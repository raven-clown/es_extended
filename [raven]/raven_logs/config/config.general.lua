Config = Config or {}

--@ The raven and the versions in the server console when raven_core is not on the server. With raven_core its config/console.lua decides
--@   Mark       the small raven in front of the start report. Scripts that start together share one report, it is there while one of them has it on
--@   Updates    whether a newer version of this script is out, one question to the release page for all of them. Nothing is downloaded
--@ false instead of the table leaves this script out of the report
Config.StartReport = { Mark = true, Updates = true }

--@ Framework used for the character name and identifier, weapon names and anti-cheat flags
--@ 'raven_core' | 'esx'. Default | 'raven_core' @string
Config.Framework = "raven_core"

--@ Server name in the embed footer and on the log page
Config.ServerName = "raven"

--@ Every log is written to SQL first. Discord is only a copy and never the place a log can be lost
--@ Webhooks live in server.cfg, never in this file. Each category reads the convar named in webhook
--@   set esx_webhook_anticheat "https://discord.com/api/webhooks/..."
--@ Category keys are lower case. A log with a category not listed here goes to default
--@ webhook     convar name. An empty convar sends the category to the default webhook
--@ discord     false keeps the category in SQL only
--@ color       key in Config.Colors
--@ screenshot  attach a screenshot of the player (needs a capture resource, see config.capture.lua, and raven_logs_url for Discord)
--@ video       seconds of video recorded from the moment of the log (needs screencapture or a custom Video function). Sent as a second message with a link
--@ coalesce    seconds. The same event from the same player is written once per window, then one line with the count
--@ flood       false never folds this category into the FloodLimit summary
--@ keep        days to keep this category, overrides Config.KeepDays
Config.Categories = {
    default = { webhook = "esx_webhook_default", color = "default" },
    anticheat = { webhook = "esx_webhook_anticheat", color = "red", screenshot = true, video = 10, coalesce = 60, flood = false },
    useractions = { webhook = "esx_webhook_admin", color = "pink", keep = 365, flood = false },
    admin = { webhook = "raven_logs_admin", color = "pink", keep = 365, flood = false },
    paycheck = { webhook = "esx_webhook_paycheck", color = "green", keep = 30 },
    death = { webhook = "raven_logs_death", color = "black", screenshot = true, flood = false },
    connection = { webhook = "raven_logs_connection", color = "blue" },
    garage = { webhook = "raven_logs_garage", color = "blue" },
    expire = { webhook = "raven_logs_expire", color = "orange" },
    useitems = { webhook = "raven_logs_useitems", color = "green", discord = false, keep = 30 },
    economy = { webhook = "raven_logs_economy", color = "lightgreen", keep = 90 },
    crafting = { webhook = "raven_logs_crafting", color = "yellow", discord = false, keep = 60 },
    process = { webhook = "raven_logs_process", color = "green", discord = false, keep = 60 },
    stealjobs = { webhook = "raven_logs_stealjobs", color = "orange", discord = false, keep = 60 },
    gameshop = { webhook = "raven_logs_gameshop", color = "pink", discord = false, keep = 60 },
    radio = { webhook = "raven_logs_radio", color = "blue", discord = false, keep = 30 },
    banking = { webhook = "raven_logs_banking", color = "green", discord = false, keep = 180 },
    billing = { webhook = "raven_logs_billing", color = "yellow", discord = false, keep = 180 },
    market = { webhook = "raven_logs_market", color = "lightgreen", discord = false, keep = 90 },
    rewards = { webhook = "raven_logs_rewards", color = "lightgreen", discord = false, keep = 90 },
    travel = { webhook = "raven_logs_travel", color = "blue", discord = false, keep = 30 },
    ambulance = { webhook = "raven_logs_ambulance", color = "red", discord = false, keep = 90 },
    hold = { webhook = "raven_logs_hold", color = "blue", discord = false, keep = 30 },
    battleworld = { webhook = "raven_logs_battleworld", color = "blue", discord = false, keep = 90 },
    agency = { webhook = "raven_logs_agency", color = "blue", discord = false, keep = 180 },
    police = { webhook = "raven_logs_police", color = "blue", discord = false, keep = 180 },
    council = { webhook = "raven_logs_council", color = "yellow", discord = false, keep = 180 },
    gang = { webhook = "raven_logs_gang", color = "orange", discord = false, keep = 180 },
    phone = { webhook = "raven_logs_phone", color = "white", discord = false, keep = 60 },
    clothes = { webhook = "raven_logs_clothes", color = "blue", discord = false, keep = 90 },
    alljob = { webhook = "raven_logs_alljob", color = "lightgreen", discord = false, keep = 30 },
    garden = { webhook = "raven_logs_garden", color = "lightgreen", discord = false, keep = 30 },
    chat = { webhook = "raven_logs_chat", color = "white", keep = 30 },
    --@ Characters coming in and leaving with what they hold, jobs, duty, groups and ranks (Config.Record)
    character = { webhook = "raven_logs_character", color = "blue", discord = false, keep = 90 },
    job = { webhook = "raven_logs_job", color = "lightgreen", discord = false, keep = 365 },
    --@ Made, shared, renamed, upgraded and removed vaults are kept longer than the moves in the item history
    vault = { webhook = "raven_logs_vault", color = "orange", keep = 180 },
    trunk = { webhook = "raven_logs_trunk", color = "orange", keep = 90 },
    inventory = { webhook = "raven_logs_inventory", color = "yellow", keep = 90 },
    keys = { webhook = "raven_logs_keys", color = "blue", discord = false, keep = 30 },
    fashions = { webhook = "raven_logs_fashions", color = "white", discord = false, keep = 14 },
    announce = { webhook = "raven_logs_announce", color = "pink", keep = 180 },
}

