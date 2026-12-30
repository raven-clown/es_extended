-- raven_process creates this table on start. Run it yourself only when the database user of the server can not create tables
CREATE TABLE IF NOT EXISTS `raven_process_furnaces` (
    `id` BIGINT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `place` VARCHAR(40) NOT NULL,
    `slot` TINYINT UNSIGNED NOT NULL,
    `recipe` VARCHAR(130) NOT NULL,
    `rounds` INT UNSIGNED NOT NULL,
    `taken` INT UNSIGNED NOT NULL DEFAULT 0,
    `uses` TEXT NOT NULL,
    `duration` INT UNSIGNED NOT NULL,
    `extra` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `seed` INT UNSIGNED NOT NULL,
    `since` BIGINT UNSIGNED NOT NULL,
    `turn` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `upto` INT UNSIGNED NOT NULL DEFAULT 0,
    `ends` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `furnace` (`identifier`, `place`, `slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
