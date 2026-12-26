local MAX_NAME <const> = 64

local function validName(name)
    return type(name) == "string" and name ~= "" and #name <= MAX_NAME
end

local function isTransferable(accountName)
    local blocked = Config.NonTransferableAccounts
    return not (blocked and blocked[accountName])
end

local function getTransferTarget(playerId, target)
    if type(target) ~= "number" or target ~= math.floor(target) or target == playerId then
        return nil
    end

    local targetXPlayer = ESX.Players[target]
    if not targetXPlayer or targetXPlayer.dropping then
        return nil
    end

    local sourcePed, targetPed = GetPlayerPed(playerId), GetPlayerPed(target)
    if sourcePed == 0 or targetPed == 0 then
        return nil
    end

    if GetPlayerRoutingBucket(playerId) ~= GetPlayerRoutingBucket(target) then
        return nil
    end

    if #(GetEntityCoords(sourcePed) - GetEntityCoords(targetPed)) > (Config.DistanceGive or 3.0) then
        return nil
    end

    return targetXPlayer
end

---Asks Config.MoneyGuards and tells the player why not. A guard may have waited, so everything is looked at again
---@return boolean
local function moneyMayLeave(playerId, xPlayer, account, count, target, targetXPlayer)
    local blocked, text, asked = Core.MoneyGuarded(playerId, account, count, target)

    if not asked then
        return true
    end

    --@ Asks other resources too, so it comes before everything that has to be true when the money moves
    local locked = not blocked and Core.ItemGuarded(playerId)

    if ESX.Players[playerId] ~= xPlayer or xPlayer.dropping or targetXPlayer and getTransferTarget(playerId, target) ~= targetXPlayer then
        return false
    end

    if blocked or locked then
        xPlayer.showNotification(blocked and text or TranslateCap(blocked and "money_guarded" or "inventory_locked"))
        return false
    end

    if xPlayer.getAccount(account).money < count then
        xPlayer.showNotification(TranslateCap("imp_invalid_amount"))
        return false
    end

    return true
end

local function copyList(list)
    local copy = {}

    for i = 1, #list do
        copy[i] = list[i]
    end

    return copy
end

local inventoryOwnsAmmo <const> = Config.Compat and Config.Compat.InventoryOwnsAmmo == true

RegisterNetEvent("esx:updateWeaponAmmo", function(weaponName, ammoCount)
    local playerId = source

    if inventoryOwnsAmmo or not validName(weaponName) or not Core.Limit(playerId, "ammo", 10, 100) then
        return
    end

    ammoCount = Core.ToCount(ammoCount, true)
    local xPlayer = ESX.Players[playerId]

    if not ammoCount or not xPlayer then
        return
    end

    local _, weapon = xPlayer.getWeapon(weaponName)
    if not weapon then
        return
    end

    if ammoCount > weapon.ammo then
        SetPedAmmo(GetPlayerPed(playerId), joaat(weaponName), weapon.ammo)

        if ammoCount - weapon.ammo > (Config.AmmoTolerance or 5) then
            Core.Flag(playerId, "ammo", ("%s reported %d, server has %d"):format(weaponName, ammoCount, weapon.ammo))
        end

        return
    end

    xPlayer.updateWeaponAmmo(weaponName, ammoCount)
end)

if Config.CustomInventory then
    return
end

RegisterNetEvent("esx:useItem", function(itemName)
    local playerId = source

    if not validName(itemName) or not Core.Limit(playerId, "use", 10, 100) then
        return
    end

    local xPlayer = ESX.Players[playerId]
    local item = xPlayer and xPlayer.inventory[itemName]

    if not item or item.count < 1 then
        return
    end

    if Core.ItemGuarded(playerId) then
        return xPlayer.showNotification(TranslateCap("inventory_locked"))
    end

    ESX.UseItem(playerId, itemName)
end)

