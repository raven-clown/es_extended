-- The resource makes these tables by itself when it starts. Only the item at the end has to be added by hand
CREATE TABLE IF NOT EXISTS `raven_phone_users` (
    `uid` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `number` VARCHAR(15) NOT NULL,
    `name` VARCHAR(60) NULL,
    `about` VARCHAR(200) NULL,
    `picture` CHAR(12) CHARACTER SET ascii NULL,
    `named` INT UNSIGNED NOT NULL DEFAULT 0,
    `code_size` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `code_hash` CHAR(64) CHARACTER SET ascii NULL,
    `settings` TEXT NULL,
    `seen` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`uid`),
    UNIQUE KEY `identifier` (`identifier`),
    UNIQUE KEY `number` (`number`),
    KEY `seen` (`seen`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_contacts` (
    `owner` INT UNSIGNED NOT NULL,
    `number` VARCHAR(15) NOT NULL,
    `name` VARCHAR(60) NOT NULL,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `picture` CHAR(12) CHARACTER SET ascii NULL,
    `flags` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`owner`, `number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_notes` (
    `owner` INT UNSIGNED NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `title` VARCHAR(120) NOT NULL DEFAULT '',
    `body` TEXT NOT NULL,
    `flags` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `changed` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_media` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner` INT UNSIGNED NOT NULL,
    `name` CHAR(12) CHARACTER SET ascii NOT NULL,
    `bytes` INT UNSIGNED NOT NULL,
    `width` SMALLINT UNSIGNED NOT NULL,
    `height` SMALLINT UNSIGNED NOT NULL,
    `created` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `name` (`name`),
    KEY `owner` (`owner`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('phone_pro_max', 'R18 Pro Max', 1);
