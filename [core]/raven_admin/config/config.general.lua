Config = Config or {}

--@ Command and default key that open the panel. Players can change the key in the game's key settings
Config.Command = "admin"
Config.Key = "F10"
--@ Key that turns noclip on and off for staff with self.tools. "" leaves it unbound
Config.NoClipKey = "HOME"

--@ Staff roles. rank decides who can act on whom
--@   a staff member can only act on people ranked below them, and only give roles below their own
--@ all = true grants every permission
--@ group sets the es_extended group while the person holds the role. Only give it to roles you trust with the core's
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
            "world", "announce", "staff.manage", "screenshot",
        },
    },
    admin = {
        label = "Admin", rank = 60,
        perms = {
            "panel", "players.offline", "items.give", "weapons.give", "items.remove", "money.edit",
            "kick", "warn", "note", "ban", "unban", "teleport", "heal", "freeze", "spectate",
            "job.set", "bucket", "storage", "storage.edit", "self.tools", "vehicle", "vehicle.give", "vehicle.store", "vehicle.remove",
            "world", "announce", "screenshot",
        },
    },
    mod = {
        label = "Moderator", rank = 40,
        perms = { "panel", "players.offline", "kick", "warn", "note", "ban", "teleport", "heal", "freeze", "spectate", "bucket", "storage", "vehicle.store", "self.tools", "announce", "screenshot" },
    },
    helper = {
        label = "Helper", rank = 20,
        perms = { "panel", "warn", "note", "teleport", "heal", "spectate", "self.tools" },
    },
}

--@ Role given to anyone with this ACE, without a database row. Use it to add the first owner. In server.cfg
--@   add_ace identifier.license:xxxxxxxxxxxxxxxx raven_admin.owner allow
--@ Any identifier works (license, fivem, discord, steam)
Config.OwnerAce = "raven_admin.owner"
Config.OwnerRole = "owner"

--@ es_extended groups that only staff may hold. A player who holds one of these without a role that gives it is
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
    --@ Text shown to a banned player. {id} {reason} {until} {by}
    Message = "You are banned from this server.\nBan #{id}\nReason: {reason}\nUntil: {until}\nAppeal with this ban number.",
    --@ Text for {until} on a permanent ban
    Permanent = "permanent",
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

--@ Revive. Return true when you handled it, otherwise the panel revives on the spot with the game's own resurrect
Config.Revive = function(playerId)
    if GetResourceState("esx_ambulancejob") == "started" then
        TriggerClientEvent("esx_ambulancejob:revive", playerId)
        return true
    end
    return false
end

--@ Pictures of items and weapons, the same folder raven_inventory uses. File name is the item name plus .png
Config.ItemImages = "nui://raven_inventory/html/img/items"

--@ Profile pictures. Steam needs a Web API key and Discord a bot token, both set in server.cfg only:
--@   set raven_admin_steam_key "..."
--@   set raven_admin_discord_token "..."
--@ Without a Steam key the panel reads the public Steam profile. Without a Discord token Discord pictures are skipped
Config.Avatars = { Days = 3 }

--@ Plate on vehicles staff spawn
Config.VehiclePlate = "STAFF"

--@ raven_garage garage per vehicle type for given vehicles, and for returned vehicles that have no last garage
Config.GiveGarage = { car = "main", boat = "main", aircraft = "main", heli = "main" }

--@ Seconds an announcement stays on screen
Config.AnnounceSeconds = 10

--@ raven_logs category for every staff action
Config.LogCategory = "admin"
