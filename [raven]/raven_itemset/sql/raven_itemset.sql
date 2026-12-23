CREATE TABLE IF NOT EXISTS `raven_itemset` (
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `points` INT UNSIGNED NOT NULL DEFAULT 0,
    `since` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`, `name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_itemset_waiting` (
    `identifier` VARCHAR(64) NOT NULL,
    `things` MEDIUMTEXT NOT NULL,
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
