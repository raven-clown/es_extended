local now, handlers, flags, cancelled

local vecMeta = {}
vecMeta.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, vecMeta)
end
vecMeta.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end
vector3 = function(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, vecMeta)
end

local function boot(explosions, enabled)
    now, handlers, flags, cancelled = 1000, {}, {}, 0
    Config = { Accounts = {}, RateLimits = {}, AntiCheat = { Enabled = enabled, Events = { Explosions = explosions } } }
    Core = {}
    ESX = { Players = {} }
    GetGameTimer = function() return now end
    SetTimeout = function() end
    AddEventHandler = function(name, fn)
        handlers[name] = handlers[name] or {}
        handlers[name][#handlers[name] + 1] = fn
    end
    RegisterNetEvent = function() end
    TriggerClientEvent = function() end
    GetPlayerName = function(id) return "p" .. id end
    exports = setmetatable({}, { __call = function() end })
    GetHashKey = function() return -1569615261 end
    CancelEvent = function() cancelled = cancelled + 1 end
    GetPlayerPed = function(id) return id * 10 end
    GetEntityCoords = function() return vector3(0.0, 0.0, 0.0) end
    GetVehiclePedIsIn = function() return 0 end
    GetSelectedPedWeapon = function() return 0 end
    NetworkGetEntityFromNetworkId = function() return 0 end
    load_module("raven_core/server/modules/guard.lua")
    Core.Flag = function(playerId, reason, detail)
        flags[#flags + 1] = { id = playerId, reason = reason, detail = detail }
    end
    load_module("raven_core/server/modules/explosions.lua")
end

local function explode(sender, kind)
    for _, fn in ipairs(handlers.explosionEvent or {}) do
        fn(sender, { explosionType = kind, damageScale = 1.0, posX = 1.0, posY = 0.0, posZ = 0.0 })
    end
end

test("each_explosion_type_has_its_own_limit", function()
    boot({ Burst = 100, TypeLimits = { [4] = { Burst = 2, Refill = 5000 } } })
    explode(1, 4)
    explode(1, 4)
    explode(1, 4)
    eq(cancelled, 1)
    eq(flags[1].reason, "explosion")
    eq(flags[1].detail, "type 4 scale 1.0, too many of this type")
    for _ = 1, 10 do
        explode(1, 7)
    end
    eq(cancelled, 1, "other types are not limited by it")
    explode(2, 4)
    eq(cancelled, 1, "each player has an own quota")
    now = now + 5000
    explode(1, 4)
    eq(cancelled, 1, "the quota refills")
end)

test("the_shared_limit_still_applies", function()
    boot({ Burst = 2, Refill = 2000, TypeLimits = {} })
    explode(1, 7)
    explode(1, 8)
    explode(1, 9)
    eq(cancelled, 1)
    eq(flags[1].detail, "type 9 scale 1.0, spam")
end)

test("defaults_limit_rockets_when_the_setting_is_left_out", function()
    boot({ Burst = 100 })
    for _ = 1, 10 do
        explode(1, 4)
    end
    eq(cancelled > 0, true)
end)

test("false_turns_the_type_limits_off", function()
    boot({ Burst = 100, TypeLimits = false })
    for _ = 1, 20 do
        explode(1, 4)
    end
    eq(cancelled, 0)
end)

test("blocked_types_are_still_cancelled", function()
    boot({ Blocked = { [29] = true } })
    explode(1, 29)
    eq(cancelled, 1)
    eq(flags[1].detail, "type 29 scale 1.0, type")
end)

test("nothing_runs_when_the_anticheat_is_off", function()
    boot({ TypeLimits = { [4] = { Burst = 1, Refill = 5000 } } }, false)
    eq(handlers.explosionEvent, nil)
end)
