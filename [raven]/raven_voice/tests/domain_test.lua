for _, name in ipairs({ "pool", "rooms", "wish", "seats", "settings", "ranges", "reach", "hear" }) do
    load_module("raven_voice/shared/domain/" .. name .. ".lua")
end

local function sorted(list)
    table.sort(list)
    return list
end

test("pool_gives_each_their_own_number_and_takes_it_back", function()
    local pool = VoicePool.new(10, 0)
    eq({ pool.give(5), pool.give(6), pool.give(5) }, { 1, 2, 1 })
    eq(pool.back(5), 1)
    eq({ pool.of(5), pool.owner(1), pool.used() }, { nil, nil, 1 })
    eq(pool.back(5), nil)
    eq(pool.give(7), 1)
end)

test("pool_lets_a_number_rest_before_somebody_else_gets_it", function()
    local pool = VoicePool.new(100, 3)
    for id = 1, 5 do pool.give(id) end
    pool.back(1)
    eq(pool.give(10), 6)
    pool.back(2)
    pool.back(3)
    pool.back(4)
    eq({ pool.give(11), pool.give(12) }, { 1, 7 })
end)

test("pool_goes_beyond_2048_and_says_when_it_is_empty", function()
    local pool = VoicePool.new(65534)
    for id = 1, 5000 do pool.give(id) end
    eq({ pool.of(5000), pool.used() }, { 5000, 5000 })
    local small = VoicePool.new(2, 50)
    eq({ small.give(1), small.give(2) }, { 1, 2 })
    eq(small.give(3), nil)
    small.back(1)
    eq(small.give(3), 1)
end)

test("pool_never_runs_dry_while_players_come_and_go", function()
    local pool = VoicePool.new(2100)
    for id = 1, 2000 do pool.give(id) end
    for id = 2001, 60000 do
        pool.back(id - 2000)
        eq(pool.give(id) ~= nil, true)
    end
    eq(pool.used(), 2000)
end)

test("pool_sweep_takes_back_who_is_gone", function()
    local pool = VoicePool.new(10)
    for id = 1, 4 do pool.give(id) end
    eq(sorted(pool.sweep(function(id) return id % 2 == 0 end)), { 1, 3 })
    eq(pool.used(), 2)
end)

