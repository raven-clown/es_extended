RegisterNetEvent("esx:requestModel", function(model)
    ESX.Streaming.RequestModel(model)
end)

local CATALOG_WAIT <const> = 5000
local RESYNC_GAP <const> = 3000
local RESYNC_ANSWER_WAIT <const> = 10000

local inventoryRev = nil
local resyncAt = nil
local resyncAwaiting, resyncWanted, resyncTimer = false, false, false

ESX.SecureNetEvent("esx:playerLoad", function(data, isNew, skin)
    if type(data) ~= "table" then
        return
    end

    inventoryRev = nil
    resyncAwaiting, resyncWanted = false, false

    data.inventory = ESX.ExpandInventory(data.inventory, Core.ItemCatalog())
    ESX.PlayerData = data

    if Core.AwaitItemCatalog(CATALOG_WAIT) then
        ESX.RelabelInventory(ESX.PlayerData.inventory, Core.ItemCatalog())
    end

    TriggerEvent("esx:playerLoaded", ESX.PlayerData, isNew, skin)
end)

RegisterNetEvent("esx:playerLoaded", function(xPlayer, _, skin)
    ESX.PlayerData = xPlayer

    ESX.SpawnPlayer(skin, ESX.PlayerData.coords, function()
        TriggerEvent("esx:onPlayerSpawn")
        TriggerEvent("esx:restoreLoadout")
        TriggerServerEvent("esx:onPlayerSpawn")
        TriggerEvent("esx:loadingScreenOff")
        ShutdownLoadingScreen()
        ShutdownLoadingScreenNui()
    end)

    while not DoesEntityExist(ESX.PlayerData.ped) do
        Wait(20)
    end

    ESX.PlayerLoaded = true

    local timer = GetGameTimer()
    while not HaveAllStreamingRequestsCompleted(ESX.PlayerData.ped) and (GetGameTimer() - timer) < 2000 do
        Wait(0)
    end

    Adjustments:Load()

    ClearPedTasksImmediately(ESX.PlayerData.ped)

    if not Config.Multichar then
        Core.FreezePlayer(false)
    end

    if IsScreenFadedOut() then
        DoScreenFadeIn(500)
    end

    Actions:Init()
    StartPointsLoop()
    StartServerSyncLoops()
    NetworkSetLocalPlayerSyncLookAt(true)
end)

local isFirstSpawn = true
ESX.SecureNetEvent("esx:onPlayerLogout", function()
    ESX.PlayerLoaded = false
    isFirstSpawn = true
end)

ESX.SecureNetEvent("esx:setMaxWeight", function(newMaxWeight)
    ESX.SetPlayerData("maxWeight", newMaxWeight)
end)

ESX.SecureNetEvent("esx:setInventory", function(newInventory)
    ESX.SetPlayerData("inventory", newInventory)
end)

---@param ped number
function Core.ApplyMaxHealth(ped)
    local maxHealth <const> = Config.MaxHealth

    if not maxHealth then
        return
    end

    local previous = GetEntityMaxHealth(ped)

    if previous ~= maxHealth then
        local wasFull = GetEntityHealth(ped) >= previous

        SetEntityMaxHealth(ped, maxHealth)
        SetPedMaxHealth(ped, maxHealth)

        if wasFull then
            SetEntityHealth(ped, maxHealth)
        end
    end
end

local function onPlayerSpawn()
    local ped = PlayerPedId()

    ESX.SetPlayerData("ped", ped)
    ESX.SetPlayerData("dead", false)
    Core.ApplyMaxHealth(ped)
end

AddEventHandler("playerSpawned", onPlayerSpawn)
AddEventHandler("esx:onPlayerSpawn", function()
    onPlayerSpawn()

    if isFirstSpawn then
        isFirstSpawn = false

        if ESX.PlayerData.metadata.health and (ESX.PlayerData.metadata.health > 0 or Config.SaveDeathStatus) then
            SetEntityHealth(ESX.PlayerData.ped, ESX.PlayerData.metadata.health)
        end

        if ESX.PlayerData.metadata.armor and ESX.PlayerData.metadata.armor > 0 then
            SetPedArmour(ESX.PlayerData.ped, ESX.PlayerData.metadata.armor)
        end
    end
end)

AddEventHandler("esx:onPlayerDeath", function()
    ESX.SetPlayerData("ped", PlayerPedId())
    ESX.SetPlayerData("dead", true)
end)

