Config.Hooks = Config.Hooks or {}

--@ The name in the list. person is what Config.FrameworkPerson returned
---@param playerId integer the server id of the player
---@param person table|nil what Config.FrameworkPerson returned
---@return string
Config.Hooks.Name = function(playerId, person)
    if Config.Name == "character" and GetResourceState("raven_playersname") == "started" then
        return exports.raven_playersname:getName(playerId, "character")
    end
    return Config.Name == "character" and person.name or GetPlayerName(playerId)
end

--@ Return true to keep a player out of the lists of the others. After it would answer differently call
--@ exports.raven_radiolist:refresh(playerId)
--@ Config.Hooks.Hidden = function(playerId, channel, person)
--@     return exports.raven_playersname:isHidden(playerId)
--@ end

--@ Asked when a player chose a channel, not when a script put them on it or let them in. Return false to refuse,
--@ and the key of a text in config.locale.lua or a text that says why
---@param playerId integer the server id of the player
---@param channel integer the number of the channel
---@param person table what Config.FrameworkPerson returned
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanJoin = function(playerId, channel, person)
    return true
end

--@ A player came to a channel or left it. channel is the new one and before the old one, nil for none
---@param playerId integer the server id of the player
---@param channel integer|nil the new channel, nil for none
---@param before integer|nil the one before, nil for none
Config.Hooks.OnChannel = function(playerId, channel, before)
end

--@ The rooms. room is { channel, frequency = "67.67", password = true or false, job, label, owner, members = { playerId } }, the
--@ password itself is never handed out. Return false to refuse, and the key of a text in config.locale.lua or a text that says why

---@param playerId integer the server id of the player
---@param room table { channel, frequency, password, job } of the room they want to make
---@param person table what Config.FrameworkPerson returned
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCreateRoom = function(playerId, room, person)
    return true
end

---@param playerId integer the server id of the player
---@param room table the new room
Config.Hooks.RoomCreated = function(playerId, room)
end

---@param playerId integer the server id of the owner
---@param room table the room as it is now
---@param changes table { channel, frequency, password, lock } of what they want to change, nil for what stays
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillChangeRoom = function(playerId, room, changes)
    return true
end

---@param playerId integer the server id of the owner
---@param room table the room with its changes
---@param before integer the channel it was on
Config.Hooks.RoomChanged = function(playerId, room, before)
end

---@param playerId integer the server id of the owner
---@param room table
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillDeleteRoom = function(playerId, room)
    return true
end

---@param room table the room that is gone
---@param by integer|nil the owner who deleted it, nil when it was empty, its owner left or a script did it
Config.Hooks.RoomDeleted = function(room, by)
end

---@param playerId integer the server id of the player
---@param picture integer|string 0 for none, 1 to Config.Avatars, "phone" or "own" for one from a link
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSetPicture = function(playerId, picture)
    return true
end

---@param playerId integer the server id of the player
---@param picture integer|string 0 for none, 1 to Config.Avatars, "phone" or the name of the file
Config.Hooks.PictureSet = function(playerId, picture)
end