--@ What a log is about, found in the data other resources send with it. The log then shows up with that player too, and everything
--@ around the same bill, account, case, match or gang is one click away
--@ target   names in the data with the identifier of the player it happened to, the first one that is there counts
--@ refs     name in the data = kind of the link. The same kind and name in two resources is one link. A list in the data is a link for each
--@ false for a category turns it off, Config.About = false all of them
Config.About = {
    banking = { target = { "owner", "player" }, refs = { account = "account", from = "account", to = "account" } },
    billing = { target = { "player", "target" }, refs = { bill = "bill", bills = "bill", agency = "job" } },
    police = { target = { "target" }, refs = { case = "police_case", record = "charge", curfew = "curfew", plate = "plate" } },
    council = { target = { "target" }, refs = { service = "service" } },
    agency = { target = { "member" }, refs = { agency = "job", run = "payroll" } },
    ambulance = { target = { "patient" }, refs = { case = "medic_case" } },
    battleworld = { refs = { code = "match" } },
    gang = { target = { "player" }, refs = { gang = "gang" } },
    market = { refs = { gang = "gang", order = "order", plate = "plate" } },
    gameshop = { target = { "identifier" }, refs = { set = "itemset" } },
    phone = { refs = { shop = "phone_shop", post = "post", story = "story", chat = "chat", account = "account" } },
    clothes = { target = { "target" }, refs = { lock = "clothes_lock" } },
    process = { refs = { place = "process_place", recipe = "process_recipe" } },
    garden = { refs = { plant = "plant" } },
    travel = { refs = { to = "travel_place" } },
}

Config.Colors = {
    default = 14423100,
    blue = 255,
    red = 16711680,
    green = 65280,
    white = 16777215,
    black = 0,
    orange = 16744192,
    yellow = 16776960,
    pink = 16761035,
    lightgreen = 65309,
}

Config.Discord = {
    --@ Name and avatar the webhook posts as
    Username = "raven_logs",
    Avatar = "",
    --@ Gap between two messages on one webhook when Discord sends no rate limit headers (ms). Default | 2000 @number
    MinInterval = 2000,
    --@ Logs kept in memory per webhook. Past this the rest wait in SQL and are sent when the queue drains. Default | 2000 @number
    MaxQueue = 2000,
    --@ On start, logs that never reached Discord are sent again, oldest first
    --@ 0 sends every one of them, a number only those from the last that many hours, false turns it off. Default | 0 @number|false
    ResendHours = 0,
    --@ A webhook that answers 401, 403 or 404 (deleted or wrong link) is paused this long (ms), then tried again. Default | 900000 @number
    DeadRetry = 900000,
}

--@ Write buffered logs to SQL every this many ms. Default | 1000 @number
Config.FlushInterval = 1000

