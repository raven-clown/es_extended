local settings <const> = Config.AntiCheat or {}
local weapons <const> = settings.Weapons or {}
local onHit = weapons.OnHit

if onHit == true then
    onHit = { Enabled = true }
end

if settings.Enabled == false or weapons.Enabled == false or type(onHit) ~= "table" or onHit.Enabled ~= true then
    return
end

if Config.CustomInventory then
    Console.warning("anticheat", "Weapons.OnHit stays off, with Config.CustomInventory the core does not know who owns which weapon")
    return
end

--@ The victim is a player. The event does not name the shooter then
local ON_PLAYER <const> = 3
local HITS <const> = math.max(1, tonumber(onHit.Hits) or 3)
local WINDOW <const> = tonumber(onHit.Window) or 30000
local GRACE <const> = tonumber(onHit.Grace) or 5000
local BLOCK <const> = onHit.Block == true

local function unsigned(value)
    value = type(value) == "number" and math.tointeger(value)

    return value and value & 0xFFFFFFFF or nil
end

local allowed = { [GetHashKey("WEAPON_UNARMED") & 0xFFFFFFFF] = true }

for hash, value in pairs(weapons.Whitelist or {}) do
    hash = value and unsigned(hash)

    if hash then
        allowed[hash] = true
    end
end

--@ [playerId] = { since, count } and [playerId][weapon name, or all] = time
local hits, lost = {}, {}

---The server took this weapon away, a shot that was already on its way is not a cheat
---@param playerId number
---@param weaponName string
function Core.WeaponLost(playerId, weaponName)
    local entry = lost[playerId]

    if not entry then
        entry = {}
        lost[playerId] = entry
    end

    entry[weaponName] = GetGameTimer()
end

--@ A ped the game of this player runs, with this weapon in its hand
local function isTheirPed(entity, playerId, hash)
    return entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 1 and not IsPedAPlayer(entity)
        and NetworkGetEntityOwner(entity) == playerId and unsigned(GetSelectedPedWeapon(entity)) == hash
end

--@ Peds the game of this player runs hit with the same event, so the weapon has to be in their own hand or the event has to name them.
--@ A name that does not hold up here says nothing, the hand decides then
local function isShooter(playerId, data, hash, weapon)
    local ped = GetPlayerPed(playerId)

    if ped == 0 then
        return false
    end

    if data.damageType ~= ON_PLAYER and (data.parentGlobalId or 0) ~= 0 then
        local source = NetworkGetEntityFromNetworkId(data.parentGlobalId)

        --@ A bomb goes off long after the last one left the loadout, so for these only the hand counts
        if source == ped and weapon and not weapon.throwable then
            return true
        elseif isTheirPed(source, playerId, hash) then
            return false
        end
    end

    return unsigned(GetSelectedPedWeapon(ped)) == hash and (weapon ~= nil or GetVehiclePedIsIn(ped, false) == 0)
end

local function count(playerId, now)
    local entry = hits[playerId]

    if not entry or now - entry.since > WINDOW then
        entry = { since = now, count = 0 }
        hits[playerId] = entry
    end

    entry.count = entry.count + 1

    return entry.count
end

AddEventHandler("weaponDamageEvent", function(sender, data)
    sender = tonumber(sender)

    local xPlayer = sender and ESX.Players[sender]

    if not xPlayer or xPlayer.dropping or type(data) ~= "table" then
        return
    end

    local hash = unsigned(data.weaponType)

    if not hash or allowed[hash] then
        return
    end

    local weapon = ESX.GetWeaponFromHash(hash)

    if weapon and xPlayer.hasWeapon(weapon.name) then
        return
    end

    local now = GetGameTimer()
    local gone = lost[sender]
    local lostAt = gone and math.max(gone.all or 0, weapon and gone[weapon.name] or 0) or 0

    if lostAt > 0 and now - lostAt < GRACE or not isShooter(sender, data, hash, weapon)
        or (settings.ExemptAdmins ~= false and Core.IsPlayerAdmin(sender))
        or (Core.IsAntiCheatExempt and Core.IsAntiCheatExempt(sender, "weapon", now)) then
        return
    end

    local total = count(sender, now)

    if total < HITS then
        return
    end

    if BLOCK then
        data.canceled = true
        CancelEvent()
    end

    Core.Report(sender, "weaponHit", ("%s, %d hits without owning it"):format(weapon and weapon.name or hash, total))
end)

--@ Another character has another loadout
AddEventHandler("esx:playerLoaded", function(playerId)
    playerId = tonumber(playerId)

    if playerId and type(source) ~= "number" then
        hits[playerId] = nil
        lost[playerId] = { all = GetGameTimer() }
    end
end)

AddEventHandler("playerDropped", function()
    hits[source] = nil
    lost[source] = nil
end)
