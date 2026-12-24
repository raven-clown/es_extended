CREATE TABLE IF NOT EXISTS `raven_banking_accounts` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `number` BIGINT UNSIGNED NOT NULL,
    `kind` VARCHAR(16) NOT NULL,
    `owner` VARCHAR(64) NOT NULL,
    `name` VARCHAR(64) NOT NULL DEFAULT '',
    `color` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `balance` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `base` BIGINT NOT NULL DEFAULT 0,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `created` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `number` (`number`),
    KEY `owner` (`owner`, `kind`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_people` (
    `uid` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    PRIMARY KEY (`uid`),
    UNIQUE KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_moves` (
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `source` INT UNSIGNED NULL,
    `target` INT UNSIGNED NULL,
    `payer` INT UNSIGNED NULL,
    `payer_cash` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `payee` INT UNSIGNED NULL,
    `payee_cash` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `amount` BIGINT UNSIGNED NOT NULL,
    `fee` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `uid` INT UNSIGNED NULL,
    `channel` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `place` VARCHAR(48) NOT NULL DEFAULT '',
    `x` SMALLINT NOT NULL DEFAULT 0,
    `y` SMALLINT NOT NULL DEFAULT 0,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `ref` VARCHAR(128) NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`ref`),
    KEY `state` (`state`, `id`),
    KEY `payer` (`payer`, `state`),
    KEY `payee` (`payee`, `state`),
    KEY `target` (`target`, `state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_history` (
    `account` INT UNSIGNED NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `amount` BIGINT NOT NULL,
    `after` BIGINT NULL,
    `uid` INT UNSIGNED NULL,
    `other` INT UNSIGNED NULL,
    `channel` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `place` VARCHAR(48) NOT NULL DEFAULT '',
    `x` SMALLINT NOT NULL DEFAULT 0,
    `y` SMALLINT NOT NULL DEFAULT 0,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `move` BIGINT UNSIGNED NULL,
    PRIMARY KEY (`account`, `id`),
    KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_places` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `place` VARCHAR(32) NOT NULL,
    `x` DOUBLE NOT NULL,
    `y` DOUBLE NOT NULL,
    `z` DOUBLE NOT NULL,
    `identifier` VARCHAR(64) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