--@ Every log is also appended to raven_logs/journal the moment it is written, before SQL
--@ After a crash, a power cut or a hard stop, the next start writes whatever SQL did not get
--@ Turn off only if the resource folder is read only. Default | true @boolean
Config.Journal = true

--@ Item, money and weapon history sent by raven_core (every add and remove, with resource, event, file:line, place and the other player)
--@ Stored in raven_logs_items and shown on the log page under Items, with a trace that follows one item from where it came from to where it went
Config.Items = {
    Enabled = true, --@ false stops storing item history. Default | true @boolean
    KeepDays = 90, --@ days kept, 0 keeps forever. Default | 90 @number
    TraceDepth = 12, --@ most steps a trace follows in each direction. Default | 12 @number
    MaxBuffer = 100000, --@ records held in memory while SQL is down, the rest go to the journal on disk. Default | 100000 @number
    MoneyNames = { "money", "bank", "black_money" }, --@ accounts shown together in the money network, each as its own wallet. Default | { "money", "bank", "black_money" } @table
    GraphMaxDepth = 4, --@ most hops the network may spread from where it starts. Default | 4 @number
    GraphMaxNodes = 150, --@ most players, storages and scripts drawn in one network. Default | 150 @number
    GraphMaxRows = 20000, --@ most records read to build one network. Default | 20000 @number
    GraphRowsPerNode = 2000, --@ newest records read per player or storage in the time window. Default | 2000 @number
}

--@ The Economy view of the log page: charts of the money, items and weapons that came in and went out, by script, thing, player and time
--@ They are added up from raven_logs_items in the background, so opening the page reads little however much history there is
Config.Economy = {
    Enabled = true, --@ false closes the view and stops adding up. Default | true @boolean
    Every = 60, --@ seconds between two updates of the totals, 10 or more. Default | 60 @number
    Days = 7, --@ days shown when the view is opened. Default | 7 @number
    MaxDays = 366, --@ most days shown at once. Default | 366 @number
    HoursUpTo = 3, --@ up to this many days the charts have a bar for every hour, above it one for every day. Default | 3 @number
    --@ The totals are kept apart from the history, so they can stay after Config.Items.KeepDays removed the records. 0 keeps them forever
    KeepDays = 730, --@ days with one number per day. Default | 730 @number
    HourDays = 90, --@ days with one number per hour, for the hour chart and the busiest times. Default | 90 @number
    PeopleDays = 180, --@ days with the numbers of every character. Default | 180 @number
    --@ Hours the days start ahead of UTC, 7 for Thailand. false takes the clock of the machine
    --@ Set it when the machine runs on another time than the city. What was added up before a change keeps its old hours
    UtcOffset = false,
    --@ Scripts that take something and give it back later, such as a script for things on the ground. What they do is not counted
    --@ as made or used up. "script" for all of it, "script:event" for one event. Default | {} @string[]
    Moves = {},
    --@ How much of everything there is, counted from the saved players, vaults and trunks. config.database.lua has the tables
    Held = {
        Enabled = true, --@ false counts nothing. Default | true @boolean
        Minutes = 60, --@ minutes between two counts, 10 or more. Default | 60 @number
        Top = 20, --@ how many of the biggest holders are kept for each thing. Default | 20 @number
        PageRows = 200, --@ rows read at once. Default | 200 @number
    },
    --@ Most lines read for one page. The totals above the charts always have everything
    Scripts = 60, --@ Default | 60 @number
    Names = 200, --@ Default | 200 @number
    Pairs = 400, --@ lines with one thing of one script. Default | 400 @number
    People = 25, --@ Default | 25 @number
}

--@ Vehicle history sent by raven_garage: where each car came from, every owner, renter, plate, model and name it had, impounds and removal
--@ Stored in raven_logs_vehicles and shown on the log page under Vehicles
Config.Vehicles = {
    Enabled = true, --@ false stops storing vehicle history. Default | true @boolean
    KeepDays = 0, --@ days kept, 0 keeps forever. Default | 0 @number
    MoveKeepDays = 30, --@ days garage take-outs and stores are kept, 0 keeps them as long as KeepDays. Default | 30 @number
    MaxBuffer = 20000, --@ records held in memory while SQL is down, the rest go to the journal on disk. Default | 20000 @number
}

