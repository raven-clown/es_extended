CREATE TABLE IF NOT EXISTS `raven_billing_people` (
    `uid` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    PRIMARY KEY (`uid`),
    UNIQUE KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_billing_bills` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `kind` TINYINT UNSIGNED NOT NULL,
    `agency` VARCHAR(48) NOT NULL DEFAULT '',
    `uid` INT UNSIGNED NOT NULL,
    `issuer` INT UNSIGNED NOT NULL DEFAULT 0,
    `amount` BIGINT UNSIGNED NOT NULL,
    `paid` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `state` TINYINT UNSIGNED NOT NULL,
    `back` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `left` INT UNSIGNED NOT NULL DEFAULT 0,
    `reasons` TEXT NOT NULL,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `x` SMALLINT NOT NULL DEFAULT 0,
    `y` SMALLINT NOT NULL DEFAULT 0,
    `created` INT UNSIGNED NOT NULL,
    `seen` INT UNSIGNED NOT NULL DEFAULT 0,
    `closed` INT UNSIGNED NOT NULL DEFAULT 0,
    `how` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `judge` INT UNSIGNED NOT NULL DEFAULT 0,
    `why` VARCHAR(255) NOT NULL DEFAULT '',
    `ref` VARCHAR(128) NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`ref`),
    KEY `uid` (`uid`, `state`),
    KEY `target` (`uid`, `created`),
    KEY `issuer` (`issuer`, `created`),
    KEY `agency` (`agency`, `state`, `id`),
    KEY `closed` (`closed`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_billing_payments` (
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL DEFAULT 0,
    `bill` INT UNSIGNED NOT NULL DEFAULT 0,
    `how` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `money` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `bank` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `account` VARCHAR(64) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`),
    KEY `state` (`state`, `id`),
    KEY `uid` (`uid`, `state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_billing_parts` (
    `payment` BIGINT UNSIGNED NOT NULL,
    `bill` INT UNSIGNED NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `released` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`payment`, `bill`),
    KEY `bill` (`bill`),
    KEY `released` (`released`, `bill`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
