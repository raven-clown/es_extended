Config = Config or {}

--@ Key that opens the trunk of the vehicle behind you (players can rebind it in the game settings)
Config.Open = {
    command = "raven_trunk",
    key = "H",
}

--@ How close the player must stand to the boot (client side)
Config.Distance = 2.0

--@ How close the player must stay to the vehicle centre (server side, checked every second)
Config.ServerDistance = 6.0

--@ Open the boot door while the trunk is in use
Config.OpenDoor = true

--@ Only one player can use a trunk at a time
Config.OneUser = true

--@ Who can open a trunk
Config.Access = {
    owner = true,           -- the owner can open their own vehicle, locked or not
    unlocked = false,       -- anyone can open a vehicle that is unlocked
    unowned = false,        -- vehicles nobody owns (local cars, rentals) have a trunk
    admin = true,           -- admins can open any trunk
    jobs = {                -- job -> "locked" (any vehicle) or "unlocked" (only unlocked vehicles)
        police = "locked",
    },
}

--@ What can go in a trunk: type "whitelist" (only these) or "blacklist" (all but these)
Config.Rules = {
    items = { type = "blacklist", list = {} },
    weapons = { type = "blacklist", list = {} },
    accounts = { type = "whitelist", list = { "black_money" } },
}

--@ Linked trunk: farm and job scripts call exports.raven_trunk:store(playerId, item, count)
--@ and the items go into the trunk linked to that player (see README).
--@ item: what the player must carry for it to work, for example "card_vip". nil means no item.
--@ For other rules change Config.Hooks.CanStore in functions/config.functions.server.lua
Config.Link = {
    item = nil,
}

--@ How often changed trunks are written to the database (ms). Writes are batched into one query
Config.FlushInterval = 5000

--@ Unused trunks are dropped from memory after this long (ms)
Config.IdleUnload = 600000

--@ Owner lookups are cached for this long (ms)
Config.OwnerCache = 60000

--@ Log moves to the es_extended Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Trunk"
