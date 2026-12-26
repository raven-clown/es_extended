-- raven_agency creates these tables by itself when it starts. This file is only for who wants to do it by hand
-- With the tables of 1.0.0 run this line as well:
-- ALTER TABLE `raven_agency_shifts` ADD COLUMN `grade` SMALLINT UNSIGNED NOT NULL DEFAULT 0;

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
    `grade` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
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

-- The pay. since is where the next run begins, rules is what leaders changed, coming what counts from the next run on
CREATE TABLE IF NOT EXISTS `raven_agency_pay` (
    `agency` VARCHAR(50) NOT NULL,
    `since` BIGINT NOT NULL,
    `off` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `rules` TEXT NOT NULL,
    `coming` TEXT NULL,
    PRIMARY KEY (`agency`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- No two runs of an agency begin at the same moment, so none can be written twice
CREATE TABLE IF NOT EXISTS `raven_agency_runs` (
    `id` BIGINT UNSIGNED NOT NULL,
    `agency` VARCHAR(50) NOT NULL,
    `started` BIGINT NOT NULL,
    `ended` BIGINT NOT NULL,
    `made` BIGINT NOT NULL,
    `over` BIGINT NOT NULL DEFAULT 0,
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `rules` TEXT NOT NULL,
    `account` VARCHAR(100) NOT NULL DEFAULT '',
    `income` BIGINT NOT NULL DEFAULT 0,
    `cases` INT NOT NULL DEFAULT 0,
    `need` BIGINT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `agency` (`agency`, `started`),
    KEY `over` (`over`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- What everybody gets in a run. state is in shared/domain/pay.lua
CREATE TABLE IF NOT EXISTS `raven_agency_run_lines` (
    `run` BIGINT UNSIGNED NOT NULL,
    `line` INT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `cases` INT NOT NULL DEFAULT 0,
    `share` BIGINT NOT NULL DEFAULT 0,
    `bonus` BIGINT NOT NULL DEFAULT 0,
    `seconds` BIGINT NOT NULL DEFAULT 0,
    `salary` BIGINT NOT NULL DEFAULT 0,
    `extra` BIGINT NOT NULL DEFAULT 0,
    `carried` BIGINT NOT NULL DEFAULT 0,
    `cut` BIGINT NOT NULL DEFAULT 0,
    `total` BIGINT NOT NULL DEFAULT 0,
    `pay` BIGINT NOT NULL DEFAULT 0,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`run`, `line`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- What leaders added or took by hand. run is 0 until it was counted in one
CREATE TABLE IF NOT EXISTS `raven_agency_extras` (
    `id` BIGINT UNSIGNED NOT NULL,
    `agency` VARCHAR(50) NOT NULL,
    `run` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL DEFAULT '',
    `amount` BIGINT NOT NULL,
    `reason` VARCHAR(200) NOT NULL DEFAULT '',
    `by` VARCHAR(64) NOT NULL DEFAULT '',
    `by_name` VARCHAR(100) NOT NULL DEFAULT '',
    `at` BIGINT NOT NULL,
    PRIMARY KEY (`id`),
    KEY `agency` (`agency`, `run`, `identifier`),
    KEY `member` (`agency`, `identifier`, `at`),
    KEY `run` (`run`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- What was counted already of each piece of work
CREATE TABLE IF NOT EXISTS `raven_agency_work` (
    `agency` VARCHAR(50) NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `at` BIGINT NOT NULL,
    `paid` BIGINT NOT NULL,
    `shared` BIGINT NOT NULL,
    `taker` TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (`agency`, `id`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
