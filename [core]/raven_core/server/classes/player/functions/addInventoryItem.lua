return function(self, itemName, count, reason, force)
    local item = ESX.Items[itemName]
    count = Core.ToCount(count)

    if not item or not count then
        return false, "invalid"
    end

    local owned = self.inventory[itemName]
    local total = (owned and owned.count or 0) + count
    local limit = item.limit

    if force ~= true and limit and limit >= 0 and total > limit then
        return false, "limit"
    end

    if total > Core.MaxCount then
        return false, "overflow"
    end

    if owned then
        owned.count = total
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
    TriggerEvent("esx:playerDataChanged", self.source, "items", itemName)
    TriggerEvent("esx:onAddInventoryItem", self.source, itemName, owned.count)
    Core.QueueInventorySync(self, itemName, owned.count)

    return true
end
