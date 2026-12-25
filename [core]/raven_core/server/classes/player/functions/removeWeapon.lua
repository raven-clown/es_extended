return function(self, weaponName)
    local weaponLabel, playerPed <const> = nil, GetPlayerPed(self.source)

    if not playerPed then
        return error("xPlayer.removeWeapon ^5invalid^1 player ped!")
    end

    for k, v in ipairs(self.loadout) do
        if v.name == weaponName then
            weaponLabel = v.label

            for i = #v.components, 1, -1 do
                self.removeWeaponComponent(weaponName, v.components[i])
            end

            local weaponHash = joaat(v.name)
            RemoveWeaponFromPed(playerPed, weaponHash)
            SetPedAmmo(playerPed, weaponHash, 0)

            table.remove(self.loadout, k)
            break
        end
    end

    if weaponLabel then
        if Core.WeaponLost then
            Core.WeaponLost(self.source, weaponName)
        end

        Core.MarkPlayerDirty(self.source)
        Core.Ledger(self, "weapon", weaponName, -1, 0, nil)
        self.triggerEvent("esx:removeInventoryItem", weaponLabel, false, true)
        self.triggerEvent("esx:removeLoadoutItem", weaponName, weaponLabel)
    end
end