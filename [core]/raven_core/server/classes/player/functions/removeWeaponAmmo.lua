return function(self, weaponName, ammoCount)
    local _, weapon = self.getWeapon(weaponName)
    ammoCount = Core.ToCount(ammoCount)

    if not weapon or not ammoCount then
        return false
    end

    weapon.ammo = math.max((tonumber(weapon.ammo) or 0) - ammoCount, 0)
    Core.MarkPlayerDirty(self.source)
    SetPedAmmo(GetPlayerPed(self.source), joaat(weaponName), weapon.ammo)

    return true
end
