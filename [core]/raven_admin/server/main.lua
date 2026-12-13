local Core, A = AdminCore, AdminActions
local ESX = Core.ESX
local Staff, Players, Store = AdminStaff, AdminPlayers, AdminStore
local L = Config.Limits
local fail = Core.fail

local buckets = {}

local function limited(src)
    local now = GetGameTimer()
    local b = buckets[src]
    if not b then
        buckets[src] = { tokens = L.Burst - 1, at = now }
        return false
    end
    b.tokens = math.min(L.Burst, b.tokens + (now - b.at) / L.Refill)
    b.at = now
    if b.tokens < 1 then
        return true
    end
    b.tokens = b.tokens - 1
    return false
end

AddEventHandler("playerDropped", function()
    buckets[source] = nil
end)

ESX.RegisterServerCallback("raven_admin:call", function(src, cb, name, payload)
    local action = type(name) == "string" and A[name] or nil
    if not action then
        return cb(fail("unknown"))
    end
    if limited(src) then
        return cb(fail("slow"))
    end
    local role = Staff.roleOf(src)
    if not role or not Staff.can(role, action.perm) or not Staff.can(role, "panel") then
        return cb(fail("denied"))
    end
    local ctx = { src = src, role = role, license = Players.license(src), name = GetPlayerName(src) }
    if not ctx.license then
        return cb(fail("denied"))
    end
    local ok, result = pcall(action.run, ctx, type(payload) == "table" and payload or {})
    if not ok then
        print(("^1[raven_admin] %s failed: %s^7"):format(name, tostring(result)))
        return cb(fail("failed"))
    end
    cb(result)
end)

CreateThread(function()
    if not Store.init() then
        print("^1[raven_admin] some tables could not be created, see the errors above^7")
    end
    Staff.load()
    AdminDuty.boot()
    Players.boot()
end)
