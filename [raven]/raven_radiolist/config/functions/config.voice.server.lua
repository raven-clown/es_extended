--@ Where the server finds who is on which channel, and how it puts a player on one. Change this file,
--@ config.voice.client.lua and Config.VoiceRoute to use another voice resource

local function voice()
    return exports[Config.VoiceRoute.resource]
end

function Config.VoiceRuns()
    return GetResourceState(Config.VoiceRoute.resource) == "started"
end

--@ The channel in the state of the player, 0 for none
function Config.VoiceChannel(playerId)
    return tonumber(Player(playerId).state[Config.VoiceRoute.state]) or 0
end

--@ { [playerId] = anything } of everyone the voice resource has on the channel. The state alone is not asked, a player can change it
function Config.VoiceMembers(channel)
    return voice():getPlayersInRadioChannel(channel)
end

--@ 0 takes the player off the channel
function Config.VoiceJoin(playerId, channel)
    voice():setPlayerRadio(playerId, channel)
end

--@ The voice resource asks may(playerId) before anyone comes to this channel, whichever script or client wants it.
--@ nil takes the question away again
function Config.VoiceGuard(channel, may)
    if may then
        voice():addChannelCheck(channel, may)
    else
        voice():removeChannelCheck(channel)
    end
end
