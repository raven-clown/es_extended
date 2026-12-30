HudSeats = {}

--@ A seat that was given away stays taken for a moment, until the server sees somebody on it

---@param ms integer
---@return table
function HudSeats.new(ms)
    local taken, count = {}, 0
    local self = {}

    local function sweep(now)
        for key, entry in pairs(taken) do
            if entry.till <= now then
                taken[key] = nil
                count = count - 1
            end
        end
    end

    ---@return boolean got
    function self.take(vehicle, seat, playerId, now)
        if count >= 256 then
            sweep(now)
        end
        local key = vehicle * 32 + seat + 1
        local entry = taken[key]
        if entry and entry.till > now and entry.who ~= playerId then
            return false
        end
        count = entry and count or count + 1
        taken[key] = { who = playerId, till = now + ms }
        return true
    end

    ---@return integer
    function self.size()
        return count
    end

    return self
end

return HudSeats
