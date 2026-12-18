return function(self, itemName, count, reason)
    local item = ESX.Items[itemName]
    count = Core.ToCount(count)

    if not item or not count then
        return false
    end

    local owned = self.inventory[itemName]
    if owned then
        if owned.count + count > Core.MaxCount then
            return false
        end

        owned.count = owned.count + count
    else
        owned = {
            name = itemName,
            count = count,
            label = item.label,
            weight = item.weight,
            limit = item.limit,
        }
        self.inventory[itemName] = owned
    end

    self.weight = self.weight + item.weight * count

    Core.MarkPlayerDirty(self.source)
    Core.Ledger(self, "item", itemName, count, owned.count, type(reason) == "string" and reason or nil)
    TriggerEvent("esx:onAddInventoryItem", self.source, itemName, owned.count)
    Core.QueueInventorySync(self, itemName, owned.count)

    return true
end
