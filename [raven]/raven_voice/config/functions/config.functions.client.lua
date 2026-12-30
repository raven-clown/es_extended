Config.Hooks = Config.Hooks or {}

--@ Return false while this player cannot use the radio. Asked when they press the key and, while they talk, a few times a second.
--@ A script can also stop it with exports.raven_voice:addRadioDisableBit(1)
---@param channel number the channel they are on
---@return boolean|nil false stops it
Config.Hooks.CanTalk = function(channel)
    return not (LocalPlayer.state.isDead or IsPlayerDead(PlayerId()))
end

--@ Before the own microphone goes off or on. Return false to refuse
---@param muted boolean true turns it off
---@return boolean|nil false stops it
Config.Hooks.WillMute = function(muted)
    return true
end

---@param muted boolean true when it is off now
Config.Hooks.Muted = function(muted)
end

--@ The range of the voice changed
---@param index integer the number of the range
---@param distance number
---@param name string the name in Config.Ranges, "Custom" when a script set the distance
Config.Hooks.RangeChanged = function(index, distance, name)
end

--@ Return true to keep the plate off the screen for now, for example while a camera is open. Asked twice a second
---@return boolean
Config.Hooks.Covered = function()
    return Config.Plate.hideInPause and IsPauseMenuActive()
end

--@ How a radio channel is written on the plate. The rooms of raven_radiolist have a frequency such as 67.67, their channel is only
--@ a number behind it. Asked once for each channel, nil shows the number
---@param channel integer the channel they are on now
---@return string|nil
Config.Hooks.ChannelText = function(channel)
    if GetResourceState("raven_radiolist") == "started" then
        local ok, text = pcall(function()
            return exports.raven_radiolist:frequencyOf(channel)
        end)
        return ok and text or nil
    end
end

--@ Every message of raven_voice. code is the key of the text in config.locale.lua
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param code string the key in config.locale.lua
Config.Hooks.Notify = function(text, kind, code)
    TriggerEvent(Config.EventRoute.notify, text, kind, 3000)
end
