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
local HITS <const> = math.max(2, tonumber(onHit.Hits) or 3)
local SHOOTERS <const> = math.max(2, tonumber(onHit.Shooters) or 2)
local SPAN <const> = math.max(1000, tonumber(onHit.Span) or 5000)
local PAUSE <const> = math.max(2000, tonumber(onHit.Pause) or 15000)
--@ The event comes before the damage, so only a later hit shows what this one did
local SETTLE <const> = 1000
--@ A game that sends nothing takes no damage either
local SILENT <const> = 1000
local DEAD <const> = (settings.Movement or {}).DeadHealth or 0
local zones <const> = onHit.Zones or {}

local ignored = {}

for _, name in ipairs(onHit.Ignore or { "WEAPON_STUNGUN", "WEAPON_STUNGUN_MP", "WEAPON_SNOWBALL", "WEAPON_BALL", "WEAPON_FIREEXTINGUISHER", "WEAPON_PETROLCAN" }) do
    ignored[joaat(name) & 0xFFFFFFFF] = true
end

--@ [playerId] = { vitals, since, last, at, event, count } while health and armour stay the same. The last three are by shooter
local victims = {}

local function inZone(ped)
    if #zones == 0 then
        return false
    end

    local coords <const> = GetEntityCoords(ped)

    for i = 1, #zones do
        if #(coords - zones[i].coords) <= (zones[i].radius or 50.0) then
            return true
        end
    end

    return false
end

local function protected(playerId, xPlayer, ped, now)
    return xPlayer.dropping or GetPlayerInvincible(playerId)
        or Core.IsAntiCheatExempt(playerId, "godmode", now)
        or GetPlayerLastMsg(playerId) > SILENT
        or inZone(ped)
end

local function begin(playerId, vitals, now)
    local entry = victims[playerId]

    if entry then
        for shooter in pairs(entry.at) do
            entry.at[shooter], entry.event[shooter], entry.count[shooter] = nil, nil, nil
        end
    else
        entry = { at = {}, event = {}, count = {} }
        victims[playerId] = entry
    end

    entry.vitals, entry.since, entry.last = vitals, now, now

    return entry
end

--@ Counts the hit before this one, once it had the time to do something and nobody canceled it
local function count(entry, shooter, data, now)
    local at <const> = entry.at[shooter]

    if at and now - at < SETTLE then
        return
    end

    if at and not entry.event[shooter].canceled then
        entry.count[shooter] = (entry.count[shooter] or 0) + 1
    end

    entry.at[shooter], entry.event[shooter] = now, data
end

local function enough(entry)
    local shooters, hits = 0, 0

    for _, own in pairs(entry.count) do
        if own >= HITS then
            shooters, hits = shooters + 1, hits + own
        end
    end

    return shooters >= SHOOTERS, shooters, hits
end

AddEventHandler("weaponDamageEvent", function(sender, data)
    sender = tonumber(sender)

    if not sender or type(data) ~= "table" or data.damageType ~= ON_PLAYER or (data.overrideDefaultDamage and data.weaponDamage == 0) then
        return
    end

    local weapon <const> = type(data.weaponType) == "number" and math.tointeger(data.weaponType)

    if not weapon or ignored[weapon & 0xFFFFFFFF] then
        return
    end

    local ped <const> = Core.HitEntity(data)

    if ped == 0 or not DoesEntityExist(ped) or not IsPedAPlayer(ped) then
        return
    end

    local playerId <const> = NetworkGetEntityOwner(ped)
    local xPlayer <const> = playerId ~= sender and ESX.Players[playerId]

    if not xPlayer then
        return
    end

    local now <const> = GetGameTimer()
    local health <const> = GetEntityHealth(ped)

    if health <= DEAD or protected(playerId, xPlayer, ped, now) then
        victims[playerId] = nil
        return
    end

    local armour <const> = GetPedArmour(ped)
    local vitals <const> = health * 1000 + armour
    local entry = victims[playerId]

    if not entry or entry.vitals ~= vitals or now - entry.last > PAUSE then
        entry = begin(playerId, vitals, now)
    end

    entry.last = now
    count(entry, sender, data, now)

    if now - entry.since < SPAN then
        return
    end

    local done <const>, shooters <const>, hits <const> = enough(entry)

    if not done then
        return
    end

    victims[playerId] = nil

    if settings.ExemptAdmins == false or not Core.IsPlayerAdmin(playerId) then
        Core.Report(playerId, "godmodeHit", ("%d hits of %d players in %.0f s, health %d and armour %d never changed"):format(hits, shooters,
            (now - entry.since) / 1000, health, armour))
    end
end)

AddEventHandler("playerDropped", function()
    victims[source] = nil
end)
