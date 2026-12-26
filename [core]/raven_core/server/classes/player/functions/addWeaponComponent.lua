return function(self, weaponName, weaponComponent)
    local loadoutNum <const>, weapon <const> = self.getWeapon(weaponName)

    if weapon then
        local component = ESX.GetWeaponComponent(weaponName, weaponComponent)

        if component then
            if not self.hasWeaponComponent(weaponName, weaponComponent) then
                self.loadout[loadoutNum].components[#self.loadout[loadoutNum].components + 1] = weaponComponent
                Core.MarkPlayerDirty(self.source)
                local componentHash = ESX.GetWeaponComponent(weaponName, weaponComponent).hash
                GiveWeaponComponentToPed(GetPlayerPed(self.source), joaat(weaponName), componentHash)
                self.triggerEvent("esx:addInventoryItem", component.label, false, true)
            end
        end
    end
end