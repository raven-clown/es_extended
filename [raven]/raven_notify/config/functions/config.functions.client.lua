Config.Hooks = Config.Hooks or {}

--@ note = { id, text, title, kind, icon, duration, position, items, item }. duration is false for a message that stays.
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

--@ Plays the sound of a kind, sound is the table in Config.Kinds. Runs only while Config.Sounds is on
Config.Hooks.PlaySound = function(sound, note)
    PlaySoundFrontend(-1, sound.name, sound.set, true)
end

--@ The picture of an item, nil uses the folder in Config.Items
Config.Hooks.ItemImage = function(name)
    return nil
end

--@ True while the messages should be hidden, asked four times a second and only while one is showing
Config.Hooks.Hidden = function()
    return Config.HideInPause and IsPauseMenuActive()
end
