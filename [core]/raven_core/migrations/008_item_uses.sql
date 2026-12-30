-- How many uses the items of config/itemuses.lua had at most, so a smaller number later takes nothing away
CREATE TABLE IF NOT EXISTS `item_uses` (
	`name` VARCHAR(50) NOT NULL,
	`tier` TINYINT UNSIGNED NOT NULL,
	`uses` SMALLINT UNSIGNED NOT NULL,
	`label` VARCHAR(50) NOT NULL,
	`weight` INT NOT NULL DEFAULT 1,

	PRIMARY KEY (`name`, `tier`)
) ENGINE=InnoDB;
