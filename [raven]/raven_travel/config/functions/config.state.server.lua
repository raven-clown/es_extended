--@ What other scripts say about a player. Change the functions here to use another police, gang or job script. Each one asks nobody when
--@ the script is not running, and all of them have to answer at once, without a Wait or a database call

Config.State = {}

local function runs(resource)
    return GetResourceState(resource) == "started"
end

---@param playerId integer the server id of the player
---@return boolean true when the player is down
function Config.State.dead(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped == 0 or GetEntityHealth(ped) <= 0
end

---@param playerId integer the server id of the player
---@return boolean
function Config.State.cuffed(playerId)
    return runs("raven_police") and exports.raven_police:isCuffed(playerId) == true
end

---@param playerId integer the server id of the player
---@return boolean
function Config.State.jailed(playerId)
    return runs("raven_police") and exports.raven_police:isJailed(playerId) == true
end

--@ Who is carried, and who carries somebody
---@param playerId integer the server id of the player
---@return boolean
function Config.State.carried(playerId)
    return runs("raven_hold") and (exports.raven_hold:isCarried(playerId) == true or exports.raven_hold:isCarrying(playerId) == true)
end

--@ In a match, watching one, or during community service
---@param playerId integer the server id of the player
---@return boolean
function Config.State.activity(playerId)
    if runs("raven_battleworld") then
        local battle = exports.raven_battleworld
        if battle:isInMatch(playerId) or battle:getSpectated(playerId) or battle:getCouncil(playerId) then
            return true
        end
    end
    return runs("raven_council") and exports.raven_council:getService(playerId) ~= nil
end

--@ Only who has a warrant. "watch" is a note of the police that the player does not know about
---@param playerId integer the server id of the player
---@return boolean
function Config.State.wanted(playerId)
    return runs("raven_police") and exports.raven_police:isWanted(playerId) == "warrant"
end

--@ The gangs somebody is in, for gangs and types of a destination
---@param playerId integer the server id of the player
---@return table[] { { id, tag, type }, ... }
function Config.State.gangs(playerId)
    return runs("raven_gangsystem") and exports.raven_gangsystem:marketGangs(playerId) or {}
end

--@ A level, for level = { mining = 5 } of a destination
---@param playerId integer the server id of the player
---@param name string the name in the config
---@return number 0 without one
function Config.State.level(playerId, name)
    return runs("raven_alljob") and tonumber(exports.raven_alljob:getLevel(playerId, name)) or 0
end
