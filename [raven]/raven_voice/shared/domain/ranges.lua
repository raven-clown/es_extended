VoiceRanges = {}

--@ How far the voice goes: the list, which one is on, and a distance a script set over it

---@param list table { { distance, name }, ... } changed in place, other scripts read the same table
---@param start integer
---@return table
function VoiceRanges.new(list, start)
    local at = math.max(1, math.min(#list, math.tointeger(start) or 1))
    local custom, locked, lockedByScript = nil, false, false
    local self = { list = list }

    ---@return table { index, distance, mode }
    function self.now()
        if custom then
            return { index = at, distance = custom, mode = "Custom" }
        end
        return { index = at, distance = list[at][1], mode = list[at][2] }
    end

    ---@return boolean changed
    function self.cycle()
        if locked or lockedByScript then
            return false
        end
        custom = nil
        at = at < #list and at + 1 or 1
        return true
    end

    ---@return boolean changed
    function self.pick(index)
        if not list[index] then
            return false
        end
        at, custom = index, nil
        return true
    end

    function self.add(distance, name)
        for i = 1, #list do
            if list[i][2] == name then
                list[i][1] = distance
                return i
            end
        end
        list[#list + 1] = { distance, name }
        return #list
    end

    --@ The last one stays, a voice needs a range
    ---@return boolean removed
    function self.remove(name)
        for i = 1, #list do
            if list[i][2] == name then
                if #list == 1 then
                    return false
                end
                table.remove(list, i)
                if at == i then
                    at = 1
                elseif at > i then
                    at = at - 1
                end
                return true
            end
        end
        return false
    end

    ---@param lock? boolean the key does nothing until clear
    function self.override(distance, lock)
        custom = distance
        locked = locked or lock == true
    end

    function self.clear()
        custom, locked = nil, false
    end

    --@ false also ends the lock of override
    function self.lock(on)
        lockedByScript = on == true
        locked = locked and lockedByScript
    end

    function self.locked()
        return locked or lockedByScript
    end

    function self.index()
        return at
    end

    function self.isCustom()
        return custom ~= nil
    end

    return self
end

return VoiceRanges
