return function(self, firstItem, firstItemCount, testItem, testItemCount)
    local owned = self.inventory[firstItem]
    local test = ESX.Items[testItem]

    if not owned or not test or owned.count < firstItemCount then
        return false
    end

    local limit = test.limit

    if limit and limit >= 0 then
        local have = self.inventory[testItem]
        local after = (have and have.count or 0) + testItemCount

        if testItem == firstItem then
            after = after - firstItemCount
        end

        if after > limit then
            return false
        end
    end

    local weightWithoutFirstItem = self.weight - owned.weight * firstItemCount

    return weightWithoutFirstItem + test.weight * testItemCount <= self.maxWeight
end
