-- raven_skin creates these tables by itself when it starts. This file is only for who wants to do it by hand

-- Outfits of the wardrobes. data is { "torso_1": 5, ... } with every key of the clothes
CREATE TABLE IF NOT EXISTS `raven_skin_outfits` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `name` VARCHAR(60) NOT NULL,
    `sex` TINYINT UNSIGNED NOT NULL,
    `data` TEXT NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

-- Pieces staff locked in the game. sex 0 is male and 1 female, colour -1 is the whole piece.
-- who is a list of [kind, name, level, label], kind 1 job, 2 gang, 3 rank, 4 item, 5 nobody
CREATE TABLE IF NOT EXISTS `raven_skin_locks` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `sex` TINYINT UNSIGNED NOT NULL,
    `part` VARCHAR(20) NOT NULL,
    `piece` SMALLINT UNSIGNED NOT NULL,
    `colour` SMALLINT NOT NULL,
    `who` TEXT NOT NULL,
    `made_by` VARCHAR(100) NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `piece` (`sex`, `part`, `piece`, `colour`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
