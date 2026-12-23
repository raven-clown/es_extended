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
    load({ Character = false, Job = false, Duty = false, Group = false, Rank = false, Commands = false, WeaponSkins = false })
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
