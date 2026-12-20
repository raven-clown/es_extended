local handlers, fetched, flagged, states = {}, {}, {}, {}

function AddEventHandler(name, fn)
    handlers[name] = fn
end

function GetResourceState(name)
    return states[name] or "missing"
end

local function core(resource)
    return {
        getSharedObject = function()
            fetched[#fetched + 1] = resource
            return {
                GetPlayerFromId = function(id)
                    return id == 1 and { identifier = resource .. ":abc", name = "Somchai" } or nil
                end,
                GetWeaponList = function()
                    return { [1] = { name = "WEAPON_PISTOL" } }
                end,
            }
        end,
        flag = function(_, src, reason)
            flagged[#flagged + 1] = { src, reason }
        end,
    }
end

exports = { raven_core = core("raven_core"), es_extended = core("es_extended") }

local function framework(name)
    handlers, fetched, flagged = {}, {}, {}
    states = { raven_core = "started", es_extended = "started" }
    Config = { Framework = name }
    load_module("raven_logs/config/functions/config.framework.server.lua")
end

test("raven_core_answers_by_default", function()
    framework(nil)
    eq({ Config.FrameworkPlayer(1) }, { "raven_core:abc", "Somchai" })
    eq(Config.FrameworkPlayer(2), nil)
    eq(Config.FrameworkWeapons()[1].name, "WEAPON_PISTOL")
    eq(Config.FrameworkFlag(1, "logsStopped"), true)
    eq(flagged, { { 1, "logsStopped" } })
    eq(fetched, { "raven_core" })
end)

test("esx_mode_asks_es_extended_and_leaves_flags_to_the_log", function()
    framework("esx")
    eq({ Config.FrameworkPlayer(1) }, { "es_extended:abc", "Somchai" })
    eq(Config.FrameworkFlag(1, "logsStopped"), false)
    eq(flagged, {})
    eq(fetched, { "es_extended" })
end)

test("logs_run_without_a_framework", function()
    framework(nil)
    states = {}
    eq(Config.FrameworkStarted(), false)
    eq(Config.FrameworkPlayer(1), nil)
    eq(Config.FrameworkWeapons(), nil)
    eq(Config.FrameworkFlag(1, "logsStopped"), false)
    eq(fetched, {})
end)

test("a_restarted_core_is_asked_again", function()
    framework(nil)
    Config.FrameworkPlayer(1)
    handlers.onResourceStart("raven_core")
    Config.FrameworkPlayer(1)
    eq(fetched, { "raven_core", "raven_core" })
end)
