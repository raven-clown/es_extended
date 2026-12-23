-- raven_crafting creates this table on start. Run it yourself only when the database user of the server can not create tables
CREATE TABLE IF NOT EXISTS `raven_crafting` (
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `points` INT UNSIGNED NOT NULL DEFAULT 0,
    `since` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`, `name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
