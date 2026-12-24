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
    `frozen` INT UNSIGNED NOT NULL DEFAULT 0,
    `reason` VARCHAR(255) NOT NULL DEFAULT '',
    `notice` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `asker` INT UNSIGNED NOT NULL DEFAULT 0,
    `asked` INT UNSIGNED NOT NULL DEFAULT 0,
    `pin` VARCHAR(128) NOT NULL DEFAULT '',
    `tries` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `locked` INT UNSIGNED NOT NULL DEFAULT 0,
    `goal` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `number` (`number`),
    KEY `owner` (`owner`, `kind`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_people` (
    `uid` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `ask` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `envelope` TINYINT UNSIGNED NOT NULL DEFAULT 0,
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
    `heading` DOUBLE NOT NULL DEFAULT 0,
    `model` VARCHAR(64) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_members` (
    `account` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `rights` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `once` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `day` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `till` INT UNSIGNED NOT NULL DEFAULT 0,
    `bound` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `giver` INT UNSIGNED NOT NULL DEFAULT 0,
    `since` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`account`, `uid`),
    KEY `uid` (`uid`, `state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_grades` (
    `account` INT UNSIGNED NOT NULL,
    `grade` INT UNSIGNED NOT NULL,
    `rights` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `once` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `day` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`account`, `grade`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_log` (
    `account` INT UNSIGNED NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL DEFAULT 0,
    `person` INT UNSIGNED NOT NULL DEFAULT 0,
    `rights` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `text` VARCHAR(255) NOT NULL DEFAULT '',
    PRIMARY KEY (`account`, `id`),
    KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_envelopes` (
    `id` BIGINT UNSIGNED NOT NULL,
    `ref` VARCHAR(128) NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `account` INT UNSIGNED NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `shares` SMALLINT UNSIGNED NOT NULL,
    `random` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `own` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `wish` VARCHAR(255) NOT NULL DEFAULT '',
    `design` VARCHAR(32) NOT NULL DEFAULT '',
    `till` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`ref`),
    KEY `state` (`state`, `till`),
    KEY `uid` (`uid`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_parts` (
    `envelope` BIGINT UNSIGNED NOT NULL,
    `place` SMALLINT UNSIGNED NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `uid` INT UNSIGNED NULL,
    `at` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`envelope`, `place`),
    UNIQUE KEY `once` (`envelope`, `uid`),
    KEY `state` (`state`, `envelope`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_approvals` (
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `account` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `target` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `about` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `channel` VARCHAR(32) NOT NULL DEFAULT '',
    `place` VARCHAR(48) NOT NULL DEFAULT '',
    `till` INT UNSIGNED NOT NULL,
    `judge` INT UNSIGNED NOT NULL DEFAULT 0,
    `ref` VARCHAR(128) NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`ref`),
    KEY `account` (`account`, `state`),
    KEY `state` (`state`, `till`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_payrolls` (
    `id` BIGINT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `account` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `channel` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `state` (`state`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_wages` (
    `payroll` BIGINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`payroll`, `uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_schedules` (
    `id` BIGINT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `account` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `target` BIGINT UNSIGNED NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `every` TINYINT UNSIGNED NOT NULL,
    `first` INT UNSIGNED NOT NULL,
    `due` INT UNSIGNED NOT NULL,
    `times` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `misses` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `away` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `channel` VARCHAR(32) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`),
    KEY `due` (`state`, `away`, `due`),
    KEY `account` (`account`, `state`),
    KEY `uid` (`uid`, `state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_favorites` (
    `uid` INT UNSIGNED NOT NULL,
    `account` INT UNSIGNED NOT NULL,
    `name` VARCHAR(64) NOT NULL DEFAULT '',
    `nameless` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`uid`, `account`),
    KEY `account` (`account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_banking_slips` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uid` INT UNSIGNED NOT NULL,
    `row` BIGINT UNSIGNED NOT NULL,
    `made` INT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `uid` (`uid`, `at`, `id`),
    KEY `made` (`made`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
