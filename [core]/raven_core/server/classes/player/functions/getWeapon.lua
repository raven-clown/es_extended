return function(self, weaponName)
    for k, v in ipairs(self.loadout) do
        if v.name == weaponName then
            return k, v
        end
    end

    return nil, nil
end