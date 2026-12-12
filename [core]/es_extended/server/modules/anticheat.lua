local settings = Config.AntiCheat or {}
local exempt = {}
local rebase = {}

---@param playerId number
---@param duration? number ms, -1 keeps the exemption until cleared, 0 clears it (default 5000)
---@param check? string 'movement' | 'invisible' | 'godmode' | 'vitals' | 'weapon' | 'abilities' | 'pedmodel', nil exempts every scan check
function Core.SetAntiCheatExempt(playerId, duration, check)
    playerId = tonumber(playerId)

    if not playerId then
        return
    end

    local entry = exempt[playerId]

    if not entry then
        entry = {}
        exempt[playerId] = entry
    end

    local key = check or "all"

    if duration ~= 0 and (key == "all" or key == "movement") then
        rebase[playerId] = true
    end

    if duration == 0 then
        entry[key] = nil
    elseif duration == -1 then
        entry[key] = math.huge
    else
        entry[key] = math.max(entry[key] or 0, GetGameTimer() + (duration or 5000))
    end
end

if Config.Functions.Server.SetAntiCheatExempt ~= false then
    ESX.SetAntiCheatExempt = Core.SetAntiCheatExempt
end

exports("setAntiCheatExempt", Core.SetAntiCheatExempt)

function Core.AuthorizeEntity() end

if Config.Functions.Server.AuthorizeEntity ~= false then
    function ESX.AuthorizeEntity(...)
        return Core.AuthorizeEntity(...)
    end
end

exports("authorizeEntity", function(...)
    return Core.AuthorizeEntity(...)
end)

AddEventHandler("esx:playerFlagged", function(playerId, reason, detail)
    local xPlayer = ESX.Players[playerId]

    if ESX.DiscordLogFields then
        ESX.DiscordLogFields("AntiCheat", ("Flag: %s"):format(reason), "red", {
            { name = "Player", value = GetPlayerName(playerId) or "?", inline = true },
            { name = "ID", value = playerId, inline = true },
            { name = "Identifier", value = xPlayer and xPlayer.identifier or "?", inline = true },
            { name = "Detail", value = detail or "-" },
        })
    end

    if settings.Enabled == false then
        return
    end

    local action = settings.Actions and settings.Actions[reason] or settings.Action

    if action == "kick" then
        DropPlayer(tostring(playerId), settings.KickMessage or "Disconnected by the server protection system")
    end
end)

AddEventHandler("playerDropped", function()
    exempt[source] = nil
    rebase[source] = nil
end)

if settings.Enabled == false then
    return
end

local function bothForms(source)
    local set = {}

    for hash, value in pairs(source or {}) do
        if value and type(hash) == "number" then
            local unsigned = hash & 0xFFFFFFFF

            set[unsigned] = true
            set[unsigned > 0x7FFFFFFF and unsigned - 0x100000000 or unsigned] = true
        end
    end

    return set
end

local scanSettings = settings.Scan or {}
local movement = settings.Movement or {}
local invisible = settings.Invisible or {}
local godMode = settings.GodMode or {}
local vitals = settings.Vitals or {}
local weapons = settings.Weapons or {}
local events = settings.Events or {}
local entities = settings.Entities or {}

local weaponWhitelist = bothForms(weapons.Whitelist)
weaponWhitelist[`WEAPON_UNARMED`] = true
weaponWhitelist[`WEAPON_UNARMED` & 0xFFFFFFFF] = true

local states = {}

local function isExempt(playerId, check, now)
    local entry = exempt[playerId]

    return entry ~= nil and ((entry.all or 0) > now or (entry[check] or 0) > now)
end

local function strike(state, key, hit, needed)
    if not hit then
        state[key] = 0
        return false
    end

    local count = (state[key] or 0) + 1

    if count >= needed then
        state[key] = 0
        return true
    end

    state[key] = count
    return false
end

local spawnGrace <const> = movement.SpawnGrace or 15000
local spawnTimeout <const> = movement.SpawnTimeout or 60000
local deadHealth <const> = movement.DeadHealth or 0
local respawnMinDead <const> = movement.RespawnMinDead or 10000