RegisterNetEvent("esx:giveInventoryItem", function(target, itemType, itemName, itemCount)
    local playerId = source

    if not validName(itemName) or not Core.Limit(playerId, "give", 3, 333) then
        return
    end

    local sourceXPlayer = ESX.Players[playerId]
    local targetXPlayer = sourceXPlayer and not sourceXPlayer.dropping and getTransferTarget(playerId, target)

    if not targetXPlayer then
        return
    end

    if Core.ItemGuarded(playerId) then
        return sourceXPlayer.showNotification(TranslateCap("inventory_locked"))
    end

    if itemType == "item_standard" then
        local count = Core.ToCount(itemCount)
        local owned = sourceXPlayer.inventory[itemName]

        if not count or not owned or owned.count < count then
            return sourceXPlayer.showNotification(TranslateCap("imp_invalid_quantity"))
        end

        if not ESX.ItemAllowed("item", itemName, "give") then
            return sourceXPlayer.showNotification(TranslateCap("bound_give", owned.label))
        end

        if not targetXPlayer.canCarryItem(itemName, count) then
            return sourceXPlayer.showNotification(TranslateCap("ex_inv_lim", targetXPlayer.name))
        end

        local label = owned.label

        if sourceXPlayer.removeInventoryItem(itemName, count) then
            if not targetXPlayer.addInventoryItem(itemName, count) then
                sourceXPlayer.addInventoryItem(itemName, count, "Refund of a failed give", true)

                return sourceXPlayer.showNotification(TranslateCap("ex_inv_lim", targetXPlayer.name))
            end

            sourceXPlayer.showNotification(TranslateCap("gave_item", count, label, targetXPlayer.name))
            targetXPlayer.showNotification(TranslateCap("received_item", count, label, sourceXPlayer.name))
            Core.SaveTogether(playerId, targetXPlayer.source)
            TriggerEvent("esx:onGiveInventoryItem", playerId, target, itemType, itemName, count)
        end
    elseif itemType == "item_account" then
        local count = Core.ToCount(itemCount)
        local account = sourceXPlayer.getAccount(itemName)

        if not count or not account or account.money < count or not isTransferable(account.name) or not targetXPlayer.getAccount(account.name) then
            return sourceXPlayer.showNotification(TranslateCap("imp_invalid_amount"))
        end

        itemName = account.name

        if not moneyMayLeave(playerId, sourceXPlayer, itemName, count, target, targetXPlayer) then
            return
        end

        if not sourceXPlayer.removeAccountMoney(itemName, count, "Gave to " .. targetXPlayer.name) then
            return sourceXPlayer.showNotification(TranslateCap("imp_invalid_amount"))
        end

        if targetXPlayer.addAccountMoney(itemName, count, "Received from " .. sourceXPlayer.name) == false then
            sourceXPlayer.addAccountMoney(itemName, count, "Refund of a failed transfer")

            return sourceXPlayer.showNotification(TranslateCap("imp_invalid_amount"))
        end

        local amount = ESX.Math.GroupDigits(count)
        sourceXPlayer.showNotification(TranslateCap("gave_account_money", amount, account.label, targetXPlayer.name))
        targetXPlayer.showNotification(TranslateCap("received_account_money", amount, account.label, sourceXPlayer.name))
        Core.SaveTogether(playerId, targetXPlayer.source)
        TriggerEvent("esx:onGiveInventoryItem", playerId, target, itemType, itemName, count)
    elseif itemType == "item_weapon" then
        itemName = string.upper(itemName)

        local _, weapon = sourceXPlayer.getWeapon(itemName)
        if not weapon then
            return
        end

        local label = weapon.label

        if not ESX.ItemAllowed("weapon", itemName, "give") then
            return sourceXPlayer.showNotification(TranslateCap("bound_give", label))
        end

        if targetXPlayer.hasWeapon(itemName) then
            return sourceXPlayer.showNotification(TranslateCap("gave_weapon_hasalready", targetXPlayer.name, label))
        end

        local ammo, tint, components = weapon.ammo, weapon.tintIndex, copyList(weapon.components)

        sourceXPlayer.removeWeapon(itemName)
        targetXPlayer.addWeapon(itemName, ammo)

        if tint and tint > 0 then
            targetXPlayer.setWeaponTint(itemName, tint)
        end

        for i = 1, #components do
            targetXPlayer.addWeaponComponent(itemName, components[i])
        end

        sourceXPlayer.showNotification(TranslateCap("gave_weapon", label, targetXPlayer.name))
        targetXPlayer.showNotification(TranslateCap("received_weapon", label, sourceXPlayer.name))
        Core.SaveTogether(playerId, targetXPlayer.source)
        TriggerEvent("esx:onGiveInventoryItem", playerId, target, itemType, itemName, ammo)
    elseif itemType == "item_ammo" then
        itemName = string.upper(itemName)

        local count = Core.ToCount(itemCount)
        local _, sourceWeapon = sourceXPlayer.getWeapon(itemName)
        local _, targetWeapon = targetXPlayer.getWeapon(itemName)

        if not count or not sourceWeapon or not targetWeapon or sourceWeapon.ammo < count then
            return sourceXPlayer.showNotification(TranslateCap("imp_invalid_quantity"))
        end

        if not ESX.ItemAllowed("weapon", itemName, "give") then
            return sourceXPlayer.showNotification(TranslateCap("bound_give", sourceWeapon.label))
        end

        local _, weaponConfig = ESX.GetWeapon(itemName)
        if not weaponConfig or not weaponConfig.ammo then
            return
        end

        sourceXPlayer.removeWeaponAmmo(itemName, count)
        targetXPlayer.addWeaponAmmo(itemName, count)

        sourceXPlayer.showNotification(TranslateCap("gave_ammo", count, sourceWeapon.label, targetXPlayer.name))
        targetXPlayer.showNotification(TranslateCap("received_ammo", count, sourceWeapon.label, sourceXPlayer.name))
        Core.SaveTogether(playerId, targetXPlayer.source)
        TriggerEvent("esx:onGiveInventoryItem", playerId, target, itemType, itemName, count)
    end
end)

