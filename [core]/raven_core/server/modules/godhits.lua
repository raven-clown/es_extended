local settings <const> = Config.AntiCheat or {}
local godMode <const> = settings.GodMode or {}
local onHit = godMode.OnHit

if onHit == true then
    onHit = { Enabled = true }
end

if settings.Enabled == false or godMode.Enabled == false or type(onHit) ~= "table" or onHit.Enabled ~= true then
    return
end

--@ The victim is a player
local ON_PLAYER <const> = 3
local HITS <const> = math.max(3, tonumber(onHit.Hits) or 10)
local SHOOTERS <const> = math.max(2, tonumber(onHit.Shooters) or 2)
local SPAN <const> = math.max(1000, tonumber(onHit.Span) or 5000)
local PAUSE <const> = math.max(1000, tonumber(onHit.Pause) or 15000)
local DEAD <const> = (settings.Movement or {}).DeadHealth or 0
local zones <const> = onHit.Zones or {}

local ignored = {}

for _, name in ipairs(onHit.Ignore or { "WEAPON_STUNGUN", "WEAPON_STUNGUN_MP", "WEAPON_SNOWBALL", "WEAPON_BALL", "WEAPON_FIREEXTINGUISHER", "WEAPON_PETROLCAN" }) do
    ignored[joaat(name) & 0xFFFFFFFF] = true
end

--@ [playerId] = { vitals, hits, since, last, shooters, count } while health and armour stay the same under fire
local victims = {}

local function inZone(coords)
    for i = 1, #zones do
        if #(coords - zones[i].coords) <= (zones[i].radius or 50.0) then
            return true
        end
    end

    return false
end

local function start(playerId, vitals, now)
    local entry = victims[playerId]

    if not entry then
        entry = {}
        victims[playerId] = entry
    end

    entry.vitals, entry.hits, entry.since, entry.last, entry.shooters, entry.count = vitals, 0, now, now, {}, 0

    return entry
end

local function skipped(playerId, xPlayer, ped, now)
    return xPlayer.dropping or GetPlayerInvincible(playerId)
        or (settings.ExemptAdmins ~= false and Core.IsPlayerAdmin(playerId))
        or Core.IsAntiCheatExempt(playerId, "godmode", now)
        or inZone(GetEntityCoords(ped))
end

AddEventHandler("weaponDamageEvent", function(sender, data)
    sender = tonumber(sender)

    if not sender or type(data) ~= "table" or data.damageType ~= ON_PLAYER or WasEventCanceled()
        or (data.overrideDefaultDamage and data.weaponDamage == 0)
        or type(data.weaponType) ~= "number" or ignored[math.tointeger(data.weaponType) and math.tointeger(data.weaponType) & 0xFFFFFFFF] then
        return
    end

    local ped <const> = data.hitGlobalId and data.hitGlobalId ~= 0 and NetworkGetEntityFromNetworkId(data.hitGlobalId) or 0

    if ped == 0 or not DoesEntityExist(ped) or not IsPedAPlayer(ped) then
        return
    end

    local playerId <const> = NetworkGetEntityOwner(ped)
    local xPlayer <const> = playerId ~= sender and ESX.Players[playerId]
    local health <const> = GetEntityHealth(ped)

    if not xPlayer or health <= DEAD then
        return
    end

    local now <const> = GetGameTimer()
    local vitals <const> = health * 1000 + GetPedArmour(ped)
    local entry = victims[playerId]

    if not entry or entry.vitals ~= vitals or now - entry.last > PAUSE then
        entry = start(playerId, vitals, now)
    end

    entry.hits, entry.last = entry.hits + 1, now

    if not entry.shooters[sender] then
        entry.shooters[sender] = true
        entry.count = entry.count + 1
    end

    if entry.hits < HITS or entry.count < SHOOTERS or now - entry.since < SPAN then
        return
    end

    local hits <const>, count <const>, since <const> = entry.hits, entry.count, entry.since

    victims[playerId] = nil

    if not skipped(playerId, xPlayer, ped, now) then
        Core.Report(playerId, "godmodeHit", ("%d hits of %d players in %.0f s, health %d and armour %d never changed"):format(hits, count,
            (now - since) / 1000, health, GetPedArmour(ped)))
    end
end)

AddEventHandler("playerDropped", function()
    victims[source] = nil
end)
