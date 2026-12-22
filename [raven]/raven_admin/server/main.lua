local Core, A = AdminCore, AdminActions
local Staff, Players, Store = AdminStaff, AdminPlayers, AdminStore
local L = Config.Limits
local fail = Core.fail
local Hooks = RavenHooks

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

local function allowed(src, action)
    local role = Staff.roleOf(src)
    return role and Staff.can(role, action.perm) and Staff.can(role, "panel") and role or nil
end

Config.FrameworkAnswer("raven_admin:call", function(src, cb, name, payload)
    local action = type(name) == "string" and A[name] or nil
    if not action then
        return cb(fail("unknown"))
    end
    if limited(src) then
        return cb(fail("slow"))
    end
    if not allowed(src, action) then
        return cb(fail("denied"))
    end
    local data = type(payload) == "table" and payload or {}
    local go, why = Hooks.allow("WillAction", src, name, data)
    if not go then
        return cb(fail(type(why) == "string" and why or "denied"))
    end
    --@ The hook may have waited, the role can be gone by now
    local role = allowed(src, action)
    if not role then
        return cb(fail("denied"))
    end
    local ctx = { src = src, role = role, license = Players.license(src), name = GetPlayerName(src) }
    if not ctx.license then
        return cb(fail("denied"))
    end
    local ok, result = pcall(action.run, ctx, data)
    if not ok then
        Console.error("actions", "%s of %s (id %s) failed: %s", name, ctx.name, src, tostring(result))
        return cb(fail("failed"))
    end
    cb(result)
    if type(result) == "table" and result.ok then
        Hooks.run("OnAction", src, name, data, result)
    end
end)

CreateThread(function()
    if not Store.init() then
        Console.error("database", "some tables could not be created, see the lines above")
    end
    Staff.load()
    AdminDuty.boot()
    Players.boot()
end)
