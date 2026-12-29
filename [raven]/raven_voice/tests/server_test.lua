local kit = load_module("raven_voice/tests/kit.lua")

local PMA = "pma-voice"

local function sorted(list)
    table.sort(list)
    return list
end

local function events()
    local names = {}
    for _, entry in ipairs(kit.take()) do names[#names + 1] = entry[1] .. ":" .. entry[2] end
    return sorted(names)
end

local function trio(options)
    local world = kit.server(options)
    for id = 1, 3 do kit.join(id) end
    kit.take()
    return world
end

local function radioOf(id) return kit.state(id).radioChannel end

test("a_player_gets_a_voice_channel_and_the_states_of_pma_voice", function()
    kit.server()
    kit.join(1)
    kit.join(2)
    local state = kit.state(2)
    eq({ state.assignedChannel, state.radio, state.call, state.radioChannel, state.callChannel, state.voiceIntent }, { 2, 60, 60, 0, 0, "speech" })
end)

test("a_script_puts_players_on_a_channel_under_the_old_name", function()
    trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.call(PMA, "setPlayerRadio", 2, 5)
    kit.pass(60)
    eq({ radioOf(1), radioOf(2) }, { 5, 5 })
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5), { [1] = false, [2] = false })
    eq(kit.call(PMA, "GetPlayersInRadioChannel", 6), {})
    eq(events(), { "raven_voice:list:1", "raven_voice:list:2" })
    eq(kit.call("raven_voice", "getRadioChannel", 2), 5)
end)

test("every_export_of_pma_voice_answers_under_each_name", function()
    trio()
    for _, name in ipairs({ "isValidPlayer", "getPlayersInRadioChannel", "GetPlayersInRadioChannel", "setPlayerCall", "setPlayerRadio", "addChannelCheck", "removeChannelCheck", "overrideRadioNameGetter" }) do
        for _, resource in ipairs({ PMA, "raven_voice", "tokovoip_script" }) do
            local found = false
            for _, handler in ipairs(kit.world.events[("__cfx_export_%s_%s"):format(resource, name)] or {}) do handler(function() found = true end) end
            eq(found, true, resource .. ":" .. name)
        end
    end
end)

test("a_game_asks_for_a_channel_and_leaves_it", function()
    trio()
    kit.net(1, "pma-voice:setPlayerRadio", 5)
    eq(radioOf(1), 5)
    kit.net(1, "pma-voice:setPlayerRadio", 0)
    eq(radioOf(1), 0)
    kit.pass(60)
    eq(events(), { "raven_voice:off:1" })
end)

test("nonsense_from_a_game_changes_nothing", function()
    trio()
    kit.net(1, "pma-voice:setPlayerRadio", 5)
    for _, bad in ipairs({ "abc", -5, 0 / 0, math.huge, {}, true, 1e300 }) do
        kit.net(1, "pma-voice:setPlayerRadio", bad)
        kit.net(1, "pma-voice:setPlayerCall", bad)
        kit.pass(4000)
    end
    kit.net(1, "pma-voice:setPlayerRadio")
    kit.net(1, "pma-voice:setTalkingOnRadio", { 1 })
    eq({ radioOf(1), kit.state(1).callChannel }, { 5, 0 })
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5), { [1] = false })
end)

test("a_script_hears_of_its_mistake", function()
    trio()
    eq(pcall(kit.call, PMA, "setPlayerRadio", 1, "x"), false)
    eq(pcall(kit.call, PMA, "setPlayerCall", "x", 1), false)
end)

