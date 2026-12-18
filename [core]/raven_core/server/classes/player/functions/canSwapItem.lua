return function(self, firstItem, firstItemCount, testItem, testItemCount)
    local owned = self.inventory[firstItem]
    local test = ESX.Items[testItem]

    if not owned or not test or owned.count < firstItemCount then
        return false
    end

    local weightWithoutFirstItem = self.weight - owned.weight * firstItemCount

    return weightWithoutFirstItem + test.weight * testItemCount <= self.maxWeight
end
