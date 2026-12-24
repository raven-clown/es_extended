local games

local function boot(change)
    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_minigames/config/config.general.lua",
        "raven_minigames/config/config.features.lua", "raven_minigames/config/config.games.lua", "raven_minigames/config/config.presets.lua",
    }) do
        load_module(path)
    end
    if change then
        change(Config)
    end
    load_module("raven_minigames/shared/domain/games.lua")
    games = RavenGames.new(Config)
end

test("the_shipped_config_has_nothing_wrong_and_every_game_reads", function()
    boot()
    eq(games.problems(), {})
    local count, presets = games.count()
    eq({ count, presets }, { 24, 6 })
    for name in pairs(Config.Games) do
        local note = games.read(name)
        eq({ note.name, note.game, note.position }, { name, name, "bottom-center" })
        eq(games.fastest(note) < games.longest(note), true, name)
        eq(games.fastest(note) >= note.delay, true, name)
    end
end)

test("a_preset_and_the_options_of_a_script_come_before_the_defaults", function()
    boot()
    local note, act = games.read("lockpick", { rounds = 2, label = "Open it" })
    eq({ note.name, note.game, note.rounds, note.label, note.keys }, { "lockpick", "pins", 2, "Open it", { "A", "D", "W" } })
    eq({ act.freeze, act.anim.dict }, { true, "veh@break_in@0h@p_m_one@" })
    eq(games.read("nothing"), nil)
    eq(games.read(nil), nil)
    eq(games.read({}), nil)
end)

test("one_of_a_list_is_picked", function()
    boot()
    for _ = 1, 20 do
        local name = games.pick({ "bar", "ring" })
        eq(name == "bar" or name == "ring", true)
    end
end)

test("a_difficulty_multiplies_and_an_unknown_one_is_the_usual", function()
    boot()
    local normal, hard = games.read("bar"), games.read("bar", { difficulty = "hard" })
    eq({ hard.speed, hard.pass, hard.time }, { 1.25, math.floor(1300 / 1.25 + 0.5), 17000 })
    eq(math.abs(hard.zone - normal.zone * 0.8) < 0.001, true)
    eq(games.read("bar", { difficulty = "wild" }).speed, 1.0)
end)

