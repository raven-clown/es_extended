local handlers, flags, warnings, exported, admins, licenses, now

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

test("what_the_client_says_is_not_enough_alone", function()
    local client = { g1 = true, g2 = true, g3 = true, g4 = true }
    boot({ Enabled = true, Limit = 100, Action = "kick", Client = client })
    for _ = 1, 5 do flag("g1", "g2", "g3", "g4") end
    eq({ #flags, (exported.getAntiCheatScore(7)) }, { 0, 40 })
    flag("a", "a", "b")
    eq({ #flags, flags[1][4] }, { 1, "kick" })
    boot({ Enabled = true, Limit = 100, ClientMax = 500, Client = client })
    for _ = 1, 5 do flag("g1", "g2", "g3", "g4") end
    eq({ #flags, (exported.getAntiCheatScore(7)) }, { 0, 99 }, "also when the config says more")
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
    local client = shipped.Score.Client
    boot(shipped.Score)
    for reason in pairs(client) do flag(reason, reason, reason) end
    eq(#flags, 0)
    boot(shipped.Score)
    for _ = 1, 9 do flag("speed", "fly", "meleeReach", "fastMelee") end
    eq(#flags, 0, "a bad connection")
end)