AddEventHandler("skinchanger:modelLoaded", function()
    while not ESX.PlayerLoaded do
        Wait(100)
    end
    TriggerEvent("esx:restoreLoadout")
end)

AddEventHandler("esx:restoreLoadout", function()
    ESX.SetPlayerData("ped", PlayerPedId())

    if not Config.CustomInventory then
        local ammoTypes = {}
        RemoveAllPedWeapons(ESX.PlayerData.ped, true)

        for _, v in ipairs(ESX.PlayerData.loadout) do
            local weaponName = v.name
            local weaponHash = joaat(weaponName)

            GiveWeaponToPed(ESX.PlayerData.ped, weaponHash, 0, false, false)
            SetPedWeaponTintIndex(ESX.PlayerData.ped, weaponHash, v.tintIndex)

            local ammoType = GetPedAmmoTypeFromWeapon(ESX.PlayerData.ped, weaponHash)

            for _, v2 in ipairs(v.components) do
                local componentHash = ESX.GetWeaponComponent(weaponName, v2).hash
                GiveWeaponComponentToPed(ESX.PlayerData.ped, weaponHash, componentHash)
            end

            if not ammoTypes[ammoType] then
                AddAmmoToPed(ESX.PlayerData.ped, weaponHash, v.ammo)
                ammoTypes[ammoType] = true
            end

            Core.ApplyWeaponCosmetics(weaponName)
        end
    end
end)

---@diagnostic disable-next-line: param-type-mismatch
AddStateBagChangeHandler("VehicleProperties", nil, function(bagName, _, value)
    if not value then
        return
    end

    bagName = bagName:gsub("entity:", "")
    local netId = tonumber(bagName)
    if not netId then
        error("Tried to set vehicle properties with invalid netId")
        return
    end

    local tries = 0
    
    while not NetworkDoesEntityExistWithNetworkId(netId) do
        Wait(200)
        tries = tries + 1
        if tries > 20 then
            return error(("Invalid entity - ^5%s^7!"):format(netId))
        end
    end

    local vehicle = NetToVeh(netId)

    if NetworkGetEntityOwner(vehicle) ~= ESX.playerId then
        return
    end

    ESX.Game.SetVehicleProperties(vehicle, value)
end)

ESX.SecureNetEvent("esx:setAccountMoney", function(account)
    for i = 1, #ESX.PlayerData.accounts do
        if ESX.PlayerData.accounts[i].name == account.name then
            ESX.PlayerData.accounts[i] = account
            break
        end
    end

    ESX.SetPlayerData("accounts", ESX.PlayerData.accounts)
end)

local function getItemDef(name)
    return ESX.ItemDef(Core.ItemCatalog(), name)
end

local compat <const> = Config.Compat or {}
local syncFiresItemEvents <const> = not compat.ItemNetEvents
local clientOnAddItem <const> = compat.ClientOnAddItem == true

---@param name string
---@param count number total after the change
---@param previous number total before the change
---@param fireLocal boolean fire esx:addInventoryItem / esx:removeInventoryItem as local events
local function itemChanged(name, count, previous, fireLocal)
    if fireLocal then
        TriggerEvent(count > previous and "esx:addInventoryItem" or "esx:removeInventoryItem", name, count)
    end

    if clientOnAddItem and count > previous then
        TriggerEvent("esx:onAddInventoryItem", ESX.serverId, name, count)
    end
end

--@ One piece that became another one is no news. What came or went is told once, under the name of the item
---@param moved table<string, number>? main name to how many came
---@param notify boolean
local function piecesMoved(moved, notify)
    for base, delta in pairs(moved or {}) do
        if delta ~= 0 then
            local total = 0

            for _, entry in ipairs(ESX.PlayerData.inventory) do
                if entry.base == base or entry.name == base then
                    total = total + entry.count
                end
            end

            if notify then
                local def = getItemDef(base)
                ESX.UI.ShowInventoryItemNotification(delta > 0, def and def[1] or base, math.abs(delta), base)
            end

            itemChanged(base, total, total - delta, true)
        end
    end
end

