--@ Community service: somebody collects rubbish at a place of config.places.lua until nothing is left. The server picks each spot, looks at
--@ the distance, keeps the time and counts. Leaving the game, a crash and a restart change nothing

Config.Service = {
    --@ Tasks at once, and the number the menu starts with. Nobody has more than most left, 1000 is the highest it can be
    least = 1,
    most = 100,
    usual = 20,
    --@ Letters of the reason. It is always needed
    reason = { least = 3, most = 80 },
    --@ Meters, the list of who stands close and giving it to them
    near = 10.0,
    --@ Somebody who is down gets none from the menu
    down = false,
}

Config.Work = {
    --@ The key at the rubbish. Players can change it in the settings of the game
    key = "E",
    --@ Seconds for each task, 1 to 120
    seconds = 5,
    --@ Meters to the rubbish
    reach = 1.8,
    --@ Meters further the server still accepts, for lag
    slack = 1.5,
    --@ Meters between two tasks at least, as far as the place has spots that far apart
    apart = 15.0,
    --@ Meters a second nobody is faster than on foot. Whoever is at the next spot sooner than that does not get it counted. Raise it
    --@ when something on your server makes people run faster
    fastest = 10.0,
    --@ Seconds after which a spot nobody could finish is another one, so a place that can not be reached holds nobody up. false never
    another = 120,
    --@ What the player does: { dict, clip, flag } or { scenario = "..." }
    anim = { scenario = "WORLD_HUMAN_GARDENER_PLANT" },
    --@ The rubbish, one of them each time
    props = { "prop_rub_binbag_01", "prop_rub_binbag_03", "prop_rub_binbag_04" },
    --@ The arrow over it and how far away it is seen
    marker = { sprite = 2, size = 0.3, height = 1.1, color = { 10, 175, 251, 190 }, distance = 60.0 },
    blip = { sprite = 1, color = 3, scale = 0.8 },
}

Config.Watch = {
    --@ Seconds between two looks of the server at whoever has community service, 1 to 30. Without them nothing runs
    every = 2,
    --@ Seconds after joining until somebody outside is brought back
    join = 20,
    --@ Seconds somebody has to arrive before they are looked at again
    settle = 8,
    --@ Outside so many times without staying for a minute in between is written down by the anti-cheat of the core, and again after as many
    --@ more. From then on it does not look away any more while they are brought back
    strikes = 6,
}

--@ Controls that do nothing during community service, by the names of Features.peace. https://docs.fivem.net/docs/game-references/controls/
Config.Controls = {
    car = { 23, 75 },
    fight = { 24, 25, 37, 44, 45, 47, 58, 68, 69, 70, 91, 92, 114, 140, 141, 142, 143, 257, 263, 264, 331 },
}
