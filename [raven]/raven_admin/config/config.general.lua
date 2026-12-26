Config = Config or {}

--@ Command and default key that open the panel. Players can change the key in the game's key settings
Config.Command = "admin"
Config.Key = "F10"
--@ Key that turns noclip on and off for staff with self.tools. "" leaves it unbound
Config.NoClipKey = "HOME"
--@ Control that ends watching a player while the panel is closed, a number of the game's control list. 177 = Backspace, Esc
Config.SpectateStopControl = 177
--@ Controls a frozen player keeps: 1 and 2 look around, 245 chat, 249 talk
Config.FrozenControls = { 1, 2, 245, 249 }

--@ Staff roles. rank decides who can act on whom
--@   a staff member can only act on people ranked below them, and only give roles below their own
--@ all = true grants every permission
--@ group sets the raven_core group while the person holds the role. Only give it to roles you trust with the core's
--@   own admin commands (/setgroup, /giveitem and so on), which do not check ranks
--@ Permissions
--@   panel            open the panel, search and view players
--@   players.offline  view players who are not online
--@   items.give       give items             weapons.give   give weapons
--@   items.remove     remove items and weapons
--@   money.edit       give, remove or set money (a reason is required)
--@   purge            take one item or weapon away from every player, online and offline, and out of every vault and trunk
--@ Money, job, items, weapons and the saved spot also work on characters that are not in game (with players.offline).
--@ The character is held for a moment so a login waits until the change is saved
--@   everyone         give to, heal or revive everyone online at once
--@   kick, warn, note
--@   ban              temporary bans up to Config.Bans.MaxDays
--@   ban.permanent    permanent bans and bans longer than MaxDays
--@   unban
--@   teleport         go to, bring and send back players, teleport to the map marker, move the saved spot of an offline character
--@   heal             heal and revive        freeze   freeze a player in place
--@   kill             kill a player          spectate watch a player
--@   job.set          change a player's job
--@   bucket           move players to another dimension (routing bucket)
--@   storage          look inside a player's vaults and vehicle trunks, online or offline
--@   storage.edit     add to or take out of those vaults and trunks
--@   self.tools       noclip, god mode, invisible, super jump, fast run and swim, stamina, names over heads
--@   vehicle          spawn, repair, tune and delete vehicles for yourself
--@   vehicle.give     give owned vehicles, permanent or for a number of days (needs raven_garage)
--@   vehicle.store    return a player's vehicles to the garage: one, picked or all lost ones (needs raven_garage)
--@                    with everyone also: return every lost vehicle on the server, for after a restart
--@   vehicle.remove   delete a player's owned vehicles (needs raven_garage)
--@   vehicle.owner    move a player's vehicles to another character, online by server ID or offline by identifier
--@   vehicle.impound  send a player's vehicles to the impound (needs raven_garage). Returning them uses vehicle.store
--@   vehicle.sweep    clear empty vehicles around you: owned ones go back to their garage, the rest are deleted
--@   players.history  see a player's past names and the other accounts that share an identifier or hardware ID
--@   city             the City tab of a player: phone number, gang, time on duty, bank accounts, bills, police record, and whether they
--@                    are down, in handcuffs, in jail, doing community service or in a match right now
--@   city.free        take off handcuffs, let out of jail, end community service, take out of a match, end carrying
--@   city.bills       cancel a bill, or all open ones
--@   clothes          the clothes menu of raven_skin: try every piece on
--@   clothes.lock     lock pieces and colours there, choose who may wear them, unlock
--@   clothes.copy     look at the outfit of a player, wear it, keep it, take it as a text
--@   clothes.give     put a copied outfit on another player
--@   reports          see, claim and close reports players send with /report
--@   anticheat        see the live anticheat feed and act on it
--@   audit            search everything staff did in the panel
--@   restart          schedule or cancel a server restart
--@ Group actions (bring, send back, heal, revive, freeze, dimension) on picked players or everyone within a radius
--@ use the same permissions as the single action. Everyone online at once also needs everyone
--@   world            weather and time       announce send an announcement to everyone
--@   staff.manage     add, remove or change staff below your rank
--@   screenshot       take a screenshot of a player
--@   ip               see IP addresses
Config.Roles = {
    owner = { label = "Owner", rank = 100, all = true, group = "superadmin" },
    head = {
        label = "Head admin", rank = 80,
        perms = {
            "panel", "players.offline", "items.give", "weapons.give", "items.remove", "money.edit", "everyone", "purge",
            "kick", "warn", "note", "ban", "ban.permanent", "unban", "teleport", "heal", "freeze", "kill", "spectate",
            "job.set", "bucket", "storage", "storage.edit", "self.tools", "vehicle", "vehicle.give", "vehicle.store", "vehicle.remove",
            "vehicle.owner", "vehicle.impound", "vehicle.sweep", "players.history", "city", "city.free", "city.bills", "reports", "anticheat", "audit", "restart",
            "world", "announce", "staff.manage", "screenshot", "clothes", "clothes.lock", "clothes.copy", "clothes.give",
        },
    },
    admin = {
        label = "Admin", rank = 60,
        perms = {
            "panel", "players.offline", "items.give", "weapons.give", "items.remove", "money.edit",
            "kick", "warn", "note", "ban", "unban", "teleport", "heal", "freeze", "spectate",
            "job.set", "bucket", "storage", "storage.edit", "self.tools", "vehicle", "vehicle.give", "vehicle.store", "vehicle.remove",
            "vehicle.owner", "vehicle.impound", "vehicle.sweep", "players.history", "city", "city.free", "city.bills", "reports", "anticheat", "audit",
            "world", "announce", "screenshot", "clothes", "clothes.lock", "clothes.copy", "clothes.give",
        },
    },
    mod = {
        label = "Moderator", rank = 40,
        perms = {
            "panel", "players.offline", "kick", "warn", "note", "ban", "teleport", "heal", "freeze", "spectate", "bucket", "storage",
            "vehicle.store", "vehicle.impound", "vehicle.sweep", "players.history", "city", "city.free", "reports", "anticheat", "self.tools", "announce", "screenshot",
        },
    },
    helper = {
        label = "Helper", rank = 20,
        perms = { "panel", "warn", "note", "teleport", "heal", "spectate", "reports", "self.tools" },
    },
}

