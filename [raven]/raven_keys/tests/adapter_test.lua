local handlers, sent, fetched = {}, {}, {}

function AddEventHandler(name, fn)
    handlers[name] = fn
end

function TriggerClientEvent(name, target, text, kind)
    sent[#sent + 1] = { name, target, text, kind }
end

local function core(resource)
    return {
        getSharedObject = function()
            fetched[#fetched + 1] = resource
            return {
                GetPlayerFromId = function(id)
                    return id == 1 and { identifier = resource .. ":abc" } or nil
                end,
            }
        end,
    }
end

exports = { raven_core = core("raven_core"), es_extended = core("es_extended") }

local function framework(name)
    handlers, sent, fetched = {}, {}, {}
    Config = { Framework = name, EventRoute = { notify = "esx:showNotification" } }
    load_module("raven_keys/config/functions/config.framework.server.lua")
end

test("raven_core_answers_by_default", function()
    framework("raven_core")
    eq(Config.FrameworkIdentifier(1), "raven_core:abc")
    eq(Config.FrameworkIdentifier(2), nil)
    eq(fetched, { "raven_core" })
end)

test("esx_mode_asks_es_extended", function()
    framework("esx")
    eq(Config.FrameworkIdentifier(1), "es_extended:abc")
end)

test("a_core_restart_fetches_a_new_object", function()
    framework("raven_core")
    Config.FrameworkIdentifier(1)
    handlers.onResourceStart("some_other_resource")
    Config.FrameworkIdentifier(1)
    eq(#fetched, 1)
    handlers.onResourceStart("raven_core")
    Config.FrameworkIdentifier(1)
    eq(#fetched, 2)
end)

test("notify_goes_through_the_event_route", function()
    framework("raven_core")
    Config.FrameworkNotify(3, "hi", "info")
    eq(sent, { { "esx:showNotification", 3, "hi", "info" } })
end)