--@ What raven_logs writes down by itself when the framework says it happened. false turns a line off
Config.Record = {
    Character = true, --@ a character comes in or leaves. Default | true @boolean
    Holdings = true, --@ what the character holds at that moment: money, items and weapons. Default | true @boolean
    Job = true, --@ a new job or grade. Default | true @boolean
    Duty = true, --@ on and off duty. Default | true @boolean
    Group = true, --@ a new staff group. Default | true @boolean
    Rank = true, --@ a rank given, changed or taken. Default | true @boolean
    Commands = true, --@ commands that are not open to players, with who used them and on whom. Default | true @boolean
    WeaponSkins = true, --@ weapon skins that were rolled. Default | true @boolean
    Skin = false, --@ saved looks and outfits. Default | false @boolean
    Dimension = false, --@ moves between dimensions, many on a server that uses them for houses. Default | false @boolean
    Mutes = true, --@ staff turned the voice of a player off or on, with raven_voice or pma-voice. Default | true @boolean
    Requests = true, --@ calls for the police, the medics or another service on the phone: who called, who took it and when it was closed. Default | true @boolean
}

--@ The Players view of the log page: everything one player did in one list, and everything around a vault, a plate or a job
Config.History = {
    Enabled = true, --@ false closes the view. Default | true @boolean
    PageSize = 60, --@ lines read at once, 20 to 200. Default | 60 @number
    Days = 7, --@ days the overview adds up when a player is opened. Default | 7 @number
    MaxDays = 90, --@ most days the overview may add up. Default | 90 @number
    --@ Logs of the player that say the same as a line of the item history are left out of the full list. They still show when
    --@ their category is picked. {} shows everything twice. @string[]
    Covered = { "vault_put", "vault_take", "trunk_put", "trunk_take" },
    --@ The overview marks these for a closer look. It is a hint for staff, nobody is punished for it. false turns one off
    Watch = {
        AntiCheat = true, --@ any anti-cheat log in the days shown. Default | true @boolean
        --@ Logs of other resources that say something was not right, by the name of their event on the log page
        Events = {
            "alljob:suspicious", "crafting:suspicious", "stealjobs:suspicious", "process:suspicious", "process:high_output", "minigames:refused",
            "banking:balance_is_wrong", "drive_check", "garage_copy", "garage_model_mismatch", "impound_copy", "trunk_copy",
        },
        MoneyPerHour = 1000000, --@ this much money came in within one hour. Default | 1000000 @number|false
        MoneyFromOne = 1000000, --@ this much money came from one other player. Default | 1000000 @number|false
        SameAs = true, --@ another license uses the same Steam, Discord or FiveM account, or address with Config.StoreIp. Default | true @boolean
    },
}

--@ Most logs one player can cause per minute in one category. The rest fold into one line with counts. Default | 120 @number
Config.FloodLimit = 120

--@ Days to keep logs. 0 keeps them forever. Default | 90 @number
Config.KeepDays = 90

--@ Store player IP addresses in raven_logs_people (shown only on the log page, never on Discord). Default | false @boolean
Config.StoreIp = false

