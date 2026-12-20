local settings = Config.AntiCheat or {}
local explosions = (settings.Events or {}).Explosions or {}

if settings.Enabled == false or explosions.Enabled == false then
    return
end

local DEFAULT_TYPE_LIMITS <const> = {
    [0] = { Burst = 3, Refill = 4000 },
    [1] = { Burst = 4, Refill = 3000 },
    [2] = { Burst = 3, Refill = 4000 },
    [4] = { Burst = 3, Refill = 5000 },
    [5] = { Burst = 3, Refill = 3000 },
    [18] = { Burst = 2, Refill = 10000 },
    [32] = { Burst = 8, Refill = 1000 },
    [36] = { Burst = 2, Refill = 3000 },
    [38] = { Burst = 4, Refill = 3000 },
    [43] = { Burst = 3, Refill = 4000 },
}

local blocked = explosions.Blocked or {}
local allowed = explosions.Allowed or {}
local onlyAllowed <const> = next(allowed) ~= nil
local requireWeapon = explosions.RequireWeapon or {}
local maxDistance <const> = explosions.MaxDistance or 0
local unarmedBurst <const> = explosions.UnarmedBurst or 0
local unarmed <const> = GetHashKey("WEAPON_UNARMED") & 0xFFFFFFFF
local foreignExempt = explosions.ForeignOwnerExempt

if not foreignExempt then
    foreignExempt = {}

    for _, kind in ipairs({ 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 23, 26, 27, 28, 29, 30, 31, 34, 37 }) do
        foreignExempt[kind] = true
    end
end

local typeLimits = {}
local configured = explosions.TypeLimits

if configured == nil then
    configured = DEFAULT_TYPE_LIMITS
end

for kind, limit in pairs(configured or {}) do
    local burst, refill = tonumber(limit.Burst), tonumber(limit.Refill)

    if type(kind) == "number" and burst and refill and burst >= 1 and refill > 0 then
        typeLimits[kind] = { key = "explosion:" .. kind, burst = burst, refill = refill }
    end
end

local function explosionVerdict(sender, data)
    local kind = data.explosionType

    if blocked[kind] or (onlyAllowed and not allowed[kind]) then
        return "explosion", "type"
    end

    if (data.damageScale or 0) > (explosions.MaxDamageScale or 1.0) then
        return "explosion", "scale"
    end

    if explosions.BlockInvisible ~= false and data.isInvisible then
        return "explosion", "invisible"
    end

    if not Core.RateLimit(sender, "explosion", explosions.Burst or 8, explosions.Refill or 2000) then
        return "explosion", "spam"
    end

    local limit = typeLimits[kind]

    if limit and not Core.RateLimit(sender, limit.key, limit.burst, limit.refill) then
        return "explosion", "too many of this type"
    end

    if explosions.BlockForeignOwner ~= false and (data.ownerNetId or 0) ~= 0 and not foreignExempt[kind] then
        local owner = NetworkGetEntityFromNetworkId(data.ownerNetId)

        if owner ~= 0 and DoesEntityExist(owner) and GetEntityType(owner) == 1 and IsPedAPlayer(owner)
            and NetworkGetEntityOwner(owner) ~= sender then
            return "explosion", "owned by another player"
        end
    end

    local ped = GetPlayerPed(sender)

    if ped == 0 or not data.posX then
        return nil
    end

    local distance = #(GetEntityCoords(ped) - vector3(data.posX, data.posY, data.posZ))

    if maxDistance > 0 and distance > maxDistance then
        return "explosion", ("%.0f m away"):format(distance)
    end

    local xPlayer = ESX.Players[sender]
    local needed = requireWeapon[kind]

    if needed and xPlayer and not Config.CustomInventory then
        local found = false

        for i = 1, #needed do
            if xPlayer.hasWeapon(needed[i]) then
                found = true
                break
            end
        end

        if not found then
            return "explosion", "weapon not owned"
        end
    end

    if unarmedBurst > 0 and distance < 8.0 and GetVehiclePedIsIn(ped, false) == 0
        and (GetSelectedPedWeapon(ped) & 0xFFFFFFFF) == unarmed
        and not Core.RateLimit(sender, "unarmedExplosion", unarmedBurst, explosions.UnarmedRefill or 10000) then
        return "explosiveMelee", "explosions next to an unarmed player"
    end

    return nil
end

AddEventHandler("explosionEvent", function(sender, data)
    sender = tonumber(sender)

    if not sender or type(data) ~= "table" then
        return
    end

    local reason, detail = explosionVerdict(sender, data)

    if reason then
        CancelEvent()
        Core.Flag(sender, reason, ("type %s scale %s, %s"):format(tostring(data.explosionType), tostring(data.damageScale), detail))
    end
end)
