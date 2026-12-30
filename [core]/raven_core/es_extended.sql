CREATE TABLE IF NOT EXISTS `items` (
	`name` VARCHAR(50) NOT NULL,
	`label` VARCHAR(50) NOT NULL,
	`weight` INT NOT NULL DEFAULT 1,
	`limit` INT NOT NULL DEFAULT -1,

	PRIMARY KEY (`name`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `item_uses` (
	`name` VARCHAR(50) NOT NULL,
	`tier` TINYINT UNSIGNED NOT NULL,
	`uses` SMALLINT UNSIGNED NOT NULL,
	`label` VARCHAR(50) NOT NULL,
	`weight` INT NOT NULL DEFAULT 1,

	PRIMARY KEY (`name`, `tier`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `jobs` (
	`name` VARCHAR(50) NOT NULL,
	`label` VARCHAR(50) DEFAULT NULL,

	PRIMARY KEY (`name`)
) ENGINE=InnoDB;

INSERT IGNORE INTO `jobs` (`name`, `label`) VALUES ('unemployed', 'Unemployed');

CREATE TABLE IF NOT EXISTS `job_grades` (
	`id` INT NOT NULL AUTO_INCREMENT,
	`job_name` VARCHAR(50) DEFAULT NULL,
	`grade` INT NOT NULL,
	`name` VARCHAR(50) NOT NULL,
	`label` VARCHAR(50) NOT NULL,
	`salary` INT NOT NULL,
	`skin_male` LONGTEXT NULL DEFAULT NULL,
	`skin_female` LONGTEXT NULL DEFAULT NULL,

	PRIMARY KEY (`id`),
	UNIQUE KEY `job_grade` (`job_name`, `grade`)
) ENGINE=InnoDB;

INSERT IGNORE INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`, `skin_male`, `skin_female`) VALUES ('unemployed', 0, 'unemployed', 'Unemployed', 200, '{}', '{}');

CREATE TABLE IF NOT EXISTS `users` (
	`identifier` VARCHAR(60) NOT NULL,
	`accounts` LONGTEXT NULL DEFAULT NULL,
	`group` VARCHAR(50) NULL DEFAULT 'user',
	`inventory` LONGTEXT NULL DEFAULT NULL,
	`job` VARCHAR(50) NULL DEFAULT 'unemployed',
	`job_grade` INT NULL DEFAULT 0,
	`loadout` LONGTEXT NULL DEFAULT NULL,
	`metadata` LONGTEXT NULL DEFAULT NULL,
	`position` LONGTEXT NULL DEFAULT NULL,
	`firstname` VARCHAR(32) NULL DEFAULT NULL,
	`lastname` VARCHAR(32) NULL DEFAULT NULL,
	`dateofbirth` VARCHAR(10) NULL DEFAULT NULL,
	`sex` VARCHAR(1) NULL DEFAULT NULL,
	`height` INT NULL DEFAULT NULL,
	`skin` LONGTEXT NULL DEFAULT NULL,
	`created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
	`last_seen` TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,

	PRIMARY KEY (`identifier`),
	KEY `idx_users_job` (`job`, `job_grade`),
	KEY `idx_users_name` (`firstname`, `lastname`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `user_characters` (
	`license` VARCHAR(60) NOT NULL,
	`char_limit` INT NOT NULL DEFAULT 1,

	PRIMARY KEY (`license`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `owned_vehicles` (
	`owner` VARCHAR(60) DEFAULT NULL,
	`plate` VARCHAR(12) NOT NULL,
	`vehicle` LONGTEXT NULL DEFAULT NULL,
	`type` VARCHAR(20) NOT NULL DEFAULT 'car',
	`job` VARCHAR(20) NULL DEFAULT NULL,
	`stored` TINYINT NOT NULL DEFAULT 0,
	`parking` VARCHAR(60) NULL DEFAULT NULL,
	`pound` VARCHAR(60) NULL DEFAULT NULL,

	PRIMARY KEY (`plate`),
	KEY `idx_owned_vehicles_owner` (`owner`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `esx_migrations` (
	`version` INT NOT NULL,
	`name` VARCHAR(100) NOT NULL,
	`applied_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

	PRIMARY KEY (`version`)
) ENGINE=InnoDB;
