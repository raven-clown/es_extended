-- raven_battleworld makes these tables by itself when it starts. Run this file only when its database user may not create tables

CREATE TABLE IF NOT EXISTS `raven_battleworld_matches` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `code` CHAR(5) NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `step` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `mode` TINYINT UNSIGNED NOT NULL,
    `arena` VARCHAR(40) NOT NULL,
    `size` TINYINT UNSIGNED NOT NULL,
    `need` TINYINT UNSIGNED NOT NULL,
    `arms` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `a` INT UNSIGNED NOT NULL DEFAULT 0,
    `b` INT UNSIGNED NOT NULL DEFAULT 0,
    `name_a` VARCHAR(60) NOT NULL DEFAULT '',
    `name_b` VARCHAR(60) NOT NULL DEFAULT '',
    `score_a` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `score_b` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `winner` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `walkover` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `rounds` TEXT NULL,
    `points_a` INT NOT NULL DEFAULT 0,
    `points_b` INT NOT NULL DEFAULT 0,
    `ranked` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `story` INT UNSIGNED NOT NULL DEFAULT 0,
    `story_a` INT UNSIGNED NOT NULL DEFAULT 0,
    `story_b` INT UNSIGNED NOT NULL DEFAULT 0,
    `creator` VARCHAR(64) NOT NULL DEFAULT '',
    `creator_name` VARCHAR(100) NOT NULL DEFAULT '',
    `started` INT UNSIGNED NOT NULL,
    `ended` INT UNSIGNED NOT NULL DEFAULT 0,
    `worth` VARCHAR(24) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`),
    UNIQUE KEY `code` (`code`),
    KEY `state` (`state`, `ended`, `id`),
    KEY `step` (`step`),
    KEY `a` (`a`, `ended`),
    KEY `b` (`b`, `ended`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_people` (
    `match` INT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `side` TINYINT UNSIGNED NOT NULL,
    `ended` INT UNSIGNED NOT NULL,
    `rounds` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `kills` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `deaths` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `assists` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `revives` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `revived` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `first` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `clutch` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `best` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `heads` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `mvp` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `award` VARCHAR(40) NOT NULL DEFAULT '',
    `points` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`match`, `identifier`),
    KEY `person` (`identifier`, `ended`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_kills` (
    `match` INT UNSIGNED NOT NULL,
    `nr` SMALLINT UNSIGNED NOT NULL,
    `round` TINYINT UNSIGNED NOT NULL,
    `at` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `killer` VARCHAR(64) NOT NULL DEFAULT '',
    `victim` VARCHAR(64) NOT NULL,
    `weapon` VARCHAR(40) NOT NULL DEFAULT '',
    `head` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `far` FLOAT NOT NULL DEFAULT 0,
    PRIMARY KEY (`match`, `nr`),
    KEY `killer` (`killer`, `victim`),
    KEY `victim` (`victim`, `killer`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_arms` (
    `match` INT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `weapon` VARCHAR(40) NOT NULL,
    `rounds` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `kills` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `deaths` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `heads` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`match`, `identifier`, `weapon`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_days` (
    `identifier` VARCHAR(64) NOT NULL,
    `day` INT UNSIGNED NOT NULL,
    `mode` TINYINT UNSIGNED NOT NULL,
    `arena` VARCHAR(40) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `matches` INT UNSIGNED NOT NULL DEFAULT 0,
    `wins` INT UNSIGNED NOT NULL DEFAULT 0,
    `losses` INT UNSIGNED NOT NULL DEFAULT 0,
    `mvps` INT UNSIGNED NOT NULL DEFAULT 0,
    `rounds` INT UNSIGNED NOT NULL DEFAULT 0,
    `kills` INT UNSIGNED NOT NULL DEFAULT 0,
    `deaths` INT UNSIGNED NOT NULL DEFAULT 0,
    `assists` INT UNSIGNED NOT NULL DEFAULT 0,
    `revives` INT UNSIGNED NOT NULL DEFAULT 0,
    `revived` INT UNSIGNED NOT NULL DEFAULT 0,
    `damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `first` INT UNSIGNED NOT NULL DEFAULT 0,
    `clutch` INT UNSIGNED NOT NULL DEFAULT 0,
    `best` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `heads` INT UNSIGNED NOT NULL DEFAULT 0,
    `points` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`, `day`, `mode`, `arena`),
    KEY `day` (`day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_weapons` (
    `identifier` VARCHAR(64) NOT NULL,
    `day` INT UNSIGNED NOT NULL,
    `weapon` VARCHAR(40) NOT NULL,
    `mode` TINYINT UNSIGNED NOT NULL,
    `arena` VARCHAR(40) NOT NULL,
    `matches` INT UNSIGNED NOT NULL DEFAULT 0,
    `rounds` INT UNSIGNED NOT NULL DEFAULT 0,
    `kills` INT UNSIGNED NOT NULL DEFAULT 0,
    `deaths` INT UNSIGNED NOT NULL DEFAULT 0,
    `damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `heads` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`, `day`, `weapon`, `mode`, `arena`),
    KEY `weapon` (`weapon`, `day`),
    KEY `day` (`day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_inside` (
    `identifier` VARCHAR(64) NOT NULL,
    `code` CHAR(5) NOT NULL,
    `x` FLOAT NOT NULL,
    `y` FLOAT NOT NULL,
    `z` FLOAT NOT NULL,
    `h` FLOAT NOT NULL DEFAULT 0,
    `health` TINYINT UNSIGNED NOT NULL DEFAULT 100,
    `armour` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_sets` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(40) NOT NULL,
    `limits` TEXT NOT NULL,
    `by` VARCHAR(100) NOT NULL DEFAULT '',
    `made` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `code` CHAR(5) NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `round` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `kind` TINYINT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL DEFAULT '',
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `what` VARCHAR(100) NOT NULL DEFAULT '',
    `count` INT NOT NULL DEFAULT 0,
    `whom` VARCHAR(100) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`),
    KEY `code` (`code`, `id`),
    KEY `kind` (`kind`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_reports` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `code` CHAR(5) NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `side` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `round` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `x` FLOAT NOT NULL DEFAULT 0,
    `y` FLOAT NOT NULL DEFAULT 0,
    `z` FLOAT NOT NULL DEFAULT 0,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `by` VARCHAR(100) NOT NULL DEFAULT '',
    `lines` TEXT NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `code` (`code`, `id`),
    KEY `state` (`state`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_gangs` (
    `gang` INT UNSIGNED NOT NULL,
    `day` INT UNSIGNED NOT NULL,
    `mode` TINYINT UNSIGNED NOT NULL,
    `arena` VARCHAR(40) NOT NULL,
    `name` VARCHAR(60) NOT NULL DEFAULT '',
    `matches` INT UNSIGNED NOT NULL DEFAULT 0,
    `wins` INT UNSIGNED NOT NULL DEFAULT 0,
    `losses` INT UNSIGNED NOT NULL DEFAULT 0,
    `points` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`gang`, `day`, `mode`, `arena`),
    KEY `day` (`day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_extra` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `stat` VARCHAR(40) NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `amount` INT NOT NULL,
    `reason` VARCHAR(100) NOT NULL DEFAULT '',
    `ref` VARCHAR(80) NULL,
    `by` VARCHAR(60) NOT NULL DEFAULT '',
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`stat`, `identifier`, `ref`),
    KEY `person` (`identifier`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_sums` (
    `stat` VARCHAR(40) NOT NULL,
    `day` INT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `amount` BIGINT NOT NULL DEFAULT 0,
    PRIMARY KEY (`stat`, `day`, `identifier`),
    KEY `person` (`identifier`, `day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_schedule` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `at` INT UNSIGNED NOT NULL,
    `terms` TEXT NOT NULL,
    `names` TEXT NOT NULL,
    `note` VARCHAR(100) NOT NULL DEFAULT '',
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `made` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_fixes` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match` INT UNSIGNED NOT NULL,
    `code` CHAR(5) NOT NULL,
    `turn` SMALLINT UNSIGNED NOT NULL,
    `step` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `identifier` VARCHAR(64) NOT NULL DEFAULT '',
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `reason` VARCHAR(100) NOT NULL DEFAULT '',
    `before_a` TINYINT UNSIGNED NOT NULL,
    `before_b` TINYINT UNSIGNED NOT NULL,
    `score_a` TINYINT UNSIGNED NOT NULL,
    `score_b` TINYINT UNSIGNED NOT NULL,
    `points_a` INT NOT NULL DEFAULT 0,
    `points_b` INT NOT NULL DEFAULT 0,
    `story_a` INT NOT NULL DEFAULT 0,
    `story_b` INT NOT NULL DEFAULT 0,
    `at` INT UNSIGNED NOT NULL,
    `over` TEXT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `match` (`match`, `turn`),
    KEY `step` (`step`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_battleworld_prizes` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match` INT UNSIGNED NOT NULL,
    `code` CHAR(5) NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `things` TEXT NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 2,
    `made` INT UNSIGNED NOT NULL,
    `given` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `match` (`match`, `identifier`),
    KEY `person` (`identifier`, `made`),
    KEY `state` (`state`, `made`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
