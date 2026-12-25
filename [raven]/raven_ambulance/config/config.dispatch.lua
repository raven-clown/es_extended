--@ The window of the medics: the cases on a map, who goes to which, what happened before, and the blacklist. Each part has its switch in
--@ config.features.lua

Config.Dispatch = {
    --@ Opens the window. Players can change the key in the settings of the game
    command = "dispatch",
    key = "F5",

    --@ Who in the queue is asked for a case:
    --@   turn      whoever is free the longest
    --@   nearest   whoever is closest to the case
    --@   zone      whoever looks after the zone of the case, somebody else only when nobody of them is free
    --@   manual    nobody is asked, everybody sees the cases and takes one
    pick = "turn",
    answer = 15,        --@ seconds to answer, then the next one is asked and this one goes to the end
    again = 30,         --@ seconds until the same medic is asked for the same case again
    --@ true puts every medic who comes on duty into the queue
    join = false,
    --@ Taking a case out of the list without being asked. false leaves that to the queue and to leaders. A case somebody is being asked for
    --@ can never be taken by somebody else
    list = true,

    --@ A medic on the way who does not move for this long loses the case to the next one, seconds
    stall = 180,
    still = 10,         --@ meters that count as moving
    arrive = 15,        --@ meters to the patient at which the medic has arrived
    --@ People who are down this close to each other are one job, meters. 0 makes a job of each
    near = 50,
    most = 4,           --@ medics for one job at most

    --@ The lowest grade that sends other medics to a case and turns the queue on and off
    lead = 2,
    every = 2,          --@ seconds between two updates of the map, only for those who have it open

    --@ While a medic is asked or on the way
    keys = { take = "E", pass = "Q", more = "H" },
    --@ Where the cards for that are on the screen: "left" or "right", and percent from the top
    place = { side = "left", top = 34 },

    --@ A picture for the map instead of the drawn one: an address the page can load, and the coordinates of its edges
    --@ picture = { url = "https://example.com/map.webp", west = -5660, east = 6700, north = 8400, south = -4060 },
    picture = false,
}

--@ Parts of the map with their own price for a revive, also of a group, Features.zones. The first one that fits counts, one without areas is everywhere else.
--@ areas are rectangles { west, south, east, north }. Only change an id when nothing old should be found under it
Config.Zones = {
    { id = "hard", label = "Hard to reach", price = 3500, areas = { { -2900, 3400, -650, 5300 }, { 50, 5050, 1350, 5950 } } },
    { id = "city", label = "In the city", price = 1500, areas = { { -2300, -3700, 1500, 480 } } },
    { id = "north", label = "Up north", price = 2500, areas = { { -1100, 5950, 1700, 7600 } } },
    { id = "outside", label = "Outside the city", price = 2000 },
}

--@ Looking up old cases, Features.history
Config.History = {
    page = 40,          --@ cases loaded at once, 20 to 100
}

--@ What medics did, Features.stats
Config.Stats = {
    --@ Minutes in one place after which the time on duty stops counting. 0 always counts
    idle = 10,
}

--@ Patients the medics are warned of, Features.blacklist. It only shows a mark
Config.Blacklist = {
    edit = 2,           --@ the lowest grade that adds and removes somebody
}

--@ Somebody who calls medics and gives up while one is on the way, again and again, Features.calm
Config.Calm = {
    count = 3,          --@ that often
    within = 60,        --@ in so many minutes
    pause = 30,         --@ can not call for so many minutes
}
