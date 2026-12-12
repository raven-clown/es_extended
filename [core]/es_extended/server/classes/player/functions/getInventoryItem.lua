return function(self, itemName)
    local owned = self.inventory[itemName]
    if owned then
        return owned
    end

    local item = ESX.Items[itemName]
    if not item then
        return nil
    end

    return {
        name = itemName,
        count = 0,
        label = item.label,
        weight = item.weight,
        limit = item.limit,
    }
end
