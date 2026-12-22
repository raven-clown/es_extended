load_module("raven_lib/shared/domain/notice.lua")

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
    Config = { Framework = name, EventRoute = {}, Locale = { far = "%s is not close enough" } }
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

test("a_message_goes_to_the_client_to_show", function()
    framework("raven_core")
    Config.FrameworkNotify(3, "far", "error", "ABC 123")
    eq({ sent[1][1], sent[1][2], math.type(sent[1][3]), sent[1][4] }, { "raven_keys:notify", 3, "integer", "ABC 123" })
    eq({ RavenNotice.new(Config.Locale).read(sent[1][3], sent[1][4]) }, { "ABC 123 is not close enough", "error", "far" })
end)
