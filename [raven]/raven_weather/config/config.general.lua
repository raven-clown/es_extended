Config = Config or {}

--@ The raven and the versions in the server console when raven_core is not on the server. With raven_core its config/console.lua decides
--@   Mark       the small raven in front of the start report. Scripts that start together share one report, it is there while one of them has it on
--@   Updates    whether a newer version of this script is out, one question to the release page for all of them. Nothing is downloaded
--@ false instead of the table leaves this script out of the report
Config.StartReport = { Mark = true, Updates = true }

--@ Weather when nothing has been saved yet
Config.Weather = "EXTRASUNNY"

--@ Weather types the server accepts
Config.Types = { "EXTRASUNNY", "CLEAR", "NEUTRAL", "SMOG", "FOGGY", "OVERCAST", "CLOUDS", "CLEARING", "RAIN", "THUNDER", "SNOW", "BLIZZARD", "SNOWLIGHT", "XMAS", "HALLOWEEN" }

--@ Seconds a weather change takes to blend in on every client
Config.Blend = 15

--@ Game clock. Times of day are minutes after midnight (360 = 06:00)
--@ DayMs and NightMs are real milliseconds per game minute (the game's own speed is 2000)
Config.Clock = {
    Hour = 12,
    Minute = 0,
    DayStart = 360,
    NightStart = 1080,
    DayMs = 5000,
    NightMs = 1000,
    Freeze = false,
}

--@ Blackout when nothing has been saved yet
Config.Blackout = false

--@ Automatic weather cycle on the server. Each weather stays for a random number of minutes
--@ between the two values, then the next one is drawn from its weights
--@ A weather missing from Weathers uses Default
Config.Cycle = {
    Enabled = false,
    Default = { minutes = { 30, 60 }, next = { EXTRASUNNY = 1 } },
    Weathers = {
        EXTRASUNNY = { minutes = { 120, 180 }, next = { EXTRASUNNY = 6, CLEAR = 2, CLOUDS = 2 } },
        CLEAR = { minutes = { 30, 60 }, next = { EXTRASUNNY = 5, CLOUDS = 3, OVERCAST = 1 } },
        CLOUDS = { minutes = { 20, 40 }, next = { EXTRASUNNY = 3, CLEAR = 2, OVERCAST = 2 } },
        OVERCAST = { minutes = { 15, 30 }, next = { CLOUDS = 3, RAIN = 2, CLEARING = 1 } },
        RAIN = { minutes = { 5, 10 }, next = { CLEARING = 3, THUNDER = 1 } },
        THUNDER = { minutes = { 5, 8 }, next = { RAIN = 2, CLEARING = 2 } },
        CLEARING = { minutes = { 10, 20 }, next = { CLEAR = 3, EXTRASUNNY = 3 } },
        XMAS = { minutes = 3, next = { EXTRASUNNY = 1 } },
    },
}

--@ The weather of a real place. It rains in the game while it rains there. The cycle waits as long as this is on
--@ The data comes from Open-Meteo.com, free without a key when a server does not earn money with it. Only the coordinates are sent
--@ The clock of the game is not changed by this
Config.Real = {
    Enabled = true,
    Latitude = 34.0522,
    Longitude = -118.2437,
    --@ Minutes between two questions, and how many hours ahead (24 to 168)
    Minutes = 10,
    Hours = 168,
    --@ Minutes a weather set by staff or another script stays before the real one is back
    Hold = 60,
    Url = "https://api.open-meteo.com/v1/forecast",
    --@ Weather codes of the service. XMAS is the only weather of the game with snow on the ground
    Codes = {
        [0] = "EXTRASUNNY", [1] = "CLEAR", [2] = "CLOUDS", [3] = "OVERCAST",
        [45] = "FOGGY", [48] = "FOGGY",
        [51] = "CLEARING", [53] = "CLEARING", [55] = "RAIN", [56] = "RAIN", [57] = "RAIN",
        [61] = "RAIN", [63] = "RAIN", [65] = "RAIN", [66] = "RAIN", [67] = "RAIN", [80] = "RAIN", [81] = "RAIN", [82] = "RAIN",
        [71] = "SNOWLIGHT", [77] = "SNOWLIGHT", [85] = "SNOWLIGHT", [73] = "XMAS", [75] = "XMAS", [86] = "XMAS",
        [95] = "THUNDER", [96] = "THUNDER", [99] = "THUNDER",
    },
}

--@ Areas that always show one time, for example interiors or event maps far from the city
--@ coords and radius in metres, hour and minute shown inside
Config.FixedTime = {
    { coords = vector3(3476.32, -1625.24, 649.18), radius = 300.0, hour = 12, minute = 0 },
    { coords = vector3(-3982.07, 2592.11, 5.00), radius = 200.0, hour = 12, minute = 0 },
    { coords = vector3(-3967.56, 7582.74, 5.01), radius = 200.0, hour = 12, minute = 0 },
    { coords = vector3(-8787.00, -8039.15, 2189.29), radius = 200.0, hour = 12, minute = 0 },
}

--@ A player may pick a weather for their own screen only. Empty command turns it off
--@ /myweather XMAS, /myweather off
Config.Personal = {
    Command = "myweather",
    Allowed = { "EXTRASUNNY", "XMAS", "SNOW" },
}

--@ Admin commands. A player needs the ACE below, the server console always may
--@ weather <type>, time <hour> [minute], freezetime [on|off], blackout [on|off], weathercycle [on|off]
Config.Ace = "raven_weather.admin"
Config.Commands = {
    weather = "weather",
    time = "time",
    freeze = "freezetime",
    blackout = "blackout",
    cycle = "weathercycle",
}

--@ raven_logs category for admin changes
Config.LogCategory = "admin"
