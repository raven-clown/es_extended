local flags = {}
local netEvents = {}
local exported = {}
local states = {}

Core = {
    Flag = function(playerId, reason, detail)
        flags[#flags + 1] = { id = playerId, reason = reason, detail = detail }
    end,
}
RegisterNetEvent = function(name, fn)
    netEvents[name] = fn
end
GetResourceState = function(name) return states[name] or "missing" end
exports = function(name, fn) exported[name] = fn end

local function send(name, playerId, ...)
    source = playerId
    netEvents[name](...)
end

local function boot(settings)
    flags, netEvents, exported = {}, {}, {}
    Config = { AntiCheat = settings }
    load_module("raven_core/server/modules/honeypot.lua")
end

test("a_listed_event_flags_whoever_sends_it", function()
    boot({ Honeypot = { Events = { "esx_truckerjob:pay", "esx_pizza:pay" } } })
    send("esx_truckerjob:pay", 7, 50000, "x")
    eq(#flags, 1)
    eq(flags[1].id, 7)
    eq(flags[1].reason, "honeypot")
    eq(flags[1].detail, "esx_truckerjob:pay with 2 arguments")
    send("esx_pizza:pay", 3)
    eq(flags[2].detail, "esx_pizza:pay with 0 arguments")
end)

test("events_of_installed_resources_are_never_armed", function()
    states = { esx_garbagejob = "stopped" }
    boot({ Honeypot = { Events = { "esx_garbagejob:pay", "esx_ranger:pay" } } })
    eq(netEvents["esx_garbagejob:pay"], nil)
    eq(type(netEvents["esx_ranger:pay"]), "function")
    states = {}
end)

test("a_resource_that_starts_later_with_the_name_stops_the_flag", function()
    boot({ Honeypot = { Events = { "esx_ranger:pay" } } })
    states = { esx_ranger = "started" }
    send("esx_ranger:pay", 4)
    eq(#flags, 0)
    states = {}
end)

test("server_side_triggers_and_bad_sources_are_ignored", function()
    boot({ Honeypot = { Events = { "esx_ranger:pay" } } })
    send("esx_ranger:pay", "")
    send("esx_ranger:pay", 0)
    send("esx_ranger:pay", nil)
    eq(#flags, 0)
end)

test("other_resources_add_names_once", function()
    boot({ Honeypot = { Events = {} } })
    eq(exported.addHoneypot("mybank:giveAll"), true)
    eq(exported.addHoneypot("mybank:giveAll"), false)
    eq(exported.addHoneypot(""), false)
    eq(exported.addHoneypot(42), false)
    eq(exported.addHoneypot(string.rep("a", 200)), false)
    send("mybank:giveAll", 9, 1)
    eq(flags[1].detail, "mybank:giveAll with 1 arguments")
end)

test("core_event_names_are_never_armed", function()
    boot({ Honeypot = { Events = {} } })
    eq(exported.addHoneypot("esx:getSharedObject"), false)
    eq(exported.addHoneypot("es_extended:anything"), false)
    eq(exported.addHoneypot("raven_core:anything"), false)
    eq(netEvents["esx:getSharedObject"], nil)
    eq(netEvents["es_extended:anything"], nil)
    eq(netEvents["raven_core:anything"], nil)
end)

test("switched_off_arms_nothing", function()
    boot({ Honeypot = { Enabled = false, Events = { "esx_ranger:pay" } } })
    eq(netEvents["esx_ranger:pay"], nil)
    eq(exported.addHoneypot("mybank:giveAll"), false)
    boot({ Enabled = false, Honeypot = { Events = { "esx_ranger:pay" } } })
    eq(netEvents["esx_ranger:pay"], nil)
end)
