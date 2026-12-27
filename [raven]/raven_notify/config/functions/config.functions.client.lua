Config.Hooks = Config.Hooks or {}

--@ note = { id, text, title, kind, icon, duration, position, items, item, image, sound }. duration is false for a message that stays.
--@ item = { name, label, count } is set for an item the player got (count above 0) or lost (below 0)

--@ Runs before a message shows. Change the fields of note to change the message, return false to leave it out
---@param note table the message: text, title, kind, icon, position, duration, item
---@return boolean|nil false leaves it out
Config.Hooks.WillShow = function(note)
    return true
end

--@ The message was handed to the screen. It may still wait for room
---@param note table the message as it is shown
Config.Hooks.OnShown = function(note)
end

--@ The message left the screen, by itself or because it was removed
---@param note table the message that left
Config.Hooks.OnRemoved = function(note)
end

--@ Runs before every sound, only while Config.Sounds is on. Return true when you played it yourself with a sound script of
--@ your own. sound = { id, file or name and set, volume, loop, coords, distance }, note is the message, announcement,
--@ countdown, prompt or bar it belongs to, nil for one from the export playSound
---@param sound table { id, file or name and set, volume, loop, coords, distance }
---@param note table the message, announcement, countdown, prompt or bar
---@return boolean|nil true when you played it yourself
Config.Hooks.PlaySound = function(sound, note)
    return false
end

--@ The picture of an item, nil uses the folder in Config.Items
---@param name string the name of the item
---@return string|nil address of the picture
Config.Hooks.ItemImage = function(name)
    return nil
end

--@ True while the messages should be hidden, asked four times a second and only while one is showing
---@return boolean true while nothing should show
Config.Hooks.Hidden = function()
    return Config.HideInPause and IsPauseMenuActive()
end

--@ True while Config.MarginInVehicle holds. Asked four times a second, only while something shows and that table is not empty
---@return boolean true while the margin for vehicles is used
Config.Hooks.InVehicle = function()
    return IsPedInAnyVehicle(PlayerPedId(), false)
end

--@ Runs before an announcement shows. note = { text, title, by, kind, icon, style, position, duration }.
--@ Change the fields to change it, return false to leave it out
---@param note table { text, title, by, kind, icon, style, position, duration }
---@return boolean|nil false leaves it out
Config.Hooks.WillShowAnnounce = function(note)
    return true
end

--@ A countdown has this many seconds left, one of its marks in config.panels.lua
---@param id string|integer the id of the countdown
---@param seconds integer the time in seconds
---@param note table the countdown as it was started
Config.Hooks.OnCountdownMark = function(id, seconds, note)
end

--@ A countdown ran out. One that was stopped before does not come here
---@param id string|integer the id of the countdown
Config.Hooks.OnCountdownEnd = function(id)
end

--@ Runs before a progress bar starts. Return false to refuse it, handcuffed for example
--@ note = { label, duration, cancel, kind, icon, style, position }
---@param note table { label, duration, cancel, kind, icon, style, position }
---@return boolean|nil false refuses it
Config.Hooks.CanStartProgress = function(note)
    return true
end

--@ done is true when the bar ran to the end, false when it was stopped
---@param note table the bar as it was started
---@param done boolean true when it ran to the end, false when it was stopped
Config.Hooks.OnProgressEnd = function(note, done)
end
