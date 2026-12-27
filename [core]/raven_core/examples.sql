-- Items and jobs for the examples in the configs of the raven scripts, for a server that has none of its own yet.
-- Nothing runs this file by itself. Start the server once, import it, start again. See docs/installation.md
-- What is there already stays as it is, and importing it twice changes nothing.

-- Food and tools of the shops, the workbench, the boxes and the robberies
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('bread', 'Bread', 1),
    ('water', 'Water', 1),
    ('bandage', 'Bandage', 1),
    ('medikit', 'First aid kit', 1),
    ('phone', 'Phone', 1),
    ('radio', 'Radio', 1),
    ('fixkit', 'Repair kit', 1),
    ('repairkit', 'Car repair kit', 1),
    ('lockpick', 'Lockpick', 1),
    ('pliers', 'Pliers', 1),
    ('hammer', 'Hammer', 1),
    ('blowtorch', 'Blowtorch', 1),
    ('iron', 'Iron', 1),
    ('copper', 'Copper', 1),
    ('plastic', 'Plastic', 1),
    ('glass', 'Glass', 1),
    ('fabric', 'Fabric', 1);

-- raven_gameshop: what opens a set
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('starter_box', 'Starter box', 1),
    ('newcomer_set', 'Newcomer set', 1),
    ('tool_choice', 'Tool set', 1),
    ('surprise_bag', 'Surprise bag', 1),
    ('supply_cards', 'Supply cards', 1),
    ('supply_box', 'Supply box', 1),
    ('street_case', 'Street case', 1),
    ('weapon_crate', 'Weapon crate', 1),
    ('holiday_crate', 'Holiday crate', 1),
    ('holiday_key', 'Holiday key', 0),
    ('gate_key', 'Gate key', 0),
    ('scratch_ticket', 'Scratch ticket', 0),
    ('tarot_deck', 'Tarot deck', 0);

-- raven_alljob and raven_economy: what the jobs give and the buyers take
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('work_stone', 'Stone', 1),
    ('work_rice', 'Rice', 1),
    ('work_shoyu', 'Soy beans', 1),
    ('work_shellfish', 'Shellfish', 1),
    ('work_seaweed', 'Seaweed', 1),
    ('work_shrimp', 'Shrimp', 1),
    ('work_crab', 'Crab', 1),
    ('work_squid', 'Squid', 1),
    ('work_scr_steel', 'Scrap steel', 1),
    ('work_fish_1', 'Mackerel', 1),
    ('work_fish_2', 'Sardine', 1),
    ('work_fish_3', 'Sea bass', 1),
    ('work_salmon', 'Salmon', 1),
    ('work_tree', 'Timber', 1),
    ('b_cocain', 'Coca leaves', 1),
    ('scr_steel', 'Steel plate', 1),
    ('steel_parts', 'Steel parts', 1),
    ('coin_exp', 'Experience coin', 0);

-- raven_expire: cards that run out, and the boxes they come in
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('card_vip', 'VIP card', 0),
    ('card_x2', 'Double card', 0),
    ('card_newplayer', 'Newcomer card', 0),
    ('card_premium', 'Premium card', 0),
    ('card_premium_v2', 'Premium card 2', 0),
    ('card_unlock', 'Unlock card', 0),
    ('fas_booster', 'Booster', 0),
    ('box_card_new', 'Newcomer card, 7 days', 0),
    ('doo_vip_1', 'VIP card, 1 day', 0),
    ('doo_vip_3', 'VIP card, 3 days', 0),
    ('doo_vip_5', 'VIP card, 5 days', 0),
    ('doo_vip_7', 'VIP card, 7 days', 0),
    ('doo_vip_15', 'VIP card, 15 days', 0),
    ('doo_vip_30', 'VIP card, 30 days', 0),
    ('box_x2_3hr', 'Double card, 3 hours', 0),
    ('box_x2_1', 'Double card, 1 day', 0),
    ('box_x2_3', 'Double card, 3 days', 0),
    ('box_x2_5', 'Double card, 5 days', 0),
    ('box_x2_7', 'Double card, 7 days', 0),
    ('box_x2_15', 'Double card, 15 days', 0),
    ('box_x2_30', 'Double card, 30 days', 0),
    ('box_booster', 'Booster, 30 days', 0),
    ('doo_premium', 'Premium card, 31 days', 0),
    ('doo_premium_v2', 'Premium card 2, 31 days', 0),
    ('doo_premium_max', 'Premium set', 0),
    ('doo_premium_max_v2', 'Premium set 2', 0),
    ('box_fmj', 'FMJ, 14 days', 0),
    ('box_sandking', 'Sandking, 14 days', 0),
    ('box_gtb2', 'Itali GTB, 14 days', 0),
    ('box_boat3', 'Tropic, 3 days', 0),
    ('box_boat5', 'Tropic, 5 days', 0),
    ('box_boat7', 'Tropic, 7 days', 0);

-- raven_useitems, raven_ambulance, raven_fashions and raven_phone
INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('i_repair', 'Repair tools', 1),
    ('i_repair_e', 'Repair tools, on duty', 1),
    ('i_aed', 'Defibrillator', 1),
    ('i_aed_all', 'Defibrillator, whole area', 1),
    ('i_bodybag', 'Body bag', 1),
    ('i_ammo_shotgun', 'Shotgun shells', 1),
    ('i_ammo_rev', 'Revolver rounds', 1),
    ('i_dive_e', 'Diving set', 1),
    ('i_tomtun', 'Costume', 1),
    ('i_pain', 'Painkillers', 1),
    ('i_armor', 'Body armor', 1),
    ('i_medkit', 'Medkit', 1),
    ('i_saline', 'Saline drip', 1),
    ('box_pain', 'Box of painkillers', 1),
    ('box_aed', 'Box of defibrillators', 1),
    ('box_armor', 'Box of body armor', 1),
    ('card_reskin', 'New look card', 0),
    ('card_unjail_5', 'Out of jail, 5 minutes', 0),
    ('card_unjail_10', 'Out of jail, 10 minutes', 0),
    ('card_unjail_15', 'Out of jail, 15 minutes', 0),
    ('card_unjail_30', 'Out of jail, 30 minutes', 0),
    ('card_unjail_60', 'Out of jail, 60 minutes', 0),
    ('fas_example_backpack', 'Backpack', 1),
    ('fas_example_radio', 'Chest radio', 1),
    ('fas_example_pair', 'Wrist cuffs', 1),
    ('phone_pro_max', 'R18 Pro Max', 1);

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
