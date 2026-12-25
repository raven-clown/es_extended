--@ The weapons of the page with the limits. Order is the order there. Only add new ones at the end: what a player saved counts by place
--@   name    of the weapon
--@   kind    "melee" (the default) or "gun". A room with melee weapons only allows the melee weapons of this list
--@   most    how many one side holds at once, nil is no limit, 0 does not allow it. A room can change it
--@   also    other weapons that are the same one, a skin for example. See Config.Lock.merge
Config.Weapons = {
    { name = "WEAPON_WRENCH", most = 3 },
    { name = "WEAPON_POOLCUE", most = 5, also = { "WEAPON_POOLCUE_LV2", "WEAPON_POOLCUE_LV3" } },
    { name = "WEAPON_BAT", most = 5 },
    { name = "WEAPON_MACHETE", most = 2, also = { "WEAPON_MACHETE_LV2", "WEAPON_MACHETE_LV3" } },
    { name = "WEAPON_HATCHET", most = 1 },
    { name = "WEAPON_KNIFE" },
    { name = "WEAPON_SWITCHBLADE" },
    { name = "WEAPON_GOLFCLUB", most = 0 },
    { name = "WEAPON_BATTLEAXE", most = 1 },
    { name = "WEAPON_CROWBAR" },
    { name = "WEAPON_HAMMER" },
    { name = "WEAPON_KNUCKLE", also = { "WEAPON_KNUCKLE_LV2", "WEAPON_KNUCKLE_LV3" } },
    { name = "WEAPON_BOTTLE", also = { "WEAPON_BOTTLE_LV2", "WEAPON_BOTTLE_LV3" } },
    { name = "WEAPON_DAGGER" },
    { name = "WEAPON_NIGHTSTICK" },
    { name = "WEAPON_FLASHLIGHT" },
    { name = "WEAPON_STONE_HATCHET", most = 1 },
    { name = "WEAPON_PISTOL", kind = "gun" },
    { name = "WEAPON_COMBATPISTOL", kind = "gun" },
    { name = "WEAPON_PISTOL50", kind = "gun", most = 3 },
    { name = "WEAPON_MICROSMG", kind = "gun" },
    { name = "WEAPON_SMG", kind = "gun" },
    { name = "WEAPON_PUMPSHOTGUN", kind = "gun", most = 3 },
    { name = "WEAPON_ASSAULTRIFLE", kind = "gun", most = 5 },
    { name = "WEAPON_CARBINERIFLE", kind = "gun", most = 5 },
    { name = "WEAPON_SNIPERRIFLE", kind = "gun", most = 1 },
}

--@ Too many of one weapon on one side. Whoever raised it last loses it from the hand, it stays in the bag
Config.Lock = {
    --@ true: the weapons in also count together with their main one. false: each has the limit on its own
    merge = true,
    --@ Tells the player why the hand is empty
    tell = true,
    --@ A weapon that is put away and a player who is down free their place at once. false: only the next round does
    free = true,
    --@ ms the server waits for a hand to change before it does not count the hits any more
    patience = 1500,
    --@ Sets of limits that can be saved
    sets = 20,
}

--@ Fists always work. false forbids them as well
Config.Fists = true
