HudDuty = {}

--@ How many police and medics are on duty, kept up to date with each change instead of counting everybody

---@param jobs table { police = string[], medics = string[] }
---@return table
function HudDuty.new(jobs)
    local kinds, people, counts = {}, {}, { police = 0, medics = 0 }
    for kind, names in pairs(jobs) do
        for _, name in ipairs(names) do
            kinds[name] = kind
        end
    end
    local self = {}

    ---@return boolean changed One of the counts is another now
    function self.set(playerId, job, onDuty)
        local kind = onDuty and kinds[job] or nil
        local before = people[playerId]
        if before == kind then
            return false
        end
        if before then
            counts[before] = counts[before] - 1
        end
        if kind then
            counts[kind] = counts[kind] + 1
        end
        people[playerId] = kind
        return true
    end

    ---@return boolean changed
    function self.drop(playerId)
        return self.set(playerId, nil, false)
    end

    ---@return integer police
    ---@return integer medics
    function self.counts()
        return counts.police, counts.medics
    end

    return self
end

return HudDuty
