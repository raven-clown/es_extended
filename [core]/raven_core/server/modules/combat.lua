local settings = Config.AntiCheat or {}

if settings.Enabled == false then
    return
end

local events = settings.Events or {}
local melee = settings.Melee or {}
local rate = melee.Rate or {}
local reach = melee.Reach or {}
local clearTasks = events.ClearTasks or {}

local adminCache = {}

local function isAdmin(playerId, now)
    if settings.ExemptAdmins == false then
        return false
    end

    local entry = adminCache[playerId]

    if not entry or now - entry[2] > 60000 then
        entry = { Core.IsPlayerAdmin(playerId) == true, now }
        adminCache[playerId] = entry
    end

    return entry[1]
end

local function countRecent(list, now, window)
    local kept = 0

    for i = 1, #list do
        if now - list[i] < window then
            kept = kept + 1
            list[kept] = list[i]
        end
    end

    for i = #list, kept + 1, -1 do
        list[i] = nil
    end

    return kept
end

local function record(store, playerId, now, window, needed)
    local list = store[playerId]

    if not list then
        list = {}
        store[playerId] = list
    end

    local count = countRecent(list, now, window) + 1
    list[count] = now

    if count > needed then
        table.remove(list, 1)
        count = needed
    end

    return count >= needed
end

local function unsignedHash(value)
    value = type(value) == "number" and math.tointeger(value)

    return value and value & 0xFFFFFFFF or nil
end

local function distance(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z

    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function speedOf(entity)
    local v = GetEntityVelocity(entity)

    return v and math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z) or 0.0
end

local function playerBehind(entity, sender)
    if not entity or entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 1 or not IsPedAPlayer(entity) then
        return nil
    end

    local owner = NetworkGetEntityOwner(entity)

    if owner and owner > 0 and owner ~= sender then
        return owner
    end

    return nil
end

local function hitEntity(data)
    local netId = data.hitGlobalId

    if (not netId or netId == 0) and type(data.hitGlobalIds) == "table" then
        netId = data.hitGlobalIds[1]
    end

    if not netId or netId == 0 then
        return 0
    end

    return NetworkGetEntityFromNetworkId(netId)
end

Core.HitEntity = hitEntity

if melee.Enabled ~= false and (rate.Enabled ~= false or reach.Enabled ~= false) then
    local weapons = {}

    for _, name in ipairs(melee.Weapons or { "WEAPON_UNARMED" }) do
        local hash = unsignedHash(type(name) == "string" and GetHashKey(name) or name)

        if hash then
            weapons[hash] = true
        end
    end

    local swings = {}
    local farHits = {}

    local rateWindow <const> = rate.Window or 2000
    local rateNeeded <const> = (rate.MaxHits or 5) + 1
    local reachWindow <const> = reach.Window or 30000
    local reachNeeded <const> = math.max(1, reach.Strikes or 3)
    local maxReach <const> = reach.MaxDistance or 6.0
    local lag <const> = reach.LagSeconds or 0.25
    local mountedExtra <const> = reach.MountedExtra or 3.0

    local function checkReach(sender, ped, data, now)
        local target = hitEntity(data)

        if target == 0 or not DoesEntityExist(target) or GetEntityType(target) ~= 1 then
            return false
        end

        local mount = GetVehiclePedIsIn(ped, false)

        if mount == 0 then
            mount = GetEntityAttachedTo(ped)
        end

        local gap = distance(GetEntityCoords(ped), GetEntityCoords(target))
        local allowed = maxReach + (speedOf(mount ~= 0 and mount or ped) + speedOf(target)) * lag

        if mount ~= 0 then
            allowed = allowed + mountedExtra
        end

        if gap <= allowed then
            return false
        end

        local victim = playerBehind(target, sender)

        if record(farHits, sender, now, reachWindow, reachNeeded) then
            Core.Flag(sender, "meleeReach", ("%.1f m, allowed %.1f m, on %s"):format(gap, allowed, victim and ("player " .. victim) or "a ped"))
        end

        return true
    end

    AddEventHandler("weaponDamageEvent", function(sender, data)
        if type(data) ~= "table" or not weapons[unsignedHash(data.weaponType) or -1] then
            return
        end

        sender = tonumber(sender)

        if not sender then
            return
        end

        local now = GetGameTimer()

        if isAdmin(sender, now) or (Core.IsAntiCheatExempt and Core.IsAntiCheatExempt(sender, "melee", now)) then
            return
        end

        local cancel = false

        if rate.Enabled ~= false and record(swings, sender, now, rateWindow, rateNeeded) then
            Core.Flag(sender, "fastMelee", ("%d melee hits within %d ms"):format(rateNeeded, rateWindow))
            cancel = rate.Block == true
        end

        if reach.Enabled ~= false then
            local ped = GetPlayerPed(sender)

            if ped ~= 0 and checkReach(sender, ped, data, now) and reach.Block == true then
                cancel = true
            end
        end

        if cancel then
            data.canceled = true
            CancelEvent()
        end
    end)

    AddEventHandler("playerDropped", function()
        swings[source] = nil
        farHits[source] = nil
    end)
end

if events.BlockClearTasks ~= false or clearTasks.Enabled ~= false then
    AddEventHandler("clearPedTasksEvent", function(sender, data)
        sender = tonumber(sender)

        if not sender or type(data) ~= "table" then
            return
        end

        local immediate = data.immediately == true and events.BlockClearTasks ~= false
        local target = nil

        if clearTasks.Enabled ~= false and data.pedId and not isAdmin(sender, GetGameTimer()) then
            target = playerBehind(NetworkGetEntityFromNetworkId(data.pedId), sender)
        end

        if immediate or (target and clearTasks.Block == true) then
            CancelEvent()
        end

        if immediate then
            Core.Flag(sender, "clearTasks", target and ("on player %d"):format(target) or nil)
        elseif target then
            Core.Flag(sender, "clearTasksPlayer", ("on player %d"):format(target))
        end
    end)
end

AddEventHandler("playerDropped", function()
    adminCache[source] = nil
end)

AddEventHandler("esx:setGroup", function(playerId)
    playerId = tonumber(playerId)

    if playerId then
        adminCache[playerId] = nil
    end
end)
