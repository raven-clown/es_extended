Config = Config or {}
Config.Jobs = {}

--@ The files in config/jobs call this. Every .lua file in that folder is loaded, so a job can have a file of its own
function AddJob(def)
    Config.Jobs[#Config.Jobs + 1] = def
end

--@ Key that starts the theft at the place you stand at (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_stealjobs",
    key = "E",
}

--@ Key that gives up a theft that runs. The bar of raven_notify has a cancel key of its own. false turns it off
Config.Cancel = {
    command = "raven_stealjobs_cancel",
    key = "X",
}

--@ /stealreset all starts every cooldown over, /stealreset all bins only those of the job bins, /stealreset 12 bins the own cooldown of
--@ the player with id 12. For the console and whoever has the ace command.stealreset. false turns it off
Config.ResetCommand = "stealreset"

--@ How the text at a place looks when the job does not say. Every field can be left out, then raven_notify decides
--@ place      "world" floats over the place, "screen" is the panel at the edge of the screen
--@ style      "card" with a panel, "plain" only the text and its key
--@ offset     metres above the place, for "world"
--@ distance   how far away it is still seen, for "world"
--@ position   where on the screen, for "screen"
--@ icon, kind an icon and a kind of raven_notify
Config.Prompt = {
    place = "world",
    style = "card",
    offset = 0.35,
}

--@ What shows the time of a theft when the job does not say: "bar" is the bar of raven_notify, "prompt" fills the text at the place,
--@ "none" shows nothing
Config.Show = "bar"

--@ ms a theft takes when the job does not say
Config.Duration = 5000

--@ Who counts as police for police and alert when the job does not say
Config.Police = {
    jobs = { "police" },
    --@ true counts only officers on duty, false everybody with the job
    duty = true,
    --@ How long a count is used before it is made again (ms)
    refresh = 5000,
}

--@ The blip an officer sees when the job does not say, false for none. seconds is how long, radius a circle around it in metres
Config.AlertBlip = { sprite = 161, color = 1, scale = 1.0, seconds = 60, radius = 0.0, route = false }

--@ Controls that are off during a theft, a job can have its own with controls = { ... }. false leaves all of them on.
--@ 24, 25 attack and aim, 140 to 143 melee, 22 jump, 23 enter a vehicle, 37 weapon wheel
Config.Controls = { 24, 25, 140, 141, 142, 143, 22, 23, 37 }

--@ Two props closer together than this are the same place, in metres. It also covers a prop that was pushed a little
Config.SameProp = 0.7

--@ Extra metres the server allows on top of the radius before it stops the theft
Config.DistanceSlack = 1.5

--@ A start from further away than this many metres past the radius is reported to the anti-cheat of the core
Config.CheatDistance = 15.0

--@ How often the server looks whether the player is still there, alive and allowed to (ms)
Config.CheckEvery = 500

--@ ms a player waits after giving up before the next theft
Config.Rest = 3000

--@ Requests of one player: burst at once, then one more every refill ms
Config.RateLimit = { burst = 4, refill = 700 }

--@ Cooldowns with more seconds than this left are kept in the database over a restart. false keeps none
Config.SaveFrom = 300

--@ How often new cooldowns are written to the database (ms). Everything that changed goes in one query
Config.SaveInterval = 30000

--@ Show the particles, sounds and moving props of a theft to players close by as well
Config.Nearby = {
    enable = true,
    --@ Metres. A sound has a distance of its own on top of it
    distance = 25.0,
    --@ The most players that get them, the closest first
    most = 32,
    --@ How long the list of players at a place is used before it is made again (ms)
    refresh = 3000,
}

--@ The resource that runs the game of a job. When it stops, thefts that wait for a game end without a cost. To use another one
--@ change PlayGame and StopGame in config.functions.server.lua as well
Config.GameResource = "raven_minigames"

--@ How often the game of a player may fail to open without a cost: free times in a row, and the ms until one more is free. After that
--@ it counts as lost, with free = 0 always. A game the server could not start never counts
Config.GameFailures = { free = 2, refill = 600000 }

--@ The category of raven_logs, or the name in Config.DiscordLogs of the core without raven_logs. "" turns the logs off
Config.LogCategory = "stealjobs"

--@ Turn one kind of log off with false, or give it a color for the Discord logs of the core. log = false in a job turns off
--@ everything of that job
Config.Logs = {
    -- ["Stolen"] = false,
    -- ["Theft failed"] = "orange",
    --@ Wanted to steal from far away
    -- ["Suspicious"] = false,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    --@ The items a player gets are shown by raven_notify or the core already
    stolen = false,
    failed = { duration = 4000 },
    alert = { title = "Dispatch", duration = 10000 },
}

--@ Shows where every job, blocked zone and place is, and prints the coords of a prop you stand at in the F8 console.
--@ For setting up, never on a live server
Config.Debug = false
