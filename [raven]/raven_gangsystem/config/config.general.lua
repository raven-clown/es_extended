Config = Config or {}

--@ What the gang system can do. false: it is gone from the window, the server refuses it and nothing of it keeps running.
--@ A type in config/types and a tier in it can turn off more with features = { ... }, never turn on what is off here
Config.Features = {
    --@ The whole window. Without it other scripts still use the exports
    window = true,
    --@ The list of all gangs, for everybody
    board = true,
    --@ The page of the council, see config.council.lua
    council = true,
    --@ Players found a gang themselves, see Config.Create
    create = false,
    --@ The leader can disband. The council always can
    disband = true,

    invite = true,
    --@ Members with the right take others out. The council still can
    kick = true,
    leave = true,
    --@ Moving members up and down, and making somebody else the leader. The council still can
    promote = true,
    --@ The leader changes names and rights of the ranks in the game
    ranks = true,
    --@ Reserves: members with a limit and rights of their own
    reserve = true,
    --@ Days before somebody who left can join again
    wait = true,

    --@ A text on the page of the gang
    notice = true,
    --@ Who came, left and changed what
    history = true,
    --@ The gangs a player was in before
    profile = true,
    --@ When a member was here last
    seen = true,

    --@ Protected until a date, and marks such as a blacklist
    protect = true,
    marks = true,

    --@ Fights two gangs agree on, with points and an end. See config.story.lua
    story = true,
    --@ Won and lost stories on the page of a gang and on the board
    winrate = true,
    --@ A bar on the screen when a story starts, has new points or ends
    banner = true,
    --@ What the gangs play for, written into the contract
    stake = true,

    --@ Points and a board for every type, by month and all together. See config.ranking.lua
    ranking = true,
    --@ Everybody reads which gang got or lost how many points, when and why
    rankLog = true,
    --@ A board of its own for citizens, one by one. Whoever is in a gang is not on it
    rankPeople = true,
    --@ What the best gangs of a month win. It hands out things, so look at Config.Prizes before you turn it on
    prizes = false,

    --@ Vehicles of the gang, with raven_garage. See config.garage.lua
    cars = true,
    --@ Members lend a vehicle: it stays theirs and comes back whenever they want, or when they leave
    carLend = true,
    --@ Members give a vehicle to the gang for good
    carGive = true,
    --@ Who may take a vehicle, set for each one
    carRules = true,
    --@ Vehicles that nobody takes out of the gang, only an admin unlocks them
    carLock = true,
    --@ Who took a vehicle, stored it and so on
    carHistory = true,

    --@ Vaults of the gang, with raven_vault. See config.vault.lua
    vault = true,
    --@ Who took what out and put what in
    vaultHistory = true,
    --@ How much a member takes out in a day, for each rank
    vaultLimit = false,
    --@ A button in the window opens a vault, wherever the player is. Without it only the places of raven_vault do
    vaultAnywhere = false,

    --@ Members see each other on the map, with raven_squad. See config.together.lua
    map = true,
    --@ A radio channel for every gang, with raven_radiolist
    radio = true,
    --@ The tag above the head, with raven_playersname. It tells everybody who is in which gang
    names = false,

    --@ Rights for the account of the gang, with raven_banking
    bank = true,
    --@ A right to pay bills from it, with raven_billing
    bankBills = true,

    --@ These three hand out things, so look at the prices and amounts before you turn them on.
    --@ Tickets of the gang, from items members hand in and from other scripts. See config.shop.lua
    tickets = false,
    --@ A shop that takes tickets for items, money, weapons and vehicles. It needs tickets = true
    shop = false,
    --@ Members sign together and get things for the gang. See config.welfare.lua
    welfare = false,

    --@ Logos from html/logos, and from a link. Without them every gang has a badge of its tag, a shape and a colour
    logo = false,
    logoLink = false,
    --@ Gangs upload a PNG of their own. See config.logo.lua, and Config.LogoBy for who may do it
    logoUpload = false,
    --@ These three count for every new logo, wherever it is from. They do not count for the council.
    --@ A new logo costs money
    logoFee = false,
    --@ Days between two new logos
    logoWait = false,
    --@ The council looks at a new logo before others see it. It needs the right logo in config.council.lua
    logoAsk = false,

    --@ Items for members, and a job. See config/types
    cards = false,
    job = false,
}

