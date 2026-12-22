local games

local function boot(change)
    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_minigames/config/config.general.lua",
        "raven_minigames/config/config.games.lua", "raven_minigames/config/config.presets.lua",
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
    eq({ count, presets }, { 16, 6 })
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
    eq({ note.name, note.game, note.rounds, note.label, note.keys }, { "lockpick", "ring", 2, "Open it", { "W", "A", "S", "D" } })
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

test("mistakes_in_the_config_are_named", function()
    boot(function(config)
        config.Difficulty = "easier"
        config.Games.bar.keys = { "F13" }
        config.Games.bar.zone = "wide"
        config.Presets = { ring = { game = "ring" }, door = { game = "knock", difficulty = "wild", position = "up" } }
    end)
    eq(games.problems(), {
        "Config.Difficulty: easier is not in Config.Difficulties",
        "bar: these keys can not be used: F13",
        "bar: zone has to be a number from 2 to 60",
        "preset door: the difficulty wild is not in Config.Difficulties",
        "preset door: there is no game knock",
        "preset door: there is no position up",
        "preset ring has the name of a game and is not used",
    })
    eq(games.read("door"), nil)
end)
