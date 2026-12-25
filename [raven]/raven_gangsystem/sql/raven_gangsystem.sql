-- raven_gangsystem creates these tables itself when it starts. Only needed when its database user may not create tables

CREATE TABLE IF NOT EXISTS `raven_gangsystem` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `type` VARCHAR(20) NOT NULL,
    `name` VARCHAR(60) NOT NULL,
    `tag` VARCHAR(8) NOT NULL,
    `tier` VARCHAR(20) NOT NULL,
    `most` SMALLINT UNSIGNED NULL,
    `color` CHAR(6) CHARACTER SET ascii NOT NULL,
    `shape` VARCHAR(10) NOT NULL,
    `logo` VARCHAR(255) NULL,
    `notice` VARCHAR(500) NULL,
    `notice_by` VARCHAR(80) NULL,
    `notice_at` INT UNSIGNED NULL,
    `marks` VARCHAR(255) NULL,
    `protect` INT UNSIGNED NULL,
    `ranks` TEXT NULL,
    `created` INT UNSIGNED NOT NULL,
    `edited` INT UNSIGNED NULL,
    `gone` INT UNSIGNED NULL,
    `removed` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `roster` MEDIUMTEXT NULL,
    PRIMARY KEY (`id`),
    KEY `removed` (`removed`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_members` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `slot` VARCHAR(20) NOT NULL DEFAULT '',
    `gang` INT UNSIGNED NOT NULL,
    `name` VARCHAR(80) NOT NULL,
    `sex` CHAR(1) NULL,
    `rank` VARCHAR(20) NOT NULL,
    `reserve` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `joined` INT UNSIGNED NOT NULL,
    `by_name` VARCHAR(80) NULL,
    `seen` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `character` (`identifier`, `slot`),
    KEY `gang` (`gang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_past` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `gang` INT UNSIGNED NOT NULL,
    `name` VARCHAR(80) NOT NULL,
    `joined` INT UNSIGNED NOT NULL,
    `left_at` INT UNSIGNED NOT NULL,
    `why` TINYINT UNSIGNED NOT NULL,
    `by_name` VARCHAR(80) NULL,
    `reason` VARCHAR(255) NULL,
    `wait` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `identifier` (`identifier`, `id`),
    KEY `wait` (`wait`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_history` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `gang` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `what` TINYINT UNSIGNED NOT NULL,
    `council` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `actor` VARCHAR(64) NULL,
    `actor_name` VARCHAR(80) NULL,
    `target` VARCHAR(80) NULL,
    `before` VARCHAR(500) NULL,
    `after` VARCHAR(500) NULL,
    PRIMARY KEY (`id`),
    KEY `gang` (`gang`, `id`),
    KEY `council` (`council`, `id`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_cards` (
    `identifier` VARCHAR(64) NOT NULL,
    `item` VARCHAR(60) NOT NULL,
    `count` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`identifier`, `item`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_stories` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `a` INT UNSIGNED NOT NULL,
    `b` INT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `sa` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `sb` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `name` VARCHAR(60) NOT NULL,
    `fights` SMALLINT UNSIGNED NOT NULL,
    `need` SMALLINT UNSIGNED NULL,
    `count` VARCHAR(255) NOT NULL,
    `place` VARCHAR(255) NOT NULL,
    `stake` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `from` INT UNSIGNED NOT NULL,
    `till` INT UNSIGNED NOT NULL,
    `paused` INT UNSIGNED NULL,
    `by_name` VARCHAR(80) NULL,
    `created` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_points` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `story` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `sa` SMALLINT UNSIGNED NOT NULL,
    `sb` SMALLINT UNSIGNED NOT NULL,
    `council` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `by_name` VARCHAR(80) NULL,
    `ref` VARCHAR(80) NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`story`, `ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_cars` (
    `plate` VARCHAR(20) NOT NULL,
    `gang` INT UNSIGNED NOT NULL,
    `given` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `by_name` VARCHAR(80) NULL,
    `least` VARCHAR(20) NULL,
    `people` TEXT NULL,
    `locked` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`plate`),
    KEY `gang` (`gang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_rides` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `gang` INT UNSIGNED NOT NULL,
    `plate` VARCHAR(20) NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `what` TINYINT UNSIGNED NOT NULL,
    `by_name` VARCHAR(80) NULL,
    `who` VARCHAR(80) NULL,
    `place` VARCHAR(80) NULL,
    `fuel` TINYINT UNSIGNED NULL,
    `engine` TINYINT UNSIGNED NULL,
    `body` TINYINT UNSIGNED NULL,
    PRIMARY KEY (`id`),
    KEY `car` (`gang`, `plate`, `id`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_took` (
    `gang` INT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `day` INT UNSIGNED NOT NULL,
    `items` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `weapons` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `accounts` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`day`, `gang`, `identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_store` (
    `gang` INT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `name` VARCHAR(60) NOT NULL DEFAULT '',
    `count` BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (`gang`, `kind`, `name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_claims` (
    `round` INT UNSIGNED NOT NULL,
    `slot` VARCHAR(20) NOT NULL DEFAULT '',
    `identifier` VARCHAR(64) NOT NULL,
    `gang` INT UNSIGNED NOT NULL,
    `type` VARCHAR(20) NOT NULL,
    `name` VARCHAR(80) NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `till` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`round`, `slot`, `identifier`),
    KEY `till` (`till`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_people` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(80) NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_ranks` (
    `month` INT UNSIGNED NOT NULL,
    `type` VARCHAR(20) NOT NULL,
    `holder` INT UNSIGNED NOT NULL,
    `group` VARCHAR(20) NOT NULL DEFAULT '',
    `points` INT UNSIGNED NOT NULL DEFAULT 0,
    `at` INT UNSIGNED NOT NULL,
    `place` SMALLINT UNSIGNED NULL,
    PRIMARY KEY (`month`, `type`, `holder`, `group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_ranklog` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `type` VARCHAR(20) NOT NULL,
    `holder` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `month` INT UNSIGNED NOT NULL,
    `what` TINYINT UNSIGNED NOT NULL,
    `group` VARCHAR(20) NULL,
    `points` INT NOT NULL DEFAULT 0,
    `who` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `by_name` VARCHAR(80) NULL,
    `reason` VARCHAR(255) NULL,
    `ref` VARCHAR(80) NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`type`, `holder`, `ref`),
    KEY `type` (`type`, `id`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_months` (
    `month` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_prizes` (
    `type` VARCHAR(20) NOT NULL,
    `list` TEXT NOT NULL,
    PRIMARY KEY (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_rewards` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `type` VARCHAR(20) NOT NULL,
    `holder` INT UNSIGNED NOT NULL,
    `month` INT UNSIGNED NOT NULL DEFAULT 0,
    `place` SMALLINT UNSIGNED NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `name` VARCHAR(60) NOT NULL,
    `count` INT UNSIGNED NOT NULL,
    `ammo` SMALLINT UNSIGNED NULL,
    `vehicle` VARCHAR(20) NULL,
    `garage` VARCHAR(60) NULL,
    `label` VARCHAR(80) NULL,
    `at` INT UNSIGNED NOT NULL,
    `till` INT UNSIGNED NOT NULL DEFAULT 0,
    `who` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `by_name` VARCHAR(80) NULL,
    `reason` VARCHAR(255) NULL,
    `taken` INT UNSIGNED NULL,
    `taken_by` VARCHAR(64) NULL,
    `taken_name` VARCHAR(80) NULL,
    PRIMARY KEY (`id`),
    KEY `type` (`type`, `id`),
    KEY `holder` (`type`, `holder`),
    KEY `taken` (`taken`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_paid` (
    `ref` VARCHAR(80) NOT NULL,
    `gang` INT UNSIGNED NOT NULL,
    `tickets` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `back` INT UNSIGNED NULL,
    PRIMARY KEY (`ref`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_fields` (
    `gang` INT UNSIGNED NOT NULL,
    `field` VARCHAR(10) CHARACTER SET ascii NOT NULL,
    `changed` INT UNSIGNED NULL,
    `wanted` VARCHAR(255) NULL,
    `asked` INT UNSIGNED NULL,
    `asked_by` VARCHAR(64) NULL,
    `asked_name` VARCHAR(80) NULL,
    `price` BIGINT NULL,
    `pay_from` VARCHAR(20) CHARACTER SET ascii NULL,
    PRIMARY KEY (`gang`, `field`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_dues` (
    `ref` VARCHAR(80) NOT NULL,
    `gang` INT UNSIGNED NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `fields` VARCHAR(60) CHARACTER SET ascii NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gangsystem_files` (
    `name` CHAR(12) CHARACTER SET ascii NOT NULL,
    `gang` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
