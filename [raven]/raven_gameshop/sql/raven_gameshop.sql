CREATE TABLE IF NOT EXISTS `raven_gameshop` (
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `points` INT UNSIGNED NOT NULL DEFAULT 0,
    `since` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`, `name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gameshop_waiting` (
    `identifier` VARCHAR(64) NOT NULL,
    `things` MEDIUMTEXT NOT NULL,
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gameshop_orders` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(64) NOT NULL,
    `package` VARCHAR(64) NULL,
    `channel` VARCHAR(64) NOT NULL,
    `amount` INT UNSIGNED NOT NULL,
    `received` INT UNSIGNED NULL,
    `points` INT UNSIGNED NOT NULL DEFAULT 0,
    `bonus` INT UNSIGNED NOT NULL DEFAULT 0,
    `first` INT UNSIGNED NOT NULL DEFAULT 0,
    `things` TEXT NULL,
    `status` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `given` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `byhand` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `ref` VARCHAR(100) NULL,
    `sender` VARCHAR(100) NULL,
    `proof` VARCHAR(500) NULL,
    `note` VARCHAR(255) NULL,
    `created` BIGINT UNSIGNED NOT NULL,
    `paid` BIGINT UNSIGNED NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`ref`),
    KEY `owner` (`identifier`, `id`),
    KEY `state` (`status`, `given`),
    KEY `proof` (`proof`(64)),
    KEY `hand` (`byhand`, `received`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_gameshop_history` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `set` VARCHAR(64) NOT NULL,
    `count` SMALLINT UNSIGNED NOT NULL,
    `paid` TEXT NOT NULL,
    `got` MEDIUMTEXT NOT NULL,
    `at` BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `owner` (`identifier`, `id`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
