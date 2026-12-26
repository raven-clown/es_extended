Config = Config or {}

--@ How the window opens. command = "" turns the command off. key can be changed by every player in the settings of the game, "" has none
Config.Open = {
    command = "battle",
    key = "",
    --@ Places that open it as well. ped, object, marker, title and blip are like in raven_vault
    points = {
        -- { coords = vector3(-267.6, -957.5, 31.2), radius = 1.5, ped = { model = "s_m_y_blackops_01", heading = 200.0 } },
    },
}

--@ Who creates rooms and looks after them. One of these is enough
Config.Council = {
    --@ [job] = the lowest grade
    jobs = { council = 0 },
    --@ groups of the framework
    groups = {},
    --@ Admins of the framework
    admin = true,
    --@ true: somebody of a gang that fights may pause and cancel that match as well, and change what it is worth
    ownGang = false,
}

--@ The gangs of raven_gangsystem that can fight. kinds are its types, whoever is in none of them counts as without a gang
Config.Gangs = {
    kinds = { "gang", "family", "mc", "lady" },
}

--@ Every match has a world of its own. The first number and how many can run at the same time
Config.Worlds = { first = 7100, most = 20 }

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = { burst = 8, refill = 300 }

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Battleworld" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
}

--@ Days a match is kept. What each player did in all of them stays. false keeps everything
Config.Keep = { days = false }

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "battleworld"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Room"] = "blue",
    ["Challenge"] = "blue",
    ["Schedule"] = "blue",
    ["Schedule missed"] = "orange",
    ["Kit weapon gone"] = "orange",
    ["Match started"] = "blue",
    ["Match over"] = "green",
    ["Prize"] = "green",
    ["Match cancelled"] = "yellow",
    ["Match paused"] = "yellow",
    ["Match corrected"] = "orange",
    ["Council mode"] = "blue",
    ["Report"] = "blue",
    ["Report waits"] = "orange",
    ["Weapon put away"] = false,
}
