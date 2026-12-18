local settings = Config.WeaponSkins or {}
local enabled <const> = settings.Enabled ~= false and type(settings.Weapons) == "table"

function Core.ApplyWeaponCosmetics()
    return false
end

function Core.ApplyWeaponCosmeticsWhenReady() end

if not enabled then
    return
end

local render = settings.Render or {}
local verify = settings.Verify or {}
local ZERO <const> = vector3(0.0, 0.0, 0.0)

local function getState(weaponName)
    local metadata = ESX.PlayerData.metadata
    local all = type(metadata) == "table" and metadata.weaponSkins

    return type(all) == "table" and all[weaponName] or nil
end

local function getLoadoutTint(weaponName)
    local loadout = ESX.PlayerData.loadout or {}

    for i = 1, #loadout do
        if loadout[i].name == weaponName then
            return loadout[i].tintIndex or 0
        end
    end

    return 0
end

---@param weaponName string
---@param report? boolean true when called from the periodic self check
---@return boolean applied false while the ped does not hold the weapon yet
function Core.ApplyWeaponCosmetics(weaponName, report)
    local cosmetics = ESX.GetWeaponCosmetics(weaponName)
    local ped = PlayerPedId()

    if not cosmetics or not HasPedGotWeapon(ped, cosmetics.hash, false) then
        return false
    end

    local want, tint = ESX.ResolveWeaponCosmetics(cosmetics.name, getState(cosmetics.name))
    local stray

    for i = 1, #cosmetics.managedList do
        local hash = cosmetics.managedList[i]
        local has = HasPedGotWeaponComponent(ped, cosmetics.hash, hash)

        if has and not want[hash] then
            RemoveWeaponComponentFromPed(ped, cosmetics.hash, hash)
            stray = stray or hash
        elseif not has and want[hash] then
            GiveWeaponComponentToPed(ped, cosmetics.hash, hash)
        end
    end

    if tint then
        if GetPedWeaponTintIndex(ped, cosmetics.hash) ~= tint then
            SetPedWeaponTintIndex(ped, cosmetics.hash, tint)
        end
    elseif not report then
        SetPedWeaponTintIndex(ped, cosmetics.hash, getLoadoutTint(cosmetics.name))
    end

    if stray and report then
        TriggerServerEvent("esx:weaponSkinReport", ESX.serverId, stray)
    end

    return true
end

function Core.ApplyWeaponCosmeticsWhenReady(weaponName)
    if not ESX.GetWeaponCosmetics(weaponName) then
        return
    end

    CreateThread(function()
        for _ = 1, 20 do
            if Core.ApplyWeaponCosmetics(weaponName) then
                return
            end

            Wait(100)
        end
    end)
end

ESX.SecureNetEvent("esx:weaponCosmetics", function(weaponName, state)
    local metadata = ESX.PlayerData.metadata

    if type(metadata) ~= "table" or type(weaponName) ~= "string" then
        return
    end

    if type(metadata.weaponSkins) ~= "table" then
        metadata.weaponSkins = {}
    end

    metadata.weaponSkins[weaponName] = state or nil
    Core.ApplyWeaponCosmetics(weaponName)
    TriggerEvent("esx:weaponCosmeticsChanged", weaponName, state or false)
end)

local anyEffects = false

