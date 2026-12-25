local handlers, flags, warnings, exported, admins, licenses, now, round

local function boot(score, extra)
    handlers, flags, warnings, exported, admins, now = {}, {}, {}, {}, {}, 1000
    licenses = { [7] = "license:a", [8] = "license:b" }
    Config = { AntiCheat = { Score = score } }
    for k, v in pairs(extra or {}) do Config.AntiCheat[k] = v end
    Core = {
        IsPlayerAdmin = function(id) return admins[id] == true end,
        Flag = function(...) flags[#flags + 1] = { ... } return true end,
    }
    Console = { warning = function(_, text, ...) warnings[#warnings + 1] = text:format(...) end }
    GetGameTimer = function() return now end
    GetPlayerName = function(id) return licenses[id] and "x" or nil end
    GetPlayerIdentifierByType = function(id) return licenses[tonumber(id)] end
    AddEventHandler = function(name, fn) handlers[name] = fn end
    Wait = coroutine.yield
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        round = function() assert(coroutine.resume(thread)) end
        round()
    end
    exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
    load_module("raven_core/server/modules/score.lua")
end

local function flag(...)
    for _, reason in ipairs({ ... }) do handlers["esx:playerFlagged"](7, reason) end
end

test("no_score_until_it_is_turned_on", function()
    for _, value in ipairs({ false, "x", {}, { Enabled = false } }) do
        boot(value)
        eq({ next(handlers), next(exported) }, {})
    end
    boot(true, { Enabled = false })
    eq(next(handlers), nil)
    boot(true)
    eq(type(handlers["esx:playerFlagged"]), "function")
end)

test("several_reasons_reach_the_limit", function()
    boot({ Enabled = true, Limit = 60 })
    flag("a", "b")
    eq(#flags, 0)
    flag("c")
    eq(flags, { { 7, "score", "60 points: a 20, b 20, c 20", "log" } })
    flag("a", "b")
    eq(#flags, 1, "it starts again from zero")
    flag("c")
    eq(#flags, 2)
end)

test("one_or_two_checks_never_fill_it", function()
    boot({ Enabled = true, Limit = 100, Points = { a = 100, b = 100 } })
    for _ = 1, 50 do flag("a", "b") end
    eq(#flags, 0)
    eq((exported.getAntiCheatScore(7)), 400)
    boot({ Enabled = true, Limit = 100, Reasons = 1, Points = { a = 100 } })
    for _ = 1, 50 do flag("a") end
    eq(#flags, 0, "two is the least")
end)

local CLIENT <const> = { "guardAnim", "guardBones", "guardSilent", "guardDecoy", "ammo", "weaponskin_self", "skin", "skinReport", "weaponskinReport", "logsStopped" }
local MANUAL <const> = { Enabled = true, Action = "kick", Limit = 100, Reasons = 3, Repeat = 2, Minutes = 30 }

test("what_the_client_says_is_not_enough_alone", function()
    for _, score in ipairs({ true, MANUAL, { Enabled = true, Groups = { client = { Max = 40 } } } }) do
        boot(score)
        for _ = 1, 5 do flag(table.unpack(CLIENT)) end
        eq({ #flags, (exported.getAntiCheatScore(7)) }, { 0, 40 })
    end
    boot({ Enabled = true, Groups = { client = { Max = 500 } } })
    for _ = 1, 5 do flag(table.unpack(CLIENT)) end
    eq({ #flags, (exported.getAntiCheatScore(7)) }, { 0, 99 }, "also when the config says more")
end)

test("one_server_check_next_to_the_client_is_not_enough", function()
    boot(MANUAL)
    for _ = 1, 5 do flag("guardAnim", "guardSilent", "honeypot") end
    eq(#flags, 0)
    flag("weaponEvent")
    eq({ #flags, flags[1][4] }, { 1, "kick" })
end)

test("one_cause_is_one_reason", function()
    boot(MANUAL)
    for _ = 1, 9 do flag("noclip", "godmode", "invisible") end
    eq({ #flags, (exported.getAntiCheatScore(7)) }, { 0, 40 })
    boot(MANUAL)
    for _ = 1, 9 do flag("speed", "fly", "fastMelee", "meleeReach", "farmEarly", "farmFar") end
    eq({ #flags, (exported.getAntiCheatScore(7)) }, { 0, 40 })
end)

test("groups_of_the_config_are_added", function()
    boot({ Enabled = true, Limit = 100, Groups = { mine = { Max = 25, Reasons = { "a", "b", "c", "d", "e" } }, hidden = { Reasons = { "f" } }, broken = 5 } })
    for _ = 1, 5 do flag("a", "b", "c", "d", "e") end
    eq((exported.getAntiCheatScore(7)), 25)
    for _ = 1, 5 do flag("f", "noclip") end
    eq({ #flags, #warnings, (exported.getAntiCheatScore(7)) }, { 0, 1, 65 })
end)

test("an_own_group_takes_a_reason_out_of_a_built_in_one", function()
    for _, name in ipairs({ "mine", "a", "zz", "own", "soft", "x1", "x2" }) do
        boot({ Enabled = true, Groups = { client = { Max = 40, Reasons = { "ammo", "skin" } }, hidden = {}, connection = {}, [name] = { Max = 5, Reasons = { "ammo" } } } })
        for _ = 1, 3 do flag("ammo") end
        eq({ (exported.getAntiCheatScore(7)), #warnings }, { 5, 0 }, name)
    end
    boot({ Enabled = true, Groups = { one = { Max = 5, Reasons = { "ammo" } }, two = { Max = 7, Reasons = { "ammo" } } } })
    flag("ammo")
    eq({ (exported.getAntiCheatScore(7)), #warnings }, { 7, 1 })
end)

test("a_group_that_gives_nothing_is_no_reason", function()
    boot({ Enabled = true, Groups = { client = { Max = 0 } } })
    flag("honeypot", "honeypot", "weaponEvent", "guardSilent")
    eq(#flags, 0)
    flag("a")
    eq(#flags, 1)
end)

test("a_flag_that_kicks_or_bans_gives_no_points", function()
    boot({ Enabled = true, Limit = 20 }, { Actions = { a = "ban", b = "kick" } })
    flag("a", "b")
    handlers["esx:playerFlagged"](7, "c", nil, "kick")
    eq((exported.getAntiCheatScore(7)), 0)
    Core.IsBeingBanned = function(id) return id == 7 end
    flag("c", "d", "e")
    eq((exported.getAntiCheatScore(7)), 0)
    boot({ Enabled = true, Limit = 20 }, { Action = "kick" })
    flag("a")
    eq((exported.getAntiCheatScore(7)), 0)
end)

test("a_score_that_is_not_written_is_not_lost", function()
    boot({ Enabled = true, Limit = 60 })
    local taken = false
    Core.Flag = function(...) flags[#flags + 1] = { ... } return taken end
    flag("a", "b", "c")
    eq({ #flags, (exported.getAntiCheatScore(7)) }, { 1, 60 })
    taken = true
    flag("d")
    eq({ #flags, (exported.getAntiCheatScore(7)) }, { 2, 0 })
    boot({ Enabled = true, Limit = 60 }, { Actions = { score = false } })
    flag("a", "b", "c", "d")
    eq({ #flags, (exported.getAntiCheatScore(7)) }, { 0, 80 })
end)

test("people_without_points_are_forgotten", function()
    boot({ Enabled = true, Minutes = 10 })
    flag("a")
    now = now + 5 * 60000
    round()
    eq((exported.getAntiCheatScore(7)), 10)
    now = now + 5 * 60000
    round()
    eq((exported.getAntiCheatScore(7)), 0)
end)

test("points_fade", function()
    boot({ Enabled = true, Limit = 60, Minutes = 10 })
    flag("a", "b")
    now = now + 5 * 60000
    eq({ exported.getAntiCheatScore(7) }, { 20, { a = 10, b = 10 } })
    flag("c")
    eq(#flags, 0)
    now = now + 5 * 60000
    eq({ exported.getAntiCheatScore(7) }, { 10, { c = 10 } })
end)

test("a_new_visit_goes_on_where_the_last_one_ended", function()
    boot({ Enabled = true, Limit = 60 })
    flag("a", "b")
    licenses[9], licenses[7] = "license:a", nil
    handlers["esx:playerFlagged"](9, "c")
    eq({ #flags, flags[1][1] }, { 1, 9 })
end)

test("some_flags_do_not_count", function()
    boot({ Enabled = true, Limit = 20, Points = { nothing = 0 } })
    flag("nothing", "score", "a", "score")
    eq({ exported.getAntiCheatScore(7) }, { 20, { a = 20 } })
    admins[8] = true
    for _, reason in ipairs({ "a", "b", "c" }) do handlers["esx:playerFlagged"](8, reason) end
    handlers["esx:playerFlagged"](99, "a")
    handlers["esx:playerFlagged"](7, nil)
    eq({ #flags, (exported.getAntiCheatScore(8)), (exported.getAntiCheatScore("x")) }, { 0, 0, 0 })
end)

test("a_guess_gives_no_points", function()
    boot({ Enabled = true, Limit = 20, Points = { cameraFar = 50 } })
    Core.GuessReasons = { cameraFar = true }
    flag("cameraFar", "cameraFar", "a")
    eq({ exported.getAntiCheatScore(7) }, { 20, { a = 20 } })
end)

test("a_ban_and_other_mistakes_are_told", function()
    boot({ Enabled = true, Limit = 60, Action = "ban", Points = { a = "many" } })
    eq(#warnings, 2)
    flag("a", "b", "c")
    eq(flags[1][4], "log")
end)

test("the_shipped_config_is_off_and_no_single_group_kicks", function()
    boot(nil)
    joaat = function() return 1 end
    vector3 = function() end
    local text = __read("raven_core/config/server/anticheat.lua"):gsub("`([^`]+)`", 'joaat("%1")')
    assert(load(text))()
    local shipped = Config.AntiCheat
    eq({ shipped.Score.Enabled, shipped.Score.Action, shipped.Trail.Enabled }, { false, "log", false })
    shipped.Score.Enabled = true
    local groups, points = shipped.Score.Groups, shipped.Score.Points
    for name, group in pairs(groups) do
        for _, own in ipairs({ shipped.Score, true }) do
            boot(own)
            for _ = 1, 5 do flag(table.unpack(group.Reasons)) end
            eq({ #flags, (exported.getAntiCheatScore(7)), #warnings }, { 0, 40, 0 }, name)
        end
    end
    for reason, worth in pairs(points) do
        boot(true)
        flag(reason)
        eq((exported.getAntiCheatScore(7)), worth, reason)
    end
end)