test("with_the_server_deciding_a_game_is_refused_and_a_script_is_not", function()
    local world = trio({ config = function(c) c.ServerDecides = { radio = true, calls = true } end })
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.net(1, "pma-voice:setPlayerRadio", 911)
    kit.net(1, "pma-voice:setPlayerRadio", 912)
    kit.net(1, "pma-voice:setPlayerCall", 44)
    eq({ radioOf(1), kit.state(1).callChannel }, { 5, 0 })
    local refused = kit.take("raven_voice:refused")
    eq({ #refused, refused[1][2], refused[1][3] }, { 3, 1, 1 })
    eq(#world.lines, 2)
    kit.net(1, "pma-voice:setPlayerRadio", 0)
    eq(radioOf(1), 0)
end)

test("a_state_a_game_writes_itself_is_put_right", function()
    local world = trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.state(1):set("radioChannel", 911, true)
    kit.state(1):set("assignedChannel", 2, true)
    kit.state(1):set("callChannel", 3, true)
    eq(kit.call(PMA, "getPlayersInRadioChannel", 911), {})
    kit.pass(600)
    eq({ radioOf(1), kit.state(1).assignedChannel, kit.state(1).callChannel, #world.lines }, { 5, 1, 0, 3 })
end)

test("a_state_written_again_and_again_costs_one_answer_each_time", function()
    local world = trio()
    local before = world.writes
    for i = 1, 100 do kit.state(1):set("radioChannel", 900 + i, true) end
    kit.pass(600)
    eq({ world.writes - before, radioOf(1) }, { 101, 0 })
end)

test("a_check_of_a_script_decides_and_a_refused_player_is_on_nothing", function()
    trio()
    kit.world.caller = "raven_radiolist"
    kit.call(PMA, "addChannelCheck", 5, function(id) return id == 1 end)
    kit.world.caller = nil
    kit.call(PMA, "setPlayerRadio", 2, 9)
    kit.pass(60)
    kit.take()
    kit.net(1, "pma-voice:setPlayerRadio", 5)
    kit.net(2, "pma-voice:setPlayerRadio", 5)
    kit.pass(60)
    eq({ radioOf(1), radioOf(2) }, { 5, 0 })
    eq(events(), { "pma-voice:radioChangeRejected:2", "raven_voice:list:1", "raven_voice:off:2", "raven_voice:refused:2" })
    kit.world.invoking = nil
    kit.fire("onResourceStop", "raven_radiolist")
    kit.net(2, "pma-voice:setPlayerRadio", 5)
    eq(radioOf(2), 5)
end)

test("a_check_that_fails_lets_nobody_in", function()
    local world = trio()
    kit.call(PMA, "addChannelCheck", 5, function() error("broken") end)
    kit.net(1, "pma-voice:setPlayerRadio", 5)
    eq({ radioOf(1), #world.lines }, { 0, 1 })
    kit.call(PMA, "removeChannelCheck", 5)
    kit.net(1, "pma-voice:setPlayerRadio", 5)
    eq(radioOf(1), 5)
end)

test("a_check_that_waits_does_not_move_somebody_who_went_on", function()
    trio()
    kit.call(PMA, "addChannelCheck", 5, function() Wait(500) return true end)
    -- a check can only wait in a thread of its own, the way the game runs an event
    kit.net(1, "pma-voice:setPlayerRadio", 5)
    kit.net(1, "pma-voice:setPlayerRadio", 7)
    kit.net(2, "pma-voice:setPlayerRadio", 5)
    kit.net(3, "pma-voice:setPlayerRadio", 5)
    kit.leave(3)
    kit.pass(1000)
    eq({ radioOf(1), radioOf(2) }, { 7, 5 })
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5), { [2] = false })
end)

test("a_hook_can_refuse_and_hears_afterwards", function()
    local heard = {}
    trio({ hooks = function(h)
        h.WillJoinRadio = function(id, channel, before) heard[#heard + 1] = { "will", id, channel, before } return channel ~= 13 end
        h.JoinedRadio = function(id, channel, before) heard[#heard + 1] = { "done", id, channel, before } end
    end })
    kit.call(PMA, "setPlayerRadio", 1, 12)
    kit.call(PMA, "setPlayerRadio", 1, 13)
    eq(heard, { { "will", 1, 12, 0 }, { "done", 1, 12, 0 }, { "will", 1, 13, 12 }, { "done", 1, 0, 12 } })
end)

test("talking_goes_to_the_others_on_the_channel_only", function()
    trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.call(PMA, "setPlayerRadio", 2, 5)
    kit.call(PMA, "setPlayerRadio", 3, 6)
    kit.pass(60)
    kit.take()
    kit.net(1, "pma-voice:setTalkingOnRadio", true)
    kit.net(1, "pma-voice:setTalkingOnRadio", true)
    eq(kit.take(), { { "pma-voice:setTalkingOnRadio", 2, 1, true } })
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5), { [1] = true, [2] = false })
    kit.net(3, "pma-voice:setPlayerRadio", 0)
    kit.take()
    kit.net(3, "pma-voice:setTalkingOnRadio", true)
    eq(kit.take(), {})
end)

test("a_game_that_floods_talking_ends_on_its_last_word", function()
    trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.call(PMA, "setPlayerRadio", 2, 5)
    kit.pass(60)
    kit.take()
    for i = 1, 501 do kit.net(1, "pma-voice:setTalkingOnRadio", i % 2 == 1) end
    eq(#kit.take(), 12)
    kit.pass(3100)
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5)[1], true)
    kit.net(1, "pma-voice:setTalkingOnRadio", false)
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5)[1], false)
end)

test("a_game_that_floods_channels_ends_on_its_last_wish", function()
    local world = trio()
    local before = world.writes
    for i = 1, 500 do kit.net(1, "pma-voice:setPlayerRadio", i) end
    eq({ radioOf(1), world.writes - before }, { 6, 6 })
    kit.pass(3100)
    eq(radioOf(1), 500)
end)

test("what_a_script_decides_counts_over_an_older_wish", function()
    trio()
    for i = 1, 10 do kit.net(1, "pma-voice:setPlayerRadio", i) end
    kit.call(PMA, "setPlayerRadio", 1, 77)
    kit.pass(5000)
    eq(radioOf(1), 77)
end)

test("who_leaves_gives_everything_back_and_is_never_seated_again", function()
    trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.call(PMA, "setPlayerRadio", 2, 5)
    kit.call(PMA, "setPlayerCall", 1, 8)
    kit.pass(60)
    kit.take()
    -- another script takes the player out of the call after they left, while the server still knows the id
    AddEventHandler("playerDropped", function()
        kit.call(PMA, "setPlayerCall", source, 0)
        kit.call(PMA, "setPlayerRadio", source, 5)
    end)
    kit.leave(1)
    kit.pass(60)
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5), { [2] = false })
    eq({ kit.call(PMA, "isValidPlayer", 1), kit.call("raven_voice", "getVoiceChannel", 1) }, {})
    local change = kit.take("raven_voice:change")
    eq(change, { { "raven_voice:change", 2, 1, {}, { 1 } } })
end)