test("values_are_kept_in_their_limits", function()
    boot()
    local note = games.read("keys", { rounds = 1000, misses = -4, length = "7", grow = 0 / 0, time = math.huge, speed = "fast" })
    eq({ note.rounds, note.misses, note.length, note.grow, note.time, note.speed }, { 20, 0, 7, 1, note.time, 1.0 })
    eq(note.time >= 12000, true)
    eq(games.read("bar", { time = false }).time, 0)
    eq(games.read("bar", { label = false }).label, nil)
    eq(#games.read("bar", { label = ("ก"):rep(200) }).label, 180, "cut between letters")
end)

test("keys_are_known_ones_and_enough_for_the_game", function()
    boot()
    eq(games.read("bar", { keys = "f" }).keys, { "F" })
    eq(games.read("bar", { keys = { "spacebar", "F13", "SPACE" } }).keys, { "SPACE" })
    eq(games.read("bar", { keys = { "F13" } }).keys, { "E" })
    eq(games.read("balance", { keys = { "Q" } }).keys, { "A", "D" })
    eq(games.read("targets").keys, {})
    eq(games.read("wires", { keys = { "1", "2", "3" }, length = 8 }).length, 3)
end)

test("options_come_out_on_the_other_side_as_they_went_in", function()
    boot()
    local place, packed = games.pack("lockpick", { rounds = 3, label = "x", sound = false, prop = { model = "p" }, onDone = print, other = 1, anim = print })
    eq(type(place), "number")
    local name, options = games.unpack(place, packed)
    eq({ name, options }, { "lockpick", { rounds = 3, label = "x", sound = false, prop = { model = "p" } } })
    eq(games.unpack("x", nil), nil)
    local look = { look = "card", object = "reel", parts = { hint = false }, left = "Bites left" }
    _, options = games.unpack(games.pack("fishing", look))
    eq(options, look)
end)

test("the_arguments_of_older_scripts", function()
    boot()
    local old = games.old({ text = "Steal", speed = 2, success = 4, failed = 3, position = "center" })
    local note = games.read("bar", old)
    eq({ note.label, note.speed, note.rounds, note.misses, note.position }, { "Steal", 2, 4, 2, "middle-center" })
    eq(games.old({ position = "random" }).position, "random")
    eq({ games.old({ position = "left" }).position, games.old({ position = "top" }).position }, { "middle-left", "top-center" })
    eq(games.old(nil), {})
end)

test("random_is_another_place_of_the_list", function()
    boot(function(config) config.RandomPositions = { "top-left" } end)
    eq(games.read("bar", { position = "random" }).position, "top-left")
    eq(games.read("bar", { position = "somewhere" }).position, "bottom-center")
end)

test("more_to_do_gets_more_time_and_there_is_always_enough", function()
    boot()
    eq(games.read("pressure").time, 40000)
    eq(games.read("pressure", { rounds = 3 }).time, 120000)
    eq(games.read("bar", { rounds = 1 }).time, 20000)
    eq(games.read("bar", { rounds = 6, time = 25000 }).time, 25000)
    for name in pairs(Config.Games) do
        for _, difficulty in ipairs({ "easy", "normal", "hard", "extreme" }) do
            for _, options in ipairs({ { rounds = 5 }, { rounds = 20 }, { hold = 60000 }, { time = 1000 } }) do
                options.difficulty = difficulty
                local note = games.read(name, options)
                eq(note.time > (games.fastest(note) - note.delay) * 1.3, true, name)
                eq(games.longest(note) > games.fastest(note), true, name)
            end
        end
    end
end)

test("a_line_missing_in_the_config_does_not_break_a_game", function()
    boot(function(config)
        for _, game in pairs(config.Games) do
            for field in pairs(game) do
                game[field] = nil
            end
        end
    end)
    for name in pairs(Config.Games) do
        local note = games.read(name)
        eq({ note.rounds, note.speed }, { 1, 1.0 })
        eq(games.fastest(note) > 0, true)
        eq(name == "targets" or #note.keys > 0, true)
    end
    eq(games.problems()[1], "align: faster is missing")
end)

test("what_a_script_lets_the_player_do_takes_the_place_of_the_preset", function()
    boot()
    local _, act = games.read("repair", { anim = { dict = "a", clip = "b" } })
    eq({ act.scenario, act.anim.dict }, { nil, "a" })
    _, act = games.read("lockpick", { scenario = "S", freeze = false })
    eq({ act.scenario, act.anim, act.freeze }, { "S", nil, false })
end)

test("the_key_to_give_up_is_a_known_one", function()
    boot(function(config) config.CancelKey = "backspace" end)
    eq({ games.cancelKey() }, { "BACK", true })
    boot(function(config) config.CancelKey = "F13" end)
    eq({ games.cancelKey() }, { "ESCAPE", false })
    eq(games.problems(), { "Config.CancelKey: F13 can not be used, it is ESCAPE now" })
end)

test("targets_always_has_the_mouse_and_the_mark_of_pulse_stays_on_the_line", function()
    boot()
    eq(games.read("targets", { mouse = false }).mouse, true)
    eq(games.read("wires", { mouse = false }).mouse, false)
    eq(games.read("pulse", { zone = 60 }).zone, 36)
end)

test("a_look_and_its_parts_come_from_the_script_the_preset_the_game_and_the_config", function()
    boot(function(config)
        config.Look.parts.time = false
        config.Games.bar.parts = { hint = false }
        config.Presets.repair.parts = { hint = true, title = false }
    end)
    eq(games.read("ring").look, "scene")
    eq(games.read("ring", { look = "card" }).look, "card")
    eq(games.read("ring", { look = "neon" }).look, "scene")
    eq(games.read("bar").parts, { title = true, hint = false, rounds = true, misses = true, time = false, cancel = true })
    eq(games.read("repair", { parts = { time = true } }).parts, { title = false, hint = true, rounds = true, misses = true, time = true, cancel = true })
    eq(games.read("bar", { parts = "none", left = "Tries left" }).left, "Tries left")
end)

test("a_look_that_is_off_is_not_used", function()
    boot(function(config) config.Features.card = false end)
    eq(games.read("bar", { look = "card" }).look, "scene")
    boot(function(config) config.Features.scene = false end)
    eq(games.read("bar").look, "card")
    boot(function(config) config.Features.scene, config.Features.card = false, false end)
    eq(games.read("bar").look, "scene")
    eq(games.problems(), { "Config.Features: both looks are off, the scene is used" })
    boot(function(config) config.Features, config.Look = nil, nil end)
    eq({ games.read("bar").look, games.read("bar").parts.time }, { "scene", true })
end)

test("the_scene_of_a_game_shows_what_the_preset_says", function()
    boot()
    eq({ games.read("twobuttons").object, games.read("fishing").object }, { "jack", "reel" })
    eq({ games.read("fishing", { object = "boat" }).object, games.read("bar", { object = "reel" }).object }, { "jack" })
end)

test("a_preset_from_before_the_scenes_still_reels_in_a_fish", function()
    boot(function(config)
        config.Presets.fishing.object = nil
        config.Texts.left, config.Texts.seconds = nil, nil
    end)
    eq(games.read("fishing").object, "reel")
    eq({ games.read("fishing", { object = "jack" }).object, games.read("twobuttons", { icon = "fish" }).object, games.read("bar", { icon = "fish" }).object }, { "jack", "reel" })
    eq(games.problems(), {})
end)

test("a_game_that_is_off_does_not_start_and_a_preset_takes_the_other_one", function()
    boot(function(config)
        config.Features.ring, config.Features.pins = false, false
        config.Presets.door = { game = "ring", instead = "bar", keys = { "W", "A" }, rounds = 9, label = "Door", freeze = true }
    end)
    eq({ games.read("ring"), games.pick("ring"), games.off("ring"), games.off("bar"), games.off("nothing") }, { nil, nil, true, false, false })
    eq({ games.read("lockpick"), games.off("lockpick") }, { nil, true })
    local bar = games.read("bar")
    local note, act = games.read("door", { misses = 9, rounds = 8, zone = 14, keys = { "S" }, hint = "Press when the needle is in the zone", left = "Picks left", difficulty = "hard", delay = 0, color = "danger" })
    eq({ note.name, note.game, note.keys, note.rounds, note.label, note.misses, act.freeze }, { "door", "bar", { "E" }, 3, "Door", bar.misses, true })
    eq({ note.hint, note.left, note.zone, note.delay, note.color }, { bar.hint, nil, bar.zone * 0.8, 0, "danger" }, "what a script sets for a lock does not fit a beam")
    eq({ games.off({ "ring", "lockpick" }), games.off({ "ring", "bar" }), games.off({ "nothing" }), games.off({}) }, { true, false, false, false })
    for _ = 1, 20 do
        eq(games.pick({ "ring", "bar", "lockpick" }), "bar")
    end
    eq({ games.pick({ "ring" }), { games.count() } }, { nil, { 22, 6 } })
    eq(games.problems(), {})
end)

test("lockpick_and_safe_take_ring_and_code_when_their_game_is_off", function()
    boot(function(config) config.Features.pins, config.Features.dial = false, false end)
    local lock, safe = games.read("lockpick"), games.read("safe")
    eq({ lock.game, lock.length, lock.keys, lock.label }, { "ring", nil, { "W", "A", "S", "D" }, "Pick the lock" })
    eq({ safe.game, safe.label, safe.length }, { "code", "Open the safe", 4 })
    eq(games.problems(), {})
end)

test("a_word_list_gives_words_of_one_length", function()
    boot()
    local note = games.read("terminal")
    eq({ note.length, note.choices, #note.words >= 8 }, { 5, 8, true })
    for i = 1, #note.words do
        eq(#note.words[i], 5)
    end
    eq({ games.read("terminal", { length = 6 }).length, games.read("terminal", { length = 9 }).length }, { 6, 5 })
    note = games.read("terminal", { words = { "gold", "Bold", "gold", "a b", "silver", 1234 }, length = 6 })
    eq({ note.words, note.length, note.choices }, { { "GOLD", "BOLD", "1234" }, 4, 3 })
    eq(#games.read("terminal", { words = { "ONE" } }).words >= 8, true)
    eq(games.read("bar", { words = { "GOLD", "BOLD" } }).words, nil)
end)

test("the_words_and_choices_travel_from_the_server", function()
    boot()
    local _, options = games.unpack(games.pack("terminal", { words = { "GOLD", "BOLD" }, choices = 3 }))
    eq(options, { words = { "GOLD", "BOLD" }, choices = 3 })
end)

test("the_new_games_keep_to_what_their_scenes_can_show", function()
    boot()
    local function field(name, key, options)
        return games.read(name, options)[key]
    end
    eq({ field("pins", "length", { length = 10 }), field("print", "length", { length = 10 }), field("dial", "length", { length = 10 }), field("drill", "length", { length = 10 }) }, { 8, 8, 6, 5 })
    eq({ field("pins", "zone", { zone = 60 }), field("dial", "zone", { zone = 60 }), field("tension", "zone", { zone = 60 }) }, { 30, 10, 30 })
    eq({ field("breach", "length", { length = 9, grid = 3 }), field("breach", "length", { length = 9 }) }, { 5, 7 })
    eq({ field("tension", "mouse", { mouse = false }), field("breach", "mouse", { mouse = false }), field("pins", "mouse") }, { true, false, nil })
    eq(field("drill", "drain", { speed = 2 }), 45, "the bit cools down at its own pace")
end)

test("the_least_time_of_the_new_games_is_the_shortest_way_through", function()
    boot()
    local function least(name, options)
        local note = games.read(name, options)
        return games.fastest(note) - note.delay
    end
    eq({ least("pins"), least("dial"), least("print") }, {
        math.floor(5 * 1600 * (0.35 - 0.07) * 0.9), math.floor(3 * 5200 * (0.2 - 0.02) * 0.9), math.floor(4 * 1600 * (0.25 - 0.06) * 0.9),
    })
    eq({ least("tension"), least("drill"), least("signal"), least("breach"), least("terminal") }, {
        810, 8100, math.floor((1800 + 380) * 0.9), 162, 0,
    })
    eq({ least("breach", { length = 1 }), least("terminal", { rounds = 3 }) }, { 0, 684 }, "the first key can already be the right one")
end)

test("a_new_game_leaves_the_time_it_takes_to_win", function()
    boot()
    local function played(name, options)
        local note = games.read(name, options)
        return note.time - (games.fastest(note) - note.delay) * 5.9 > 0
    end
    eq({ played("pins", { time = 1000 }), played("dial", { time = 1000 }), played("print", { time = 1000 }) }, { true, true, true })
    eq({ played("pins", { speed = 0.1 }), played("dial", { speed = 0.1 }), played("print", { speed = 0.1 }) }, { true, true, true })
end)

test("a_drill_can_always_get_through", function()
    boot()
    eq({ games.read("drill", { drain = 0 }).drain, games.read("drill", { drain = 5 }).drain }, { 10, 10 })
    local fast = games.read("drill", { power = 100, difficulty = "extreme" })
    eq(fast.power * fast.speed <= 70, true, "a bit lasts long enough to let go")
    local plain = games.read("drill")
    eq({ plain.power, plain.drain, plain.time }, { 26, 45, 40000 })
    for _, options in ipairs({ { time = 1000 }, { drain = 0 }, { hold = 30000, time = 5000 }, { power = 100, difficulty = "extreme" }, { rounds = 3, time = 1000 } }) do
        local note = games.read("drill", options)
        local cooling = note.hold * 1.1 * note.power * note.speed / note.drain
        eq(note.time > (note.hold + cooling) * note.rounds, true)
    end
    eq(games.read("twobuttons", { drain = 0 }).drain, 0)
end)

test("words_that_can_not_be_used_are_named", function()
    boot(function(config)
        config.Games.terminal.words = { "GOLD", "two words", "BOLD" }
        config.Presets.vault = { game = "terminal", words = { "ONE", "FOUR" } }
    end)
    eq(games.problems(), {
        "preset vault: words needs at least two of the same length",
        "terminal: a word has 3 to 10 letters and digits, these are left out: two words",
    })
    eq(games.read("vault").words, { "GOLD", "BOLD" })
end)

test("mistakes_in_the_config_are_named", function()
    boot(function(config)
        config.Difficulty = "easier"
        config.Games.bar.keys = { "F13" }
        config.Games.bar.zone = "wide"
        config.Presets = { ring = { game = "ring" }, door = { game = "knock", difficulty = "wild", position = "up", instead = "push" } }
        config.Features.knock = true
        config.Look.style = "neon"
        config.Games.ring.object = "reel"
        config.Games.ring.parts = { titel = false }
    end)
    eq(games.problems(), {
        "Config.Difficulty: easier is not in Config.Difficulties",
        "Config.Features: there is no game or look knock",
        "Config.Look: there is no look neon",
        "bar: these keys can not be used: F13",
        "bar: zone has to be a number from 2 to 60",
        "preset door: the difficulty wild is not in Config.Difficulties",
        "preset door: there is no game knock",
        "preset door: there is no game push for instead",
        "preset door: there is no position up",
        "preset ring has the name of a game and is not used",
        "ring: there is no object reel",
        "ring: there is no part titel",
    })
    eq(games.read("door"), nil)
end)
