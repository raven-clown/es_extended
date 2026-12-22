RavenRow = {}

--@ Tables from the server travel with numbers instead of field names. Both sides build the same row from the same file

---@param fields string[] Field names. Only add new ones at the end
---@param enums? table<string, string[]> Fields that hold one of a few words. The word travels as its place in the list
---@return table
function RavenRow.new(fields, enums)
    enums = enums or {}
    local places = {}
    for name, words in pairs(enums) do
        places[name] = {}
        for i = 1, #words do
            places[name][words[i]] = i
        end
    end

    local self = {}

    --@ Fields that are not in the list stay behind. A word that is not in its enum travels as it is
    function self.pack(entry)
        local out = {}
        for i = 1, #fields do
            local name = fields[i]
            local value = entry[name]
            if value ~= nil and places[name] then
                value = places[name][value] or value
            end
            out[i] = value
        end
        return out
    end

    function self.unpack(packed)
        local out = {}
        for i, value in pairs(packed) do
            local name = fields[i]
            if name then
                local words = enums[name]
                out[name] = words and words[value] or value
            end
        end
        return out
    end

    function self.packAll(list)
        local out = {}
        for i = 1, #list do
            out[i] = self.pack(list[i])
        end
        return out
    end

    function self.unpackAll(list)
        local out = {}
        for i = 1, #(list or {}) do
            out[i] = self.unpack(list[i])
        end
        return out
    end

    return self
end

return RavenRow