test("a_player_without_a_goodbye_is_found_by_the_sweep", function()
    trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.world.players[1] = nil
    kit.pass(61000)
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5), {})
    eq(kit.call("raven_voice", "getVoiceChannel", 1), nil)
end)

test("an_id_that_comes_again_starts_from_nothing", function()
    trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.leave(1)
    kit.join(1)
    eq({ radioOf(1), kit.call(PMA, "isValidPlayer", 1).radio }, { 0, 0 })
end)

test("calls_work_like_the_radio", function()
    trio()
    kit.call(PMA, "setPlayerCall", 1, 88)
    kit.call(PMA, "setPlayerCall", 2, 88)
    kit.pass(60)
    eq(kit.state(1).callChannel, 88)
    eq(kit.call("raven_voice", "getPlayersInCall", 88), { [1] = true, [2] = true })
    kit.call(PMA, "setPlayerCall", 1, 0)
    kit.pass(60)
    eq(kit.call("raven_voice", "getPlayersInCall", 88), { [2] = true })
end)

test("a_feature_that_is_off_does_nothing", function()
    trio({ config = function(c) c.Features.radio = false end })
    eq(kit.call(PMA, "setPlayerRadio", 1, 5), false)
    kit.net(1, "pma-voice:setPlayerRadio", 5)
    kit.net(1, "pma-voice:setTalkingOnRadio", true)
    eq({ radioOf(1), #kit.take() }, { 0, 0 })
    kit.call(PMA, "setPlayerCall", 1, 5)
    eq(kit.state(1).callChannel, 5)
end)

test("a_convar_that_turns_the_radio_off_takes_everybody_off_it", function()
    local world = trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    world.convars.voice_enableRadios = "0"
    world.convarChanged()
    kit.pass(300)
    eq({ radioOf(1), kit.call(PMA, "setPlayerRadio", 1, 5) }, { 0, false })
end)

test("staff_mute_for_a_time_and_let_go_again", function()
    local world = trio()
    local mute = world.commands.muteply
    eq(mute.restricted, true)
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.call(PMA, "setPlayerRadio", 2, 5)
    kit.net(1, "pma-voice:setTalkingOnRadio", true)
    mute.fn(9, { "1", "60" })
    eq({ world.mumble[1], kit.state(1).muted, kit.call(PMA, "getPlayersInRadioChannel", 5)[1] }, { true, true, false })
    eq(world.told[#world.told], { "pma-voice:playerMuted", 1, 9, true, 60 })
    kit.net(1, "pma-voice:setTalkingOnRadio", true)
    eq(kit.call(PMA, "getPlayersInRadioChannel", 5)[1], false)
    kit.pass(60100)
    eq({ world.mumble[1], kit.state(1).muted }, { false, false })
end)

test("the_timer_of_an_older_mute_does_not_end_a_newer_one", function()
    local world = trio()
    local mute = world.commands.muteply.fn
    mute(0, { "1", "10" })
    mute(0, { "1" })
    eq(world.mumble[1], false)
    mute(0, { "1", "100" })
    kit.pass(20000)
    eq(world.mumble[1], true)
    mute(0, { "77" })
    mute(0, {})
end)

test("a_restart_takes_nobody_off_and_keeps_a_mute", function()
    local world = trio()
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.call(PMA, "setPlayerRadio", 2, 5)
    kit.call(PMA, "setPlayerCall", 2, 70)
    world.commands.muteply.fn(0, { "3", "600" })
    kit.fire("onResourceStop", "raven_voice")
    local text, bags = world.convars.raven_voice_seats, world.bags
    eq(type(text), "table")
    bags[2].radioChannel = 912
    local next = kit.server({ players = { 1, 2, 3 }, bags = bags, convars = { raven_voice_seats = text } })
    eq({ radioOf(1), radioOf(2), kit.state(2).callChannel, next.convars.raven_voice_seats }, { 5, 5, 70, "" })
    eq(sorted({ next.bags[1].assignedChannel, next.bags[2].assignedChannel, next.bags[3].assignedChannel }), { 1, 2, 3 })
    kit.net(1, "raven_voice:ready")
    kit.pass(60)
    eq({ kit.take()[1][1], next.mumble[3] }, { "raven_voice:list", true })
    kit.pass(601000)
    eq(next.mumble[3], false)
end)

test("players_who_were_here_before_the_start_get_a_channel", function()
    kit.server({ players = { 4, 9 }, bags = { [4] = { radioChannel = 33, pmaVoiceInit = true } } })
    eq({ kit.state(4).assignedChannel, kit.state(9).assignedChannel, radioOf(4) }, { 1, 2, 0 })
end)

test("scripts_hear_of_the_start_and_stop_under_the_old_name", function()
    local world = trio()
    local heard = {}
    for _, name in ipairs({ "onResourceStart", "onServerResourceStart", "onResourceStop", "onServerResourceStop" }) do
        AddEventHandler(name, function(resource) if resource == PMA then heard[#heard + 1] = name end end)
    end
    kit.fire("onResourceStart", "raven_voice")
    kit.fire("onServerResourceStart", "raven_voice")
    kit.fire("onResourceStop", "raven_voice")
    kit.fire("onResourceStop", "something_else")
    eq(heard, { "onResourceStart", "onServerResourceStart", "onResourceStop", "onServerResourceStop" })
    eq(#world.lines, 0)
end)

test("two_voice_resources_are_noticed", function()
    local world = trio({ folders = { "raven_core", PMA } })
    eq({ #world.lines, world.lines[1]:match("^warning start: The folder pma%-voice") ~= nil }, { 1, true })
    AddEventHandler("__cfx_export_pma-voice_isValidPlayer", function(set) set(function() end) end)
    kit.fire("onServerResourceStart", PMA)
    eq(world.lines[2]:match("^error start: pma%-voice runs too") ~= nil, true)
    -- started before this one, it is found at the start and its start event still comes
    kit.fire("onServerResourceStart", PMA)
    eq(#world.lines, 2)
end)

test("the_sound_is_set_at_once_and_only_when_nobody_chose_one", function()
    eq(kit.server().convars.voice_useNativeAudio, "true")
    local world = kit.server({ convars = { voice_use3dAudio = "true" } })
    eq(world.convars.voice_useNativeAudio, nil)
end)

test("names_go_along_when_they_are_wanted", function()
    trio({ config = function(c) c.Features.names = true end })
    kit.call(PMA, "overrideRadioNameGetter", 1, function(id) return "Unit " .. id end)
    kit.call(PMA, "setPlayerRadio", 1, 5)
    kit.pass(60)
    eq(kit.take("raven_voice:list")[1][7], { "Unit 1" })
    kit.call(PMA, "setPlayerRadio", 2, 5)
    kit.pass(60)
    eq(kit.take("raven_voice:change")[1], { "raven_voice:change", 1, 1, { 2 }, {}, { "Unit 2" } })
end)