--@ Opens the window. Players change the key in the FiveM key bindings. command = false registers none
Config.Open = { command = "gang", key = "K" }

--@ Places that open the window as well. page is "mine", "board", "rank", "story" or "council". ped, object, marker, title and blip are optional
Config.Places = {
    -- { coords = vector3(-544.5, -204.8, 38.2), radius = 2.0, page = "board", marker = { distance = 10.0 } },
}

--@ The key at a place
Config.Interact = { command = "gang_use", key = "E" }

Config.WhileDead = false

--@ red, green, blue, yellow, purple, orange, pink, white, black, gray, cyan, or a colour like "#0aaffb"
Config.Theme = "cyan"
--@ 1.0 is the normal size of the window
Config.Scale = 1.0
--@ Blurs the game behind the window
Config.Blur = true
--@ Sounds of the game for buttons and an invitation
Config.Sounds = true

--@ The columns of the member list
Config.Columns = { joined = true, seen = true, sex = false }

--@ A name with letters of any language, a tag with A to Z and 0 to 9: the map of the game has no other letters
Config.Name = { least = 2, most = 24 }
Config.Tag = { least = 2, most = 4 }
Config.NoticeLength = 200
Config.ReasonLength = 80

--@ Hours before the leader can change name, tag, colour or badge again. The council does not wait. With logoWait = true a logo has
--@ days of its own
Config.EditHours = 24

--@ Colours a gang can choose, and the shapes of its badge: shield, hex, diamond, disc, flag, cut
Config.Colors = { "#ce702e", "#d8a52c", "#5ca854", "#2c968c", "#3f78c8", "#7a62ce", "#c25594", "#8a92a0", "#c4443c", "#4a4f5c" }
Config.Shapes = { "shield", "hex", "diamond", "disc", "flag", "cut" }

--@ Files in web/public/logos, or html/logos of the built window, with their ending
Config.Logos = {}
--@ Who may set a logo: "council" alone, or "leader" for the members with the right to change name and badge as well
Config.LogoBy = "council"
--@ Hosts a logo may come from, for example "i.imgur.com". Every player who looks at the gang loads the picture from there, so the
--@ host sees their address. Empty allows none
Config.LogoHosts = {}

--@ Marks the council puts on a gang. color is "red", "accent" or "plain", who is "all" or "council"
Config.Marks = {
    blacklist = { label = "Blacklist", color = "red", who = "all" },
}

--@ One gang for each character, or one of each type
Config.OnePerType = false

--@ Founding a gang with create = true. account is money, bank or black_money
Config.Create = {
    price = 0,
    account = "bank",
    --@ The types players can found, and the name of the tier a new gang starts with. nil is the last tier of the type
    types = { "gang", "family" },
    tier = nil,
}

--@ Days a disbanded gang can be brought back by the council. After that it is gone for good
Config.KeepDisbanded = 7

--@ Days the history is kept, 0 is forever. What the council did is kept longer
Config.History = { days = 90, council = 365, page = 20 }

--@ Calls in a row and the ms until one comes back, for each player
Config.Rates = {
    look = { burst = 10, refill = 400 },
    act = { burst = 6, refill = 800 },
}

--@ A category of raven_logs, or false for no logs. Config.Logs turns single ones off
Config.LogCategory = "gang"
Config.Logs = {
    created = true,
    disbanded = true,
    restored = true,
    removed = true,
    joined = true,
    left = true,
    rank = true,
    leader = true,
    changed = true,
    council = true,
    story = true,
    car = true,
    tickets = true,
    shop = true,
    welfare = true,
    points = true,
    prizes = true,
}
