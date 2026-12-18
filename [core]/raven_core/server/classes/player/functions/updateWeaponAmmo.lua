return function(self, weaponName, ammoCount)
    local _, weapon = self.getWeapon(weaponName)
    ammoCount = Core.ToCount(ammoCount, true)

    if not weapon or not ammoCount then
        return false
    end

    weapon.ammo = math.min(ammoCount, Config.MaxAmmo or 9999)

    if weapon.ammo <= 0 then
        local _, weaponConfig = ESX.GetWeapon(weaponName)
        if weaponConfig and weaponConfig.throwable then
            self.removeWeapon(weaponName)
        end
    end

    return true
end