local function requestResync()
    local now = GetGameTimer()
    local readyAt = resyncAt and resyncAt + (resyncAwaiting and RESYNC_ANSWER_WAIT or RESYNC_GAP)

    if readyAt and now < readyAt then
        resyncWanted = true

        if not resyncTimer then
            resyncTimer = true
            SetTimeout(math.min(readyAt - now, RESYNC_GAP), function()
                resyncTimer = false

                if resyncWanted then
                    requestResync()
                end
            end)
        end

        return
    end

    resyncAt, resyncAwaiting, resyncWanted = now, true, false
    TriggerServerEvent("esx:inventoryResync")
end

ESX.SecureNetEvent("esx:inventorySync", function(changes)
    local inventory = ESX.PlayerData.inventory

    if type(changes) ~= "table" or not inventory then
        return
    end

    local rev = changes[1]

    if math.type(rev) ~= "integer" then
        return
    end

    if inventoryRev and rev ~= inventoryRev + 1 then
        requestResync()

        if rev <= inventoryRev then
            return
        end
    end

    inventoryRev = rev

    local index = {}
    for i = 1, #inventory do
        index[inventory[i].name] = i
    end

    local notified = 0
    local removed = false
    local moved

    for i = 2, #changes, 2 do
        local name, count = changes[i], changes[i + 1]
        local entry = index[name] and inventory[index[name]]
        local previous = entry and entry.count or 0
        local label = entry and entry.label

        if count > 0 then
            if entry then
                entry.count = count
            else
                local def = getItemDef(name)
                label = def and def[1] or name
                entry = { name = name, count = count, label = label, weight = def and def[2] or 0, limit = def and def[3] or nil, base = def and def[4] or nil }
                inventory[#inventory + 1] = entry
                index[name] = #inventory
            end
        elseif entry then
            entry.count = 0
            removed = true
        end

        if count ~= previous then
            local base = entry and entry.base

            if base then
                moved = moved or {}
                moved[base] = (moved[base] or 0) + count - previous
            elseif notified < (Config.InventoryNotifyLimit or 8) then
                notified = notified + 1
                ESX.UI.ShowInventoryItemNotification(count > previous, label or name, math.abs(count - previous), name)
            end

            itemChanged(name, count, previous, syncFiresItemEvents)
        end
    end

    if removed then
        local kept = 0
        local total = #inventory

        for i = 1, total do
            local entry = inventory[i]

            if entry.count > 0 then
                kept = kept + 1
                inventory[kept] = entry
            end
        end

        for i = kept + 1, total do
            inventory[i] = nil
        end
    end

    piecesMoved(moved, true)
end)

ESX.SecureNetEvent("esx:inventoryFull", function(rev, counts)
    local inventory = ESX.PlayerData.inventory

    if math.type(rev) ~= "integer" or type(counts) ~= "table" or not inventory then
        return
    end

    inventoryRev = rev
    resyncAwaiting, resyncWanted = false, false

    local before, moved = {}, {}
    for i = 1, #inventory do
        local entry = inventory[i]
        before[entry.name] = entry.count

        if entry.base then
            moved[entry.base] = (moved[entry.base] or 0) - entry.count
        end
    end

    local fresh = ESX.ExpandInventory(counts, Core.ItemCatalog())
    ESX.SetPlayerData("inventory", fresh)

    for i = 1, #fresh do
        local name, count, base = fresh[i].name, fresh[i].count, fresh[i].base

        if base then
            moved[base] = (moved[base] or 0) + count
        end

        if count ~= (before[name] or 0) then
            itemChanged(name, count, before[name] or 0, true)
        end

        before[name] = nil
    end

    for name in pairs(before) do
        TriggerEvent("esx:removeInventoryItem", name, 0)
    end

    piecesMoved(moved, false)
end)

ESX.SecureNetEvent("esx:addInventoryItem", function(item, count, showNotification, label, weight)
    if showNotification then
        return ESX.UI.ShowInventoryItemNotification(true, item, count, item)
    end

    local inventory = ESX.PlayerData.inventory

    if not inventory then
        return
    end

    for i = 1, #inventory do
        local entry = inventory[i]
        if entry.name == item then
            local previous = entry.count
            ESX.UI.ShowInventoryItemNotification(true, entry.label, count - previous, item)
            entry.count = count
            return itemChanged(item, count, previous, false)
        end
    end

    local def = getItemDef(item)
    inventory[#inventory + 1] = { name = item, count = count, label = label or (def and def[1]) or item, weight = weight or (def and def[2]) or 0, limit = def and def[3] or nil, base = def and def[4] or nil }
    ESX.UI.ShowInventoryItemNotification(true, label or item, count, item)
    itemChanged(item, count, 0, false)
end)

ESX.SecureNetEvent("esx:removeInventoryItem", function(item, count, showNotification)
    if showNotification then
        return ESX.UI.ShowInventoryItemNotification(false, item, count, item)
    end

    local inventory = ESX.PlayerData.inventory

    if not inventory then
        return
    end

    for i = 1, #inventory do
        local entry = inventory[i]
        if entry.name == item then
            ESX.UI.ShowInventoryItemNotification(false, entry.label, entry.count - count, item)

            if count > 0 then
                entry.count = count
            else
                table.remove(inventory, i)
            end
            return
        end
    end
end)

ESX.SecureNetEvent("esx:addLoadoutItem", function(weaponName, weaponLabel, ammo)
    table.insert(ESX.PlayerData.loadout, {
        name = weaponName,
        ammo = ammo,
        label = weaponLabel,
        components = {},
        tintIndex = 0,
    })

    Core.ApplyWeaponCosmeticsWhenReady(weaponName)
end)

ESX.SecureNetEvent("esx:removeLoadoutItem", function(weaponName, weaponLabel)
    for i = 1, #ESX.PlayerData.loadout do
        if ESX.PlayerData.loadout[i].name == weaponName then
            table.remove(ESX.PlayerData.loadout, i)
            break
        end
    end
end)

RegisterNetEvent("esx:addWeapon", function()
    ESX.Trace('error', "Event ^5'esx:addWeapon'^1 has been removed. Please use ^5xPlayer.addWeapon^1 instead!", true)
end)

RegisterNetEvent("esx:addWeaponComponent", function()
    ESX.Trace('error', "Event ^5'esx:addWeaponComponent'^1 has been removed. Please use ^5xPlayer.addWeaponComponent^1 instead!", true)
end)

RegisterNetEvent("esx:setWeaponAmmo", function()
    ESX.Trace('error', "Event ^5'esx:setWeaponAmmo'^1 has been removed. Please use ^5xPlayer.addWeaponAmmo^1 instead!", true)
end)

RegisterNetEvent("esx:removeWeapon", function()
    ESX.Trace('error', "Event ^5'esx:removeWeapon'^1 has been removed. Please use ^5xPlayer.removeWeapon^1 instead!", true)
end)

ESX.SecureNetEvent("esx:setWeaponTint", function(weapon, weaponTintIndex)
    SetPedWeaponTintIndex(ESX.PlayerData.ped, joaat(weapon), weaponTintIndex)
end)


ESX.SecureNetEvent("esx:removeWeaponComponent", function(weapon, weaponComponent)
    local componentHash = ESX.GetWeaponComponent(weapon, weaponComponent).hash
    RemoveWeaponComponentFromPed(ESX.PlayerData.ped, joaat(weapon), componentHash)
end)

ESX.SecureNetEvent("esx:setJob", function(Job)
    ESX.SetPlayerData("job", Job)
end)

ESX.SecureNetEvent("esx:setGroup", function(group)
    ESX.SetPlayerData("group", group)
end)

ESX.SecureNetEvent("esx:registerSuggestions", function(registeredCommands)
    for name, command in pairs(registeredCommands) do
        if command.suggestion then
            TriggerEvent("chat:addSuggestion", ("/%s"):format(name), command.suggestion.help, command.suggestion.arguments)
        end
    end
end)

function StartServerSyncLoops()

    local currentWeapon = {
        ---@type number
        ---@diagnostic disable-next-line: assign-type-mismatch
        hash = `WEAPON_UNARMED`,
        ammo = 0,
    }

    local reportAmmo <const> = not compat.InventoryOwnsAmmo

    local function updateCurrentWeaponAmmo(weaponName)
        if not reportAmmo then
            return
        end

        local newAmmo = GetAmmoInPedWeapon(ESX.PlayerData.ped, currentWeapon.hash)

        if newAmmo ~= currentWeapon.ammo then
            currentWeapon.ammo = newAmmo
            TriggerServerEvent("esx:updateWeaponAmmo", weaponName, newAmmo)
        end
    end

    CreateThread(function()
        while ESX.PlayerLoaded do
            currentWeapon.hash = GetSelectedPedWeapon(ESX.PlayerData.ped)

            if currentWeapon.hash ~= `WEAPON_UNARMED` then
                local weaponConfig = ESX.GetWeaponFromHash(currentWeapon.hash)

                if weaponConfig then
                    currentWeapon.ammo = GetAmmoInPedWeapon(ESX.PlayerData.ped, currentWeapon.hash)

                    local tick = 0

                    while GetSelectedPedWeapon(ESX.PlayerData.ped) == currentWeapon.hash do
                        updateCurrentWeaponAmmo(weaponConfig.name)

                        if tick % 5 == 0 then
                            Core.ApplyWeaponCosmetics(weaponConfig.name, true)
                        end

                        tick = tick + 1
                        Wait(1000)
                    end

                    updateCurrentWeaponAmmo(weaponConfig.name)
                end
            end
            Wait(250)
        end
    end)

    if not reportAmmo then
        return
    end

    CreateThread(function()
        local PARACHUTE_OPENING <const> = 1
        local PARACHUTE_OPEN <const> = 2

        while ESX.PlayerLoaded do
            local parachuteState = GetPedParachuteState(ESX.PlayerData.ped)

            if parachuteState == PARACHUTE_OPENING or parachuteState == PARACHUTE_OPEN then
                TriggerServerEvent("esx:updateWeaponAmmo", "GADGET_PARACHUTE", 0)

                while GetPedParachuteState(ESX.PlayerData.ped) ~= -1 do Wait(1000) end
            end
            Wait(500)
        end
    end)
end

----- Admin commands from esx_adminplus
RegisterNetEvent("esx:tpm", function()
    local GetEntityCoords = GetEntityCoords
    local GetGroundZFor_3dCoord = GetGroundZFor_3dCoord
    local GetFirstBlipInfoId = GetFirstBlipInfoId
    local DoesBlipExist = DoesBlipExist
    local DoScreenFadeOut = DoScreenFadeOut
    local GetBlipInfoIdCoord = GetBlipInfoIdCoord
    local GetVehiclePedIsIn = GetVehiclePedIsIn

    ESX.TriggerServerCallback("esx:isUserAdmin", function(admin)
        if not admin then
            return
        end
        local blipMarker = GetFirstBlipInfoId(8)
        if not DoesBlipExist(blipMarker) then
            ESX.ShowNotification(TranslateCap("tpm_nowaypoint"), "error")
            return "marker"
        end

        -- Fade screen to hide how clients get teleported.
        DoScreenFadeOut(650)
        while not IsScreenFadedOut() do
            Wait(0)
        end

        local ped, coords = ESX.PlayerData.ped, GetBlipInfoIdCoord(blipMarker)
        local vehicle = GetVehiclePedIsIn(ped, false)
        local oldCoords = GetEntityCoords(ped)

        -- Unpack coords instead of having to unpack them while iterating.
        -- 825.0 seems to be the max a player can reach while 0.0 being the lowest.
        local x, y, groundZ, Z_START = coords["x"], coords["y"], 850.0, 950.0
        local found = false
        FreezeEntityPosition(vehicle > 0 and vehicle or ped, true)

        for i = Z_START, 0, -25.0 do
            local z = i
            if (i % 2) ~= 0 then
                z = Z_START - i
            end

            NewLoadSceneStart(x, y, z, x, y, z, 50.0, 0)
            local curTime = GetGameTimer()
            while IsNetworkLoadingScene() do
                if GetGameTimer() - curTime > 1000 then
                    break
                end
                Wait(0)
            end
            NewLoadSceneStop()
            SetPedCoordsKeepVehicle(ped, x, y, z)

            while not HasCollisionLoadedAroundEntity(ped) do
                RequestCollisionAtCoord(x, y, z)
                if GetGameTimer() - curTime > 1000 then
                    break
                end
                Wait(0)
            end

            -- Get ground coord. As mentioned in the natives, this only works if the client is in render distance.
            found, groundZ = GetGroundZFor_3dCoord(x, y, z, false)
            if found then
                Wait(0)
                SetPedCoordsKeepVehicle(ped, x, y, groundZ)
                break
            end
            Wait(0)
        end

        -- Remove black screen once the loop has ended.
        DoScreenFadeIn(650)
        FreezeEntityPosition(vehicle > 0 and vehicle or ped, false)

        if not found then
            -- If we can't find the coords, set the coords to the old ones.
            -- We don't unpack them before since they aren't in a loop and only called once.
            SetPedCoordsKeepVehicle(ped, oldCoords["x"], oldCoords["y"], oldCoords["z"] - 1.0)
            ESX.ShowNotification(TranslateCap("tpm_success"), "success")
        end

        -- If Z coord was found, set coords in found coords.
        SetPedCoordsKeepVehicle(ped, x, y, groundZ)
        ESX.ShowNotification(TranslateCap("tpm_success"), "success")
    end)
end)

local noclip = false
local noclip_pos = vector3(0, 0, 70)
local heading = 0

local function noclipThread()
    while noclip do
        SetEntityCoordsNoOffset(ESX.PlayerData.ped, noclip_pos.x, noclip_pos.y, noclip_pos.z, false, false, true)

        if IsControlPressed(1, 34) then
            heading = heading + 1.5
            if heading > 360 then
                heading = 0
            end

            SetEntityHeading(ESX.PlayerData.ped, heading)
        end

        if IsControlPressed(1, 9) then
            heading = heading - 1.5
            if heading < 0 then
                heading = 360
            end

            SetEntityHeading(ESX.PlayerData.ped, heading)
        end

        if IsControlPressed(1, 8) then
            noclip_pos = GetOffsetFromEntityInWorldCoords(ESX.PlayerData.ped, 0.0, 1.0, 0.0)
        end

        if IsControlPressed(1, 32) then
            noclip_pos = GetOffsetFromEntityInWorldCoords(ESX.PlayerData.ped, 0.0, -1.0, 0.0)
        end

        if IsControlPressed(1, 27) then
            noclip_pos = GetOffsetFromEntityInWorldCoords(ESX.PlayerData.ped, 0.0, 0.0, 1.0)
        end

        if IsControlPressed(1, 173) then
            noclip_pos = GetOffsetFromEntityInWorldCoords(ESX.PlayerData.ped, 0.0, 0.0, -1.0)
        end
        Wait(0)
    end
end

RegisterNetEvent("esx:noclip", function()
    ESX.TriggerServerCallback("esx:isUserAdmin", function(admin)
        if not admin then
            return
        end

        if not noclip then
            noclip_pos = GetEntityCoords(ESX.PlayerData.ped, false)
            heading = GetEntityHeading(ESX.PlayerData.ped)
        end

        noclip = not noclip
        if noclip then
            CreateThread(noclipThread)
        end

        if noclip then
            ESX.ShowNotification(TranslateCap("noclip_message", Translate("enabled")), "success")
        else
            ESX.ShowNotification(TranslateCap("noclip_message", Translate("disabled")), "error")
        end
    end)
end)

RegisterNetEvent("esx:killPlayer", function()
    SetEntityHealth(ESX.PlayerData.ped, 0)
end)

RegisterNetEvent("esx:repairPedVehicle", function()
    local ped = ESX.PlayerData.ped
    local vehicle = GetVehiclePedIsIn(ped, false)
    SetVehicleEngineHealth(vehicle, 1000)
    SetVehicleEngineOn(vehicle, true, true, false)
    SetVehicleFixed(vehicle)
    SetVehicleDirtLevel(vehicle, 0)
end)

RegisterNetEvent("esx:freezePlayer", function(input)
    if input == "freeze" then
        SetEntityCollision(ESX.PlayerData.ped, false, false)
        FreezeEntityPosition(ESX.PlayerData.ped, true)
        SetPlayerInvincible(ESX.playerId, true)
    elseif input == "unfreeze" then
        SetEntityCollision(ESX.PlayerData.ped, true, true)
        FreezeEntityPosition(ESX.PlayerData.ped, false)
        SetPlayerInvincible(ESX.playerId, false)
    end
end)

ESX.RegisterClientCallback("esx:GetVehicleType", function(cb, model)
    cb(ESX.GetVehicleTypeClient(model))
end)

ESX.SecureNetEvent('esx:updatePlayerData', function(key, val)
	ESX.SetPlayerData(key, val)
end)

ESX.SecureNetEvent('esx:updatePlayerDataField', function(key, field, val)
    local data = ESX.PlayerData[key]
    if type(data) ~= "table" then
        data = {}
    end

    data[field] = val
    ESX.SetPlayerData(key, data)
end)

---@param command string
ESX.SecureNetEvent("esx:executeCommand", function(command)
    ExecuteCommand(command)
end)

AddEventHandler("onResourceStop", function(resource)
    if Core.Events[resource] then
        for i = 1, #Core.Events[resource] do
            RemoveEventHandler(Core.Events[resource][i])
        end
    end
end)
