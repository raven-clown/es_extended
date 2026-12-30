-- Items and jobs for the examples in the configs of the raven scripts, for a server that has none of its own yet.
-- Nothing runs this file by itself. Start the server once, import it, start again. See docs/installation.md
-- What is there already stays as it is, and importing it twice changes nothing.
--
-- The first word of a name says what kind of thing it is: food_bread, mat_iron, box_vip_7d

-- food_: eat and drink
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('food_bread', 'Bread', 1),
    ('food_water', 'Water', 1);

-- med_: treatment
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('med_bandage', 'Bandage', 1),
    ('med_kit', 'First aid kit', 1),
    ('med_saline', 'Saline drip', 1),
    ('med_pain', 'Painkillers', 1),
    ('med_aed', 'Defibrillator', 1),
    ('med_aed_area', 'Area defibrillator', 1),
    ('med_bodybag', 'Body bag', 1);

-- tool_: things to work with
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('tool_phone', 'Phone', 1),
    ('tool_radio', 'Radio', 1),
    ('tool_fixkit', 'Repair kit', 1),
    ('tool_fixkit_city', 'City repair kit', 1),
    ('tool_lockpick', 'Lockpick', 1),
    ('tool_pliers', 'Pliers', 1),
    ('tool_hammer', 'Hammer', 1),
    ('tool_blowtorch', 'Blowtorch', 1),
    ('tool_can', 'Watering can', 1);

-- gear_, wear_ and ammo_: equipment, props to wear and rounds
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('gear_armor', 'Body armor', 1),
    ('gear_dive', 'Diving set', 1),
    ('gear_vest', 'Plate vest', 1),
    ('wear_backpack', 'Backpack', 1),
    ('wear_radio', 'Chest radio', 1),
    ('wear_cuffs', 'Wrist cuffs', 1),
    ('wear_costume', 'Costume', 1),
    ('ammo_shotgun', 'Shotgun shells', 1),
    ('ammo_revolver', 'Revolver rounds', 1);

-- mat_: material to craft with and to sell
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('mat_iron', 'Iron', 1),
    ('mat_copper', 'Copper', 1),
    ('mat_plastic', 'Plastic', 1),
    ('mat_glass', 'Glass', 1),
    ('mat_fabric', 'Fabric', 1),
    ('mat_stone', 'Stone', 1),
    ('mat_scrap', 'Scrap steel', 1),
    ('mat_parts', 'Steel parts', 1),
    ('mat_wood', 'Timber', 1);

-- farm_, sea_ and drug_: what the jobs give
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('farm_rice', 'Rice', 1),
    ('farm_soy', 'Soy beans', 1),
    ('sea_shellfish', 'Shellfish', 1),
    ('sea_seaweed', 'Seaweed', 1),
    ('sea_shrimp', 'Shrimp', 1),
    ('sea_crab', 'Crab', 1),
    ('sea_squid', 'Squid', 1),
    ('sea_mackerel', 'Mackerel', 1),
    ('sea_sardine', 'Sardine', 1),
    ('sea_bass', 'Sea bass', 1),
    ('sea_salmon', 'Salmon', 1),
    ('drug_coca', 'Coca leaves', 1);

-- coin_, key_ and ticket_: small things
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('coin_exp', 'Experience coin', 0),
    ('key_holiday', 'Holiday key', 0),
    ('key_gate', 'Gate key', 0),
    ('ticket_scratch', 'Scratch ticket', 0);

-- card_: for whoever has it, or used once
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('card_vip', 'VIP card', 0),
    ('card_x2', 'Double card', 0),
    ('card_new', 'Newcomer card', 0),
    ('card_premium', 'Premium card', 0),
    ('card_premium2', 'Premium card 2', 0),
    ('card_booster', 'Booster card', 0),
    ('card_unlock', 'Unlock card', 0),
    ('card_look', 'New look card', 0),
    ('card_unjail_5', 'Jail card, 5 minutes', 0),
    ('card_unjail_10', 'Jail card, 10 minutes', 0),
    ('card_unjail_15', 'Jail card, 15 minutes', 0),
    ('card_unjail_30', 'Jail card, 30 minutes', 0),
    ('card_unjail_60', 'Jail card, 60 minutes', 0);