--@ Pictures and videos are taken on the server's request. Which resource takes them is set in config.capture.lua
--@ Files are kept in raven_logs/media and removed with their log
Config.Screenshots = {
    Enabled = true,
    --@ 'webp' | 'jpg' | 'png' (screencapture and custom only, screenshot-basic always saves jpg at the game's resolution). Default | 'webp' @string
    Encoding = "webp",
    --@ Quality from 0.1 to 1.0. Default | 0.6 @number
    Quality = 0.6,
    MaxWidth = 1280,
    MaxHeight = 720,
    --@ Seconds between two screenshots of the same player. Default | 10 @number
    Cooldown = 10,
    --@ Give up on a screenshot after this many ms and send the log without it. Default | 8000 @number
    Timeout = 8000,
}

Config.Video = {
    Enabled = true,
    --@ Longest clip in seconds. Default | 15 @number
    MaxSeconds = 15,
    --@ Seconds between two clips of the same player. Default | 120 @number
    Cooldown = 120,
    --@ Extra ms after the clip ends to wait for the upload. Default | 60000 @number
    UploadTimeout = 60000,
    MaxWidth = 1280,
    MaxHeight = 720,
}

--@ Catches players who stop the log or capture scripts on their own client
--@ The server sends a random number and the client must send it back. A client that stops raven_logs cannot answer
--@ Misses only count while the player's connection is fine, so lag and loading screens are not flagged
--@ Flags go through the raven_core anti-cheat (checks logsStopped, captureStopped, captureBlocked), set their action in its config
Config.Guard = {
    Enabled = true,
    --@ Wait after the player loads before the first check (ms). Default | 60000 @number
    Grace = 60000,
    --@ Time between checks per player (ms, plus up to a third at random). Default | 45000 @number
    Interval = 45000,
    --@ Time the client has to answer (ms). Default | 20000 @number
    Deadline = 20000,
    --@ Missed answers in a row before a flag. Default | 2 @number
    Misses = 2,
    --@ Time between hidden capture tests per player (ms, a 160x90 picture that is thrown away). Default | 900000 @number
    ProbeEvery = 900000,
    ProbeTimeout = 20000,
    --@ Capture tests in a row that get no answer before a flag. Default | 2 @number
    --@ A flag also needs another player's capture to have come through since the previous miss, so a broken capture resource flags nobody
    ProbeMisses = 2,
}

--@ Log every player death to the death category, checked on the server. Default | true @boolean
Config.Deaths = true
--@ Health at or below which a player counts as dead (match DeadHealth in the raven_core anti-cheat). Default | 0 @number
Config.DeadHealth = 0

--@ Log joins and leaves to the connection category. Default | true @boolean
Config.Connections = true

--@ Log chat messages, commands are left out
--@ true | false. Default | false @boolean
Config.Chat = false

--@ Log page and API at http://<server>:30120/raven_logs/
--@ Set the key in server.cfg, at least 24 characters, or the page stays closed
--@   set raven_logs_token "a-long-random-string"
--@ Set the public address so Discord can show screenshots and link videos
--@   set raven_logs_url "http://1.2.3.4:30120/raven_logs"
Config.Http = {
    Enabled = true,
    --@ Failed logins allowed per address within LockSeconds, then the page is locked for it. Default | 10 @number
    MaxFails = 10,
    LockSeconds = 600, --@ Default | 600 @number
    --@ Addresses of your own proxy in front of the page, for example { "127.0.0.1" }. Only from these the address in
    --@ X-Forwarded-For is used, without it everyone behind the proxy counts as one address. Default | {} @table
    Proxies = {},
}

Config.Labels = {
    player = "Player",
    target = "Target",
    chat = "%s said",
    character = "Character",
    steam = "Steam",
    discord = "Discord",
    license = "License",
    identifier = "Identifier",
    fivem = "FiveM",
    coords = "Coordinates",
    dimension = "Dimension",
    repeated = "Repeated %d more times in %d s: %s",
    repeatedNote = "\nEvery one of them is in SQL, search the log page for the full list",
    joined = "Joined the server",
    left = "Left the server: %s",
    killedBy = "Killed by %s with %s at %.1f m",
    died = "Died: %s",
    txWarn = "txAdmin warning",
    txBan = "txAdmin ban",
    txKick = "txAdmin kick",
    txRevoke = "txAdmin action revoked",
    txAnnounce = "txAdmin announcement",
    txHeal = "txAdmin heal",
    characterIn = "Character came in",
    characterNew = "New character",
    characterOut = "Character left",
    holds = "%s, %d kinds of items, %d weapons",
    jobNew = "New job",
    jobGrade = "New grade",
    jobChange = "%s (%s, grade %s) to %s (%s, grade %s)",
    dutyOn = "On duty",
    dutyOff = "Off duty",
    group = "New group",
    change = "%s to %s",
    rankOn = "Rank given",
    rankOff = "Rank taken",
    rankLevel = "%s, level %s",
    command = "Used /%s",
    skin = "Look saved",
    outfit = "Outfit changed",
    dimensionMoved = "Moved to another dimension",
    dimensionChange = "%s to %s",
    rolled = "Weapon skin rolled",
    rolledSkin = "%s: %s for %s",
    muted = "Voice turned off",
    unmuted = "Voice turned on",
    mutedFor = "%d seconds",
    mutedByScript = "from the console or a script",
    requestOpened = "Called a service",
    requestTaken = "Took a request",
    requestBack = "Request waits again",
    requestClosed = "Request closed",
    request = "%s, request %s",
    requestHidden = "number hidden",
    requestWith = "Was there",
}
