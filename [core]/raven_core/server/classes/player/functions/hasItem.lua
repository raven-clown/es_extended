return function(self, itemName, amount)
    local owned = self.inventory[itemName]

    return owned ~= nil and owned.count >= (amount or 1)
end
