return function(self, items)
    if type(items) ~= "table" then
        return false
    end

    local wanted = {}

    if items[1] ~= nil then
        for i = 1, #items do
            local entry = items[i]
            local name = type(entry) == "table" and (entry.name or entry[1])
            local count = type(entry) == "table" and Core.ToCount(entry.count or entry[2])

            if type(name) ~= "string" or not count then
                return false
            end

            wanted[name] = (wanted[name] or 0) + count
        end
    else
        for name, count in pairs(items) do
            count = Core.ToCount(count)

            if type(name) ~= "string" or not count then
                return false
            end

            wanted[name] = count
        end
    end

    for name, count in pairs(wanted) do
        local owned = self.inventory[name]

        if not owned or owned.count < count then
            return false
        end
    end

    for name, count in pairs(wanted) do
        self.removeInventoryItem(name, count)
    end

    return true
end
