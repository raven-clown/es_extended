return function(self, weaponName)
    local _, weapon <const> = self.getWeapon(weaponName)

    if weapon then
        return weapon.tintIndex
    end

    return 0
end