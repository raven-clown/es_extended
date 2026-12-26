-- raven_police creates these tables by itself when it starts. This file is only for who wants to do it by hand

-- Cases that are over. at, taken, ended and changed are seconds since 1970, taken is 0 when nobody went. result is a place in Wire.ENDS
-- of shared/domain/wire.lua: 1 caught, 2 fined, 3 nobody found, 4 false report, 5 nobody went, 6 time ran out, 7 closed by a script
CREATE TABLE IF NOT EXISTS `raven_police_cases` (
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` VARCHAR(40) NOT NULL,
    `title` VARCHAR(60) NOT NULL DEFAULT '',
    `x` INT NOT NULL,
    `y` INT NOT NULL,
    `z` INT NOT NULL DEFAULT 0,
    `at` INT UNSIGNED NOT NULL,
    `taken` INT UNSIGNED NOT NULL DEFAULT 0,
    `ended` INT UNSIGNED NOT NULL,
    `result` TINYINT UNSIGNED NOT NULL,
    `count` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `note` VARCHAR(120) NOT NULL DEFAULT '',
    `about` VARCHAR(64) NOT NULL DEFAULT '',
    `paid` INT UNSIGNED NOT NULL DEFAULT 0,
    `changed` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `ended` (`ended`, `id`),
    KEY `kind` (`kind`, `ended`),
    KEY `by` (`by`, `ended`),
    KEY `changed` (`changed`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- The officers of a case, place 1 took it first. counts is 1 for whoever was there
CREATE TABLE IF NOT EXISTS `raven_police_crew` (
    `case` BIGINT UNSIGNED NOT NULL,
    `member` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `place` TINYINT UNSIGNED NOT NULL,
    `taken` INT UNSIGNED NOT NULL,
    `arrived` INT UNSIGNED NOT NULL DEFAULT 0,
    `ended` INT UNSIGNED NOT NULL,
    `counts` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`case`, `member`),
    KEY `member` (`member`, `ended`),
    KEY `ended` (`ended`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- Who is in handcuffs. They are still on after a reconnect and after a restart. till is 0 without an end, away is when the player left
CREATE TABLE IF NOT EXISTS `raven_police_cuffs` (
    `identifier` VARCHAR(64) NOT NULL,
    `since` INT UNSIGNED NOT NULL,
    `till` INT UNSIGNED NOT NULL DEFAULT 0,
    `away` INT UNSIGNED NOT NULL DEFAULT 0,
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- What somebody was charged with. kind is 1 for a charge, 2 for less time in jail and 3 for being let out, charges are codes of
-- Config.Charges with a comma between them. bill is the number at raven_billing. step says how far a fine is: 0 done, 1 waits for a bill,
-- 2 waits for cash, 3 cash is taken, 4 cash was taken
CREATE TABLE IF NOT EXISTS `raven_police_records` (
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `who` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `at` INT UNSIGNED NOT NULL,
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `charges` TEXT NOT NULL,
    `fine` INT UNSIGNED NOT NULL DEFAULT 0,
    `minutes` INT UNSIGNED NOT NULL DEFAULT 0,
    `place` VARCHAR(40) NOT NULL DEFAULT '',
    `note` VARCHAR(120) NOT NULL DEFAULT '',
    `case` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `step` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `bill` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `paid` INT UNSIGNED NOT NULL DEFAULT 0,
    `owed` INT UNSIGNED NOT NULL DEFAULT 0,
    `changed` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `who` (`who`, `id`),
    KEY `changed` (`changed`),
    KEY `bill` (`bill`),
    KEY `step` (`step`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- Who is in jail, inside is 0 for somebody who is out again. left and total are seconds, seen is when left was counted
CREATE TABLE IF NOT EXISTS `raven_police_jail` (
    `identifier` VARCHAR(64) NOT NULL,
    `inside` TINYINT UNSIGNED NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `place` VARCHAR(40) NOT NULL,
    `charges` TEXT NOT NULL,
    `left` INT UNSIGNED NOT NULL,
    `total` INT UNSIGNED NOT NULL,
    `seen` INT UNSIGNED NOT NULL,
    `since` INT UNSIGNED NOT NULL,
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `rev` BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (`identifier`),
    KEY `inside` (`inside`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- Warrants (kind 1) and watches (kind 2). till is 0 without an end, ended is 0 while it stands
CREATE TABLE IF NOT EXISTS `raven_police_wanted` (
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `who` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `reason` VARCHAR(120) NOT NULL DEFAULT '',
    `at` INT UNSIGNED NOT NULL,
    `till` INT UNSIGNED NOT NULL DEFAULT 0,
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `ended` INT UNSIGNED NOT NULL DEFAULT 0,
    `ended_by` VARCHAR(64) NOT NULL DEFAULT '',
    `ended_name` VARCHAR(100) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`),
    KEY `who` (`who`, `id`),
    KEY `ended` (`ended`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
