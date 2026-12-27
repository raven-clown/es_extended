--@ The channel this player is on, 0 for none
---@return integer the number of the channel, 0 for none
function Config.VoiceChannel()
    return tonumber(LocalPlayer.state[Config.VoiceRoute.state]) or 0
end

--@ The click when somebody begins and stops to talk. The voice resource keeps it for the next time by itself
---@param on boolean true plays them
function Config.VoiceClicks(on)
    exports[Config.VoiceRoute.resource]:setVoiceProperty("micClicks", on)
end
