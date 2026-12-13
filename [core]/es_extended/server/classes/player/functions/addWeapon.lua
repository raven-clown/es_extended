return function(self, weaponName, ammo)
    ammo = math.min(Core.ToCount(ammo, true) or 0, Config.MaxAmmo or 9999)

    if type(weaponName) == "string" and not self.hasWeapon(weaponName) then
        local weaponLabel <const> = ESX.GetWeaponLabel(weaponName)

        table.insert(self.loadout, {
            name = weaponName,
            ammo = ammo,
            label = weaponLabel,
            components = {},
            tintIndex = 0,
        })

        Core.MarkPlayerDirty(self.source)
        Core.Ledger(self, "weapon", weaponName, 1, 1, nil)
        GiveWeaponToPed(GetPlayerPed(self.source), joaat(weaponName), ammo, false, false)
        self.triggerEvent("esx:addInventoryItem", weaponLabel, false, true)
        self.triggerEvent("esx:addLoadoutItem", weaponName, weaponLabel, ammo)
    end
end