local function grantRespawn(state, now)
    if state.deadAt and now - state.deadAt >= respawnMinDead then
        state.respawnUntil = now + spawnGrace
    end
end

local abilities = settings.Abilities or {}
local heldTeleports = {}
local scanRound = 0
local teleportZones = movement.TeleportZones or {}

local function isTeleportZone(coords)
    for i = 1, #teleportZones do
        if #(coords - teleportZones[i].coords) <= (teleportZones[i].radius or 50.0) then
            return true
        end
    end

    return false
end

local function resolveTeleports()
    local massCount <const> = movement.MassCount or 5
    local massRadius <const> = movement.MassRadius or 40.0
    local kept = {}
    local reported = false

    for i = 1, #heldTeleports do
        local entry = heldTeleports[i]

        if entry.round >= scanRound - 1 then
            kept[#kept + 1] = entry
        elseif not entry.mass then
            local together = 0

            for j = 1, #heldTeleports do
                if #(heldTeleports[j].coords - entry.coords) <= massRadius then
                    together = together + 1
                end
            end

            if massCount > 0 and together >= massCount then
                for j = 1, #heldTeleports do
                    if #(heldTeleports[j].coords - entry.coords) <= massRadius then
                        heldTeleports[j].mass = true
                    end
                end

                if not reported then
                    reported = true
                    TriggerEvent("esx:massTeleport", entry.coords, together)

                    if ESX.DiscordLogFields then
                        ESX.DiscordLogFields("AntiCheat", "Mass teleport", "red", {
                            { name = "Players moved", value = together, inline = true },
                            { name = "Destination", value = ("%.1f, %.1f, %.1f"):format(entry.coords.x, entry.coords.y, entry.coords.z), inline = true },
                            { name = "Detail", value = "Many players were moved to one place at once. They are treated as victims and not flagged." },
                        })
                    end
                end
            else
                Core.Flag(entry.playerId, "teleport", entry.detail)
            end
        end
    end

    heldTeleports = kept
end

local function getState(playerId, now)
    local state = states[playerId]

    if not state then
        state = { t = 0, loadedAt = now, pendingSpawn = true }
        states[playerId] = state
    end

    return state
end

local function isCarried(ped, coords)
    local last = GetVehiclePedIsIn(ped, true)

    return last ~= 0 and DoesEntityExist(last) and #(GetEntityCoords(last) - coords) < 20.0
end

local function holdTeleport(playerId, ped, coords, detail, now)
    local culprit = playerId
    local vehicle = GetVehiclePedIsIn(ped, false)

    if vehicle ~= 0 then
        local owner = NetworkGetEntityOwner(vehicle)

        if owner and owner ~= playerId then
            local ownerState = states[owner]

            if not ESX.Players[owner] or isExempt(owner, "all", now) or isExempt(owner, "movement", now) or (ownerState and ownerState.admin) then
                return
            end

            culprit = owner
        end
    end

    for i = 1, #heldTeleports do
        if heldTeleports[i].playerId == culprit and heldTeleports[i].round == scanRound then
            return
        end
    end

    heldTeleports[#heldTeleports + 1] = { playerId = culprit, coords = coords, round = scanRound, detail = detail }
end

local function scan(playerId, xPlayer, now)
    if xPlayer.dropping then
        states[playerId] = nil
        return
    end

    local ped = GetPlayerPed(playerId)

    if ped == 0 then
        if states[playerId] then
            states[playerId].t = 0
        end

        return
    end

    local state = getState(playerId, now)

    if isExempt(playerId, "all", now) then
        state.t = 0
        return
    end

    if not xPlayer.spawned then
        if now - state.loadedAt < spawnTimeout then
            state.t = 0
            return
        end

        xPlayer.spawned = true
        state.pendingSpawn = false
    end

    if GetEntityHealth(ped) <= deadHealth then
        if not state.dead then
            state.dead = true
            state.deadAt = now
            state.pendingSpawn = true
        end

        return
    end

    if state.dead then
        state.dead = false
        state.pendingSpawn = false
        grantRespawn(state, now)
        state.deadAt = nil
    end

    if settings.ExemptAdmins ~= false then
        if not state.adminAt or now - state.adminAt > 60000 then
            state.admin = Core.IsPlayerAdmin(playerId)
            state.adminAt = now
        end

        if state.admin then
            state.t = 0
            return
        end
    end

    if movement.Enabled ~= false then
        local coords = GetEntityCoords(ped)
        local bucket = GetPlayerRoutingBucket(playerId)

        local exemptNow = isExempt(playerId, "movement", now)

        if state.t > 0 and state.bucket == bucket and not exemptNow and not rebase[playerId] then
            local elapsed = (now - state.t) / 1000

            if elapsed > 0.25 and elapsed < 15 then
                local dx, dy = coords.x - state.x, coords.y - state.y
                local distance = math.sqrt(dx * dx + dy * dy)
                local speed = distance / elapsed

                local onFoot = GetVehiclePedIsIn(ped, false) == 0 and GetEntityAttachedTo(ped) == 0

                if (movement.MaxClimbSpeed or 0) > 0 and strike(state, "fly", onFoot and (coords.z - state.z) / elapsed > movement.MaxClimbSpeed
                        and distance < (movement.TeleportDistance or 400.0) and not isCarried(ped, coords), movement.Strikes or 3) then
                    Core.Flag(playerId, "fly", ("%.1f m/s upward on foot"):format((coords.z - state.z) / elapsed))
                end

                if distance > (movement.TeleportDistance or 400.0) and speed > 150.0 then
                    state.speed = 0

                    if state.respawnUntil and now <= state.respawnUntil then
                        state.respawnUntil = nil
                    elseif not isTeleportZone(coords) and not isTeleportZone(vector3(state.x, state.y, state.z)) then
                        holdTeleport(playerId, ped, coords, ("%.0f m in %.1f s"):format(distance, elapsed), now)
                    end
                elseif strike(state, "speed", onFoot and speed > (movement.MaxFootSpeed or 14.0)
                        and math.abs(coords.z - state.z) / elapsed < (movement.MaxFallSpeed or 5.0)
                        and not isCarried(ped, coords), movement.Strikes or 3) then
                    Core.Flag(playerId, "speed", ("%.1f m/s on foot"):format(speed))
                end
            end
        end

        if not exemptNow then
            rebase[playerId] = nil
        end

        state.x, state.y, state.z, state.t, state.bucket = coords.x, coords.y, coords.z, now, bucket
    end

    if invisible.Enabled ~= false and not isExempt(playerId, "invisible", now)
        and strike(state, "invisible", not IsEntityVisible(ped), invisible.Strikes or 5) then
        Core.Flag(playerId, "invisible")
    end

    if godMode.Enabled ~= false and not isExempt(playerId, "godmode", now)
        and strike(state, "godmode", GetPlayerInvincible(playerId), godMode.Strikes or 5) then
        Core.Flag(playerId, "godmode")
    end

    if vitals.Enabled ~= false and not isExempt(playerId, "vitals", now) then
        local armour = GetPedArmour(ped)

        if armour > (vitals.MaxArmour or 100) then
            Core.Flag(playerId, "armour", tostring(armour))
        end

        local health = GetEntityHealth(ped)

        if health > (vitals.MaxHealth or 200) then
            Core.Flag(playerId, "health", tostring(health))
        end
    end

    if abilities.Enabled ~= false and not isExempt(playerId, "abilities", now) then
        local needed <const> = abilities.Strikes or 3

        if abilities.SuperJump ~= false and strike(state, "superjump", IsPlayerUsingSuperJump(playerId), needed) then
            Core.Flag(playerId, "superjump")
        end

        if abilities.NoClip ~= false and strike(state, "noclip", GetEntityCollisionDisabled(ped) and GetVehiclePedIsIn(ped, false) == 0
                and GetEntityAttachedTo(ped) == 0, abilities.NoClipStrikes or 5) then
            Core.Flag(playerId, "noclip")
        end

        local weaponDamage, meleeDamage = GetPlayerWeaponDamageModifier(playerId), GetPlayerMeleeWeaponDamageModifier(playerId)

        if strike(state, "modifier", weaponDamage > (abilities.MaxWeaponDamage or 1.0) + 0.01
                or meleeDamage > (abilities.MaxMeleeDamage or 1.0) + 0.01
                or GetPlayerWeaponDefenseModifier(playerId) < (abilities.MinDefense or 1.0) - 0.01, needed) then
            Core.Flag(playerId, "damageModifier", ("weapon %.2f melee %.2f defense %.2f"):format(weaponDamage, meleeDamage, GetPlayerWeaponDefenseModifier(playerId)))
        end
    end

    if Core.GetExpectedPedModel and settings.PedModel ~= false and not isExempt(playerId, "pedmodel", now) then
        local expected = Core.GetExpectedPedModel(playerId)

        if strike(state, "pedmodel", expected ~= nil and (GetEntityModel(ped) & 0xFFFFFFFF) ~= expected, 3) then
            Core.Flag(playerId, "pedmodel", tostring(GetEntityModel(ped)))
        end
    end

    if weapons.Enabled ~= false and not Config.CustomInventory and not isExempt(playerId, "weapon", now) then
        local weaponHash = GetSelectedPedWeapon(ped)

        if weaponWhitelist[weaponHash] then
            state.weapon = 0
        else
            local weapon = ESX.GetWeaponFromHash(weaponHash)

            if strike(state, "weapon", not weapon or not xPlayer.hasWeapon(weapon.name), weapons.Strikes or 2) then
                Core.Flag(playerId, "weapon", weapon and weapon.name or tostring(weaponHash))

                if weapons.Remove then
                    RemoveWeaponFromPed(ped, weaponHash)
                end
            end
        end
    end
end

CreateThread(function()
    local interval <const> = scanSettings.Interval or 3000
    local slice <const> = math.max(1, scanSettings.Slice or 64)
    local ids = {}

    while true do
        local started = GetGameTimer()
        local count = 0

        for playerId in pairs(ESX.Players) do
            count = count + 1
            ids[count] = playerId
        end

        for i = count + 1, #ids do
            ids[i] = nil
        end

        for i = 1, count do
            local xPlayer = ESX.Players[ids[i]]

            if xPlayer then
                scan(ids[i], xPlayer, GetGameTimer())
            end

            if i % slice == 0 then
                Wait(0)
            end
        end

        scanRound = scanRound + 1

        if #heldTeleports > 0 then
            resolveTeleports()
        end

        Wait(math.max(0, interval - (GetGameTimer() - started)))
    end
end)

AddEventHandler("esx:onPlayerSpawn", function()
    local playerId = source
    local state = type(playerId) == "number" and states[playerId]

    if not state or not state.pendingSpawn then
        return
    end

    if state.dead then
        return grantRespawn(state, GetGameTimer())
    end

    state.pendingSpawn = false
    Core.SetAntiCheatExempt(playerId, spawnGrace, "movement")
end)

local function confirmDeath(playerId, retry)
    local state = states[playerId]

    if not state or state.dead then
        return
    end

    local ped = GetPlayerPed(playerId)

    if ped ~= 0 and GetEntityHealth(ped) <= deadHealth then
        state.dead = true
        state.deadAt = GetGameTimer()
        state.pendingSpawn = true
    elseif retry then
        SetTimeout(750, function()
            confirmDeath(playerId, false)
        end)
    end
end

RegisterNetEvent("esx:onPlayerDeath", function()
    local playerId = source

    if type(playerId) == "number" and states[playerId] and Core.Limit(playerId, "deathNotice", 2, 5000) then
        confirmDeath(playerId, true)
    end
end)

AddEventHandler("esx:playerLoaded", function(playerId)
    if type(source) == "number" or not ESX.Players[playerId] then
        return
    end

    states[playerId] = nil
    getState(playerId, GetGameTimer())
    Core.SetAntiCheatExempt(playerId, spawnGrace, "movement")
end)

AddEventHandler("playerDropped", function()
    states[source] = nil
end)

if events.BlockGiveWeapon ~= false then
    for _, eventName in ipairs({ "giveWeaponEvent", "removeWeaponEvent", "removeAllWeaponsEvent" }) do
        AddEventHandler(eventName, function(sender)
            CancelEvent()
            Core.Flag(tonumber(sender), "weaponEvent", eventName)
        end)
    end
end

if events.BlockClearTasks ~= false then
    AddEventHandler("clearPedTasksEvent", function(sender, data)
        if type(data) == "table" and data.immediately then
            CancelEvent()
            Core.Flag(tonumber(sender), "clearTasks")
        end
    end)
end

local explosions = events.Explosions or {}

if explosions.Enabled ~= false then
    local blocked = explosions.Blocked or {}

    local allowed = explosions.Allowed or {}
    local onlyAllowed <const> = next(allowed) ~= nil
    local requireWeapon = explosions.RequireWeapon or {}
    local maxDistance <const> = explosions.MaxDistance or 0
    local unarmedBurst <const> = explosions.UnarmedBurst or 0
    local foreignExempt = explosions.ForeignOwnerExempt

    if not foreignExempt then
        foreignExempt = {}

        for _, kind in ipairs({ 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 23, 26, 27, 28, 29, 30, 31, 34, 37 }) do
            foreignExempt[kind] = true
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
            and (GetSelectedPedWeapon(ped) & 0xFFFFFFFF) == (`WEAPON_UNARMED` & 0xFFFFFFFF)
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
end

local function isForeignPlayerPed(netId, sender)
    if not netId or netId == 0 then
        return false
    end

    local entity = NetworkGetEntityFromNetworkId(netId)

    return entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 1 and IsPedAPlayer(entity)
        and NetworkGetEntityOwner(entity) ~= sender
end

local function distanceFromSender(sender, data)
    local ped = GetPlayerPed(sender)

    if ped == 0 or not data.posX then
        return 0
    end

    return #(GetEntityCoords(ped) - vector3(data.posX, data.posY, data.posZ))
end

local particles = events.Particles or {}

if particles.Enabled ~= false then
    local blocked = bothForms(particles.Blocked)
    local allowed = bothForms(particles.Allowed)
    local onlyAllowed <const> = next(allowed) ~= nil
    local maxDistance <const> = particles.MaxDistance or 0

    AddEventHandler("ptFxEvent", function(sender, data)
        sender = tonumber(sender)

        if not sender or type(data) ~= "table" then
            return
        end

        local reason, detail

        if blocked[data.effectHash] or blocked[data.assetHash] or (onlyAllowed and not allowed[data.effectHash] and not allowed[data.assetHash]) then
            reason, detail = "particle", "not allowed"
        elseif (data.scale or 0) > (particles.MaxScale or 5.0) then
            reason, detail = "particle", ("scale %.1f"):format(data.scale)
        elseif particles.BlockOnOtherPlayers ~= false and data.isOnEntity and isForeignPlayerPed(data.entityNetId, sender) then
            reason, detail = "particleAttach", "attached to another player"
        elseif not Core.RateLimit(sender, "particle", particles.Burst or 12, particles.Refill or 400) then
            reason, detail = "particleSpam", "too many effects"
        elseif maxDistance > 0 and not data.isOnEntity and distanceFromSender(sender, data) > maxDistance then
            reason, detail = "particle", "far from the player"
        end

        if reason then
            CancelEvent()
            Core.Flag(sender, reason, ("effect %s asset %s, %s"):format(tostring(data.effectHash), tostring(data.assetHash), detail))
        end
    end)
end

local fires = events.Fires or {}

if fires.Enabled ~= false then
    local maxDistance <const> = fires.MaxDistance or 0

    local function fireVerdict(sender, fire)
        if type(fire) ~= "table" then
            return nil
        end

        if fires.BlockOnOtherPlayers ~= false and fire.isEntity and isForeignPlayerPed(fire.entityGlobalId, sender) then
            return "fireAttach", "fire on another player"
        end

        if maxDistance > 0 and not fire.isEntity and distanceFromSender(sender, fire) > maxDistance then
            return "fire", "far from the player"
        end

        return nil
    end

    AddEventHandler("fireEvent", function(sender, data)
        sender = tonumber(sender)

        if not sender or type(data) ~= "table" then
            return
        end

        local reason, detail

        local list = data

        while type(list[1]) == "table" and type(list[1][1]) == "table" do
            list = list[1]
        end

        if not Core.RateLimit(sender, "fire", fires.Burst or 6, fires.Refill or 1500) then
            reason, detail = "fireSpam", "too many fires"
        elseif type(list[1]) == "table" then
            for i = 1, #list do
                reason, detail = fireVerdict(sender, list[i])

                if reason then
                    break
                end
            end
        else
            reason, detail = fireVerdict(sender, list)
        end

        if reason then
            CancelEvent()
            Core.Flag(sender, reason, detail)
        end
    end)
end

local projectiles = events.Projectiles or {}

if projectiles.Enabled ~= false then
    AddEventHandler("startProjectileEvent", function(sender, data)
        sender = tonumber(sender)

        if not sender or type(data) ~= "table" then
            return
        end

        local reason, detail

        if not Core.RateLimit(sender, "projectile", projectiles.Burst or 15, projectiles.Refill or 300) then
            reason, detail = "projectileSpam", "too many projectiles"
        elseif projectiles.CheckWeapon and not Config.CustomInventory and data.weaponHash and not weaponWhitelist[data.weaponHash] then
            local xPlayer = ESX.Players[sender]
            local ped = GetPlayerPed(sender)
            local weapon = ESX.GetWeaponFromHash(data.weaponHash)

            if xPlayer and ped ~= 0 and GetVehiclePedIsIn(ped, false) == 0 and (not weapon or not xPlayer.hasWeapon(weapon.name)) then
                reason, detail = "projectile", weapon and weapon.name or tostring(data.weaponHash)
            end
        end

        if reason then
            CancelEvent()
            Core.Flag(sender, reason, detail)
        end
    end)
end

local damage = events.Damage or {}

if damage.Enabled ~= false then
    local maxDamage <const> = damage.MaxDamage or 0
    local maxMelee <const> = damage.MaxMeleeDamage or 0
    local unarmed <const> = `WEAPON_UNARMED` & 0xFFFFFFFF

    AddEventHandler("weaponDamageEvent", function(sender, data)
        if type(data) ~= "table" or not data.overrideDefaultDamage then
            return
        end

        local amount = data.weaponDamage or 0
        local isMelee = ((data.weaponType or 0) & 0xFFFFFFFF) == unarmed

        if (maxDamage > 0 and amount > maxDamage) or (isMelee and maxMelee > 0 and amount > maxMelee) then
            CancelEvent()
            Core.Flag(tonumber(sender), "damage", ("%s damage with weapon %s"):format(tostring(amount), tostring(data.weaponType)))
        end
    end)
end

for name, value in pairs(settings.Convars or {}) do
    SetConvar(name, tostring(value))
end

if entities.Enabled ~= false then
    local blockedModels = bothForms(entities.BlockedModels)
    local MISSION <const> = 7

    local kinds <const> = { [1] = entities.Peds or {}, [2] = entities.Vehicles or {}, [3] = entities.Objects or {} }
    local kindNames <const> = { [1] = "ped", [2] = "vehicle", [3] = "object" }
    local freemode = bothForms({ [`mp_m_freemode_01`] = true, [`mp_f_freemode_01`] = true })
    local authorized = {}
    local serverPermits = {}
    local uncounted = {}
    local alive = {}
    local tracked = {}

    local function grant(entry, hash, count, ttl)
        local now = GetGameTimer()
        local permit = entry[hash]
        local expires = now + (ttl or 15000)

        if permit and permit.expires >= now and permit.count > 0 then
            permit.count = permit.count + (count or 1)
            permit.expires = math.max(permit.expires, expires)
        else
            entry[hash] = { count = count or 1, expires = expires }
        end
    end

    ---@param playerId number
    ---@param model string|number
    ---@param count? number how many entities of this model the player may create (default 1)
    ---@param ttl? number ms the permission stays valid (default 15000)
    function Core.AuthorizeEntity(playerId, model, count, ttl)
        playerId = tonumber(playerId)

        if not playerId or not model then
            return
        end

        local hash = (type(model) == "string" and joaat(model) or model) & 0xFFFFFFFF
        local entry = authorized[playerId]

        if not entry then
            entry = {}
            authorized[playerId] = entry
        end

        grant(entry, hash, count, ttl)
    end

    ---@param model string|number
    ---@param count? number entities of this model the server is about to create through a client (default 1)
    ---@param ttl? number ms (default 15000)
    function Core.AllowServerEntity(model, count, ttl)
        if model then
            grant(serverPermits, (type(model) == "string" and joaat(model) or model) & 0xFFFFFFFF, count, ttl)
        end
    end

    local function take(entry, hash)
        local permit = entry and entry[hash]

        if not permit or permit.expires < GetGameTimer() or permit.count <= 0 then
            return false
        end

        permit.count = permit.count - 1

        if permit.count <= 0 then
            entry[hash] = nil
        end

        return true
    end

    local function reject(owner, reason, detail)
        CancelEvent()
        Core.Flag(owner, reason, detail)
    end

    AddEventHandler("entityCreating", function(entity)
        local model = GetEntityModel(entity)
        local kind = GetEntityType(entity)
        local owner = NetworkGetEntityOwner(entity)
        local scripted = kind == 3 or GetEntityPopulationType(entity) == MISSION

        if blockedModels[model] then
            CancelEvent()

            if scripted and owner and owner > 0 then
                Core.Flag(owner, "entity", tostring(model))
            end

            return
        end

        local rules = kinds[kind]

        if not scripted or not owner or owner <= 0 or not rules or (kind == 1 and IsPedAPlayer(entity)) then
            return
        end

        if take(serverPermits, model & 0xFFFFFFFF) then
            uncounted[entity] = true
            return
        end

        if take(authorized[owner], model & 0xFFFFFFFF) then
            return
        end

        if rules.Mode == "block" or rules.Mode == "authorize" then
            return reject(owner, "entityUnauthorized", ("%s %s"):format(kindNames[kind], tostring(model)))
        end

        if kind == 1 and rules.BlockFreemode ~= false and freemode[model] then
            return reject(owner, "pedClone", "player model ped created by a client")
        end

        if kind == 2 and rules.BlockedTypes and rules.BlockedTypes[GetVehicleType(entity)] then
            return reject(owner, "vehicle", ("%s %s"):format(tostring(GetVehicleType(entity)), tostring(model)))
        end

        local counts = alive[owner]

        if rules.MaxPerPlayer and counts and (counts[kind] or 0) >= rules.MaxPerPlayer then
            return reject(owner, "entityLimit", ("%s limit %d"):format(kindNames[kind], rules.MaxPerPlayer))
        end

        if not Core.RateLimit(owner, "entity", entities.Burst or 20, entities.Refill or 1000) then
            return reject(owner, "entitySpam", tostring(model))
        end
    end)

    AddEventHandler("entityCreated", function(entity)
        if uncounted[entity] then
            uncounted[entity] = nil
            return
        end

        if not DoesEntityExist(entity) then
            return
        end

        local kind = GetEntityType(entity)
        local owner = NetworkGetFirstEntityOwner(entity)

        if not kinds[kind] or not owner or owner <= 0 or (kind == 1 and IsPedAPlayer(entity))
            or (kind ~= 3 and GetEntityPopulationType(entity) ~= MISSION) then
            return
        end

        local counts = alive[owner]

        if not counts then
            counts = {}
            alive[owner] = counts
        end

        counts[kind] = (counts[kind] or 0) + 1
        tracked[entity] = owner * 4 + kind
    end)

    AddEventHandler("entityRemoved", function(entity)
        uncounted[entity] = nil

        local packed = tracked[entity]

        if not packed then
            return
        end

        tracked[entity] = nil

        local counts = alive[packed // 4]

        if counts then
            counts[packed % 4] = math.max((counts[packed % 4] or 1) - 1, 0)
        end
    end)

    AddEventHandler("playerDropped", function()
        authorized[source] = nil
        alive[source] = nil
    end)

    if entities.Lockdown and entities.Lockdown ~= "inactive" then
        for _, bucket in ipairs(entities.LockdownBuckets or { 0 }) do
            SetRoutingBucketEntityLockdownMode(bucket, entities.Lockdown)
        end
    end
end