for weaponName in pairs(settings.Weapons) do
    local cosmetics = ESX.GetWeaponCosmetics(weaponName)

    if cosmetics then
        cosmetics.effectList = {}

        for i = 1, #cosmetics.managedList do
            local hash = cosmetics.managedList[i]

            if cosmetics.effects[hash] and #cosmetics.effectList < 62 then
                cosmetics.effectList[#cosmetics.effectList + 1] = { hash = hash, effect = cosmetics.effects[hash] }
                anyEffects = true
            end
        end
    end
end

local verifyEnabled <const> = verify.Enabled ~= false

if not anyEffects and not verifyEnabled then
    return
end

local active = {}
local strikes = {}

local function stopEffects(ped)
    local entry = active[ped]

    if entry then
        for i = 1, #entry.handles do
            StopParticleFxLooped(entry.handles[i], false)
        end

        active[ped] = nil
    end
end

local function startEffects(ped, entity, cosmetics, signature, tick)
    local handles = {}
    local complete = true

    for i = 1, #cosmetics.effectList do
        if signature & (1 << (i - 1)) ~= 0 then
            local effect = cosmetics.effectList[i].effect

            if HasNamedPtfxAssetLoaded(effect.dict) then
                local offset, rot = effect.offset or ZERO, effect.rot or ZERO

                UseParticleFxAsset(effect.dict)

                local handle = StartParticleFxLoopedOnEntity(effect.name, entity, offset.x, offset.y, offset.z, rot.x, rot.y, rot.z, effect.scale or 1.0, false, false, false)

                if effect.color then
                    SetParticleFxLoopedColour(handle, effect.color[1] / 255, effect.color[2] / 255, effect.color[3] / 255, false)
                end

                if effect.alpha then
                    SetParticleFxLoopedAlpha(handle, effect.alpha)
                end

                handles[#handles + 1] = handle
            else
                RequestNamedPtfxAsset(effect.dict)
                complete = false
            end
        end
    end

    active[ped] = { entity = entity, signature = complete and signature or -1, handles = handles, tick = tick }
end

local function contains(list, value)
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end

    return false
end

local function verifyPed(player, ped, cosmetics)
    local serverId = GetPlayerServerId(player)
    local allowed = Player(serverId).state.wsk

    if type(allowed) ~= "table" then
        return
    end

    local bad

    for i = 1, #cosmetics.managedList do
        local hash = cosmetics.managedList[i]

        if HasPedGotWeaponComponent(ped, cosmetics.hash, hash) and not contains(allowed, hash) then
            bad = hash
            break
        end
    end

    if not bad then
        strikes[serverId] = nil
        return
    end

    local strike = strikes[serverId]

    if not strike or strike.hash ~= bad then
        strike = { hash = bad, count = 0 }
        strikes[serverId] = strike
    end

    strike.count = strike.count + 1

    if strike.count >= (verify.Strikes or 2) then
        strike.count = 0
        TriggerServerEvent("esx:weaponSkinReport", serverId, bad)
    end
end

CreateThread(function()
    local interval <const> = render.Interval or 500
    local maxDistance <const> = render.Distance or 25.0
    local maxPlayers <const> = render.MaxPlayers or 12
    local verifyEvery <const> = math.max(1, math.floor((verify.Interval or 2000) / interval))
    local tick = 0

    while true do
        Wait(interval)
        tick = tick + 1

        local verifyNow = verifyEnabled and tick % verifyEvery == 0
        local myPed = PlayerPedId()
        local myCoords = GetEntityCoords(myPed)
        local players = GetActivePlayers()
        local drawn = 0

        for i = 1, #players do
            local ped = GetPlayerPed(players[i])
            local cosmetics = ped ~= 0 and ESX.GetWeaponCosmeticsFromHash(GetSelectedPedWeapon(ped))

            if cosmetics and (ped == myPed or #(GetEntityCoords(ped) - myCoords) <= maxDistance) then
                if cosmetics.effectList[1] and drawn < maxPlayers then
                    local entity = GetCurrentPedWeaponEntityIndex(ped)
                    local signature = 0

                    if entity ~= 0 then
                        for j = 1, #cosmetics.effectList do
                            if HasPedGotWeaponComponent(ped, cosmetics.hash, cosmetics.effectList[j].hash) then
                                signature = signature | (1 << (j - 1))
                            end
                        end
                    end

                    local entry = active[ped]

                    if entry and (entry.entity ~= entity or entry.signature ~= signature) then
                        stopEffects(ped)
                        entry = nil
                    end

                    if signature ~= 0 then
                        drawn = drawn + 1

                        if entry then
                            entry.tick = tick
                        else
                            startEffects(ped, entity, cosmetics, signature, tick)
                        end
                    end
                end

                if verifyNow and ped ~= myPed then
                    verifyPed(players[i], ped, cosmetics)
                end
            end
        end

        for ped, entry in pairs(active) do
            if entry.tick ~= tick then
                stopEffects(ped)
            end
        end
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        for ped in pairs(active) do
            stopEffects(ped)
        end
    end
end)