local function rooms()
    local out = {}
    local function note(kind)
        return function(...) out[#out + 1] = { kind, ... } end
    end
    return VoiceRooms.new({ list = note("list"), change = note("change"), off = note("off"), talk = note("talk") }), out
end

test("rooms_send_the_list_to_who_comes_and_the_change_to_the_others", function()
    local r, out = rooms()
    for id = 1, 3 do r.ready(id) end
    r.put(1, 5)
    r.put(2, 5)
    r.flush()
    eq(#out, 2)
    out[1], out[2] = nil, nil
    r.put(3, 5)
    eq(#out, 0)
    r.flush()
    local list, change
    for _, entry in pairs(out) do
        if entry[1] == "list" then list = entry else change = entry end
    end
    eq({ list[2], list[3], sorted(list[4]), list[5] }, { 3, 5, { 1, 2, 3 }, {} })
    eq({ sorted(change[2]), change[3], change[4] }, { { 1, 2 }, { 3 }, {} })
end)

test("rooms_collect_who_comes_and_goes_at_once", function()
    local r, out = rooms()
    for id = 1, 40 do r.ready(id) end
    r.put(1, 7)
    r.flush()
    for id = 2, 40 do r.put(id, 7) end
    r.put(2, 0)
    r.flush()
    local lists, changes, offs = 0, 0, 0
    for _, entry in ipairs(out) do
        if entry[1] == "list" then lists = lists + 1 elseif entry[1] == "change" then changes = changes + 1 else offs = offs + 1 end
    end
    eq({ lists, changes, offs }, { 39, 1, 1 })
end)

test("rooms_leaving_and_coming_back_within_one_flush_ends_on_the_channel", function()
    local r, out = rooms()
    r.ready(1)
    r.ready(2)
    r.put(1, 5)
    r.put(2, 5)
    r.flush()
    for i = #out, 1, -1 do out[i] = nil end
    r.put(1, 0)
    r.put(1, 5)
    r.flush()
    eq(r.at(1), 5)
    eq(out[1], { "off", 1 })
    local change
    for _, entry in ipairs(out) do if entry[1] == "change" then change = entry end end
    eq({ change[2], change[3], change[4] }, { { 2 }, { 1 }, { 1 } })
end)

test("rooms_everybody_knows_a_voice_before_it_talks", function()
    local r, out = rooms()
    r.ready(1)
    r.ready(2)
    r.put(1, 5)
    r.flush()
    r.put(2, 5)
    eq(r.talk(2, true), true)
    eq(out[#out], { "talk", { 1 }, 2, true })
    eq(out[#out - 1][1] ~= "talk", true)
    eq({ r.talk(2, true), r.talk(9, true) }, { false, false })
    eq(r.members(5), { [1] = false, [2] = true })
end)

test("rooms_send_nothing_to_a_game_that_does_not_listen_yet", function()
    local r, out = rooms()
    r.put(1, 5)
    r.put(2, 5)
    r.flush()
    eq(#out, 0)
    r.ready(1)
    eq({ out[1][1], out[1][2], out[1][3], sorted(out[1][4]) }, { "list", 1, 5, { 1, 2 } })
    r.ready(1)
    eq(#out, 1)
end)

test("rooms_keep_nothing_of_an_empty_channel", function()
    local r = rooms()
    r.put(1, 5)
    eq(r.leave(1), 5)
    eq({ r.members(5), r.waiting(), next(r.everyone()) }, { {}, false, nil })
end)

test("wish_channel_takes_numbers_only", function()
    local top = 1000
    eq({ VoiceWish.channel(5, top), VoiceWish.channel("7", top), VoiceWish.channel(2.0, top), VoiceWish.channel(101.5, top), VoiceWish.channel(0, top) }, { 5, 7, 2, 101.5, 0 })
    for _, bad in ipairs({ -1, 1001, 0 / 0, math.huge, -math.huge, "x", {}, true }) do
        eq(VoiceWish.channel(bad, top), nil, tostring(bad))
    end
    eq(math.type(VoiceWish.channel(5.0, top)), "integer")
end)

local function clock()
    local time, timers = 0, {}
    return function() return time end, function(ms, fn) timers[#timers + 1] = { time + ms, fn } end, function(ms)
        time = time + ms
        local due = timers
        timers = {}
        for _, timer in ipairs(due) do
            if timer[1] <= time then timer[2]() else timers[#timers + 1] = timer end
        end
    end
end

test("wish_pace_lets_the_first_through_and_only_the_last_after", function()
    local now, later, pass = clock()
    local pace = VoiceWish.pace({ 2, 1000 }, later, now)
    local done = {}
    local function run(value) done[#done + 1] = value end
    for i = 1, 50 do pace.ask(1, i, run) end
    eq(done, { 1, 2 })
    pass(1000)
    eq(done, { 1, 2, 50 })
    pace.ask(1, 60, run)
    eq(done, { 1, 2, 50, 60 })
end)

test("wish_pace_forgets_what_a_script_decided_over", function()
    local now, later, pass = clock()
    local pace = VoiceWish.pace({ 1, 1000 }, later, now)
    local done = {}
    local function run(value) done[#done + 1] = value end
    pace.ask(1, "a", run)
    pace.ask(1, "b", run)
    pace.forget(1)
    pass(2000)
    eq(done, { "a" })
    pace.ask(1, "c", run)
    pace.ask(1, "d", run)
    pace.leave(1)
    pass(2000)
    eq(done, { "a", "c" })
end)

test("wish_pace_counts_each_player_alone", function()
    local now, later = clock()
    local pace = VoiceWish.pace({ 1, 1000 }, later, now)
    local done = 0
    for id = 1, 100 do pace.ask(id, id, function() done = done + 1 end) end
    eq(done, 100)
end)

test("seats_come_back_for_who_is_still_here", function()
    local rows = VoiceSeats.pack({ [1] = 5, [2] = 9 }, { [2] = 77 }, { [1] = 1100, [3] = 900 })
    local back = VoiceSeats.unpack(rows, function(id) return id ~= 9 end, 1000, tonumber)
    table.sort(back, function(a, b) return a.id < b.id end)
    eq(back, { { id = 1, radio = 5, call = 0, seconds = 100 }, { id = 2, radio = 9, call = 77, seconds = 0 }, { id = 3, radio = 0, call = 0, seconds = 1 } })
    eq(VoiceSeats.unpack({ { "x" }, 5, {} }, function() return true end, 0, tonumber), {})
    eq(VoiceSeats.unpack(false, function() return true end, 0, tonumber), {})
end)

local function config(change)
    Config = nil
    for _, name in ipairs({ "general", "features", "radio", "look" }) do load_module("raven_voice/config/config." .. name .. ".lua") end
    if change then change(Config) end
    return Config
end

local function read(convars, change)
    local wrong = {}
    local settings = VoiceSettings.read(config(change), function(name) return (convars or {})[name] end, function(text) wrong[#wrong + 1] = text end)
    return settings, wrong
end

test("settings_of_the_files_are_right_as_they_are", function()
    local settings, wrong = read()
    eq(wrong, {})
    eq({ settings.keys.range, settings.volume.radio, settings.features.radio, settings.native, settings.decides.radio }, { "Z", 60, true, true, false })
end)

test("settings_a_convar_wins_when_it_is_set", function()
    local settings, wrong = read({ voice_enableRadios = "0", voice_defaultCycle = "F11", voice_defaultRadioVolume = "35", voice_refreshRate = "300", voice_enableUi = "false",
        voice_externalAddress = "10.0.0.5:30120", voice_externalPort = "30120", voice_disableVehicleRadioAnim = "1", voice_allowSetIntent = "" })
    eq(wrong, {})
    eq({ settings.features.radio, settings.keys.range, settings.volume.radio, settings.refresh, settings.features.plate, settings.external.port, settings.inVehicles, settings.features.intent },
        { false, "F11", 35, 300, false, 30120, false, true })
end)

test("settings_a_volume_written_as_a_part_of_one_counts_in_percent", function()
    local settings = read({ voice_defaultRadioVolume = "0.3", voice_defaultCallVolume = "1.0" })
    eq({ settings.volume.radio, settings.volume.call }, { 30, 100 })
end)

test("settings_say_what_is_wrong_and_go_on", function()
    local settings, wrong = read({ voice_enableCalls = "maybe", voice_defaultCallVolume = "900" }, function(c)
        c.Refresh = "fast"
        c.Features.radoi = true
        c.Limits.channel = { 0 }
        c.Audio = "loud"
        c.Volume.radio = 300
    end)
    eq({ settings.refresh, settings.features.calls, settings.volume.call, settings.volume.radio, settings.limits.channel }, { 200, true, 60, 60, { 6, 3000 } })
    eq(#wrong, 7)
end)

test("settings_the_page_never_looks_more_often_than_it_should", function()
    eq({ (read({ voice_refreshRate = "0" })).refresh, (read({ voice_refreshRate = "999999" })).refresh }, { 50, 2000 })
end)

test("settings_ranges_are_checked", function()
    local wrong = {}
    local function say(text) wrong[#wrong + 1] = text end
    eq(VoiceSettings.ranges({ { 3, "A" }, { "x", "B" }, { 5, "C" } }, say), { { 3.0, "A" }, { 5.0, "C" } })
    eq(VoiceSettings.ranges(nil, say), { { 3.0, "Normal" } })
    eq(#wrong, 2)
end)

test("settings_audio_leaves_the_owner_alone", function()
    local function pick(convars, audio, mine)
        return VoiceSettings.audio(audio, function(name) return convars[name] end, mine)
    end
    eq(pick({}, "native"), { set = "voice_useNativeAudio" })
    eq(pick({}, "3d"), { set = "voice_use3dAudio" })
    eq(pick({}, false), {})
    eq(pick({ voice_use2dAudio = "true" }, "native"), {})
    eq(pick({ voice_useNativeAudio = "false" }, "native"), {})
    eq(pick({ voice_useNativeAudio = "true" }, "native", "voice_useNativeAudio"), { set = "voice_useNativeAudio" })
    eq(pick({ voice_useNativeAudio = "true" }, "2d", "voice_useNativeAudio"), { set = "voice_use2dAudio", clear = "voice_useNativeAudio" })
end)

test("settings_another_sound_in_a_convar_takes_the_other_ranges", function()
    eq((read({ voice_use3dAudio = "true" })).native, false)
    eq((read({ voice_useNativeAudio = "true" })).native, true)
    eq((read({ voice_useNativeAudio = "false" })).native, false)
end)

test("ranges_go_round_and_keep_a_distance_of_a_script_apart", function()
    local r = VoiceRanges.new({ { 1.0, "A" }, { 2.0, "B" }, { 3.0, "C" } }, 2)
    r.cycle()
    r.cycle()
    eq(r.now(), { index = 1, distance = 1.0, mode = "A" })
    r.override(20.0, true)
    eq({ r.now(), r.cycle() }, { { index = 1, distance = 20.0, mode = "Custom" }, false })
    r.clear()
    eq({ r.cycle(), r.now().mode }, { true, "B" })
    r.lock(true)
    eq(r.cycle(), false)
    r.lock(false)
    eq(r.cycle(), true)
end)

test("ranges_can_be_added_and_taken_away", function()
    local list = { { 1.0, "A" }, { 2.0, "B" } }
    local r = VoiceRanges.new(list, 2)
    eq({ r.add(9.0, "C"), r.add(5.0, "A") }, { 3, 1 })
    eq(list, { { 5.0, "A" }, { 2.0, "B" }, { 9.0, "C" } })
    eq({ r.remove("A"), r.now().mode }, { true, "B" })
    eq({ r.remove("B"), r.now().mode }, { true, "C" })
    eq({ r.remove("C"), r.remove("X"), r.now().mode }, { false, false, "C" })
end)

test("ranges_start_somewhere_that_exists", function()
    eq(VoiceRanges.new({ { 1.0, "A" } }, 9).now().mode, "A")
    eq(VoiceRanges.new({ { 1.0, "A" } }, -2).now().mode, "A")
end)

test("reach_tells_differences_only", function()
    local log = {}
    local r = VoiceReach.new(function(key) log[#log + 1] = "+" .. key end, function(key) log[#log + 1] = "-" .. key end)
    r.want("a") r.want("b")
    eq(r.settle(), 2)
    r.want("a") r.want("b")
    eq(r.settle(), 0)
    r.want("b")
    r.settle()
    eq({ log[3], r.has("a"), r.has("b"), r.count() }, { "-a", false, true, 1 })
    r.lost()
    r.want("b")
    eq({ r.settle(), log[4] }, { 1, "+b" })
end)

test("hear_the_strongest_reason_wins", function()
    local loud = { radio = 0.6, call = 0.4 }
    eq({ VoiceHear.decide({}, loud) }, { -1.0 })
    eq({ VoiceHear.decide({ call = true }, loud) }, { 0.4, "call" })
    eq({ VoiceHear.decide({ call = true, talking = true, radio = true }, loud) }, { 0.6, "radio" })
    eq({ VoiceHear.decide({ call = true, talking = true, radio = false }, loud) }, { 0.4, "call" })
    eq({ VoiceHear.decide({ off = true, talking = true, radio = true, call = true }, loud) }, { 0.0 })
end)

test("hear_takes_the_radio_sound_off_a_moment_later", function()
    local log, later = {}, {}
    local h = VoiceHear.new({
        volume = function(id, volume) log[#log + 1] = ("v%d=%s"):format(id, volume) end,
        effect = function(id, effect) log[#log + 1] = ("e%d=%s"):format(id, tostring(effect)) end,
        later = function(fn) later[#later + 1] = fn end,
    })
    h.set(1, 0.6, "radio")
    h.set(1, 0.6, "radio")
    eq(log, { "v1=0.6", "e1=radio" })
    h.set(1, -1.0, nil)
    eq(log[3], "v1=-1.0")
    h.set(1, 0.6, "radio")
    later[1]()
    eq({ h.effect(1), #log }, { "radio", 4 })
    h.set(1, -1.0, nil)
    later[2]()
    eq({ h.effect(1), log[#log] }, { nil, "e1=nil" })
end)
