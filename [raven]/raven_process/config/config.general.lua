Config = Config or {}
Config.Places = {}

--@ The files in config/places call this. Every .lua file in that folder is loaded, so a place can have a file of its own
function AddPlace(def)
    local from = type(def) == "table" and debug and debug.getinfo and debug.getinfo(2, "S")
    if from then
        --@ So a mistake is reported with the file it is in
        def.file = from.short_src:match("([^/\\]+%.lua)") or def.file
    end
    Config.Places[#Config.Places + 1] = def
end

--@ Players can change these in the settings of the game
Config.Keys = {
    --@ Starts the work, goes on at the next station, opens the furnaces
    use = { command = "raven_process", key = "E" },
    stop = { command = "raven_process_stop", key = "X" },
    --@ Another recipe where a point has several
    before = { command = "raven_process_before", key = "UP" },
    after = { command = "raven_process_after", key = "DOWN" },
    --@ Another rate where a recipe has several
    less = { command = "raven_process_less", key = "LEFT" },
    more = { command = "raven_process_more", key = "RIGHT" },
}

--@ Metres around a point, when neither the place nor the point says something else
Config.Radius = 2.0

--@ What a recipe and its place leave open. A recipe comes first, then its place, then this list.
--@ Every name of a recipe but takes, gives, name and label can stand here, see config/places/rice_mill.lua
Config.Defaults = {
    duration = 4000,
    most = 50,
    --@ Chance out of 100 for one more, when a game was won, a level gives it or a chain was done with all stars. 0 turns it off,
    --@ and all of it together ends at 50
    extra = 10,
    --@ When a bonus does not fit into the bag: "skip" leaves it out and goes on, "stop" ends the work before anything is taken. What a
    --@ recipe gives otherwise always has to fit
    bonusFull = "skip",
}

--@ People who work at the same point help each other. faster is percent for every other one, most is where it ends. Everybody works with
--@ their own goods. false turns it off, helpers = { faster = 5, most = 20 } in a place is only for that place
Config.Helpers = { faster = 10, most = 30 }

--@ Everything that makes a round faster together is never more than this many percent
Config.FasterMost = 60

--@ Chain
Config.Chain = {
    --@ Seconds to get to the next station until the work is over. Nothing is lost then
    wait = 60,
    --@ Seconds to the next station that still give three stars, twice as long gives two
    quick = 8,
}

--@ police = 2 in a place asks for this many of these
Config.Police = { jobs = { "police" }, duty = true }

--@ Metres on top of the radius before the work stops, for lag
Config.DistanceSlack = 1.5
--@ Who asks to work from this many metres further away is reported to the anti-cheat of the core
Config.CheatDistance = 15.0

--@ ms between two looks at the clock. All workers share it, it stands still while nobody works
Config.Tick = 100
--@ ms between two looks whether somebody is still there, alive and on foot
Config.CheckEvery = 1000

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = { burst = 8, refill = 300 }

--@ Things one person made in one hour until it goes to the logs. Nothing else happens. false turns it off
Config.OutputMost = 3000

--@ Experience for raven_alljob is handed over after this many rounds, and when the work ends
Config.XpEvery = 10

--@ The size of everything raven_process draws, 1.0 is as designed
Config.Scale = 1.0

--@ Pictures of items: bread.png for the item bread. An item without one shows its first letter
Config.ImagePath = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items")

--@ What players close by see and hear of the work
Config.Nearby = {
    enable = true,
    distance = 25.0,
    --@ The most players that get it, the closest first
    most = 24,
    refresh = 3000,
}

--@ Look of the points when a place does not say it: false for none
Config.Marker = { sprite = 27, size = 1.0, distance = 8.0 }

--@ How the messages look. default is for all of them, a key of config.locale.lua sets one on its own, false hides it
Config.Notify = {
    default = { duration = 4500 },
}

--@ Category of raven_logs, or the name in Config.DiscordLogs of the core without it. "" turns the logs off
Config.LogCategory = "process"
--@ Each kind on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Processed"] = "green",
    ["Furnace filled"] = false,
    ["Furnace emptied"] = "green",
    ["High output"] = "orange",
    ["Suspicious"] = "red",
}
