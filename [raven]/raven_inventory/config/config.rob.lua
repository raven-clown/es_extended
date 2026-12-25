--@ Robbing other players
--@ A robber holds one of the weapons below, stands next to a player who is dead, has their hands up or is in handcuffs,
--@ presses the key and waits out the progress bar. Then the target's inventory opens like a search
--@ The server checks every rule again when the bar ends, so a modified client cannot skip any of them
--@ jobs: who may rob, false lets every job rob
--@ offDuty: jobs that may rob as well, but only while they are off duty
--@ weapons: the robber must hold one of these, by weapon name
--@ zones: places where nobody can be robbed, { coords = vector3(x, y, z), radius = 50.0 }
--@ maxTime: seconds the target's inventory stays open to the robber
--@ The robber has to keep meeting every rule while the inventory is open, or it closes
--@ cooldown: seconds after a robbery ends, or a progress bar is cancelled, before anyone can rob that player again. 0 or false turns it off
--@ Once a robbery is open the robber may step back to Config.Search.distance before it closes
--@ When a robbery ends the target's hands go down, unless they are dead
--@ put: false means the robber can only take, never plant items on the target
--@ items, weapons, accounts below the rules say what may be taken, same list format as Config.ItemActions
Config.Rob = {
    enabled = true,
    command = "rob",
    key = "G",
    distance = 1.5,
    duration = 7000,
    maxTime = 60,
    cooldown = 60,
    put = false,
    jobs = { "unemployed" },
    offDuty = { "police", "ambulance", "council", "nightclub" },
    weapons = { "WEAPON_POOLCUE_LV3", "WEAPON_BOTTLE_LV3", "WEAPON_MACHETE_LV3", "WEAPON_KNUCKLE_LV3" },
    zones = {},
    take = {
        weapons = { type = "whitelist", list = {} },
        accounts = { type = "whitelist", list = { "money", "black_money" } },
        items = {
            type = "whitelist",
            list = {
                "i_phone", "coin_exp",
                "b_cement", "b_lockpick", "b_pliers", "b_capa", "b_capb", "b_capc",
                "b_dose_a", "b_dose_b", "b_dose_c", "b_vibra", "b_scr_vibra",
                "b_emerald", "b_scr_emerald", "b_cocain", "b_pros_cocain",
                "box_cement", "box_gem", "box_stone", "box_weapon", "box_armor",
                "box_gold", "box_copper", "box_steel", "box_diamond",
                "work_shellfish", "work_shrimp", "work_seaweed", "work_crab", "work_squid",
                "work_gem", "work_stone", "work_scr_stone", "work_gold", "work_copper",
                "work_steel", "work_diamond", "work_scr_steel", "work_bait", "work_rod",
                "work_fish_1", "work_fish_2", "work_fish_3", "work_egg", "work_feed",
                "work_tree", "work_water", "work_salmon", "work_rice", "work_shoyu",
                "food_sushi", "food_sushiroll", "food_bento",
            },
        },
    },
}

--@ Hands up: the key raises or lowers your hands. With hands up you cannot move or open the inventory,
--@ and anyone allowed to rob can rob you. While someone is robbing you, your hands stay up
Config.HandsUp = {
    enabled = true,
    command = "handsup",
    key = "Y",
}
