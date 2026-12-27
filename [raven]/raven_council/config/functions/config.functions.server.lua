Config.Hooks = Config.Hooks or {}

--@ WillGive and WillChange run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened. Other scripts use the events in config.events.lua instead.
--@ What a service has is written there too

--@ playerId gives it, nil for a script. target is { identifier, name, playerId = nil when they are away }, place the name of the place
---@param playerId integer the server id of the player
---@param target table { identifier, name, playerId = nil when they are away }
---@param count integer how many
---@param reason string what they did
---@param place string the name of the place
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillGive = function(playerId, target, count, reason, place)
    return true
end

--@ count is what is added, below 0 what is taken off. With all of what is left it ends
---@param playerId integer the server id of the player
---@param service table { id, identifier, name, playerId, total, done, left, reason, place, by, byName, at }
---@param count integer how many
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillChange = function(playerId, service, count)
    return true
end

--@ order is { by = identifier of who did it, byName, count }, by is nil for a script
---@param service table { id, identifier, name, playerId, total, done, left, reason, place, by, byName, at }
---@param order table { by = identifier or nil for a script, byName, count }
Config.Hooks.Given = function(service, order)
end

---@param service table { id, identifier, name, playerId, total, done, left, reason, place, by, byName, at }
---@param order table { by = identifier or nil for a script, byName, count }
Config.Hooks.Changed = function(service, order)
end

--@ It is over. how is "done" or "cancelled"
---@param service table { id, identifier, name, playerId, total, done, left, reason, place, by, byName, at }
---@param order table { by = identifier or nil for a script, byName, count }
---@param how string "done" or "cancelled"
Config.Hooks.Done = function(service, order, how)
end

--@ True while the player is somewhere else for a good reason, an event of yours for example. They are not brought back until it is false
---@param playerId integer the server id of the player
---@return boolean true while they are not brought back
Config.Hooks.IsAway = function(playerId)
    return false
end