--@ Parts of the City tab on the page of a player, false leaves one out. A part whose script does not run is left out by itself.
--@ Config.City = false removes the tab. Which script each part talks to is in functions/config.city.server.lua
Config.City = {
    phone = true, --@ number (raven_phone)
    gang = true, --@ gang and rank (raven_gangsystem)
    duty = true, --@ hours on duty (raven_agency)
    shop = true, --@ points (raven_gameshop)
    bank = true, --@ accounts and balances (raven_banking)
    bills = true, --@ open bills (raven_billing)
    police = true, --@ record, jail, handcuffs, wanted (raven_police)
    service = true, --@ community service (raven_council)
    medic = true, --@ whether they are down (raven_ambulance)
    match = true, --@ battle room (raven_battleworld)
    hold = true, --@ carrying and being carried (raven_hold)
}

--@ Role given to anyone with this ACE, without a database row. Use it to add the first owner. In server.cfg
--@   add_ace identifier.license:xxxxxxxxxxxxxxxx raven_admin.owner allow
--@ Any identifier works (license, fivem, discord, steam)
Config.OwnerAce = "raven_admin.owner"
Config.OwnerRole = "owner"

--@ raven_core groups that only staff may hold. A player who holds one of these without a role that gives it is
--@ set back to "user" when they load, so a group given by hand or with /setgroup cannot outlive the staff list.
--@ Set it to {} to manage groups yourself
Config.StaffGroups = { "admin", "superadmin" }

