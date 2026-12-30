--@ Where players can go. Each zone is a tab in the window, each destination a card

--@ A zone:
--@   name      letters, numbers and _, for config.points.lua and the exports
--@   label     what the tab says
--@   enable    false takes it away with everything in it

--@ A destination:
--@   name      letters, numbers and _, every destination needs its own
--@   label     its name in the window
--@   text      a line below it
--@   image     a picture, see Config.Images, or a link or nui://... of your own
--@   scene     what is drawn without a picture: "city", "beach", "harbor", "mountain", "airport", "desert", "arena" or "house"
--@   to        vector4(x, y, z, heading), or a list of them. Several are used in turn, so not everybody lands on one spot
--@   cars      the same for vehicles that come along, to when left out
--@   enable    false takes it away
--@
--@   price     what it costs. account = "bank" for only this account
--@   wait      seconds until the same character can go there again
--@   countdown seconds before it goes, instead of the ones in config.features.lua. 0 goes at once
--@   open      { from = "20:00", to = "23:00", days = { "fri", "sat" } } or a list of them, in the time of the server. Always without it
--@   vehicle   "with": the vehicle comes along with everybody in it, only its driver can go. "leave": it stays behind.
--@             Without it nobody can go from inside a vehicle
--@   dimension a name of config/dimensions.lua in raven_core. Without it players stay in the one they are in.
--@             room = "own" gives everybody a room of their own when the dimension has rooms, room = "event_1" one for all
--@
--@ Who can go there. Without any of these everybody can
--@   jobs      { police = 0 } from this grade up, { police = { 2, 4 } } only these grades, { police = true } everyone there
--@   duty      true: only on duty
--@   gangs     { "LSV", 12 } only these gangs, by their tag or number
--@   types     { "gang", "family" } only gangs of these types. With gangs and types one of them is enough
--@   level     { mining = 5 } a level of raven_alljob, for another script see config.state.server.lua
--@   item      "ticket", or { name = "ticket", count = 1, take = true }. take uses it up
--@   hidden    true: whoever can not go there because of these does not see it. Otherwise the card says why

Config.Zones = {
    {
        name = "city",
        label = "City",
        list = {
            {
                name = "square",
                label = "Legion Square",
                text = "The middle of the city",
                scene = "city",
                to = { vector4(195.2, -933.8, 30.7, 144.0), vector4(201.9, -929.4, 30.7, 150.0), vector4(188.3, -938.1, 30.7, 138.0) },
                price = 100,
                wait = 60,
            },
            {
                name = "hospital",
                label = "Pillbox hospital",
                text = "By the main entrance",
                scene = "house",
                to = { vector4(298.6, -584.5, 43.3, 72.0), vector4(296.9, -579.8, 43.2, 72.0) },
                price = 50,
                wait = 60,
            },
            {
                name = "airport",
                label = "Airport",
                text = "Arrivals, by the taxis",
                scene = "airport",
                to = { vector4(-1037.6, -2737.6, 20.2, 330.0), vector4(-1033.0, -2735.0, 20.2, 330.0) },
                price = 250,
                wait = 120,
            },
            {
                name = "arena",
                label = "Arena",
                text = "Open in the evening",
                scene = "arena",
                to = { vector4(-248.5, -2028.9, 29.9, 230.0), vector4(-251.6, -2032.6, 29.9, 230.0) },
                price = 200,
                wait = 120,
                open = { from = "18:00", to = "02:00" },
            },
        },
    },
    {
        name = "coast",
        label = "Coast",
        list = {
            {
                name = "beach",
                label = "Vespucci beach",
                text = "Sand, sun and the pier",
                scene = "beach",
                to = { vector4(-1223.8, -1491.2, 4.4, 125.0), vector4(-1220.1, -1496.7, 4.4, 125.0) },
                price = 150,
                wait = 60,
            },
            {
                name = "harbor",
                label = "Harbor",
                text = "Between ships and cranes",
                scene = "harbor",
                to = vector4(816.4, -2982.6, 6.0, 90.0),
                price = 150,
                wait = 60,
            },
        },
    },
    {
        name = "north",
        label = "North",
        list = {
            {
                name = "sandy",
                label = "Sandy Shores",
                text = "Dust and wide roads",
                scene = "desert",
                to = vector4(1848.6, 3683.7, 34.3, 210.0),
                cars = vector4(1861.0, 3672.0, 33.8, 210.0),
                price = 400,
                wait = 180,
                vehicle = "with",
            },
            {
                name = "paleto",
                label = "Paleto Bay",
                text = "Between forest and sea",
                scene = "mountain",
                to = vector4(-440.6, 6019.4, 31.5, 315.0),
                cars = vector4(-434.0, 6028.0, 31.3, 315.0),
                price = 600,
                wait = 180,
                vehicle = "with",
            },
        },
    },
}
