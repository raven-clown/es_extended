-- What the sample places give and the sample items of raven_core do not have yet. Leave out what you do not use
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('food_rice', 'Milled rice', 1),
    ('food_flour', 'Rice flour', 1),
    ('farm_bran', 'Rice bran', 1),
    ('food_fillet', 'Fish fillet', 1),
    ('food_soymilk', 'Soy milk', 1),
    ('food_tofu', 'Tofu', 1),
    ('food_cornmeal', 'Cornmeal', 1),
    ('food_pickles', 'Pickled cabbage', 1),
    ('food_pumpkinsoup', 'Pumpkin soup', 1),
    -- The harvests for garden_kitchen.lua, the same as in raven_garden
    ('farm_corn', 'Corn', 1),
    ('farm_cabbage', 'Cabbage', 1),
    ('farm_pumpkin', 'Pumpkin', 1),
    ('farm_seed_pumpkin', 'Pumpkin seed', 1);