Config.Bans = {
    --@ Hardware IDs that must match one ban before it blocks the machine. Hardware IDs block, they never add the new
    --@ account to the ban, so other people who later use a shared PC are not banned on their own machines
    TokenMatch = 2,
    --@ Ban by IP as well. Net cafes and mobile data share IPs, so this is off
    Ip = false,
    --@ A banned player who comes back on a new account and still has an old identifier (license, Steam, Discord and so on)
    --@ is blocked, and the new account's identifiers and hardware IDs are added to the same ban
    Link = true,
    --@ Longest temporary ban in days without the ban.permanent permission
    MaxDays = 30,
    --@ Seconds somebody who joins waits for the database when the server has just started
    Wait = 10,
    --@ When bans can not be read after that: true lets them in and checks them as soon as it works, false turns them away
    LetIn = true,
    --@ Text shown to somebody who is turned away
    Closed = "The server is still starting. Try again in a minute.",
    --@ Text shown to a banned player. {id} {reason} {until} {by}
    Message = "You are banned from this server.\nBan #{id}\nReason: {reason}\nUntil: {until}\nAppeal with this ban number.",
    --@ Text for {until} on a permanent ban
    Permanent = "permanent",
}

--@ Bans the core asks for when a check in raven_core's anticheat config is set to 'ban'
--@ Staff are never banned this way, the panel logs a skipped ban instead
Config.AutoBan = {
    Enabled = true, --@ false = refuse, the core kicks and logs instead
    Hours = 0, --@ Length of each ban, 0 = permanent
    By = "Anticheat", --@ Name shown as who gave the ban and at the start of the reason
    Resources = { "raven_core" }, --@ Resources allowed to ask for a ban
    KickMessage = "Disconnected by the server protection system", --@ Shown when the ban cannot be written
}

--@ /report for players. Staff with the reports permission are told at once and see the list in the panel
Config.Reports = {
    Enabled = true,
    Command = "report",
    --@ Seconds between two reports from one player
    Cooldown = 60,
    --@ Open reports one player may have at a time
    MaxOpen = 2,
    MinLength = 5,
    MaxLength = 300,
}

--@ Server restarts. At the time everyone is saved, kicked with Locale.RestartKick and the server quits, so it needs
--@ txAdmin or another process manager to start it again. Times use the server's clock, "HH:MM". Leave Times empty
--@ when txAdmin already schedules restarts; staff with the restart permission can still plan one from the panel
Config.Restarts = {
    Times = {},
    --@ Minutes before the restart when everyone gets a warning
    Warn = { 30, 15, 10, 5, 1 },
    --@ Minutes before the restart when a clock starts to count down on every screen, false for none. Needs raven_notify
    --@ or your own script in the hook RestartCountdown
    Countdown = 5,
    --@ Name shown on the warning banner
    By = "Server",
}

--@ Live anticheat feed from raven_core flags. Repeats of one flag by one player inside Window seconds fold into one row
Config.Feed = {
    Keep = 200,
    Window = 60,
    --@ Short in-game notice for staff with the anticheat permission: "duty" (only on duty), "all" or false
    Notify = "duty",
}

--@ Ready-made reasons shown as one-click choices in the ban, kick and warn forms
Config.Reasons = { "Cheating", "Random deathmatch", "Vehicle deathmatch", "Exploiting a bug", "Toxic behavior", "Breaking roleplay" }

Config.Limits = {
    --@ Most of one item in one action
    Items = 1000,
    --@ Most ammo with one weapon
    Ammo = 250,
    --@ Largest amount of money in one action
    Money = 10000000,
    --@ Most players picked by hand for one give or group action
    Players = 64,
    --@ Widest radius in metres for "everyone near me"
    Radius = 250,
    --@ Most copies of one vehicle in one give, and the longest timed vehicle in days
    Vehicles = 5,
    VehicleDays = 365,
    --@ Widest radius in metres for clearing abandoned vehicles
    SweepRadius = 300,
    --@ Actions per staff member: burst, then one more every refill ms
    Burst = 20,
    Refill = 500,
}

