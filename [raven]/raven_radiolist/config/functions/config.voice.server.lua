--@ Where the server finds who is on which channel, and how it puts a player on one. Change this file,
--@ config.voice.client.lua and Config.VoiceRoute to use another voice resource

local function voice()
    return exports[Config.VoiceRoute.resource]
end

---@return boolean true while the voice resource runs
function Config.VoiceRuns()
    return GetResourceState(Config.VoiceRoute.resource) == "started"
end

--@ The channel in the state of the player, 0 for none
---@param playerId integer the server id of the player
---@return integer the number of the channel, 0 for none
function Config.VoiceChannel(playerId)
    return tonumber(Player(playerId).state[Config.VoiceRoute.state]) or 0
end

--@ { [playerId] = anything } of everyone the voice resource has on the channel. The state alone is not asked, a player can change it
---@param channel integer the number of the channel
---@return table { [playerId] = anything }
function Config.VoiceMembers(channel)
    return voice():getPlayersInRadioChannel(channel)
end

--@ 0 takes the player off the channel
---@param playerId integer the server id of the player
---@param channel integer the number of the channel, 0 for none
function Config.VoiceJoin(playerId, channel)
    voice():setPlayerRadio(playerId, channel)
end

--@ The voice resource asks may(playerId) before anyone comes to this channel, whichever script or client wants it.
--@ nil takes the question away again. An older pma-voice has no way to do that, there the old question stays and still answers right
---@param channel integer the number of the channel
---@param may (fun(playerId: integer): boolean)|nil asked before anyone comes in, nil takes the question away
function Config.VoiceGuard(channel, may)
    if may then
        voice():addChannelCheck(channel, may)
    else
        local ok, err = pcall(function()
            voice():removeChannelCheck(channel)
        end)
        if not ok and not tostring(err):find("No such export", 1, true) then
            error(err, 0)
        end
    end
end
