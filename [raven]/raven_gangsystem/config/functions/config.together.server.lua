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
function Config.TogetherOn(part)
    local resource = Config[part].resource
    return type(resource) == "string" and GetResourceState(resource) == "started"
end

---@param color integer 0xRRGGBBAA
function Config.MapCreate(gangId, tag, color)
    --@ One of the same name can be left from before
    ask("Map", "removeSquad", squad(gangId))
    local label = tostring(Config.Map.label or "[%s]"):gsub("%%s", tag)
    return ask("Map", "createSquad", squad(gangId), { like = Config.Map.like, label = label, color = color }) == true
end

function Config.MapRemove(gangId)
    return ask("Map", "removeSquad", squad(gangId)) == true
end

function Config.MapAdd(gangId, playerId)
    return ask("Map", "addMember", squad(gangId), playerId) == true
end

function Config.MapTake(gangId, playerId)
    return ask("Map", "removeMember", squad(gangId), playerId) == true
end

--@ Lets a player use the channel
function Config.RadioAllow(playerId, channel)
    return ask("Radio", "allowChannel", playerId, channel, true) == true
end

--@ Takes it back, and the player off the channel
function Config.RadioTake(playerId, channel)
    if ask("Radio", "getChannel", playerId) == channel then
        ask("Radio", "setChannel", playerId, 0)
    end
    return ask("Radio", "allowChannel", playerId, channel, false) == true
end

--@ Puts a player on it, as the button of the window does
function Config.RadioJoin(playerId, channel)
    return ask("Radio", "setChannel", playerId, channel) == true
end

---@param color string|nil "#0aaffb"
function Config.NamesSet(playerId, tag, color)
    return ask("Names", "set", playerId, { tag = tag or false, color = color or false }) == true
end
