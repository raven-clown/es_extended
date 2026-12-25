-- raven_market creates this table by itself when it starts. This file is only for who wants to do it by hand
-- Purchases with tickets, written down before a ticket is taken. state: 1 begun, 3 done, 4 cancelled,
-- 5 refused, the tickets still have to go back

CREATE TABLE IF NOT EXISTS `raven_market_orders` (
    `id` BIGINT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `gang` INT UNSIGNED NOT NULL,
    `shop` VARCHAR(40) NOT NULL,
    `price` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `name` VARCHAR(60) NOT NULL,
    `count` BIGINT UNSIGNED NOT NULL,
    `ammo` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `plate` VARCHAR(12) NOT NULL DEFAULT '',
    `forgang` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `state` (`state`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
