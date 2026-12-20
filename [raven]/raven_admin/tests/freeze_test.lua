local bags, calls, online, coreState, failExport

local function boot(frozenAlready)
    bags, calls, coreState, failExport = {}, {}, "started", false
    online = { "7", "8" }
    for id, value in pairs(frozenAlready or {}) do
        bags[id] = { raven_admin_frozen = value }
    end
    GetPlayers = function() return online end
    Player = function(id)
        id = tonumber(id)
        bags[id] = bags[id] or {}
        local store = bags[id]
        return { state = setmetatable({ set = function(_, key, value, replicated)
            store[key] = value
            store[key .. ":replicated"] = replicated
        end }, { __index = store }) }
    end
    GetResourceState = function(name) return name == "raven_core" and coreState or "missing" end
    exports = setmetatable({
        raven_core = setmetatable({}, {
            __index = function(_, key)
                if key == "getSharedObject" then
                    return function() return {} end
                end
                if key == "setFrozen" then
                    return function(_, src, on)
                        if failExport then
                            error("old core")
                        end
                        calls[#calls + 1] = { src, on }
                    end
                end
            end,
        }),
    }, { __call = function() end })
    AdminInput, AdminStaff, AdminPlayers = {}, {}, {}
    load_module("raven_admin/server/core.lua")
end

test("a_freeze_sets_the_state_bag_and_tells_the_core", function()
    boot()
    AdminCore.freeze(7, true)
    eq(bags[7].raven_admin_frozen, true)
    eq(bags[7]["raven_admin_frozen:replicated"], true)
    AdminCore.freeze(7, false)
    eq(bags[7].raven_admin_frozen, false)
    eq(calls, { { 7, true }, { 7, false } })
end)

test("a_core_without_the_export_still_freezes_on_the_client", function()
    boot()
    failExport = true
    AdminCore.freeze(7, true)
    eq(bags[7].raven_admin_frozen, true)
    coreState = "stopped"
    AdminCore.freeze(7, false)
    eq(bags[7].raven_admin_frozen, false)
    eq(calls, {})
end)

test("players_frozen_before_a_restart_are_given_back_to_the_core", function()
    boot({ [7] = true, [8] = false })
    eq(calls, { { 7, true } }, "only a freeze is restored, a state bag never lifts one")
end)
