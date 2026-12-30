Config = {}

--@ How the radio and the list look and where they stand is in config.look.lua, the channels are in config.channels.lua

--@ Keys a player can change in the settings of the game. false in place of an entry leaves the command out,
--@ key = "" keeps the command without a key
Config.Keys = {
    --@ Opens the radio. /radio 5 goes to channel 5 without it, /radio 0 leaves the channel
    open = { command = "radio", key = "F3" },
    --@ The list: everyone, only those who talk, hidden, and again from the start
    list = { command = "radiolist", key = "MINUS" },
}

--@ The item a player needs for the radio, false for none. Using it opens the radio, and who loses it is off the channel
Config.Item = false

--@ The radio closes by itself once the player is on the channel
Config.CloseOnJoin = true

--@ The list of a player who never chose one: "all", "talking" or "hidden"
Config.ListAtStart = "all"

--@ Keeps the list a player chose and their last channel for the next time they join
Config.RememberChoice = true

--@ The own name is in the list too
Config.ShowSelf = true

--@ The list goes away while the pause menu or the big map is open
Config.HideInPause = true

--@ Which name shows: "character" (the name in the game) or "account" (the name on Steam, or on FiveM without Steam).
--@ With "character" a name a script gave a player in raven_playersname goes before it
Config.Name = "character"

--@ Seconds between two looks at the names, for players who got another one. false reads a name only when somebody joins
Config.NameSeconds = 60

--@ A short text in front of the name, by job
Config.Tags = {
    police = { text = "PD", color = "#5aa9ff" },
    ambulance = { text = "EMS", color = "#5fd3a2" },
    mechanic = { text = "MECH", color = "#f5b545" },
}

--@ The tag only shows on duty. A job without duty in the core always is
Config.TagsOnDuty = true

--@ Players who are on the radio but in nobody's list, and players who get no list. A rule is a table with
--@ jobs = { "mechanic", police = 2 } (police from grade 2 up) and groups = { "admin" }, one of them is enough.
--@ true is everyone, false nobody
Config.Hidden = false
Config.NoList = false

--@ How often the server sends what changed on the channels, in ms. Players who join and leave in that time go out together
Config.Update = 200

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional. While the radio is open it shows by itself why a channel is refused
Config.Notify = {
    default = { title = nil, duration = 4000 },
    --@ Only shown to players who hide the list, the others see the channel in it
    -- joined = false,
    -- left = false,
}

--@ The category of raven_logs, or the name in Config.DiscordLogs of the core without raven_logs. "" turns the logs off
Config.LogCategory = "radio"

--@ Turn one kind of log off with false, or give it a color for the Discord logs of the core
Config.Logs = {
    -- ["Joined a radio channel"] = false,
    -- ["Left a radio channel"] = false,
    -- ["Made a radio room"] = false,
    -- ["Changed a radio room"] = false,
    -- ["Deleted a radio room"] = false,
    -- ["Wrong radio password"] = false,
}
