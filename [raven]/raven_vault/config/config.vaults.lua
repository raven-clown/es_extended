--@ One entry per vault type. The key is the vault name used by exports and logs.
--@
--@ shared   false: every player gets their own vault, stored as "<id>:<identifier>" (id defaults to "player")
--@          true:  everyone who can open it shares one vault, stored under `id`
--@ jobs     job name -> lowest grade that can open it. nil lets everyone open it
--@ take     job name -> lowest grade that can take things out. nil means anyone who can open it
--@ item     item name, or a list of names, the player must carry (any one of them) to open it
--@ capacity max total (count or weight, see `mode`). nil or 0 means no limit
--@ slots    max different items and weapons. nil means no limit
--@ rules    what may be stored: type "whitelist" (only these) or "blacklist" (all but these)
--@ bucket   routing bucket the player must be in. nil allows any bucket

Config.Vaults = {
    personal = {
        label = "Personal vault",
        icon = "lucide:vault",
        shared = false,
        capacity = 500,
        rules = {
            items = { type = "blacklist", list = {} },
            weapons = { type = "blacklist", list = {} },
            accounts = { type = "whitelist", list = { "black_money" } },
        },
        locations = {
            { coords = vector3(-1082.07, -247.79, 37.76), radius = 1.5 },
        },
        marker = { sprite = 27, size = 1.2, distance = 12.0, offset = -0.95 },
        blip = { enable = true, name = "Vault", sprite = 587, color = 5, scale = 0.7 },
    },

    police = {
        label = "Police armory",
        icon = "mdi:police-badge",
        shared = true,
        id = "society:police",
        jobs = { police = 0 },
        take = { police = 2 },
        rules = {
            items = { type = "blacklist", list = {} },
            weapons = { type = "whitelist", list = { "WEAPON_STUNGUN", "WEAPON_NIGHTSTICK", "WEAPON_PUMPSHOTGUN" } },
            accounts = { type = "whitelist", list = { "black_money" } },
        },
        locations = {
            { coords = vector3(451.83, -973.23, 30.69), radius = 1.5 },
        },
        marker = { sprite = 27, size = 1.2, distance = 12.0, offset = -0.95 },
    },

    ambulance = {
        label = "Hospital storage",
        icon = "mdi:hospital-box",
        shared = true,
        id = "society:ambulance",
        jobs = { ambulance = 0 },
        rules = {
            items = { type = "blacklist", list = {} },
            weapons = { type = "whitelist", list = {} },
            accounts = { type = "whitelist", list = {} },
        },
        locations = {
            { coords = vector3(306.45, -601.41, 43.28), radius = 1.5 },
        },
        marker = { sprite = 27, size = 1.2, distance = 12.0, offset = -0.95 },
    },
}
