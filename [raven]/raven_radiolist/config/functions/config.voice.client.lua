--@ The channel this player is on, 0 for none
---@return integer the number of the channel, 0 for none
function Config.VoiceChannel()
    return tonumber(LocalPlayer.state[Config.VoiceRoute.state]) or 0
end

--@ This bit in the state disableRadio is ours
local SILENT <const> = 1024
local volume = nil

--@ The player hears nobody on the radio, or hears them again
---@param on boolean true turns the radio off
function Config.VoiceSilent(on)
    local voice = exports[Config.VoiceRoute.resource]
    if GetResourceState("raven_voice") == "started" then
        if on then
            voice:addRadioDisableBit(SILENT)
        else
            voice:removeRadioDisableBit(SILENT)
        end
    elseif on then
        --@ pma-voice forgets who is on the channel when a bit is set, so the volume goes down there
        volume = volume or voice:getRadioVolume()
        voice:setRadioVolume(0)
    elseif volume then
        voice:setRadioVolume(volume)
        volume = nil
    end
end

--@ The click when somebody begins and stops to talk. The voice resource keeps it for the next time by itself
---@param on boolean true plays them
function Config.VoiceClicks(on)
    exports[Config.VoiceRoute.resource]:setVoiceProperty("micClicks", on)
end
