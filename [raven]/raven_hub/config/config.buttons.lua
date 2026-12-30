--@ The pages with buttons. Each button opens something of another script, and is not there while that script is not running.
--@ Other scripts add their own with exports.raven_hub:addButton(), see README.md
--@
--@ A page:
--@   name       of the page, addButton uses it
--@   label      on its tab
--@   buttons    in the order they are shown
--@
--@ A button:
--@   name       of the button, once in the whole list and without a ":"
--@   label      what players read
--@   text       a second line, can be left out
--@   icon       home, bell, send, alert, gear, shield, cross, scales, briefcase, phone, id, globe, gift, bag, cart, coin, bill, car,
--@              swords, flag, trophy, users, star, book, map, pin, calendar, wrench or spark
--@   jobs       only shown to these jobs: { police = 0 } from grade 0. The script behind it checks on its own whether they may
--@
--@ What it does, one of these:
--@   resource, export, args    calls an export on the client: { resource = "my_shop", export = "open", args = { "main" } }
--@   event, args               a client event. With resource it only shows while that one runs
--@   command                   a command as if the player had typed it, with resource the same way
--@   waypoint                  sets the mark on the map: vector3(0.0, 0.0, 0.0)
--@   page                      "home", "news", "report", "settings" or the name of a page of this list. Not shown while the
--@                             player does not have that page
Config.Categories = {
    {
        name = "gangs", label = "Gangs", buttons = {
            { name = "gang", label = "Your gang", text = "Members, ranks and the vault", icon = "users", resource = "raven_gangsystem", export = "open" },
            { name = "battle", label = "Battles", text = "Rooms to join and to create", icon = "swords", resource = "raven_battleworld", export = "open", args = { "rooms" } },
            { name = "ranking", label = "Ranking", text = "The best gangs and players", icon = "trophy", resource = "raven_battleworld", export = "open", args = { "ranking" } },
        },
    },
    {
        name = "shops", label = "Shops", buttons = {
            { name = "gameshop", label = "City shop", text = "Packages for your points", icon = "bag", resource = "raven_gameshop", export = "openStore" },
            { name = "prices", label = "Prices", text = "What things are worth today", icon = "coin", resource = "raven_economy", command = "economy" },
            { name = "bills", label = "Bills", text = "What you still have to pay", icon = "bill", resource = "raven_billing", export = "open" },
        },
    },
    {
        name = "work", label = "Work", buttons = {
            { name = "jobs", label = "Job board", text = "Jobs for everybody", icon = "briefcase", resource = "raven_alljob", export = "openBoard" },
            { name = "agency", label = "Your service", text = "Duty, people and vehicles", icon = "id", resource = "raven_agency", export = "open", jobs = { police = 0, ambulance = 0, council = 0 } },
            { name = "police", label = "Police board", text = "People, warrants and calls", icon = "shield", resource = "raven_police", export = "openBoard", jobs = { police = 0 } },
            { name = "medics", label = "Dispatch", text = "Who needs help", icon = "cross", resource = "raven_ambulance", export = "openDispatch", jobs = { ambulance = 0 } },
        },
    },
    {
        name = "you", label = "You", buttons = {
            { name = "rewards", label = "Rewards", text = "The calendar and your days in a row", icon = "gift", resource = "raven_rewards", export = "open" },
            { name = "phone", label = "Phone", text = "Messages, calls and the bank", icon = "phone", resource = "raven_phone", export = "open" },
        },
    },
}

--@ The round buttons beside the window, in this order. home, news, travel, report and settings are the ones of the hub, each with its
--@ switch in config.features.lua. A button like the ones above can stand between them
Config.Rail = { "home", "news", "travel", "report", "settings" }

--@ What players set on the page Settings. A line with a script that is not running is not shown, and without any line the page is gone
--@   choices    get and set are exports of the resource on the client: get returns the value that is chosen now, set gets the new one
--@              and answers false when it can not be changed
--@   without choices it is a button like the ones above, icon and action included
--@   jobs       as for a button, with choices as well
Config.Settings = {
    {
        name = "hud", label = "Speedometer", text = "Where the numbers of your vehicle stand", icon = "car", resource = "raven_hud", get = "getMode", set = "setMode",
        choices = { { value = "corner", label = "Corner" }, { value = "middle", label = "Middle" } },
    },
    { name = "phone", label = "Phone", text = "Sounds, picture and size of your phone", icon = "phone", resource = "raven_phone", export = "openApp", args = { "settings" } },
}
