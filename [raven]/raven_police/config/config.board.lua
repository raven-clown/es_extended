--@ The board of cases: what was reported, who goes there and how it ended

Config.Board = {
    --@ Opens the window. Players can change the key in the settings of the game
    command = "cases",
    key = "F5",

    open = 5,           --@ minutes until a case that nobody takes is gone
    taken = 30,         --@ minutes until a case is closed by itself after somebody took it
    officers = 6,       --@ officers for one case at most
    most = 60,          --@ open cases at once, more are not accepted

    --@ The same kind again this close and this soon is the same case, Features.board.merge
    merge = { meters = 60, seconds = 60 },

    --@ Meters to the place at which an officer has arrived. Only whoever was there gets the case counted for the pay of raven_agency
    arrive = 80,
    --@ The same person reports again and the same officer closes it: it does not count again for so many minutes
    again = 10,
    --@ What can be chosen when a case is closed, and whether it counts. Leave one out and it can not be chosen
    results = {
        caught = true,      --@ caught
        fined = true,       --@ fined and let go
        nobody = true,      --@ nobody found
        ["false"] = false,  --@ false report
    },

    every = 2,          --@ seconds between two updates of the officers on the map, only for those who have it open
    latest = 5,         --@ closed cases below the open ones, 0 to 10

    --@ A picture for the map instead of the drawn one: an address the page can load, and the coordinates of its edges
    --@ picture = { url = "https://example.com/map.webp", west = -5660, east = 6700, north = 8400, south = -4060 },
    picture = false,
}

--@ The small cards for new cases, Features.board.cards. Every player can turn off kinds for themselves in the window
Config.Alerts = {
    seconds = 20,       --@ how long a card stays
    most = 4,           --@ cards at once, the oldest goes first
    --@ Held together with the number on the card to take the case. Players can change this key in the settings of the game
    hold = "LMENU",
    side = "right",     --@ "left" or "right"
    top = 8,            --@ percent of the screen above them
    sound = true,       --@ see NewCase in config.functions.client.lua
}

--@ What can be reported. id is the name for addCase and is saved with the case, so only change it when nothing old should be found under it.
--@   label    what everybody reads. A script can give a case a title of its own
--@   blur     meters the pin can be away from the real place
--@   again    seconds until the same person can report this kind again
--@   service  calls of raven_phone to this service become a case of this kind
Config.Kinds = {
    { id = "call", label = "Emergency call", blur = 0, again = 60, service = "police" },
    { id = "rob", label = "Robbery", blur = 25 },
    --@ raven_stealjobs moves the place by itself, see alert.blur there
    { id = "steal", label = "Theft", blur = 0 },
    { id = "other", label = "Report", blur = 0 },
}

Config.History = {
    days = 90,          --@ days a case is kept. 0 keeps all of them
    page = 40,          --@ cases loaded at once, 20 to 100
}
