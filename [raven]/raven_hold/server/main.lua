--@ What clients ask for, the exports, and what ends carrying from outside

local Desk, Questions, Setup = HoldDesk, HoldQuestions, HoldSetup
local book <const>, poses <const>, limits <const> = Setup.book, Setup.poses, Setup.limits

local function isId(value)
    return math.type(value) == "integer" and value > 0
end

--@ A client names a player and a pose. Everything else the server finds out by itself
Config.FrameworkEvent("raven_hold:carry", function(playerId, targetId, index)
    local pose = isId(index) and poses.byIndex[index]
    if not isId(targetId) or not isId(index) then
        return Config.FrameworkFlag(playerId, ("asked for player %s in pose %s"):format(tostring(targetId), tostring(index)))
    elseif not pose or pose.cuffed then
        return Config.FrameworkNotify(playerId, "off", "error")
    end
    local done, why, gap = Desk.start(playerId, targetId, pose, {})
    if gap and limits.report > 0 and gap > limits.report then
        Config.FrameworkFlag(playerId, ("wanted to carry %s from %.0f m away"):format(targetId, gap))
    end
    if why then
        Config.FrameworkNotify(playerId, why, done and "info" or "error")
    end
end)

if Setup.features.living then
    Config.FrameworkEvent("raven_hold:answer", function(playerId, id, yes)
        Questions.answer(playerId, id, yes)
    end)
end

Config.FrameworkEvent("raven_hold:release", function(playerId)
    local _, why = Desk.letGo(playerId)
    if why then
        Config.FrameworkNotify(playerId, why, "error")
    end
end, true)

AddEventHandler("playerDropped", function()
    local playerId = tonumber(source)
    Desk.leave(playerId)
    Setup.forbidden.forget(playerId)
end)

AddEventHandler("onResourceStop", function(name)
    Setup.forbidden.drop(name)
end)

AddEventHandler(Config.EventRoute.playerLogout, function(playerId)
    Desk.leave(tonumber(playerId))
end)

--@ A little later, so a script that also calls forbid or release has done so. Without the event the next look finds it
if Setup.features.follow then
    AddEventHandler(Config.EventRoute.dimensionChanged, function(playerId)
        playerId = tonumber(playerId)
        if playerId and book.carries(playerId) then
            SetTimeout(250, function()
                Desk.examine(playerId)
            end)
        end
    end)
end

--@ Somebody went down or woke up. The state is read a little later, so a change the server does not accept is put back by then
AddStateBagChangeHandler(Config.DeadState.name, nil, function(bagName)
    local playerId = GetPlayerFromStateBagName(bagName)
    if playerId and playerId ~= 0 and book.of(playerId) then
        SetTimeout(50, function()
            Desk.examine(playerId)
        end)
    end
end)

--@ pose is a key or a number of config.poses.lua, the first one that fits when it is left out. All rules count, a living player is
--@ asked unless playerId is in one of Config.Jobs. options.force = true leaves out the question and the pause between two carriers
---@param playerId integer Who carries
---@param targetId integer Who is carried
---@param pose string|integer|nil
---@param options table|nil { force }
---@return boolean done
---@return string|nil why "asked" when the answer is still to come, a key of config.locale.lua or a text of a hook when it did not work
exports("carry", function(playerId, targetId, pose, options)
    playerId, targetId = math.tointeger(tonumber(playerId)), math.tointeger(tonumber(targetId))
    if not playerId or not targetId then
        return false, "gone"
    end
    local found = HoldPoses.find(poses, pose, RavenHooks.blocks("IsDead", targetId))
    if not found then
        return false, "no_pose"
    end
    local done, why = Desk.start(playerId, targetId, found, { force = type(options) == "table" and options.force == true })
    return done, why
end)

--@ Ends it from either side, whatever features.free says
---@return boolean released false when the player neither carries nor is carried
exports("release", function(playerId)
    local hold = book.of(tonumber(playerId))
    return hold ~= nil and Desk.finish(hold, "script")
end)

--@ Keeps a player out of carrying on either side, for scripts and with force as well, until the same resource calls it with false.
--@ What they are in ends at once. It is gone when that resource stops or the player leaves the server, not with a change of character
---@param on boolean
---@return boolean done false when there is no such player
exports("forbid", function(playerId, on)
    local owner = GetInvokingResource() or GetCurrentResourceName()
    playerId = math.tointeger(tonumber(playerId))
    if not playerId or not GetPlayerName(playerId) then
        return false
    end
    Desk.forbid(playerId, owner, on == true)
    return true
end)

---@return boolean carrying
exports("isCarrying", function(playerId)
    return book.carries(tonumber(playerId)) ~= nil
end)

---@return boolean carried
---@return integer|nil carrier Who carries them
exports("isCarried", function(playerId)
    local hold = book.held(tonumber(playerId))
    return hold ~= nil, hold and hold.carrier
end)

---@return integer|nil target Who this player carries
---@return string|nil pose
exports("getCarried", function(playerId)
    local hold = book.carries(tonumber(playerId))
    if hold then
        return hold.target, hold.pose.key
    end
end)

Console.loaded(#poses.list, "poses")
