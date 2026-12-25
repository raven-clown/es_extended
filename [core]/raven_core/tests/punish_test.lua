local now, handlers, dropped, banned, printed, states, adminExport
local realPrint = print

local function boot(anticheat)
    now, handlers, dropped, banned, printed, states = 1000, {}, {}, {}, {}, {}
    adminExport = function(playerId, reason, detail)
        banned[#banned + 1] = { id = playerId, reason = reason, detail = detail }
        return true
    end
    Config = { Accounts = {}, RateLimits = {}, AntiCheat = anticheat or {} }
    Core = {}
    ESX = { Players = {} }
    GetGameTimer = function() return now end
    SetTimeout = function() end
    AddEventHandler = function(name, fn)
        handlers[name] = handlers[name] or {}
        handlers[name][#handlers[name] + 1] = fn
    end
    TriggerEvent = function(name, ...)
        for _, fn in ipairs(handlers[name] or {}) do
            fn(...)
        end
    end
    RegisterNetEvent = function() end
    TriggerClientEvent = function() end
    GetPlayerName = function(id) return "p" .. id end
    GetResourceState = function(name) return states[name] or "missing" end
    DropPlayer = function(id, message) dropped[#dropped + 1] = { id = id, message = message } end
    print = function(line)
        printed[#printed + 1] = line
        if line:sub(1, 3) == "ok " or line:sub(1, 5) == "FAIL " then
            realPrint(line)
        end
    end
    exports = setmetatable({
        raven_admin = setmetatable({}, {
            __index = function(_, key)
                if key == "autoBan" then
                    return function(_, ...) return adminExport(...) end
                end
            end,
        }),
    }, { __call = function() end })
    load_module("raven_core/server/modules/guard.lua")
    load_module("raven_core/server/modules/punish.lua")
end

test("log_is_the_default_and_never_drops_anyone", function()
    boot({})
    Core.Flag(7, "teleport", "500 m")
    eq(#dropped, 0)
    eq(#banned, 0)
end)

test("kick_drops_with_the_kick_message", function()
    boot({ Actions = { teleport = "kick" }, KickMessage = "bye" })
    Core.Flag(7, "teleport", "500 m")
    eq(dropped, { { id = "7", message = "bye" } })
end)

test("ban_goes_to_raven_admin_when_it_is_started", function()
    boot({ Actions = { explosion = "ban" } })
    states.raven_admin = "started"
    Core.Flag(7, "explosion", "type 4 spam")
    eq(banned, { { id = 7, reason = "explosion", detail = "type 4 spam" } })
    eq(#dropped, 0)
end)

test("ban_falls_back_to_kick_and_log_without_raven_admin", function()
    boot({ Action = "ban", KickMessage = "bye" })
    Core.Flag(7, "explosion", "type 4 spam")
    eq(#banned, 0)
    eq(dropped, { { id = "7", message = "bye" } })
    local found = false
    for _, line in ipairs(printed) do
        if line:find("not started", 1, true) then
            found = true
        end
    end
    eq(found, true, "the console says why the ban became a kick")
end)

test("ban_falls_back_to_kick_when_raven_admin_refuses_or_fails", function()
    boot({ Action = "ban", KickMessage = "bye" })
    states.raven_admin = "started"
    adminExport = function() return false, "off" end
    Core.Flag(7, "explosion")
    eq(#dropped, 1)
    adminExport = function() error("broken") end
    Core.Flag(8, "explosion")
    eq(#dropped, 2)
end)

test("nothing_kicks_while_a_ban_is_written", function()
    boot({ Actions = { honeypot = "ban", other = "kick" }, Score = { Enabled = true, Action = "kick" } })
    states.raven_admin = "started"
    Core.IsPlayerAdmin = function() return false end
    GetPlayerIdentifierByType = function() return "license:a" end
    CreateThread = function() end
    load_module("raven_core/server/modules/score.lua")
    for _, reason in ipairs({ "a", "b", "c", "d" }) do Core.Flag(7, reason) end
    eq(#dropped, 0)
    Core.Flag(7, "honeypot")
    Core.Flag(7, "e")
    Core.Flag(7, "other")
    eq({ #banned, #dropped }, { 1, 0 })
    now = now + 31000
    Core.Flag(7, "other")
    eq(#dropped, 1)
end)

test("another_ban_resource_can_be_set", function()
    boot({ Action = "ban", BanResource = "mybans" })
    states.raven_admin = "started"
    Core.Flag(7, "explosion")
    eq(#banned, 0, "raven_admin is not asked")
    eq(#dropped, 1)
end)

test("an_action_passed_with_the_flag_wins_over_the_config", function()
    boot({ Action = "ban" })
    states.raven_admin = "started"
    Core.Flag(7, "secureEvent", "x:go rate", "log")
    eq(#banned, 0)
    eq(#dropped, 0)
    Core.Flag(8, "secureEvent", "x:go payload", "ban")
    eq(#banned, 1)
end)

test("kick_and_ban_are_not_held_back_by_the_log_cooldown", function()
    boot({})
    states.raven_admin = "started"
    Core.Flag(7, "secureEvent", "x:go rate", "log")
    Core.Flag(7, "secureEvent", "x:go payload", "ban")
    eq(#banned, 1)
    Core.Flag(7, "secureEvent", "x:go rate", "log")
    eq(printed, {
        "cheat guard: p7 (id 7) was caught, secureEvent: x:go rate",
        "cheat guard: p7 (id 7) was caught, secureEvent: x:go payload",
        "cheat action: p7 (id 7) was handed to raven_admin for a ban, secureEvent",
    }, "the second log line is held back")
end)

test("a_report_is_a_log_until_its_reason_is_named", function()
    boot({ Action = "ban" })
    states.raven_admin = "started"
    for _ = 1, 50 do
        now = now + 60000
        eq(Core.Report(7, "crafting", "x"), true)
    end
    eq({ #printed, #dropped, #banned }, { 50, 0, 0 }, "many of them do not add up to a ban")
    eq(Core.Report(7, "crafting", "y"), true)
    eq(#printed, 50)
    boot({ Action = "log", Actions = { crafting = "kick" } })
    Core.Report("7", "crafting", "x")
    eq(#dropped, 1)
end)

test("a_burst_of_reports_kicks_once", function()
    boot({ Actions = { crafting = "kick" } })
    for _ = 1, 50 do eq(Core.Report(7, "crafting", "x"), true) end
    eq({ #dropped, #printed }, { 1, 2 })
    now = now + 20000
    Core.Report(7, "crafting", "still here")
    eq({ #dropped, #printed }, { 1, 3 }, "who stays is still written down")
    source = 7
    TriggerEvent("playerDropped")
    Core.Report(7, "crafting", "x")
    eq(#dropped, 2, "the next player with this id")
end)

test("a_long_detail_is_not_cut_inside_a_letter", function()
    boot({})
    local timers = {}
    SetTimeout = function(_, fn) timers[#timers + 1] = fn end
    Core.Report(7, "crafting", "a")
    Core.Report(7, "crafting", "x" .. ("ก"):rep(40))
    Core.Report(7, "crafting", "b")
    now = now + 10001
    timers[1]()
    eq(printed[2]:match("crafting: (.+)$"), "x" .. ("ก"):rep(29) .. "; b (2 reports since the last line)")
end)

test("reports_during_the_cooldown_become_one_line_at_its_end", function()
    boot({})
    local timers = {}
    SetTimeout = function(ms, fn) timers[#timers + 1] = { ms, fn } end
    eq(Core.Report(7, "crafting", "a"), true)
    now = now + 4000
    for i = 1, 20 do eq(Core.Report(7, "crafting", "b" .. i), true) end
    eq({ #printed, #timers, timers[1][1] }, { 1, 1, 6001 })
    now = now + 6001
    timers[1][2]()
    eq(#printed, 2)
    eq(printed[2]:match("crafting: (.+)$"), "b1; b2; b3; b4; b20 (20 reports since the last line)")
    Core.Report(7, "crafting", "c")
    now = now + 10001
    timers[2][2]()
    eq(printed[3]:match("crafting: (.+)$"), "c", "a single one reads like any other")
    now = now + 10001
    Core.Report(7, "crafting", "d")
    eq({ #printed, #timers }, { 4, 2 }, "nothing waits, nothing is held")
end)

test("held_reports_are_written_when_the_player_leaves", function()
    boot({})
    local timers = {}
    SetTimeout = function(_, fn) timers[#timers + 1] = fn end
    Core.Report(7, "crafting", "a")
    Core.Report(7, "crafting", "b")
    Core.Report(7, "crafting", "b")
    Core.Report(7, "optimize")
    Core.Report(7, "optimize")
    source = 7
    TriggerEvent("playerDropped")
    eq(#printed, 4)
    now = now + 20000
    timers[1]()
    timers[2]()
    eq(#printed, 4, "once")
    table.sort(printed)
    eq(printed[2]:match("crafting: (.+)$"), "b (2 reports since the last line)")
end)

test("a_report_that_does_not_fit_is_not_taken", function()
    boot({})
    GetPlayerName = function() return nil end
    eq({ Core.Report(7, "crafting"), Core.Report("x", "crafting"), Core.Report(7, ""), Core.Report(7, 5) }, { false, false, false, false })
end)

test("false_ignores_a_check_unless_the_flag_has_its_own_action", function()
    boot({ Action = "kick", Actions = { crafting = false } })
    local seen = 0
    AddEventHandler("esx:playerFlagged", function() seen = seen + 1 end)
    Core.Flag(7, "crafting", "x")
    eq(Core.Report(7, "crafting", "x"), true)
    eq({ seen, #printed, #dropped }, { 0, 0, 0 })
    Core.Flag(7, "crafting", "x", "kick")
    eq({ seen, #dropped }, { 1, 1 })
end)

test("switched_off_anticheat_only_logs", function()
    boot({ Enabled = false, Action = "ban" })
    states.raven_admin = "started"
    Core.Flag(7, "explosion", nil, "ban")
    eq(#banned, 0)
    eq(#dropped, 0)
end)

test("core_ban_is_callable_on_its_own", function()
    boot({})
    states.raven_admin = "started"
    eq(Core.Ban(7, "secureEvent", "x:go"), true)
    states.raven_admin = nil
    eq(Core.Ban(8, "secureEvent", "x:go"), false)
    eq(dropped[1].id, "8")
end)
