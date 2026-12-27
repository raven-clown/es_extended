--@ The map, the radio and the names above the heads. For other scripts than raven_squad, raven_radiolist and raven_playersname change the
--@ functions here and the resources in config/config.together.lua. Each returns true when it is done, false is tried again later

local function ask(part, name, ...)
    local resource = Config[part].resource
    if type(resource) ~= "string" or GetResourceState(resource) ~= "started" then
        return nil
    end
    local args = table.pack(...)
    local ok, value = pcall(function()
        return exports[resource][name](exports[resource], table.unpack(args, 1, args.n))
    end)
    if not ok then
        Console.error("together", "%s of %s failed: %s", name, resource, tostring(value))
        return nil
    end
    return value
end

local function squad(gangId)
    return ("gang:%d"):format(gangId)
end

---@param part string "Map", "Radio" or "Names"
---@return boolean true while it runs
function Config.TogetherOn(part)
    local resource = Config[part].resource
    return type(resource) == "string" and GetResourceState(resource) == "started"
end

---@param gangId integer the id of the gang
---@param tag string the tag of the gang
---@param color integer 0xRRGGBBAA
---@return boolean
function Config.MapCreate(gangId, tag, color)
    --@ One of the same name can be left from before
    ask("Map", "removeSquad", squad(gangId))
    local label = tostring(Config.Map.label or "[%s]"):gsub("%%s", tag)
    return ask("Map", "createSquad", squad(gangId), { like = Config.Map.like, label = label, color = color }) == true
end

---@param gangId integer the id of the gang
---@return boolean
function Config.MapRemove(gangId)
    return ask("Map", "removeSquad", squad(gangId)) == true
end

---@param gangId integer the id of the gang
---@param playerId integer the server id of the player
---@return boolean
function Config.MapAdd(gangId, playerId)
    return ask("Map", "addMember", squad(gangId), playerId) == true
end

---@param gangId integer the id of the gang
---@param playerId integer the server id of the player
---@return boolean
function Config.MapTake(gangId, playerId)
    return ask("Map", "removeMember", squad(gangId), playerId) == true
end

--@ Lets a player use the channel
---@param playerId integer the server id of the player
---@param channel integer the number of the channel
---@return boolean
function Config.RadioAllow(playerId, channel)
    return ask("Radio", "allowChannel", playerId, channel, true) == true
end

--@ Takes it back, and the player off the channel
---@param playerId integer the server id of the player
---@param channel integer the number of the channel
---@return boolean
function Config.RadioTake(playerId, channel)
    if ask("Radio", "getChannel", playerId) == channel then
        ask("Radio", "setChannel", playerId, 0)
    end
    return ask("Radio", "allowChannel", playerId, channel, false) == true
end

--@ Puts a player on it, as the button of the window does
---@param playerId integer the server id of the player
---@param channel integer the number of the channel
---@return boolean
function Config.RadioJoin(playerId, channel)
    return ask("Radio", "setChannel", playerId, channel) == true
end

---@param playerId integer the server id of the player
---@param tag string|nil the tag, nil takes it away
---@param color string|nil "#0aaffb"
---@return boolean
function Config.NamesSet(playerId, tag, color)
    return ask("Names", "set", playerId, { tag = tag or false, color = color or false }) == true
end
