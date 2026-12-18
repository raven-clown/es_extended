return function(self, itemName, count)
    count = Core.ToCount(count, true)

    if not ESX.Items[itemName] or not count then
        return false
    end

    local owned = self.inventory[itemName]
    local current = owned and owned.count or 0

    if count > current then
        return self.addInventoryItem(itemName, count - current, nil, true)
    elseif count < current then
        return self.removeInventoryItem(itemName, current - count)
    end

    return true
end
