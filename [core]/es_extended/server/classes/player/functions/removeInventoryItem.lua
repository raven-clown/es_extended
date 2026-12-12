return function(self, itemName, count)
    local owned = self.inventory[itemName]
    count = Core.ToCount(count)

    if not count then
        return false
    end

    if not owned or owned.count < count then
        return false
    end

    local newCount = owned.count - count
    owned.count = newCount
    self.weight = self.weight - owned.weight * count

    if newCount == 0 then
        self.inventory[itemName] = nil
    end

    Core.MarkPlayerDirty(self.source)
    TriggerEvent("esx:onRemoveInventoryItem", self.source, itemName, newCount)
    Core.QueueInventorySync(self, itemName, newCount)

    return true
end
