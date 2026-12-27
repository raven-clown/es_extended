--@ Usable box items. Using one removes it and gives every entry.
--@
--@ type   "item", "weapon" or "vehicle"
--@ name   item name, weapon name or vehicle model
--@ count  items only, default 1
--@ ammo   weapons only, default 0
--@ time   { "min" | "hour" | "day", n }, or seconds. No time gives a normal copy that never expires.
--@        Timed items and weapons must be listed in config.items.lua.
--@ vtype  vehicles only: owned_vehicles.type (car, boat, aircraft ...), default car
--@ garage vehicles only: garage it is parked in, default Config.DefaultGarage

Config.Boxes = {
    box_car_fmj_14d = { { type = "vehicle", name = "fmj", vtype = "car", time = { "day", 14 } } },
    box_car_sandking_14d = { { type = "vehicle", name = "sandking", vtype = "car", time = { "day", 14 } } },
    box_car_gtb_14d = { { type = "vehicle", name = "italigtb2", vtype = "car", time = { "day", 14 } } },
    box_car_shabu_30d = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 30 } } },
    box_car_shabu_15d = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 15 } } },
    box_car_shabu_7d = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 7 } } },
    box_car_shabu_3d = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 3 } } },
    box_car_shabu_1d = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 1 } } },
    box_boat_3d = { { type = "vehicle", name = "tropic", vtype = "boat", time = { "day", 3 } } },
    box_boat_5d = { { type = "vehicle", name = "tropic", vtype = "boat", time = { "day", 5 } } },
    box_boat_7d = { { type = "vehicle", name = "tropic", vtype = "boat", time = { "day", 7 } } },

    box_new_7d = { { type = "item", name = "card_new", time = { "day", 7 } } },
    box_vip_1d = { { type = "item", name = "card_vip", time = { "day", 1 } } },
    box_vip_3d = { { type = "item", name = "card_vip", time = { "day", 3 } } },
    box_vip_5d = { { type = "item", name = "card_vip", time = { "day", 5 } } },
    box_vip_7d = { { type = "item", name = "card_vip", time = { "day", 7 } } },
    box_vip_15d = { { type = "item", name = "card_vip", time = { "day", 15 } } },
    box_vip_30d = { { type = "item", name = "card_vip", time = { "day", 30 } } },
    box_x2_3h = { { type = "item", name = "card_x2", time = { "hour", 3 } } },
    box_x2_1d = { { type = "item", name = "card_x2", time = { "day", 1 } } },
    box_x2_3d = { { type = "item", name = "card_x2", time = { "day", 3 } } },
    box_x2_5d = { { type = "item", name = "card_x2", time = { "day", 5 } } },
    box_x2_7d = { { type = "item", name = "card_x2", time = { "day", 7 } } },
    box_x2_15d = { { type = "item", name = "card_x2", time = { "day", 15 } } },
    box_x2_30d = { { type = "item", name = "card_x2", time = { "day", 30 } } },
    box_booster_30d = { { type = "item", name = "card_booster", time = { "day", 30 } } },
    box_premium_31d = { { type = "item", name = "card_premium", time = { "day", 31 } } },
    box_premium2_31d = { { type = "item", name = "card_premium2", time = { "day", 31 } } },
    box_premium_max_31d = {
        { type = "item", name = "card_premium", time = { "day", 31 } },
        { type = "item", name = "card_unlock" },
    },
    box_premium2_max_31d = {
        { type = "item", name = "card_premium2", time = { "day", 31 } },
        { type = "item", name = "card_unlock" },
    },

    box_bottle_10d = { { type = "weapon", name = "WEAPON_BOTTLE_LV1", time = { "day", 10 } } },
    box_cue_10d = { { type = "weapon", name = "WEAPON_POOLCUE_LV1", time = { "day", 10 } } },
}
