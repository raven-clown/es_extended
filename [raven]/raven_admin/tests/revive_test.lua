local started, sent, down, refuses

function GetResourceState(name) return started[name] and "started" or "missing" end
function TriggerClientEvent(...) sent[#sent + 1] = { ... } end

local function boot(...)
    started, sent, down, refuses = {}, {}, {}, false
    for _, name in ipairs({ ... }) do
        started[name] = true
    end
    exports = { raven_ambulance = {
        isDown = function(_, id) return down[id] ~= nil end,
        revive = function(_, id, options)
            if not down[id] or refuses then
                return false, "busy"
            end
            down[id] = nil
            sent[#sent + 1] = { "up", id, options }
            return true
        end,
    } }
    Config = {}
    load_module("raven_admin/config/functions/config.functions.server.lua")
end

test("a revive goes to raven_ambulance when the player is down", function()
    boot("raven_ambulance", "esx_ambulancejob")
    down[4] = true
    eq(Config.Hooks.Revive(4), true)
    eq(sent, { { "up", 4, { how = "admin", health = 100 } } })
end)

test("somebody who stands is healed by the panel", function()
    boot("raven_ambulance")
    eq({ Config.Hooks.Revive(4), #sent }, { false, 0 })
end)

test("somebody raven_ambulance keeps down is not raised past it", function()
    boot("raven_ambulance")
    down[4], refuses = true, true
    eq({ Config.Hooks.Revive(4), #sent }, { true, 0 })
end)

test("other ambulance scripts are called as before", function()
    boot("esx_ambulancejob")
    eq(Config.Hooks.Revive(4), true)
    eq(sent, { { "esx_ambulancejob:revive", 4 } })
    boot()
    eq(Config.Hooks.Revive(4), false)
end)
