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
    gangs = true,           -- admins and these jobs open the vehicles of a gang too (raven_garage 3.4.0)
}

--@ Which vehicles have a trunk that can be used
--@ needBoot     only vehicles with a boot door
--@ wrecked      also vehicles with a dead engine
--@ occupied     also while someone sits in the vehicle
--@ maxSpeed     the vehicle may not move faster than this (metres per second). nil checks nothing
Config.Vehicle = {
    needBoot = false,
    wrecked = true,
    occupied = true,
    maxSpeed = nil,
}

--@ true lets a dead player use trunks and keeps an open one open
Config.UseWhileDead = false

--@ What can go in a trunk: type "whitelist" (only these) or "blacklist" (all but these)
Config.Rules = {
    items = { type = "blacklist", list = {} },
    weapons = { type = "blacklist", list = {} },
    accounts = { type = "whitelist", list = { "black_money" } },
}

--@ Other rules for some vehicles, the first entry that matches is used instead of Config.Rules.
--@ models are spawn names, types are server vehicle types (see config.capacity.lua)
Config.SpecialRules = {
    -- {
    --     models = { "stockade" }, types = {}, plates = {},
    --     rules = {
    --         items = { type = "whitelist", list = { "gold_bar" } },
    --         weapons = { type = "whitelist", list = {} },
    --         accounts = { type = "whitelist", list = { "money", "black_money" } },
    --     },
    -- },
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

--@ Log moves to the raven_core Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Trunk"

--@ Turn one kind of log off with false
Config.Logs = {
    -- ["Trunk open"] = false,
    -- ["Trunk put"] = false,
    -- ["Trunk take"] = false,
    -- ["Trunk copy"] = false,
    -- ["Trunk purge"] = false,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- too_far = false,
}
