-- raven_council creates these on its own at the first start. Only for whoever runs the database without that right

CREATE TABLE IF NOT EXISTS `raven_council_service` (
    `id` BIGINT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `total` INT UNSIGNED NOT NULL,
    `done` INT UNSIGNED NOT NULL DEFAULT 0,
    `reason` VARCHAR(200) NOT NULL DEFAULT '',
    `place` VARCHAR(50) NOT NULL DEFAULT '',
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `at` BIGINT NOT NULL,
    `ended` BIGINT NOT NULL DEFAULT 0,
    `rev` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `identifier` (`identifier`),
    KEY `ended` (`ended`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_council_log` (
    `id` BIGINT UNSIGNED NOT NULL,
    `service` BIGINT UNSIGNED NOT NULL,
    `at` BIGINT NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `about` VARCHAR(64) NOT NULL,
    `about_name` VARCHAR(100) NOT NULL DEFAULT '',
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `count` INT NOT NULL DEFAULT 0,
    `reason` VARCHAR(200) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`),
    KEY `about` (`about`, `id`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
