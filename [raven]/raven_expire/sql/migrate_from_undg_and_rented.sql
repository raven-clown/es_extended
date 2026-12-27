-- Moves data from the old item expiry table (undgitemexpired) and raven_rented (table raven_rented).
-- Run raven_garage/sql/migrate_from_raven_vehicles.sql first, then this file, with both old resources stopped.
-- Safe to run more than once. The old tables are read only and left as they are.
--
-- The names below are the ones the old script used. An item keeps the name it has in your items table, so write the same names
-- into config.items.lua (card_newplayer is card_new there, card_premium_v2 is card_premium2, fas_booster is card_booster).
-- Edit 'main' in the rentals step if your default garage has another name (Config.DefaultGarage in raven_garage).

CREATE TABLE IF NOT EXISTS `raven_expire` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(60) NOT NULL,
    `kind` VARCHAR(8) NOT NULL,
    `name` VARCHAR(64) NOT NULL,
    `count` INT NOT NULL DEFAULT 1,
    `expires_at` INT NOT NULL,
    `created_at` INT NOT NULL,
    PRIMARY KEY (`id`),
    KEY `identifier` (`identifier`),
    KEY `expires_at` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `owned_vehicles`
    ADD COLUMN IF NOT EXISTS `expires_at` INT NULL DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS `renter` VARCHAR(60) NULL DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS `rent_until` INT NULL DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS `rent_garage` VARCHAR(60) NULL DEFAULT NULL,
    ADD INDEX IF NOT EXISTS `renter` (`renter`);

INSERT INTO `raven_expire` (`identifier`, `kind`, `name`, `count`, `expires_at`, `created_at`)
SELECT u.`identifier`, 'item', u.`get`, 1, MAX(UNIX_TIMESTAMP(u.`datetime`)), UNIX_TIMESTAMP()
FROM `undgitemexpired` u
WHERE LOWER(u.`type`) = 'item'
    AND u.`get` IN ('card_vip', 'card_x2', 'card_newplayer', 'card_premium', 'card_premium_v2', 'fas_booster')
    AND NOT EXISTS (
        SELECT 1 FROM `raven_expire` e
        WHERE e.`identifier` = u.`identifier` AND e.`kind` = 'item' AND e.`name` = u.`get`
    )
GROUP BY u.`identifier`, u.`get`;

INSERT INTO `raven_expire` (`identifier`, `kind`, `name`, `count`, `expires_at`, `created_at`)
SELECT u.`identifier`, 'weapon', UPPER(u.`get`), 1, MAX(UNIX_TIMESTAMP(u.`datetime`)), UNIX_TIMESTAMP()
FROM `undgitemexpired` u
WHERE LOWER(u.`type`) = 'weapon'
    AND UPPER(u.`get`) IN ('WEAPON_BOTTLE_LV1', 'WEAPON_POOLCUE_LV1')
    AND NOT EXISTS (
        SELECT 1 FROM `raven_expire` e
        WHERE e.`identifier` = u.`identifier` AND e.`kind` = 'weapon' AND e.`name` = UPPER(u.`get`)
    )
GROUP BY u.`identifier`, UPPER(u.`get`);

UPDATE `owned_vehicles` v
JOIN (
    SELECT `plate`, MAX(UNIX_TIMESTAMP(`datetime`)) AS `until`
    FROM `undgitemexpired`
    WHERE LOWER(`type`) = 'vehicle' AND `plate` IS NOT NULL AND `plate` <> ''
    GROUP BY `plate`
) u ON u.`plate` = v.`plate`
SET v.`expires_at` = u.`until`
WHERE v.`expires_at` IS NULL;

UPDATE `owned_vehicles` v
JOIN `raven_rented` r ON r.`plate` = v.`plate`
SET v.`owner` = r.`owner`,
    v.`renter` = r.`renter`,
    v.`rent_until` = CASE
        WHEN CAST(r.`time` AS CHAR) REGEXP '^[0-9]+$' THEN CAST(r.`time` AS UNSIGNED)
        ELSE UNIX_TIMESTAMP(r.`time`)
    END,
    v.`rent_garage` = COALESCE(v.`parking`, 'main')
WHERE v.`owner` = r.`renter`
    AND r.`owner` IS NOT NULL
    AND r.`owner` <> r.`renter`;
