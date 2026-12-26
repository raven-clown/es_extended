PoliceBans = {}

--@ Who has nothing to do with officers right now, because a resource said so. Each resource only takes back what it said itself

local Bans = PoliceBans

--@ { [playerId] = { [resource] = true } }
local bans = {}

---@return boolean
function Bans.has(playerId)
    return bans[playerId] ~= nil
end

---@param by string name of the resource
---@param on boolean
---@return boolean changed whether the player is held back now and was not before, or the other way round
function Bans.set(by, playerId, on)
    local before, entry = bans[playerId] ~= nil, bans[playerId] or {}
    entry[by] = on == true or nil
    bans[playerId] = next(entry) and entry or nil
    return before ~= (bans[playerId] ~= nil)
end

function Bans.leave(playerId)
    bans[playerId] = nil
end

--@ A resource that stopped can not take anything back any more
---@return integer[] free player ids nobody holds back now
function Bans.stopped(by)
    local held, free = {}, {}
    for playerId, entry in pairs(bans) do
        if entry[by] then
            held[#held + 1] = playerId
        end
    end
    for _, playerId in ipairs(held) do
        if Bans.set(by, playerId, false) then
            free[#free + 1] = playerId
        end
    end
    return free
end

---@return string|nil why a key of config.locale.lua when one of the two is held back
function Bans.why(officerId, targetId)
    return bans[officerId] and "you_in_event" or bans[targetId] and "target_in_event" or nil
end

return Bans
