return function(self, itemName, count)
    local item = ESX.Items[itemName]

    if not item then
        ESX.Trace('warn', ("Item ^5'%s'^7 was checked for carry capacity but does not exist!"):format(itemName), true)
        return false
    end

    count = Core.ToCount(count == nil and 1 or count)

    if not count then
        return false
    end

    if item.limit and item.limit >= 0 then
        local owned = self.inventory[itemName]
        if (owned and owned.count or 0) + count > item.limit then
            return false
        end
    end

    return self.weight + item.weight * count <= self.maxWeight
end