--@ Weather and time for everyone. Set Enabled = false if another resource already syncs them
Config.World = {
    Enabled = true,
    Weather = "EXTRASUNNY",
    Hour = 12,
    Minute = 0,
    --@ Real milliseconds per game minute (the game's own speed is 2000)
    MinuteMs = 2000,
    FreezeTime = false,
    --@ Seconds a weather change takes to blend in
    Blend = 15,
    Types = { "EXTRASUNNY", "CLEAR", "NEUTRAL", "CLOUDS", "OVERCAST", "CLEARING", "RAIN", "THUNDER", "FOGGY", "SMOG", "SNOWLIGHT", "SNOW", "BLIZZARD", "XMAS", "HALLOWEEN" },
}

--@ Pictures of items and weapons, the same folder raven_inventory uses. File name is the item name plus .png
--@ The convar raven_item_images overrides it when it holds a nui:// or https:// path
Config.ItemImages = "nui://raven_inventory/html/img/items"
do
    local path = GetConvar("raven_item_images", "")
    if path:find("^nui://") or path:find("^https?://") then
        Config.ItemImages = path
    end
end

--@ Profile pictures. Steam needs a Web API key and Discord a bot token, both set in server.cfg only:
--@   set raven_admin_steam_key "..."
--@   set raven_admin_discord_token "..."
--@ Without a Steam key the panel reads the public Steam profile. Without a Discord token Discord pictures are skipped
Config.Avatars = { Days = 3 }

--@ Letters at the start of plates on vehicles staff spawn, 3 or 4 of A-Z. raven_core's generatePlate adds
--@ the digits (STF 123 or STF 1234), so every spawn gets a plate nothing else uses and the raven_keys key opens
--@ only that vehicle. Any other value gives random letters
Config.VehiclePlate = "STF"
--@ Hours the key of such a vehicle works, see Config.GiveVehicleKey in config/functions/config.resources.server.lua
Config.VehicleKeyHours = 6

--@ raven_garage garage per vehicle type for given vehicles, and for returned vehicles that have no last garage
Config.GiveGarage = { car = "main", boat = "main", aircraft = "main", heli = "main" }

--@ Seconds an announcement stays on screen
Config.AnnounceSeconds = 10

--@ Seconds between two announcements of one staff member
Config.AnnounceCooldown = 5

--@ How the self tools feel
Config.Tools = {
    --@ Noclip speeds the mouse wheel goes through, and the one it starts with
    NoClipSpeeds = { 0.4, 1.2, 3.0, 8.0 },
    NoClipStart = 2,
    --@ Times the speed while Shift or Alt is held
    NoClipFast = 3.0,
    NoClipSlow = 0.25,
    --@ Names over heads: how far they show in metres, and the colours { red, green, blue, alpha }, also while talking
    NameDistance = 60.0,
    NameColor = { 235, 236, 240, 235 },
    TalkColor = { 10, 175, 251, 255 },
    --@ How see-through staff are on their own screen while invisible, 0 to 255
    InvisibleAlpha = 140,
    --@ Fast run and fast swim. The game allows up to 1.49
    RunSpeed = 1.49,
    SwimSpeed = 1.49,
}

--@ raven_logs category for every staff action
Config.LogCategory = "admin"

--@ Actions that are not logged, by the title they have in the log
Config.Logs = {
    -- ["Heal"] = false,
    -- ["Go to player"] = false,
    -- ["Tool noclip"] = false,
    -- ["On duty"] = false,
    -- ["Off duty"] = false,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- Received = false,
}

--@ Size and colours of the window. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, window, backdrop, written like "#0aaffb" or "rgba(10, 12, 18, 0.72)"
Config.Look = {
    scale = 1.0,
    colors = {
        accent = "#0aaffb",
    },
}
