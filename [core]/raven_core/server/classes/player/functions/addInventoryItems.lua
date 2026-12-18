return function(self, items)
    if type(items) ~= "table" then
        return 0
    end

    local added = 0

    if items[1] ~= nil then
        for i = 1, #items do
            local entry = items[i]

            if type(entry) == "table" and self.addInventoryItem(entry.name or entry[1], entry.count or entry[2]) then
                added = added + 1
            end
        end
    else
        for name, count in pairs(items) do
            if self.addInventoryItem(name, count) then
                added = added + 1
            end
        end
    end

    return added
end
