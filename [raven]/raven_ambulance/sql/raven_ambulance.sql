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

-- Every case that is over: who was down, who helped, where, and what became of the fee. changed is when it ended or its fee moved last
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
    `taken` INT UNSIGNED NOT NULL DEFAULT 0,
    `arrived` INT UNSIGNED NOT NULL DEFAULT 0,
    `zone` VARCHAR(40) NOT NULL DEFAULT '',
    `changed` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `step` (`step`),
    KEY `ended` (`ended`),
    KEY `changed` (`changed`),
    KEY `bill` (`bill`),
    KEY `patient` (`patient`, `ended`),
    KEY `medic` (`medic`, `ended`),
    KEY `zone` (`zone`, `ended`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- Who went to a case. role: 1 took it, 2 came to help, 3 treated without taking it. arrived 0 never got there. counts: it is one of their
-- cases, the same medic and patient again shortly after is not
CREATE TABLE IF NOT EXISTS `raven_ambulance_crew` (
    `case` BIGINT UNSIGNED NOT NULL,
    `medic` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `role` TINYINT UNSIGNED NOT NULL,
    `taken` INT UNSIGNED NOT NULL DEFAULT 0,
    `arrived` INT UNSIGNED NOT NULL DEFAULT 0,
    `ended` INT UNSIGNED NOT NULL,
    `counts` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`case`, `medic`),
    KEY `medic` (`medic`, `ended`),
    KEY `ended` (`ended`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- What each medic did on each day, kept when the cases are deleted. day is a number like 20261225
CREATE TABLE IF NOT EXISTS `raven_ambulance_days` (
    `day` INT UNSIGNED NOT NULL,
    `medic` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `cases` INT UNSIGNED NOT NULL DEFAULT 0,
    `arrivals` INT UNSIGNED NOT NULL DEFAULT 0,
    `arrive` INT UNSIGNED NOT NULL DEFAULT 0,
    `finish` INT UNSIGNED NOT NULL DEFAULT 0,
    `fees` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `skips` INT UNSIGNED NOT NULL DEFAULT 0,
    `duty` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`day`, `medic`),
    KEY `medic` (`medic`, `day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- Patients the medics are warned of
CREATE TABLE IF NOT EXISTS `raven_ambulance_blacklist` (
    `patient` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `reason` VARCHAR(100) NOT NULL DEFAULT '',
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`patient`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
