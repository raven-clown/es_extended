Config.Hooks = Config.Hooks or {}

--@ Before a player comes to a radio channel, whoever put them there. Return false to refuse, they are on no channel then.
--@ It may wait, for example for the database. The checks other scripts add with addChannelCheck are asked as well
---@param playerId integer the server id of the player
---@param channel number the channel
---@param before number the channel they are on now, 0 for none
---@return boolean|nil false stops it
Config.Hooks.WillJoinRadio = function(playerId, channel, before)
    return true
end

--@ A player came to a radio channel, or left it with channel 0
---@param playerId integer the server id of the player
---@param channel number the new channel, 0 for none
---@param before number the one before, 0 for none
Config.Hooks.JoinedRadio = function(playerId, channel, before)
end

--@ The same for a call
---@param playerId integer the server id of the player
---@param channel number the number of the call
---@param before number the call they are in now, 0 for none
---@return boolean|nil false stops it
Config.Hooks.WillJoinCall = function(playerId, channel, before)
    return true
end

---@param playerId integer the server id of the player
---@param channel number the new call, 0 for none
---@param before number the one before, 0 for none
Config.Hooks.JoinedCall = function(playerId, channel, before)
end

--@ Before somebody is muted or let go with /muteply. Return false to refuse
---@param playerId integer the server id of the player
---@param muted boolean true mutes them
---@param seconds integer for how long
---@param by integer the server id of the staff, 0 for the console or a script
---@return boolean|nil false stops it
Config.Hooks.WillMutePlayer = function(playerId, muted, seconds, by)
    return true
end

---@param playerId integer the server id of the player
---@param muted boolean
---@param seconds integer for how long, 0 when they can talk again
---@param by integer the server id of the staff, 0 for the console, a script or when the time is over
Config.Hooks.MutedPlayer = function(playerId, muted, seconds, by)
end

--@ The name that goes along with Config.Features.names. Scripts can also set one with overrideRadioNameGetter
---@param playerId integer the server id of the player
---@return string
Config.Hooks.RadioName = function(playerId)
    return GetPlayerName(playerId) or ""
end