-- box_: opens and gives something. The end of the name says how long that lasts, 3h or 7d
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('box_starter', 'Starter box', 1),
    ('box_newcomer', 'Newcomer box', 1),
    ('box_tools', 'Tool box', 1),
    ('box_surprise', 'Surprise box', 1),
    ('box_cards', 'Supply cards', 1),
    ('box_supply', 'Supply box', 1),
    ('box_street', 'Street box', 1),
    ('box_weapon', 'Weapon box', 1),
    ('box_holiday', 'Holiday box', 1),
    ('box_tarot', 'Tarot deck', 0),
    ('box_pain', 'Painkiller box', 1),
    ('box_aed', 'Defibrillator box', 1),
    ('box_armor', 'Armor box', 1),
    ('box_vip_1d', 'VIP box, 1 day', 0),
    ('box_vip_3d', 'VIP box, 3 days', 0),
    ('box_vip_5d', 'VIP box, 5 days', 0),
    ('box_vip_7d', 'VIP box, 7 days', 0),
    ('box_vip_15d', 'VIP box, 15 days', 0),
    ('box_vip_30d', 'VIP box, 30 days', 0),
    ('box_x2_3h', 'Double box, 3 hours', 0),
    ('box_x2_1d', 'Double box, 1 day', 0),
    ('box_x2_3d', 'Double box, 3 days', 0),
    ('box_x2_5d', 'Double box, 5 days', 0),
    ('box_x2_7d', 'Double box, 7 days', 0),
    ('box_x2_15d', 'Double box, 15 days', 0),
    ('box_x2_30d', 'Double box, 30 days', 0),
    ('box_new_7d', 'New player box, 7 days', 0),
    ('box_booster_30d', 'Booster box, 30 days', 0),
    ('box_premium_31d', 'Premium box, 31 days', 0),
    ('box_premium2_31d', 'Premium box 2, 31 days', 0),
    ('box_premium_max_31d', 'Premium max, 31 days', 0),
    ('box_premium2_max_31d', 'Premium max 2, 31 days', 0),
    ('box_car_fmj_14d', 'Car box, FMJ, 14 days', 0),
    ('box_car_sandking_14d', 'Car box, Sandking, 14 days', 0),
    ('box_car_gtb_14d', 'Car box, GTB, 14 days', 0),
    ('box_boat_3d', 'Boat box, 3 days', 0),
    ('box_boat_5d', 'Boat box, 5 days', 0),
    ('box_boat_7d', 'Boat box, 7 days', 0);

INSERT IGNORE INTO `jobs` (`name`, `label`) VALUES
    ('police', 'Police'),
    ('ambulance', 'Medical service'),
    ('council', 'City council'),
    ('mechanic', 'Mechanic');

-- A job that has grades already keeps exactly those
INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`)
SELECT 'police', `new`.`grade`, `new`.`name`, `new`.`label`, `new`.`salary`, '{}', '{}'
FROM (
    SELECT 0 AS `grade`, 'recruit' AS `name`, 'Recruit' AS `label`, 300 AS `salary`
    UNION ALL SELECT 1, 'officer', 'Officer', 400
    UNION ALL SELECT 2, 'senior', 'Senior officer', 500
    UNION ALL SELECT 3, 'sergeant', 'Sergeant', 600
    UNION ALL SELECT 4, 'lieutenant', 'Lieutenant', 700
    UNION ALL SELECT 5, 'captain', 'Captain', 800
    UNION ALL SELECT 6, 'boss', 'Chief', 900
) AS `new`
WHERE NOT EXISTS (SELECT 1 FROM `job_grades` WHERE `job_name` = 'police');

INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`)
SELECT 'ambulance', `new`.`grade`, `new`.`name`, `new`.`label`, `new`.`salary`, '{}', '{}'
FROM (
    SELECT 0 AS `grade`, 'trainee' AS `name`, 'Trainee' AS `label`, 300 AS `salary`
    UNION ALL SELECT 1, 'medic', 'Medic', 450
    UNION ALL SELECT 2, 'doctor', 'Doctor', 600
    UNION ALL SELECT 3, 'boss', 'Chief doctor', 900
) AS `new`
WHERE NOT EXISTS (SELECT 1 FROM `job_grades` WHERE `job_name` = 'ambulance');

INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`)
SELECT 'council', `new`.`grade`, `new`.`name`, `new`.`label`, `new`.`salary`, '{}', '{}'
FROM (
    SELECT 0 AS `grade`, 'clerk' AS `name`, 'Clerk' AS `label`, 300 AS `salary`
    UNION ALL SELECT 1, 'inspector', 'Inspector', 450
    UNION ALL SELECT 2, 'secretary', 'Secretary', 600
    UNION ALL SELECT 3, 'boss', 'Mayor', 900
) AS `new`
WHERE NOT EXISTS (SELECT 1 FROM `job_grades` WHERE `job_name` = 'council');

INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`)
SELECT 'mechanic', `new`.`grade`, `new`.`name`, `new`.`label`, `new`.`salary`, '{}', '{}'
FROM (
    SELECT 0 AS `grade`, 'apprentice' AS `name`, 'Apprentice' AS `label`, 300 AS `salary`
    UNION ALL SELECT 1, 'mechanic', 'Mechanic', 400
    UNION ALL SELECT 2, 'senior', 'Senior mechanic', 500
    UNION ALL SELECT 3, 'foreman', 'Foreman', 650
    UNION ALL SELECT 4, 'boss', 'Owner', 900
) AS `new`
WHERE NOT EXISTS (SELECT 1 FROM `job_grades` WHERE `job_name` = 'mechanic');
