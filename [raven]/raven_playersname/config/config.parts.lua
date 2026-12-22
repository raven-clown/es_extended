--@ The parts of a label. Rules are explained at the top of config.general.lua
--@   see       who sees this part
--@   of        whose part shows
--@   own       true shows a player this part over their own head too, even when see does not let them (needs Config.Self)
--@   distance  shows only this close, in meters. Without it Config.Distance counts
--@ Examples:
--@   only staff sees the ping:                     ping = { see = Config.Staff, of = true }
--@   only medics from grade 1 and staff see health: health = { see = { groups = { "admin" }, jobs = { ambulance = 1 } }, of = true }
--@   nobody sees the health of staff:              health = { see = true, of = { except = Config.Staff } }
--@   colleagues see each other's job:              job = { see = { sameJob = true }, of = true }
Config.Parts = {
    --@ The number of the player on the server
    id = { see = true, of = true },
    name = { see = true, of = true },
    job = { see = Config.Staff, of = true },
    ping = { see = true, of = true },
    --@ below = 100 shows it only for players who are hurt
    health = { see = true, of = true, below = false },
    --@ hideEmpty = true leaves the bar out for players without armor
    armor = { see = true, of = true, hideEmpty = true },
    --@ The mark and the color of a player who is talking
    talking = { see = true, of = true },
    tag = { see = true, of = true },
}

--@ The lines of a label and the order of the parts in them, two lines at most.
--@ Health and armor are bars and have their place in config.look.lua
Config.Lines = {
    { "id", "name", "ping" },
    { "tag", "job" },
}
