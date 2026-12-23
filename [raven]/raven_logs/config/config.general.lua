Config = Config or {}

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
    stealjobs = { webhook = "raven_logs_stealjobs", color = "orange", discord = false, keep = 60 },
    gameshop = { webhook = "raven_logs_gameshop", color = "pink", discord = false, keep = 60 },
    chat = { webhook = "raven_logs_chat", color = "white", keep = 30 },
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

--@ Vehicle history sent by raven_garage: where each car came from, every owner, renter, plate, model and name it had, impounds and removal
--@ Stored in raven_logs_vehicles and shown on the log page under Vehicles
Config.Vehicles = {
    Enabled = true, --@ false stops storing vehicle history. Default | true @boolean
    KeepDays = 0, --@ days kept, 0 keeps forever. Default | 0 @number
    MoveKeepDays = 30, --@ days garage take-outs and stores are kept, 0 keeps them as long as KeepDays. Default | 30 @number
    MaxBuffer = 20000, --@ records held in memory while SQL is down, the rest go to the journal on disk. Default | 20000 @number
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
    --@ Failed logins allowed per address in 10 minutes. Default | 10 @number
    MaxFails = 10,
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
}
