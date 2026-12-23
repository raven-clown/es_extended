CREATE TABLE IF NOT EXISTS `raven_vault` (
	`id` VARCHAR(100) NOT NULL,
	`items` LONGTEXT NULL DEFAULT NULL,
	`accounts` LONGTEXT NULL DEFAULT NULL,
	`weapons` LONGTEXT NULL DEFAULT NULL,
	PRIMARY KEY (`id`)
) ENGINE=InnoDB;

-- Owner, name, level, members and history of vaults. The resource creates these on its own as well
CREATE TABLE IF NOT EXISTS `raven_vault_owned` (
	`id` VARCHAR(100) NOT NULL,
	`type` VARCHAR(60) NOT NULL,
	`owner` VARCHAR(80) NOT NULL,
	`owner_name` VARCHAR(80) NULL,
	`name` VARCHAR(100) NULL,
	`level` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
	`made` TINYINT(1) NOT NULL DEFAULT 0,
	`created` INT UNSIGNED NOT NULL DEFAULT 0,
	PRIMARY KEY (`id`),
	KEY `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `raven_vault_members` (
	`vault` VARCHAR(100) NOT NULL,
	`identifier` VARCHAR(80) NOT NULL,
	`name` VARCHAR(80) NULL,
	`rights` TINYINT UNSIGNED NOT NULL DEFAULT 0,
	PRIMARY KEY (`vault`, `identifier`),
	KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `raven_vault_history` (
	`n` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
	`vault` VARCHAR(100) NOT NULL,
	`at` INT UNSIGNED NOT NULL,
	`identifier` VARCHAR(80) NOT NULL,
	`name` VARCHAR(80) NULL,
	`act` TINYINT UNSIGNED NOT NULL,
	`kind` TINYINT UNSIGNED NOT NULL,
	`item` VARCHAR(64) NOT NULL,
	`amount` INT UNSIGNED NOT NULL,
	PRIMARY KEY (`n`),
	KEY `vault` (`vault`, `n`),
	KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
