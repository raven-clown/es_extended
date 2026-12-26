return function(self, weaponName, weaponComponent)
    local loadoutNum <const>, weapon <const> = self.getWeapon(weaponName)

    if weapon then
        local component <const> = ESX.GetWeaponComponent(weaponName, weaponComponent)

        if component then
            if self.hasWeaponComponent(weaponName, weaponComponent) then
                for k, v in ipairs(self.loadout[loadoutNum].components) do
                    if v == weaponComponent then
                        table.remove(self.loadout[loadoutNum].components, k)
                        break
                    end
                end

                Core.MarkPlayerDirty(self.source)
                self.triggerEvent("esx:removeWeaponComponent", weaponName, weaponComponent)
                self.triggerEvent("esx:removeInventoryItem", component.label, false, true)
            end
        end
    end
end