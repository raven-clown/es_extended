-- raven_garden makes these tables by itself. This file is for whoever makes them by hand

CREATE TABLE IF NOT EXISTS `raven_garden_plants` (
    `id` INT UNSIGNED NOT NULL,
    `kind` VARCHAR(32) NOT NULL,
    `owner` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `x` INT NOT NULL,
    `y` INT NOT NULL,
    `z` INT NOT NULL,
    `heading` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `born` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `grown` INT UNSIGNED NOT NULL DEFAULT 0,
    `water` INT UNSIGNED NOT NULL DEFAULT 0,
    `food` VARCHAR(40) NOT NULL DEFAULT '',
    `op` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `mover` VARCHAR(64) NOT NULL DEFAULT '',
    `arg` VARCHAR(40) NOT NULL DEFAULT '',
    `gone` INT UNSIGNED NOT NULL DEFAULT 0,
    `gone_by` VARCHAR(64) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`),
    KEY `gone` (`gone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_garden_rain` (
    `began` INT UNSIGNED NOT NULL,
    `ended` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`began`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_garden_state` (
    `id` TINYINT UNSIGNED NOT NULL,
    `skipped` BIGINT NOT NULL DEFAULT 0,
    `beat` BIGINT NOT NULL DEFAULT 0,
    `ids` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

INSERT IGNORE INTO `raven_garden_state` (`id`) VALUES (1);
