--@ Sounds by name. The name works everywhere a sound can be set in the config, in every export that takes a sound, and in
--@   exports.raven_notify:playSound("bell")             on the client
--@   exports.raven_notify:playSound(playerId, "bell")   on the server
--@ An entry is a game sound { name = "...", set = "..." }, or a file { file = "bell.ogg", volume = 0.5 }.
--@ Put your files (ogg, mp3, wav) in the folder sounds of this resource, or use one of another resource with
--@ "nui://my_sounds/bell.ogg". Keep this file the same on the server and the client: restart raven_notify after a change
Config.SoundList = {
    click = { name = "NAV_UP_DOWN", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    select = { name = "SELECT", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    error = { name = "ERROR", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    success = { name = "CHECKPOINT_PERFECT", set = "HUD_MINI_GAME_SOUNDSET" },
    message = { name = "Text_Arrive_Tone", set = "Phone_SoundSet_Default" },
    announce = { name = "Event_Message_Purple", set = "GTAO_FM_Events_Soundset" },
    beep = { name = "CONFIRM_BEEP", set = "HUD_MINI_GAME_SOUNDSET" },
    warning = { name = "5_SEC_WARNING", set = "HUD_MINI_GAME_SOUNDSET" },
    -- bell = { file = "bell.ogg", volume = 0.5 },
    -- alarm = { file = "nui://my_sounds/alarm.ogg", volume = 0.6, loop = true },
}

--@ Turns every file up or down, 0.0 to 1.0. Game sounds follow the settings of the player's game
Config.SoundVolume = 1.0

--@ How far a sound at a place in the world is heard, in metres, when the script does not say
Config.SoundDistance = 20.0
