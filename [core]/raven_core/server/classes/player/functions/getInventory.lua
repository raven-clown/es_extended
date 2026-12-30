return function(self, minimal)
    local inventory = {}

    if minimal then
        for name, item in pairs(self.inventory) do
            inventory[name] = item.count
        end

        return inventory
    end

    local index = 0
    for _, item in pairs(self.inventory) do
        index = index + 1
        inventory[index] = item
    end

    return inventory
end
