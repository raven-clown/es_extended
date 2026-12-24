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
--@ cost     item used up every time the vault is opened: { item = "vault_ticket", count = 1 }. nil opens for free
--@ openTime ms the player waits before the vault opens, shown with Config.Hooks.Progress. nil opens at once
--@ bucket   routing bucket the player must be in. nil allows any bucket

--@ The rest is optional. A vault without it is the plain one it always was.
--@
--@ automatic false: nobody has this vault until it is created. true (the default): every player, or the job, has one
--@ create    players can get more of them: { most = 3, price = { ... }, require = { ... } }
--@           most: how many one player, or the job, can create. nil or 0 means no limit
--@           price: one or more of { item = "wood", count = 10 }, { account = "money", count = 5000 }, { weapon = "WEAPON_BAT" }.
--@           keep = true on an entry only has to be carried and is not taken
--@           require: what raven_core meetsRequirement takes: { jobs = { police = 2 }, groups = { vip = true }, ranks = { gold = 1 }, duty = true }
--@ share     the owner picks who gets in: { most = 10, default = { "put", "take", "history" }, rights = { ... } }
--@           rights are "put", "take", "craft" (scripts like raven_crafting may use what is in it for them, also without "take"),
--@           "history" (may read it) and "manage" (name, upgrades, people). rights lists the ones the owner can hand out,
--@           default the ones a new member starts with. The owner switches each of them on and off per person.
--@           most: how many people fit in one vault besides the owner. nil or 0 means no limit
--@           joins: how many vaults of this kind of others one player can be in. nil or 0 means no limit
--@           ask: false adds a player without asking them, see Config.Invite
--@ perPlayer how many vaults of this kind one player can have in all, created and joined together. 1: whoever is in the vault of
--@           somebody else can neither create one nor join another. nil or 0 means no limit. The vault everybody has anyway does not
--@           count. Players who are over a lower limit keep what they have. Not for shared vaults, their jobs say who gets in
--@ users     how many can use one vault at the same time, for every kind of vault: 1, or { most = 2, crafting = true, idle = 120 }.
--@           crafting: someone whose craft takes from it uses it too, until the craft is over. false does not count or stop them
--@           idle: the vault closes for a player who did nothing with it for so many seconds, works without most as well
--@           nil or 0 means no limit. Staff never count
--@ levels    upgrades in order: { { capacity = 800, slots = 40, price = { ... }, require = { ... } }, ... }. capacity and slots above
--@           are the start. A level that leaves one out keeps it, 0 means no limit. nil or false: this vault has no upgrades.
--@           Config.Features turns this and the others off everywhere
--@ manage    shared vaults: job name -> lowest grade that can name, upgrade, create and delete
--@ craft     false: nothing in it can be used at a crafting table. Also job name -> lowest grade that can. nil follows take
--@ history   false keeps none. For a shared vault also job name -> lowest grade that can read it. See Config.History
--@ rename    false: no names. true: also a vault without create can be named by its owner
--@ delete    false: a created vault can not be deleted by its owner
--@ group     true: one vault for each group, such as a gang of raven_gangsystem. The group says who opens it, who takes out and which
--@           of `levels` it has, see config/functions/config.groups.server.lua. Those levels have no price. create, share, manage
--@           and rename do nothing here. Without a script for groups nobody has one

