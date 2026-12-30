ProcessOutput = {}

--@ How much everybody made in the last hour, in six slots of ten minutes. Who made nothing for an hour is forgotten

local SPAN <const>, SLOTS <const> = 600, 6

---@return table { add(id, count, now), get(id, now), size() }
function ProcessOutput.new()
    local self, people, swept = {}, {}, 0

    local function sum(entry, slot)
        local out = 0
        for i = slot - SLOTS + 1, slot do
            out = out + (entry[i] or 0)
        end
        return out
    end

    local function sweep(slot)
        for id, entry in pairs(people) do
            for i in pairs(entry) do
                if type(i) == "number" and i <= slot - SLOTS then
                    entry[i] = nil
                end
            end
            if sum(entry, slot) == 0 then
                people[id] = nil
            end
        end
    end

    ---@return integer total of the last hour
    function self.add(id, count, now)
        local slot = now // SPAN
        if slot ~= swept then
            swept = slot
            sweep(slot)
        end
        local entry = people[id] or {}
        people[id] = entry
        entry[slot] = (entry[slot] or 0) + count
        return sum(entry, slot)
    end

    function self.get(id, now)
        return people[id] and sum(people[id], now // SPAN) or 0
    end

    --@ True once an hour for the same person
    function self.tell(id, now)
        local entry = people[id]
        if not entry or entry.told and now - entry.told < SPAN * SLOTS then
            return false
        end
        entry.told = now
        return true
    end

    function self.size()
        local count = 0
        for _ in pairs(people) do
            count = count + 1
        end
        return count
    end

    return self
end

return ProcessOutput
