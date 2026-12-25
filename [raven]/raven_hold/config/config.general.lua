Config = {}

--@ What can be done is in config.features.lua, the poses are in config.poses.lua, places without carrying in config.zones.lua

--@ Commands and their keys. A player can change the keys in the settings of the game. key = "" keeps the command without a key
Config.Keys = {
    --@ The list of poses. While you carry somebody or are carried it puts them down or lets you go.
    --@ /carry with the key of a pose, for example /carry piggyback, takes that pose without the list.
    --@ raven_playersname has F9 for the names as well, change one of the two when you use both
    menu = { command = "carry", key = "F9" },
    --@ Picks up the nearest body at once, and puts it down again
    body = { command = "carrybody", key = "" },
    --@ The answer to somebody who wants to carry you
    accept = { command = "carryaccept", key = "E" },
    refuse = { command = "carryrefuse", key = "Q" },
}

--@ Where the list of poses stands, as your menu resource calls it
Config.MenuAlign = "top-right"

--@ Jobs that carry people without asking (features.jobs) and that an old body does no harm (features.rot).
--@ { "ambulance", police = 2 } is everyone in ambulance and police from grade 2 up
Config.Jobs = { "police", "ambulance", "council" }

--@ They count only on duty. A job without duty in the core always is
Config.JobsOnDuty = true

--@ Distances in metres and times in ms. All of them are measured by the server
Config.Limits = {
    --@ Added to the distance of a pose, for players who move while the server hears of it
    room = 1.5,
    --@ Further apart than this again and again, three looks as a rule, and the carrying is over
    gap = 8.0,
    --@ How often the server looks at everyone who carries somebody. Nothing runs while nobody does
    check = 1000,
    --@ Somebody who wants to carry a player further away than this is reported to the anti-cheat of the core as "hold",
    --@ and so is who is suddenly somewhere else after they were put down. 0 reports nobody
    report = 40.0,
}

--@ How often a client may ask the server: so many at once, and one more every refill ms
Config.RateLimit = { burst = 4, refill = 500 }

--@ Controls of the game that do nothing for a while, by their number. An empty list leaves everything on
Config.Blocked = {
    --@ Who has both hands full: weapons, aiming, punching, the weapon wheel and cover
    hands = { 24, 25, 37, 44, 140, 141, 142, 257, 263, 264 },
    --@ Who is carried: the same, and walking, jumping and getting into vehicles
    carried = { 21, 22, 23, 24, 25, 30, 31, 36, 37, 44, 75, 140, 141, 142, 257, 263, 264 },
    --@ Who is asked. Q would take cover
    asked = { 44 },
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 4000 },
    -- asked = false,
}

--@ The category of raven_logs, or the name in Config.DiscordLogs of the core without raven_logs. "" turns the logs off
Config.LogCategory = "hold"

--@ Turn one kind of log off with false, or give it a color for the Discord logs of the core
Config.Logs = {
    -- ["Carried a player"] = false,
    -- ["Took over a body"] = false,
    -- ["Carrying ended"] = false,
}
