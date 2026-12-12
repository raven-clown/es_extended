CREATE TABLE IF NOT EXISTS `raven_trunk` (
	`plate` VARCHAR(12) NOT NULL,
	`items` LONGTEXT NULL DEFAULT NULL,
	`accounts` LONGTEXT NULL DEFAULT NULL,
	`weapons` LONGTEXT NULL DEFAULT NULL,
	PRIMARY KEY (`plate`)
) ENGINE=InnoDB;

-- An existing raven_trunk table from raven_garage only needs the weapons column.
-- raven_trunk adds it on start, this line does the same by hand.
ALTER TABLE `raven_trunk` ADD COLUMN IF NOT EXISTS `weapons` LONGTEXT NULL DEFAULT NULL;
