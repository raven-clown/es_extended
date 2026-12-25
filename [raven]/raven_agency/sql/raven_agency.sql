-- raven_agency creates these tables by itself when it starts. This file is only for who wants to do it by hand

-- Time on duty. A shift is one line, or several when the time stopped in between, with the same number in shift. What counts is always the
-- time from started to ended, both in seconds since 1970. open lines are still running
CREATE TABLE IF NOT EXISTS `raven_agency_shifts` (
    `id` BIGINT UNSIGNED NOT NULL,
    `shift` BIGINT UNSIGNED NOT NULL,
    `agency` VARCHAR(50) NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `started` BIGINT NOT NULL,
    `ended` BIGINT NOT NULL,
    `open` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `agency` (`agency`, `ended`),
    KEY `member` (`agency`, `identifier`, `ended`),
    KEY `identifier` (`identifier`, `ended`),
    KEY `ended` (`ended`),
    KEY `open` (`open`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- The history. What kind, a and b mean is in shared/domain/wire.lua
CREATE TABLE IF NOT EXISTS `raven_agency_log` (
    `id` BIGINT UNSIGNED NOT NULL,
    `agency` VARCHAR(50) NOT NULL,
    `at` BIGINT NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `about` VARCHAR(64) NOT NULL,
    `about_name` VARCHAR(100) NOT NULL DEFAULT '',
    `a` INT NOT NULL DEFAULT 0,
    `b` INT NOT NULL DEFAULT 0,
    `reason` VARCHAR(200) NOT NULL DEFAULT '',
    PRIMARY KEY (`id`),
    KEY `agency` (`agency`, `id`),
    KEY `about` (`agency`, `about`, `id`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
