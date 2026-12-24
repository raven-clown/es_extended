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
    `before` VARCHAR(255) NULL,
    `after` VARCHAR(255) NULL,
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
