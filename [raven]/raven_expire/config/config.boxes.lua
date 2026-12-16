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
    box_fmj = { { type = "vehicle", name = "fmj", vtype = "car", time = { "day", 14 } } },
    box_sandking = { { type = "vehicle", name = "sandking", vtype = "car", time = { "day", 14 } } },
    box_gtb2 = { { type = "vehicle", name = "italigtb2", vtype = "car", time = { "day", 14 } } },
    doo_car_1299 = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 30 } } },
    doo_car_799 = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 15 } } },
    doo_car_499 = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 7 } } },
    doo_car_259 = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 3 } } },
    doo_car_99 = { { type = "vehicle", name = "shabulightfuryfly", vtype = "car", time = { "day", 1 } } },
    box_boat3 = { { type = "vehicle", name = "tropic", vtype = "boat", time = { "day", 3 } } },
    box_boat5 = { { type = "vehicle", name = "tropic", vtype = "boat", time = { "day", 5 } } },
    box_boat7 = { { type = "vehicle", name = "tropic", vtype = "boat", time = { "day", 7 } } },

    box_card_new = { { type = "item", name = "card_newplayer", time = { "day", 7 } } },
    doo_vip_1 = { { type = "item", name = "card_vip", time = { "day", 1 } } },
    doo_vip_3 = { { type = "item", name = "card_vip", time = { "day", 3 } } },
    doo_vip_5 = { { type = "item", name = "card_vip", time = { "day", 5 } } },
    doo_vip_7 = { { type = "item", name = "card_vip", time = { "day", 7 } } },
    doo_vip_15 = { { type = "item", name = "card_vip", time = { "day", 15 } } },
    doo_vip_30 = { { type = "item", name = "card_vip", time = { "day", 30 } } },
    box_x2_3hr = { { type = "item", name = "card_x2", time = { "hour", 3 } } },
    box_x2_1 = { { type = "item", name = "card_x2", time = { "day", 1 } } },
    box_x2_3 = { { type = "item", name = "card_x2", time = { "day", 3 } } },
    box_x2_5 = { { type = "item", name = "card_x2", time = { "day", 5 } } },
    box_x2_7 = { { type = "item", name = "card_x2", time = { "day", 7 } } },
    box_x2_15 = { { type = "item", name = "card_x2", time = { "day", 15 } } },
    box_x2_30 = { { type = "item", name = "card_x2", time = { "day", 30 } } },
    box_booster = { { type = "item", name = "fas_booster", time = { "day", 30 } } },
    doo_premium = { { type = "item", name = "card_premium", time = { "day", 31 } } },
    doo_premium_v2 = { { type = "item", name = "card_premium_v2", time = { "day", 31 } } },
    doo_premium_max = {
        { type = "item", name = "card_premium", time = { "day", 31 } },
        { type = "item", name = "card_unlock" },
    },
    doo_premium_max_v2 = {
        { type = "item", name = "card_premium_v2", time = { "day", 31 } },
        { type = "item", name = "card_unlock" },
    },

    box_bottle = { { type = "weapon", name = "WEAPON_BOTTLE_LV1", time = { "day", 10 } } },
    box_pool = { { type = "weapon", name = "WEAPON_POOLCUE_LV1", time = { "day", 10 } } },
}
