HoldForbid = {}

--@ Which players other resources keep out of carrying. Each resource has its own word, a player is free when none is left

function HoldForbid.new()
    local self = {}
    local words = {}

    ---@param owner string The resource that says it
    function self.set(playerId, owner, on)
        local mine = words[playerId]
        if on then
            mine = mine or {}
            mine[owner] = true
            words[playerId] = mine
        elseif mine then
            mine[owner] = nil
            if next(mine) == nil then
                words[playerId] = nil
            end
        end
    end

    ---@return boolean
    function self.has(playerId)
        return words[playerId] ~= nil
    end

    function self.forget(playerId)
        words[playerId] = nil
    end

    --@ The resource stopped
    function self.drop(owner)
        for playerId in pairs(words) do
            self.set(playerId, owner, false)
        end
    end

    return self
end

return HoldForbid
