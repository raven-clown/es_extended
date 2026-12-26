--@ Shops on the map. The name in front has letters, numbers and _, scripts open a shop by it

--@ parts     what is sold there, in this order:
--@             clothes   torso, tshirt, arms, pants, shoes, chain, bags, vest, decals
--@             extras    hat, mask, glasses, ears, watch, bracelet
--@             hair      hair, eyebrows, beard, chest
--@             face      parents, eyes, nose, cheeks, mouth, chin, skin, makeup, blush, lipstick
--@             sex       man or woman. Clothes have other numbers then, so sell them there too
--@ like      the name of another shop: everything of it counts here as well, except its points. What stands here wins
--@ enable    false takes it away
--@ label     the name over the panel and of the blip, a text of config.locale.lua when left out
--@ icon      shirt, scissors, mask, glasses, hat, ring or face
--@ first     the part that is open at first
--@ points    vector3(x, y, z), vector4 with a heading for its prop or ped, or a list of them. Without points only a script opens it
--@ radius    meters around a point, 1.5 when left out
--@ key       another key only for this shop
--@ text      the text at the point, "[E] Clothes" when left out
--@ prices    other prices than in config.prices.lua: { torso = 500 }, or { once = 300 } for one price whatever is changed
--@ pay       { "cash" }, { "bank" } or both
--@ wardrobe  false leaves the wardrobe out of this shop
--@
--@ who       who may use it, everybody when left out. For everybody else it is not on the map, and the server refuses it
--@             jobs   = { police = 2 } from this grade up, { police = { 2, 4 } } only these grades, { police = true } everybody there
--@             gangs  = { "HWK", 12 } by their tag or number (raven_gangsystem)
--@             ranks  = { vip = 1 } a rank of raven_core and its lowest level
--@             items  = { "gold_card" } or { gold_card = 2 } what they carry, it is not taken
--@             duty   = true only on duty
--@             all    = true everything has to be right, one of them is enough without it
--@
--@ marker    { sprite = 27, size = 1.0, distance = 10.0, idle = { 103, 177, 186, 150 } }
--@ blip      { sprite = 73, color = 47, scale = 0.7, name = "Clothes" }, false for none
--@ title     { text = "Clothes", offset = 0.85 } floats over the point
--@ ped       { model = "s_f_y_shop_mid", offset = -1.0, animation = { scenario = "WORLD_HUMAN_CLIPBOARD" } } places somebody there
--@ object    { model = "prop_cs_shopping_bag" } places a prop

local MARKER <const> = { sprite = 27, size = 1.0, distance = 8.0 }

Config.Shops = {
    clothes = {
        icon = "shirt",
        parts = { "torso", "tshirt", "arms", "pants", "shoes", "chain", "bags", "vest", "decals" },
        points = {
            vector3(72.3, -1399.1, 29.4),
            vector3(-703.8, -152.3, 37.4),
            vector3(-167.9, -299.0, 39.7),
            vector3(428.7, -800.1, 29.5),
            vector3(-829.4, -1073.7, 11.3),
            vector3(-1447.8, -242.5, 49.8),
            vector3(11.6, 6514.2, 31.9),
            vector3(123.6, -219.4, 54.6),
            vector3(1696.3, 4829.3, 42.1),
            vector3(618.1, 2759.6, 42.1),
            vector3(1190.6, 2713.4, 38.2),
            vector3(-1193.4, -772.3, 17.3),
            vector3(-3172.5, 1048.1, 20.9),
            vector3(-1108.4, 2708.9, 19.1),
        },
        blip = { sprite = 73, color = 47, scale = 0.7 },
        marker = MARKER,
    },

    barber = {
        icon = "scissors",
        parts = { "hair", "eyebrows", "beard", "chest", "makeup", "blush", "lipstick" },
        points = {
            vector3(-814.3, -183.8, 37.6),
            vector3(136.8, -1708.4, 29.3),
            vector3(-1282.6, -1116.8, 7.0),
            vector3(1931.5, 3729.7, 32.8),
            vector3(1212.8, -472.9, 66.2),
            vector3(-32.9, -152.3, 57.1),
            vector3(-278.1, 6228.5, 31.7),
        },
        blip = { sprite = 71, color = 51, scale = 0.7 },
        marker = MARKER,
        wardrobe = false,
    },

    masks = {
        icon = "mask",
        parts = { "mask" },
        points = vector3(-1338.1, -1278.2, 4.9),
        blip = { sprite = 362, color = 0, scale = 0.7 },
        marker = MARKER,
        wardrobe = false,
    },

    hats = {
        icon = "hat",
        parts = { "hat" },
        points = {
            vector3(81.6, -1400.6, 29.4),
            vector3(-705.8, -159.0, 37.5),
            vector3(-161.3, -295.8, 39.8),
            vector3(419.3, -800.6, 29.6),
            vector3(-824.4, -1081.7, 11.4),
            vector3(4.8, 6520.9, 32.0),
        },
        blip = false,
        marker = MARKER,
        wardrobe = false,
    },

    glasses = {
        icon = "glasses",
        parts = { "glasses" },
        points = {
            vector3(75.3, -1391.1, 29.4),
            vector3(-713.1, -160.1, 37.5),
            vector3(-156.2, -300.5, 39.8),
            vector3(425.5, -807.9, 29.6),
            vector3(-820.9, -1072.9, 11.4),
            vector3(3.6, 6511.6, 32.0),
        },
        blip = false,
        marker = MARKER,
        wardrobe = false,
    },

    jewellery = {
        icon = "ring",
        parts = { "ears", "watch", "bracelet" },
        points = {
            vector3(80.4, -1389.5, 29.4),
            vector3(-709.4, -153.8, 37.5),
            vector3(-163.1, -302.0, 39.8),
            vector3(420.8, -809.7, 29.6),
            vector3(-817.1, -1076.0, 11.4),
            vector3(-0.8, 6513.7, 32.0),
        },
        blip = false,
        marker = MARKER,
        wardrobe = false,
    },

    surgery = {
        icon = "face",
        parts = { "parents", "eyes", "nose", "cheeks", "mouth", "chin", "skin" },
        points = vector3(311.4, -594.1, 43.3),
        blip = { sprite = 102, color = 8, scale = 0.7 },
        marker = MARKER,
        wardrobe = false,
    },

    --@ The clothes shop with prices of its own, only for people with the rank vip
    -- clothes_vip = {
    --     like = "clothes",
    --     label = "Tailor",
    --     points = vector3(-1450.7, -236.6, 49.8),
    --     prices = { torso = 900, pants = 700, shoes = 600 },
    --     pay = { "bank" },
    --     who = { ranks = { vip = 1 } },
    -- },
}
