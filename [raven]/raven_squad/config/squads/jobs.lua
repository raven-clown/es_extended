Config.Squads = Config.Squads or {}

--@ Config.Squads.<name> = {
--@     label = "[PD]",          stands in front of the name on the map
--@     name = true,             false shows only the label
--@     members = rule,          who is on the squad by themselves. Left out: only players a script adds
--@     viewers = rule,          who sees the squad without being on it
--@     seeEachOther = true,     false shows the squad only to viewers
--@     priority = 0,            for a player on two squads the blip of the higher one shows
--@     update = 1000,           ms, Config.Update when left out
--@     blip = { ... },          fields that differ from Config.Blip
--@     dead = { ... },          fields that differ from Config.Dead
--@ }
--@
--@ A rule is true (everyone with a character) or a table:
--@     jobs = { "mechanic", police = 2 }     one of these jobs, police from grade 2 up
--@     groups = { "admin" }                  or one of these groups
--@     squads = { "police" }                 or a member of these squads. Only for viewers
--@     duty = true                           and on duty. A job without duty always is

Config.Squads.police = {
    label = "[PD]",
    name = true,
    members = { jobs = { police = 0 }, duty = true },
    viewers = false,
    seeEachOther = true,
    priority = 0,
    update = 1000,
    blip = { color = 38, heading = "cone" },
    dead = { show = true },
}

Config.Squads.ambulance = {
    label = "[EMS]",
    name = true,
    members = { jobs = { ambulance = 0 }, duty = true },
    --@ Example: the police sees the medics too
    --@ viewers = { squads = { "police" } },
    viewers = false,
    seeEachOther = true,
    priority = 0,
    update = 1000,
    blip = { color = 1 },
    dead = { show = true, color = 40 },
}

--@ Config.Squads.mechanic = {
--@     label = "[MEC]",
--@     members = { jobs = { mechanic = 0 }, duty = true },
--@     blip = { color = 47 },
--@     dead = { show = false },
--@ }
