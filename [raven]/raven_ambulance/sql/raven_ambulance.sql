-- raven_ambulance creates these tables by itself when it starts. This file is only for who wants to do it by hand

-- Players who are down right now, so that leaving and a restart change nothing
CREATE TABLE IF NOT EXISTS `raven_ambulance_downs` (
    `identifier` VARCHAR(64) NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `kind` TINYINT UNSIGNED NOT NULL,
    `since` INT UNSIGNED NOT NULL,
    `till` INT UNSIGNED NOT NULL,
    `seen` INT UNSIGNED NOT NULL,
    `here` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `away` INT UNSIGNED NOT NULL DEFAULT 0,
    `called` INT UNSIGNED NOT NULL DEFAULT 0,
    `cause` BIGINT NOT NULL DEFAULT 0,
    `mode` VARCHAR(60) NOT NULL DEFAULT '',
    `x` FLOAT NOT NULL DEFAULT 0,
    `y` FLOAT NOT NULL DEFAULT 0,
    `z` FLOAT NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`),
    KEY `here` (`here`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- Every case that is over: who was down, who helped, where, and what became of the fee
CREATE TABLE IF NOT EXISTS `raven_ambulance_cases` (
    `id` BIGINT UNSIGNED NOT NULL,
    `how` TINYINT UNSIGNED NOT NULL,
    `patient` VARCHAR(64) NOT NULL,
    `patient_name` VARCHAR(100) NOT NULL DEFAULT '',
    `medic` VARCHAR(64) NOT NULL DEFAULT '',
    `medic_name` VARCHAR(100) NOT NULL DEFAULT '',
    `since` INT UNSIGNED NOT NULL,
    `called` INT UNSIGNED NOT NULL DEFAULT 0,
    `ended` INT UNSIGNED NOT NULL,
    `cause` BIGINT NOT NULL DEFAULT 0,
    `mode` VARCHAR(60) NOT NULL DEFAULT '',
    `place` VARCHAR(60) NOT NULL DEFAULT '',
    `x` FLOAT NOT NULL DEFAULT 0,
    `y` FLOAT NOT NULL DEFAULT 0,
    `z` FLOAT NOT NULL DEFAULT 0,
    `fee` INT UNSIGNED NOT NULL DEFAULT 0,
    `paid` INT UNSIGNED NOT NULL DEFAULT 0,
    `step` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `bill` INT UNSIGNED NOT NULL DEFAULT 0,
    `counts` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    PRIMARY KEY (`id`),
    KEY `step` (`step`),
    KEY `ended` (`ended`),
    KEY `bill` (`bill`),
    KEY `patient` (`patient`, `ended`),
    KEY `medic` (`medic`, `ended`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
