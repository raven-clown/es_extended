Config = Config or {}

local pickaxe = {
    { model = "prop_tool_pickaxe", bone = 6286, pos = vec3(0.04, -0.12, -0.04), rot = vec3(-78.0, -4.0, -14.0) },
}

local swing = { dict = "melee@large_wpn@streamed_core", clip = "ground_attack_0", flag = 9 }
local kneel = { dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@", clip = "machinic_loop_mechandplayer", flag = 9 }

--@ Jobs, in the order the job board shows them. XP is saved under the job's track, or its id when it
--@ has no track. Do not rename either once players have XP in it.
--@   track                level shared with other jobs (see Config.Tracks). Leave it out for a level of its own
--@   perks                replaces the track's or Config.Perks for this job only (the level stays shared)
--@   label, icon          board name and icon (pick, drop, grain, shell, fish, leaf, crab, squid, gear, flask)
--@   coords, radius       job area. Points are placed inside it the same way on every client
--@   prop                 model of a point. richProp is used on points from a spot with yield
--@   item, amount         main item and how many per gather ({ min, max } or a number)
--@   bonus                extra items, each with a percent chance
--@   duration, respawn    gather time and grow back time (ms)
--@   xp                   XP per gather
--@   vip                  needs Config.Vip.item
--@   requires             levels needed in tracks (a job id when the job has no track), { sea = 10 }
--@   needs                items the player must hold to work the job. A name, or { item, breaks } where
--@                        breaks is the percent chance one of them breaks on each gather:
--@                        needs = { "gloves", { item = "blowtorch", breaks = 5 } }
--@   secret               left off the board, the map and waypoints until the player can work it
--@   boost                false turns Config.Boosters off for this job
--@   trunk                false turns the trunk off for this job. A table sets this job's own
--@                        mode and rules on top of Config.Trunk (rules are added, false removes one):
--@                        trunk = { mode = "garage", rules = { garages = { "mine_lot" }, car = true } }
--@                        trunk = { mode = "both", rules = { boat = true } }
--@                        trunk = { rules = { models = { "rebel", "bison" }, vip = false } }
--@                        The rules are in config/functions/config.vehicles.server.lua
--@   anim, tool, blip     animation, props held while gathering, map blip { sprite, colour, scale, name }
Config.Jobs = {
    {
        id = "mine",
        label = "Mine",
        icon = "pick",
        coords = vector3(2953.616, 2787.934, 41.522),
        radius = 25.0,
        prop = "aidenta_seacity_crystal",
        item = "work_stone",
        amount = { 1, 2 },
        duration = 2000,
        xp = 12,
        vip = true,
        anim = swing,
        tool = pickaxe,
        blip = { sprite = 618, colour = 0, scale = 1.0 },
    },
    {
        id = "rice",
        label = "Rice",
        icon = "grain",
        coords = vector3(2532.27, 4814.71, 33.87),
        radius = 25.0,
        prop = "aidenta_seacity_rice",
        item = "work_rice",
        amount = 1,
        bonus = { { item = "coin_exp", amount = 1, chance = 50 } },
        duration = 2000,
        vip = true,
        anim = kneel,
        blip = { sprite = 616, colour = 0, scale = 1.0 },
    },
    {
        id = "shoyu",
        label = "Shoyu",
        icon = "drop",
        coords = vector3(2532.63, 4356.85, 40.12),
        radius = 25.0,
        prop = "aidenta_seacity_shoyu",
        item = "work_shoyu",
        amount = 1,
        bonus = { { item = "coin_exp", amount = 1, chance = 50 } },
        duration = 2000,
        vip = true,
        anim = kneel,
        blip = { sprite = 613, colour = 0, scale = 1.0 },
    },
    {
        id = "shellfish",
        label = "Shellfish",
        icon = "shell",
        coords = vector3(1424.69, 1499.65, 113.81),
        radius = 25.0,
        prop = "aidenta_seacity_shell",
        item = "work_shellfish",
        amount = 1,
        bonus = { { item = "coin_exp", amount = 1, chance = 50 } },
        duration = 2000,
        vip = true,
        anim = kneel,
        blip = { sprite = 614, colour = 0, scale = 1.0 },
    },
    {
        id = "seaweed",
        label = "Seaweed",
        icon = "leaf",
        coords = vector3(-625.36, 2801.06, 37.77),
        radius = 25.0,
        prop = "aidenta_seacity_seaweed",
        item = "work_seaweed",
        amount = 1,
        bonus = { { item = "coin_exp", amount = 1, chance = 50 } },
        duration = 2000,
        vip = true,
        anim = kneel,
        blip = { sprite = 615, colour = 0, scale = 1.0 },
    },
    {
        id = "shrimp",
        track = "sea",
        label = "Shrimp",
        icon = "fish",
        coords = vector3(339.79, 2465.01, 48.24),
        radius = 25.0,
        prop = "aidenta_seacity_lobster",
        item = "work_shrimp",
        amount = 1,
        bonus = { { item = "coin_exp", amount = 1, chance = 50 } },
        duration = 2000,
        xp = 14,
        vip = true,
        requires = { seaweed = 5 },
        anim = kneel,
        blip = { sprite = 619, colour = 0, scale = 1.0 },
    },
    {
        id = "crab",
        track = "sea",
        label = "Crab",
        icon = "crab",
        coords = vector3(-1385.59, 2389.24, 30.27),
        radius = 25.0,
        prop = "aidenta_seacity_crab",
        item = "work_crab",
        amount = 1,
        bonus = { { item = "coin_exp", amount = 1, chance = 50 } },
        duration = 2000,
        xp = 14,
        vip = true,
        requires = { shellfish = 5 },
        anim = kneel,
        blip = { sprite = 620, colour = 0, scale = 1.0 },
    },
    {
        id = "steel",
        label = "Scrap steel",
        icon = "gear",
        coords = vector3(2487.77, 3113.55, 48.22),
        radius = 25.0,
        prop = "aidenta_seacity_metalscrap",
        item = "work_scr_steel",
        amount = { 1, 2 },
        bonus = { { item = "coin_exp", amount = 1, chance = 30 } },
        duration = 2000,
        xp = 14,
        vip = true,
        requires = { mine = 5 },
        anim = kneel,
        blip = { sprite = 611, colour = 0, scale = 1.0 },
    },
    {
        id = "squid",
        track = "sea",
        label = "Squid",
        icon = "squid",
        coords = vector3(-2761.05, 2438.31, 2.68),
        radius = 25.0,
        prop = "aidenta_seacity_squid",
        item = "work_squid",
        amount = 1,
        bonus = { { item = "coin_exp", amount = 1, chance = 50 } },
        duration = 2000,
        xp = 16,
        vip = true,
        requires = { sea = 10 },
        anim = kneel,
        blip = { sprite = 612, colour = 0, scale = 1.0 },
    },
    {
        id = "cocaine",
        label = "Coca field",
        icon = "flask",
        coords = vector3(-386.13, 4323.60, 54.09),
        radius = 25.0,
        prop = "aidenta_seacity_cocain",
        item = "b_cocain",
        amount = 1,
        duration = 2000,
        xp = 16,
        vip = true,
        requires = { rice = 10 },
        secret = true,
        boost = false,
        trunk = false,
        anim = kneel,
    },
}
