local handlers, written, clock

local function load(record)
    handlers, written, clock = {}, {}, 1000
    source = nil
    Config = { Categories = {} }
    GetGameTimer = function() return clock end
    AddEventHandler = function(name, fn)
        handlers[name] = handlers[name] or {}
        table.insert(handlers[name], fn)
    end
    load_module("raven_logs/config/config.general.lua")
    load_module("raven_logs/config/config.events.lua")
    for key, value in pairs(record or {}) do
        Config.Record[key] = value
    end
    Config.FrameworkHoldings = function()
        return { accounts = { bank = 500, money = 20 }, items = { bread = 2 }, weapons = { WEAPON_BAT = 0 } }
    end
    People = { resolve = function(id) return id == 3 and { char = "Officer 3" } or nil end }
    Logs = { write = function(entry) written[#written + 1] = entry end }
    load_module("raven_logs/server/record.lua")
end

local function fire(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end

local POLICE <const> = { name = "police", label = "Police", grade = 2, grade_label = "Sergeant" }
local NOBODY <const> = { name = "unemployed", label = "Unemployed", grade = 0, grade_label = "None" }

test("joining_an_agency_is_written_with_both_jobs_and_the_duty_that_comes_with_it_is_not", function()
    load()
    fire(Config.EventRoute.setJob, 3, POLICE, NOBODY)
    clock = 1040
    fire(Config.EventRoute.setDuty, 3, true, POLICE)
    eq(#written, 1)
    eq({ written[1].category, written[1].event, written[1].actor, written[1].refs }, { "job", "job:new", 3, { "job:police", "job:unemployed" } })
    fire(Config.EventRoute.setDuty, 3, false, POLICE)
    eq(written[2].event, "job:off")
end)

test("a_new_grade_is_not_a_new_job_and_the_same_one_is_nothing", function()
    load()
    fire(Config.EventRoute.setJob, 3, { name = "police", grade = 3 }, { name = "police", grade = 2 })
    fire(Config.EventRoute.setJob, 3, POLICE, POLICE)
    eq({ #written, written[1].event }, { 1, "job:grade" })
end)

test("someone_who_comes_in_is_written_with_what_they_hold", function()
    load()
    fire(Config.EventRoute.playerLoaded, 3, {}, false)
    eq({ written[1].event, written[1].data.held.accounts.bank }, { "character:in", 500 })
    load({ Holdings = false })
    fire(Config.EventRoute.playerLoaded, 3, {}, true)
    eq({ written[1].event, written[1].data }, { "character:new" })
end)

test("a_player_cannot_send_these_events", function()
    load()
    source = 3
    fire(Config.EventRoute.setGroup, 3, "admin", "user")
    fire(Config.EventRoute.setJob, 3, POLICE, NOBODY)
    source = ""
    eq(#written, 0)
    fire(Config.EventRoute.setGroup, 3, "admin", "user")
    eq(written[1].refs, { "group:admin", "group:user" })
end)

test("every_line_can_be_turned_off", function()
    load({ Character = false, Job = false, Duty = false, Group = false, Rank = false, Commands = false, WeaponSkins = false, Mutes = false, Requests = false })
    fire(Config.EventRoute.playerMuted, 4, 3, true, 60)
    fire(Config.EventRoute.requestOpened, { id = 7, service = "police", playerId = 4 })
    fire(Config.EventRoute.requestTaken, { id = 7, service = "police", playerId = 4 }, 3)
    fire(Config.EventRoute.requestBack, { id = 7, service = "police", playerId = 4 })
    fire(Config.EventRoute.requestClosed, { id = 7, service = "police", playerId = 4 }, 3)
    fire(Config.EventRoute.playerLoaded, 3, {}, false)
    fire(Config.EventRoute.setJob, 3, POLICE, NOBODY)
    fire(Config.EventRoute.setDuty, 3, true, POLICE)
    fire(Config.EventRoute.setGroup, 3, "admin", "user")
    fire(Config.EventRoute.rankChanged, 3, "vip", 1)
    fire(Config.EventRoute.commandUsed, 3, "giveitem", "giveitem 4 bread 1", 4)
    fire(Config.EventRoute.skinRolled, 3, "a", "b", "c")
    fire(Config.EventRoute.skinChanged, 3, "skin")
    fire(Config.EventRoute.dimensionChanged, 3, 5, 0)
    eq(#written, 0)
end)

test("a_command_names_who_it_was_used_on", function()
    load()
    fire(Config.EventRoute.commandUsed, 3, "giveitem", "giveitem 4 bread 1", 4)
    eq({ written[1].category, written[1].event, written[1].target, written[1].message }, { "admin", "command:giveitem", 4, "giveitem 4 bread 1" })
end)

test("a_mute_names_who_did_it_to_whom_and_for_how_long", function()
    load()
    fire(Config.EventRoute.playerMuted, 4, 3, true, 900)
    fire(Config.EventRoute.playerMuted, 4, 0, false, 900)
    eq({ written[1].category, written[1].event, written[1].actor, written[1].target, written[1].message }, { "admin", "voice:muted", 3, 4, "900 seconds" })
    eq({ written[2].event, written[2].actor, written[2].target, written[2].message }, { "voice:unmuted", nil, 4, "from the console or a script" })
end)

test("a_mute_without_an_end_or_with_odd_values_breaks_nothing", function()
    load()
    fire(Config.EventRoute.playerMuted, 4, 3, true)
    fire(Config.EventRoute.playerMuted, "4", nil, true, "soon")
    fire(Config.EventRoute.playerMuted, nil, 3, true, 5)
    eq({ #written, written[1].message, written[2].target, written[2].message }, { 2, nil, 4, nil })
end)

test("a_request_is_followed_from_the_call_to_the_end", function()
    load()
    local request = { id = 7, service = "mechanic", playerId = 4, name = "Kit", number = "081" }
    fire(Config.EventRoute.requestOpened, request)
    fire(Config.EventRoute.requestTaken, request, 3)
    fire(Config.EventRoute.requestBack, request)
    fire(Config.EventRoute.requestClosed, request, 3)
    local seen = {}
    for i, entry in ipairs(written) do
        eq({ entry.category, entry.message, entry.refs }, { "phone", "mechanic, request 7", { "request:7", "phone_service:mechanic" } })
        seen[i] = { entry.event, entry.actor, entry.target }
    end
    eq(seen, { { "phone:request_opened", 4 }, { "phone:request_taken", 3, 4 }, { "phone:request_back", nil, 4 }, { "phone:request_closed", 3, 4 } })
end)

test("a_caller_who_closes_or_is_gone_is_not_their_own_target", function()
    load()
    fire(Config.EventRoute.requestClosed, { id = 7, service = "police", playerId = 4 }, 4)
    fire(Config.EventRoute.requestClosed, { id = 8, service = "police" })
    fire(Config.EventRoute.requestClosed, "text")
    eq({ #written, written[1].actor, written[1].target, written[2].actor, written[2].target }, { 2, 4 })
end)

test("a_case_closed_elsewhere_still_names_who_was_with_the_caller", function()
    load()
    fire(Config.EventRoute.requestClosed, { id = 7, service = "police", playerId = 4, number = "081", taker = 3 })
    fire(Config.EventRoute.requestClosed, { id = 7, service = "police", playerId = 4, number = "081", taker = 3 }, 3)
    fire(Config.EventRoute.requestClosed, { id = 8, service = "police", playerId = 4, number = "081", taker = 9 })
    eq({ written[1].actor, written[1].target, written[1].fields }, { nil, 4, { { name = "Was there", value = "Officer 3" } } })
    eq({ written[2].actor, written[2].fields }, { 3 })
    eq(written[3].fields, nil)
end)

test("a_hidden_number_is_marked_and_the_console_is_named", function()
    load()
    fire(Config.EventRoute.requestOpened, { id = 7, service = "police", playerId = 4 })
    eq(written[1].message, "police, request 7, number hidden")
    fire(Config.EventRoute.playerMuted, 4, 0, true, 60)
    fire(Config.EventRoute.playerMuted, 4, 0, false)
    eq({ written[2].actor, written[2].message, written[3].message }, { nil, "60 seconds, from the console or a script", "from the console or a script" })
end)

test("a_config_without_the_new_texts_writes_nothing_new_and_goes_on", function()
    load()
    for _, name in ipairs({ "muted", "unmuted", "mutedFor", "requestOpened", "requestTaken", "requestBack", "requestClosed", "request" }) do
        Config.Labels[name] = nil
    end
    fire(Config.EventRoute.playerMuted, 4, 3, true, 60)
    fire(Config.EventRoute.requestOpened, { id = 7, service = "police", playerId = 4 })
    eq(#written, 0)
    fire(Config.EventRoute.setGroup, 3, "admin", "user")
    eq(#written, 1)
end)
