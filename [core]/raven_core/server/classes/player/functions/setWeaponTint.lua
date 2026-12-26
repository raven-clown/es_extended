return function(self, weaponName, weaponTintIndex)
    local loadoutNum <const>, weapon <const> = self.getWeapon(weaponName)

    if weapon then
        local _, weaponObject <const> = ESX.GetWeapon(weaponName)

        if weaponObject.tints and weaponObject.tints[weaponTintIndex] then
            self.loadout[loadoutNum].tintIndex = weaponTintIndex
            Core.MarkPlayerDirty(self.source)
            self.triggerEvent("esx:setWeaponTint", weaponName, weaponTintIndex)
            self.triggerEvent("esx:addInventoryItem", weaponObject.tints[weaponTintIndex], false, true)
        end
    end
end