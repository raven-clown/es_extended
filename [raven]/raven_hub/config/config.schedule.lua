--@ Events that come back. All times are the clock of the server. This list only shows them, the script an event belongs to starts it
--@   label, text    what players read
--@   icon           see config.buttons.lua
--@   times          when a round begins, up to eight of them: { "18:00", "21:00" }
--@   days           { "mon", "tue", "wed", "thu", "fri", "sat", "sun" }, every day when it is left out
--@   before         minutes before a round the button to join opens, 10 when it is left out
--@   lasts          minutes a round goes on, the button stays open until then, 30 when it is left out
--@   jobs           only shown to these jobs: { police = 0 }
--@   and what the button does, the same as for a button in config.buttons.lua: an export, an event, a command or a waypoint. The script
--@   behind it checks whether somebody can still join. An event without any of it only shows its times
--@ With resource an event is only shown while that one runs
Config.Schedule = {
    { label = "Street race", text = "Meet at the start, any car", icon = "flag", times = { "18:00", "20:00", "22:00" }, waypoint = vector3(-1041.0, -2745.0, 21.4) },
    { label = "Night market", text = "Traders come to the old harbour", icon = "cart", times = { "19:30" }, days = { "fri", "sat" }, lasts = 90, waypoint = vector3(1207.0, -3113.0, 5.5) },
}

--@ Matches that are planned in raven_battleworld, one card for each mode. Nothing has to be set for them
Config.Battles = {
    --@ How many rounds of each mode are shown, eight fit
    most = 8,
    --@ What the button opens
    join = { resource = "raven_battleworld", export = "open", args = { "schedule" } },
    modes = {
        gangs = { label = "Gang battle", text = "Two gangs, one arena", icon = "swords" },
        citizens = { label = "Citizens against each other", text = "Two sides without gangs", icon = "users" },
        open = { label = "Open battle", text = "Everybody can come", icon = "trophy" },
    },
}
