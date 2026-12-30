-- The resource makes these tables itself when it starts. Run this only when its database user may not create tables
CREATE TABLE IF NOT EXISTS `raven_rewards_people` (
    `owner` VARCHAR(80) NOT NULL,
    `start` INT NOT NULL DEFAULT 0,
    `last` INT NOT NULL DEFAULT -1,
    `count` INT UNSIGNED NOT NULL DEFAULT 0,
    `premium` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_rewards_days` (
    `owner` VARCHAR(80) NOT NULL,
    `day` INT NOT NULL,
    `seconds` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `day`),
    KEY `day` (`day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_rewards_claims` (
    `id` BIGINT UNSIGNED NOT NULL,
    `owner` VARCHAR(80) NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `period` INT NOT NULL,
    `slot` INT UNSIGNED NOT NULL,
    `track` TINYINT UNSIGNED NOT NULL,
    `identifier` VARCHAR(80) NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `step` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `things` TEXT NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `once` (`owner`, `kind`, `period`, `slot`, `track`),
    KEY `period` (`kind`, `period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
