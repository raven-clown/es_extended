Config.Squads = Config.Squads or {}

--@ Squads for scripts: gangs, events, two teams that play against each other. Nobody is on them until a script says so:
--@     exports.raven_squad:addMember("team", playerId)
--@     exports.raven_squad:createSquad("arena_red", { like = "team", label = "[RED]", color = 1 })

Config.Squads.team = {
    label = "[TEAM]",
    name = true,
    priority = 1,
    update = 1000,
    blip = { color = 2 },
    dead = { show = true },
}

--@ raven_gangsystem makes one like this for every gang with members on the server, with the tag and the color of the gang
Config.Squads.gang = {
    label = "[GANG]",
    name = true,
    priority = 1,
    update = 2000,
    blip = {},
    dead = { show = true },
}
