return function(self, weaponName, weaponComponent)
    local _, weapon <const> = self.getWeapon(weaponName)

    if weapon then
        for _, v in ipairs(weapon.components) do
            if v == weaponComponent then
                return true
            end
        end

        return false
    end

    return false
end