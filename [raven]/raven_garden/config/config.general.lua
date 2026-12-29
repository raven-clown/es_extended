Config = {}

--@ What can be done is in config.features.lua, what grows in config.plants.lua, the can, water and fertiliser in config.tools.lua, places in
--@ config.zones.lua and the plate at a plant in config.look.lua

--@ Keys while you stand at a plant or at a place with water. A player can change them in the settings of the game
Config.Keys = {
    --@ The next thing there is to do: harvest, or water it, or fill the can at a place with water
    use = { command = "gardenuse", key = "E" },
    --@ Fertiliser, while the plant can still take it and you have some
    feed = { command = "gardenfeed", key = "G" },
    --@ Stops what you are doing
    stop = { command = "gardenstop", key = "X" },
}

--@ All of them are measured by the server
Config.Limits = {
    --@ Plants of one person at the same time. Config.Vip and Config.Levels add to it
    person = 5,
    --@ Metres between two plants, whoever they belong to. A field in config.zones.lua can have its own
    spacing = 1.0,
    --@ So many plants within so many metres, so that nobody fills one place until it stutters
    areaRadius = 25.0,
    areaMost = 80,
    --@ How far a plant or a spot may be away, and what is added for players who move while the server hears of it
    reach = 2.0,
    room = 1.5,
    --@ How much higher or lower than the player a spot may be
    height = 2.5,
    --@ Somebody who asks for something further away than this is reported to the anti-cheat of the core as "garden". 0 reports nobody
    report = 40.0,
}

--@ Who carries the item has more plants. How often they can water is Config.Can.vip
Config.Vip = {
    item = "card_vip",
    plants = 2,
}

--@ Levels of raven_alljob, features.levels. A harvest gives the xp of its plant. track is the id of a job or a track there, and the garden
--@ shares that level: "rice" is the farming job it comes with. A track exists there only while a job uses it, so a name that no job has
--@ counts nothing
Config.Levels = {
    track = "rice",
    --@ From this level on: plants more than Config.Limits.person, and the harvest times yield
    steps = {
        { level = 5, plants = 0, yield = 1.05 },
        { level = 10, plants = 1, yield = 1.1 },
        { level = 20, plants = 2, yield = 1.2 },
        { level = 30, plants = 3, yield = 1.3 },
    },
}

--@ What the player does meanwhile. time is in ms and the server measures it.
--@ anim = { dict, clip, flag }, scenario = "NAME" or prop = { model, bone, pos, rot }, all of them can be left out
Config.Work = {
    plant = { time = 4000, scenario = "WORLD_HUMAN_GARDENER_PLANT" },
    water = {
        time = 3500,
        anim = { dict = "weapon@w_sp_jerrycan", clip = "fire", flag = 49 },
        prop = { model = "prop_wateringcan", bone = 28422, pos = vector3(0.4, 0.1, 0.0), rot = vector3(90.0, 180.0, 0.0) },
    },
    feed = { time = 3000, anim = { dict = "amb@medic@standing@kneel@base", clip = "base", flag = 1 } },
    harvest = { time = 5000, scenario = "WORLD_HUMAN_GARDENER_PLANT" },
    refill = { time = 5000, anim = { dict = "amb@medic@standing@kneel@base", clip = "base", flag = 1 } },
}

--@ Plants are drawn by each player for themself, nothing of them is an entity of the server
Config.Draw = {
    --@ Metres. The server sends the plants of an area a little larger than this
    distance = 50.0,
    --@ The closest ones, never more
    most = 60,
    --@ New ones in one go, every half second
    each = 4,
    --@ How close you stand to a plant for its plate to show
    plate = 2.2,
}

--@ Everything that changed is written together. Seeds, fertiliser and harvests are written down before they move, so a crash neither
--@ loses nor doubles them
Config.Save = {
    --@ Seconds between two writes of water and growth, and so many plants in one command
    every = 15,
    batch = 100,
    --@ Seconds until a seed or a harvest that was handed over is looked at again and closed
    settle = 30,
}

--@ How often a client may ask the server: so many at once, and one more every refill ms
Config.RateLimit = { burst = 6, refill = 400 }

--@ /garden look, look [player id], remove, remove [metres], restore, restore [metres], for staff in the game. features.staff
Config.Staff = {
    command = "garden",
    --@ The most metres of remove and restore
    most = 100.0,
    --@ Days a plant that staff removed can be restored
    keep = 7,
    --@ permission is one of raven_admin while it runs, for example a new one you add to a role there. groups count without raven_admin
    rights = {
        look = { permission = "world", groups = { "admin", "superadmin" } },
        remove = { permission = "world", groups = { "admin", "superadmin" } },
        restore = { permission = "world", groups = { "admin", "superadmin" } },
    },
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 4000 },
    -- watered = false,
}

--@ The category of raven_logs, or the name in Config.DiscordLogs of the core without raven_logs. "" turns the logs off
Config.LogCategory = "garden"

--@ Turn one kind of log off with false, or give it a color for the Discord logs of the core
Config.Logs = {
    -- ["Planted"] = false,
    -- ["Fertilised"] = false,
    -- ["Harvested"] = false,
}