RegisterNetEvent("esx:removeInventoryItem", function(itemType, itemName, itemCount)
    local playerId = source

    if not validName(itemName) or not Core.Limit(playerId, "remove", 3, 333) then
        return
    end

    local xPlayer = ESX.Players[playerId]
    if not xPlayer or xPlayer.dropping then
        return
    end

    if Core.ItemGuarded(playerId) then
        return xPlayer.showNotification(TranslateCap("inventory_locked"))
    end

    if itemType == "item_standard" then
        local count = Core.ToCount(itemCount)
        local owned = xPlayer.inventory[itemName]

        if not count or not owned or owned.count < count then
            return xPlayer.showNotification(TranslateCap("imp_invalid_quantity"))
        end

        local label = owned.label

        if not ESX.ItemAllowed("item", itemName, "drop") then
            return xPlayer.showNotification(TranslateCap("bound_drop", label))
        end

        if xPlayer.removeInventoryItem(itemName, count) then
            xPlayer.showNotification(TranslateCap("threw_standard", count, label))
            TriggerEvent("esx:onDiscardInventoryItem", playerId, itemType, itemName, count)
        end
    elseif itemType == "item_account" then
        local count = Core.ToCount(itemCount)
        local account = xPlayer.getAccount(itemName)

        if not count or not account or account.money < count or not isTransferable(account.name) then
            return xPlayer.showNotification(TranslateCap("imp_invalid_amount"))
        end

        itemName = account.name

        if not moneyMayLeave(playerId, xPlayer, itemName, count) then
            return
        end

        if not xPlayer.removeAccountMoney(itemName, count, "Threw away") then
            return xPlayer.showNotification(TranslateCap("imp_invalid_amount"))
        end

        xPlayer.showNotification(TranslateCap("threw_account", ESX.Math.GroupDigits(count), account.label))
        TriggerEvent("esx:onDiscardInventoryItem", playerId, itemType, itemName, count)
    elseif itemType == "item_weapon" then
        itemName = string.upper(itemName)

        local _, weapon = xPlayer.getWeapon(itemName)
        if not weapon then
            return
        end

        local label, ammo = weapon.label, weapon.ammo

        if not ESX.ItemAllowed("weapon", itemName, "drop") then
            return xPlayer.showNotification(TranslateCap("bound_drop", label))
        end

        xPlayer.removeWeapon(itemName)
        xPlayer.showNotification(TranslateCap("threw_weapon", label))
        TriggerEvent("esx:onDiscardInventoryItem", playerId, itemType, itemName, ammo)
    end
end)