--@ title   text floating over the points: { text = "Vault", distance = 12.0, offset = 0.85, scale = 0.35, font = 4,
--@          outline = true, idle = { 103, 177, 186 }, active = { 62, 199, 88 } }
--@ object   prop at the points: { model = "prop_ld_int_safe_01", heading = 0.0, offset = 0.0, ground = true, collision = true }
--@ ped      ped at the points: { model = "s_m_m_security_01", heading = 0.0, offset = -1.0, collision = false,
--@          animation = { dict = "...", clip = "...", flag = 1 } } or animation = { scenario = "WORLD_HUMAN_CLIPBOARD" }
--@ marker   sprite, size, height, distance, offset, rotate, idle and active colours { r, g, b, a }. enable = false hides it
--@ blip     enable, name, sprite, color, scale
--@
--@ locations are places that open this vault. vaults = { "family" } on one of them opens those kinds there too.
--@ Places with a look of their own, or for several kinds, are in Config.Points at the end of this file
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
        create = {
            most = 2,
            price = { { account = "money", count = 50000 } },
        },
        levels = {
            { capacity = 750, price = { { account = "money", count = 25000 } } },
            { capacity = 1000, price = { { account = "money", count = 60000 } } },
            { capacity = 1500, price = { { account = "money", count = 150000 } } },
        },
        locations = {
            { coords = vector3(-1082.07, -247.79, 37.76), radius = 1.5, vaults = { "family", "gang", "gang_boss" } },
        },
        marker = { sprite = 27, size = 1.2, distance = 12.0, offset = -0.95 },
        blip = { enable = true, name = "Vault", sprite = 587, color = 5, scale = 0.7 },
    },

    --@ Created by one player, who lets others in
    family = {
        label = "Family vault",
        icon = "users",
        shared = false,
        automatic = false,
        capacity = 1000,
        slots = 40,
        create = {
            most = 1,
            price = { { account = "money", count = 250000 } },
        },
        --@ One family per player, their own or the one they joined
        perPlayer = 1,
        --@ users = { most = 2, crafting = true, idle = 120 },
        share = {
            most = 15,
            rights = { "put", "take", "craft", "history", "manage" },
            default = { "put", "take", "history" },
        },
        levels = {
            { capacity = 2000, slots = 60, price = { { account = "money", count = 200000 } } },
            { capacity = 4000, slots = 100, price = { { account = "money", count = 500000 } } },
            { capacity = 8000, slots = 0, price = { { account = "money", count = 1200000 } } },
        },
        rules = {
            items = { type = "blacklist", list = {} },
            weapons = { type = "blacklist", list = {} },
            accounts = { type = "whitelist", list = { "black_money" } },
        },
    },

    --@ One for every gang. Which gangs have it and who may open it is set in raven_gangsystem
    gang = {
        label = "Gang vault",
        icon = "users",
        group = true,
        capacity = 1000,
        slots = 40,
        levels = {
            { capacity = 2000, slots = 60 },
            { capacity = 3000, slots = 80 },
            { capacity = 4500, slots = 100 },
            { capacity = 6000, slots = 120 },
        },
        rules = {
            items = { type = "blacklist", list = {} },
            weapons = { type = "blacklist", list = {} },
            accounts = { type = "whitelist", list = { "black_money" } },
        },
    },

    --@ A second one for those who run the gang
    gang_boss = {
        label = "Leaders' vault",
        icon = "lucide:vault",
        group = true,
        capacity = 500,
        slots = 20,
        levels = {
            { capacity = 750, slots = 30 },
            { capacity = 1000, slots = 40 },
            { capacity = 1500, slots = 50 },
            { capacity = 2000, slots = 60 },
        },
        rules = {
            items = { type = "blacklist", list = {} },
            weapons = { type = "blacklist", list = {} },
            accounts = { type = "whitelist", list = { "black_money" } },
        },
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

--@ Places that open several kinds of vaults, or only some. vaults are names of Config.Vaults, in the order they are listed.
--@ A player who can open exactly one vault there gets it at once, otherwise the list shows. The list is always one click away.
--@
--@ label    the name in the text at the place
--@ two      true or false: two vaults at once here. nil follows Config.Two
--@ jobs     job name -> lowest grade that sees the place. nil shows it to everyone, the vaults keep their own jobs
--@ openTime, bucket, title, object, ped, marker and blip work like in Config.Vaults
Config.Points = {
    -- { label = "Family vaults", vaults = { "family" }, coords = vector3(-1080.0, -250.0, 37.76), radius = 1.5 },
    -- { label = "Storage", vaults = { "personal", "family", "police" }, coords = vector3(0.0, 0.0, 70.0), radius = 1.5, two = true,
    --   marker = { sprite = 27, size = 1.2, distance = 12.0, offset = -0.95 }, blip = { enable = true, name = "Storage", sprite = 587, color = 5, scale = 0.7 } },
}
