return function(self, weaponName)
    for _, v in ipairs(self.loadout) do
        if v.name == weaponName then
            return true
        end
    end

    return false
end