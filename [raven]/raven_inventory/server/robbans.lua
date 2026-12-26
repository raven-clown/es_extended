RobBans = {}

--@ Players nobody can rob right now, because another resource said so. Each resource only takes back what it said itself
local bans = {}

---@param by string name of the resource
---@return boolean banned whether somebody still says so
function RobBans.set(by, playerId, on)
    local entry = bans[playerId] or {}
    entry[by] = on == true or nil
    bans[playerId] = next(entry) and entry or nil
    return bans[playerId] ~= nil
end

---@return boolean
function RobBans.has(playerId)
    return bans[playerId] ~= nil
end

function RobBans.leave(playerId)
    bans[playerId] = nil
end

--@ A resource that stopped can not take anything back any more
function RobBans.stopped(by)
    for playerId in pairs(bans) do
        RobBans.set(by, playerId, false)
    end
end

return RobBans
