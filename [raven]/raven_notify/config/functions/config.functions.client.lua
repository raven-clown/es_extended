Config.Hooks = Config.Hooks or {}

--@ note = { id, text, title, kind, icon, duration, position, items, item, image, sound }. duration is false for a message that stays.
--@ item = { name, label, count } is set for an item the player got (count above 0) or lost (below 0)

--@ Runs before a message shows. Change the fields of note to change the message, return false to leave it out
Config.Hooks.WillShow = function(note)
    return true
end

--@ The message was handed to the screen. It may still wait for room
Config.Hooks.OnShown = function(note)
end

--@ The message left the screen, by itself or because it was removed
Config.Hooks.OnRemoved = function(note)
end

--@ Runs before every sound, only while Config.Sounds is on. Return true when you played it yourself with a sound script of
--@ your own. sound = { id, file or name and set, volume, loop, coords, distance }, note is the message, announcement,
--@ countdown, prompt or bar it belongs to, nil for one from the export playSound
Config.Hooks.PlaySound = function(sound, note)
    return false
end

--@ The picture of an item, nil uses the folder in Config.Items
Config.Hooks.ItemImage = function(name)
    return nil
end

--@ True while the messages should be hidden, asked four times a second and only while one is showing
Config.Hooks.Hidden = function()
    return Config.HideInPause and IsPauseMenuActive()
end

--@ True while Config.MarginInVehicle holds. Asked four times a second, only while something shows and that table is not empty
Config.Hooks.InVehicle = function()
    return IsPedInAnyVehicle(PlayerPedId(), false)
end

--@ Runs before an announcement shows. note = { text, title, by, kind, icon, style, position, duration }.
--@ Change the fields to change it, return false to leave it out
Config.Hooks.WillShowAnnounce = function(note)
    return true
end

--@ A countdown has this many seconds left, one of its marks in config.panels.lua
Config.Hooks.OnCountdownMark = function(id, seconds, note)
end

--@ A countdown ran out. One that was stopped before does not come here
Config.Hooks.OnCountdownEnd = function(id)
end

--@ Runs before a progress bar starts. Return false to refuse it, handcuffed for example
--@ note = { label, duration, cancel, kind, icon, style, position }
Config.Hooks.CanStartProgress = function(note)
    return true
end

--@ done is true when the bar ran to the end, false when it was stopped
Config.Hooks.OnProgressEnd = function(note, done)
end
