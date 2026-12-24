--@ The voices of a call. This is for pma-voice, for another voice resource only this file and config.voice.client.lua change
local VOICE <const> = "pma-voice"

---@return boolean ready
function Config.VoiceReady()
    return GetResourceState(VOICE) == "started"
end

--@ Everybody in the same channel hears each other
function Config.VoiceStart(playerId, channel)
    if Config.VoiceReady() then
        exports[VOICE]:setPlayerCall(playerId, channel)
    end
end

function Config.VoiceStop(playerId)
    if Config.VoiceReady() then
        exports[VOICE]:setPlayerCall(playerId, 0)
    end
end

--@ run(playerId, channel) whenever somebody comes into a channel. pma-voice lets a player's game ask for any of them, so the phone
--@ takes everybody out who is not in the call
function Config.VoiceWatch(run)
    AddStateBagChangeHandler("callChannel", "", function(bag, _, value)
        local playerId, channel = tonumber(bag:match("^player:(%d+)$")), tonumber(value)
        if playerId and channel and channel ~= 0 then
            run(playerId, channel)
        end
    end)
end
