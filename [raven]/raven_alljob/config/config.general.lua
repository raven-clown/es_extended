Config = Config or {}

--@ Item that opens VIP jobs (jobs with vip = true in config.jobs.lua)
Config.Vip = { item = "card_vip" }

--@ Key that gathers the point in front of you (38 = E) and key that cancels (73 = X)
Config.GatherKey = 38
Config.CancelKey = 73

--@ Job board: command and default key. Players can rebind it in Settings > Key Bindings > FiveM
Config.Board = { command = "jobs", key = "F7" }

--@ How far the player may move while gathering before it is cancelled (metres)
Config.CancelDistance = 1.5

--@ Sound when a level is reached, { name, set } of the game's own sounds. false turns it off
Config.LevelSound = { "RANK_UP", "HUD_AWARDS" }

--@ How close the player must stand to a point to gather it (metres). The server adds Config.Slack
Config.Reach = 2.0

--@ Extra metres the server allows on top of every distance, for lag
Config.Slack = 1.5

--@ How far above or below a job's centre a point may be (metres), for hills and stairs
Config.Height = 25.0

--@ A finish may arrive this much before the gather time is up, for network jitter (ms)
Config.Grace = 300

--@ A finish later than the gather time plus this is refused (ms)
Config.Late = 8000

--@ Minimum time between two gather requests by one player (ms)
Config.Gap = 300

--@ Shortest gather time any perk can reach (ms)
Config.MinDuration = 800

--@ Time before a gathered point grows back for that player (ms). A job can set its own respawn
Config.Respawn = 15000

--@ Health at or below which a player counts as down and cannot gather
Config.DeadHealth = 0

--@ Level curve. XP to go from level L to L + 1 is base * L ^ growth, rounded
--@ enabled = false turns levels off: no XP, everyone works with the level 1 perks and spots,
--@ level requirements in config.jobs.lua are ignored and the board and HUD hide levels.
--@ Saved XP stays in the database and counts again when levels are turned back on
Config.Levels = { enabled = true, max = 30, base = 100, growth = 1.5 }

--@ XP for one gather when a job sets none
Config.Xp = 10

--@ Perks by level. Each line applies from its level up and keeps what lower lines set.
--@   speed        multiplies the gather time (0.8 = 20% faster)
--@   yield        items added to every gather
--@   chance       percent chance of chanceCount more items
--@   limit        added to the item limit of what the job gives (an item limited to 40 takes 45 with limit = 5)
--@   move         walk and run speed inside the job area, 1.0 to 1.15
--@   sprint       sprint speed inside the job area, 1.0 to 1.49
--@   any other key (sell = 1.1, ...) is kept as it is for other scripts, read it with
--@   exports.raven_alljob:getPerks(playerId, track)
--@ A track in Config.Tracks or a job can replace the whole list with its own perks = { ... }
Config.Perks = {
    { level = 1, speed = 1.0, yield = 0, chance = 0, chanceCount = 1, limit = 0, sell = 1.0 },
    { level = 3, move = 1.05 },
    { level = 5, speed = 0.9, limit = 5 },
    { level = 8, sprint = 1.15 },
    { level = 10, speed = 0.85, chance = 10, sell = 1.05 },
    { level = 15, speed = 0.8, chance = 20, limit = 10, move = 1.1 },
    { level = 20, speed = 0.75, chance = 25, chanceCount = 2, yield = 1, sprint = 1.3, sell = 1.1 },
    { level = 25, limit = 15 },
    { level = 30, speed = 0.7, chance = 35, sell = 1.15 },
}

--@ Level tracks shared by several jobs. A job with track = "sea" earns and uses the sea level,
--@ a job without track has a level of its own named by its id. requires = { ... } in config.jobs.lua
--@ names tracks. label shows on the job board, perks replaces Config.Perks for the whole track
Config.Tracks = {
    sea = { label = "Sea" },
}

--@ Gather points in each job area, by the level that shows them. yield adds items on those points.
--@ A job can set its own spots = { ... }
Config.Spots = {
    { level = 1, count = 8 },
    { level = 10, count = 3, yield = 1 },
}

--@ Least distance between two points of one job (metres)
Config.PointMargin = 4.0

--@ Items that multiply the main item of a gather. The highest one the player holds counts.
--@ A job with boost = false ignores them
Config.Boosters = {
    { item = "card_x2", multiplier = 2 },
    { item = "card_newplayer", multiplier = 2 },
}

--@ Trunk of the player's own vehicle. When Config.Hooks.CanUseTrunk allows it, gathered items go
--@ straight into the trunk of an owned vehicle parked within radius metres, and what does not fit
--@ goes to the player. Needs raven_trunk. enabled = false turns trunk delivery off: everything goes
--@ to the player and the HUD hides the trunk section. A job can turn it off alone with trunk = false
--@ mode, which vehicle takes the items:
--@   "nearby"  an owned vehicle parked within radius metres
--@   "garage"  an owned vehicle parked in a garage, picked by the player in the job board (/jobs).
--@             It does not need to be anywhere near: the items wait in its trunk until it comes out
--@   "both"    the nearby vehicle when there is one, otherwise the one picked in the garage
--@   false     no trunk, everything goes to the player
--@ rules: which vehicles count, for every job. Each key is a function in
--@ config/functions/config.vehicles.server.lua, where you can edit them or add your own:
--@   rules = { boat = true }                    only boats
--@   rules = { bike = true }                    only motorbikes
--@   rules = { models = { "rebel" } }           only these models
--@   rules = { block = { "adder" } }            every model but these
--@   rules = { vip = true, level = 5 }          VIP card holders from job level 5
--@ A job can set its own mode and rules with trunk = { mode = "garage", rules = { ... } } (config.jobs.lua)
Config.Trunk = {
    enabled = true,
    radius = 40.0,
    candidates = 4,
    mode = "nearby",
    rules = {},
}

--@ How often changed XP is written to the database (ms)
Config.SaveInterval = 60000

--@ raven_logs category when raven_logs runs, otherwise the raven_core Discord log name
Config.LogCategory = "alljob"

--@ Turn one kind of log off with false, or give it a colour for Discord: "red", "green", "orange", ...
Config.Logs = {
    -- ["Gathered"] = false,
    -- ["Level up"] = false,
    -- ["Lost"] = false,
    -- ["Broke"] = false,
    -- ["Suspicious"] = false,
}

--@ Draw the job areas and points (for setting up coordinates)
Config.Debug = false

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- waypoint = false,
}

--@ Size and colours of the window. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, window, backdrop, written like "#0aaffb" or "rgba(10, 12, 18, 0.72)"
Config.Look = {
    scale = 1.0,
    colors = {
        accent = "#0aaffb",
    },
}
