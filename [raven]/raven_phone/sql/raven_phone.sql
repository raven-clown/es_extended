-- The resource makes these tables by itself when it starts. Only the item at the end has to be added by hand
CREATE TABLE IF NOT EXISTS `raven_phone_users` (
    `uid` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `identifier` VARCHAR(64) NOT NULL,
    `number` VARCHAR(15) NOT NULL,
    `name` VARCHAR(60) NULL,
    `about` VARCHAR(200) NULL,
    `picture` CHAR(12) CHARACTER SET ascii NULL,
    `named` INT UNSIGNED NOT NULL DEFAULT 0,
    `code_size` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `code_hash` CHAR(64) CHARACTER SET ascii NULL,
    `settings` TEXT NULL,
    `seen` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`uid`),
    UNIQUE KEY `identifier` (`identifier`),
    UNIQUE KEY `number` (`number`),
    KEY `seen` (`seen`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_contacts` (
    `owner` INT UNSIGNED NOT NULL,
    `number` VARCHAR(15) NOT NULL,
    `name` VARCHAR(60) NOT NULL,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `picture` CHAR(12) CHARACTER SET ascii NULL,
    `flags` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`owner`, `number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_notes` (
    `owner` INT UNSIGNED NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `title` VARCHAR(120) NOT NULL DEFAULT '',
    `body` TEXT NOT NULL,
    `flags` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `changed` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_media` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner` INT UNSIGNED NOT NULL,
    `name` CHAR(12) CHARACTER SET ascii NOT NULL,
    `bytes` INT UNSIGNED NOT NULL,
    `width` SMALLINT UNSIGNED NOT NULL,
    `height` SMALLINT UNSIGNED NOT NULL,
    `created` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `name` (`name`),
    KEY `owner` (`owner`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_chats` (
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `pair` VARCHAR(60) NULL,
    `name` VARCHAR(60) NULL,
    `picture` CHAR(12) CHARACTER SET ascii NULL,
    `theme` VARCHAR(20) CHARACTER SET ascii NULL,
    `pins` VARCHAR(255) CHARACTER SET ascii NULL,
    `last_id` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `pair` (`pair`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_members` (
    `chat` BIGINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `role` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `flags` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `unread` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `read_id` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `clear_id` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `nick` VARCHAR(40) NULL,
    `quiet` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`uid`, `chat`),
    KEY `chat` (`chat`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_messages` (
    `chat` BIGINT UNSIGNED NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `sender` INT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `body` VARCHAR(560) NOT NULL DEFAULT '',
    `ref` BIGINT UNSIGNED NULL,
    PRIMARY KEY (`chat`, `id`),
    KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_reactions` (
    `chat` BIGINT UNSIGNED NOT NULL,
    `message` BIGINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (`chat`, `message`, `uid`),
    KEY `message` (`message`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_calls` (
    `owner` INT UNSIGNED NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `number` VARCHAR(15) NOT NULL DEFAULT '',
    `state` TINYINT UNSIGNED NOT NULL,
    `seconds` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`owner`, `id`),
    KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_blocks` (
    `owner` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_plans` (
    `id` BIGINT UNSIGNED NOT NULL,
    `owner` INT UNSIGNED NOT NULL,
    `chat` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `title` VARCHAR(120) NOT NULL,
    `note` TEXT NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    `remind` SMALLINT NOT NULL DEFAULT -1,
    `again` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `zone` SMALLINT NOT NULL DEFAULT 0,
    `due` INT UNSIGNED NULL,
    PRIMARY KEY (`id`),
    KEY `chat` (`chat`, `owner`),
    KEY `due` (`due`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_bills` (
    `id` BIGINT UNSIGNED NOT NULL,
    `chat` BIGINT UNSIGNED NOT NULL,
    `owner` INT UNSIGNED NOT NULL,
    `account` VARCHAR(20) NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `note` VARCHAR(240) NOT NULL DEFAULT '',
    `closed` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `chat` (`chat`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_bill_people` (
    `bill` BIGINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `account` VARCHAR(20) DEFAULT NULL,
    `tries` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`bill`, `uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_posts` (
    `id` BIGINT UNSIGNED NOT NULL,
    `author` INT UNSIGNED NOT NULL,
    `root` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `parent` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `shown` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `shower` INT UNSIGNED NOT NULL DEFAULT 0,
    `audience` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `open` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `body` TEXT NOT NULL,
    `pictures` VARCHAR(255) CHARACTER SET ascii NOT NULL DEFAULT '',
    `likes` INT UNSIGNED NOT NULL DEFAULT 0,
    `reposts` INT UNSIGNED NOT NULL DEFAULT 0,
    `replies` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `shown` (`shown`),
    KEY `open` (`open`, `shown`),
    KEY `root` (`root`, `id`),
    KEY `author` (`author`, `root`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_post_marks` (
    `post` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`post`, `kind`, `uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_post_hidden` (
    `owner` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_post_follows` (
    `owner` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `uid`),
    KEY `uid` (`uid`, `owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_post_private` (
    `uid` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_post_requests` (
    `owner` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `uid`),
    KEY `uid` (`uid`, `owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_post_close` (
    `owner` INT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `uid`),
    KEY `uid` (`uid`, `owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_stories` (
    `id` BIGINT UNSIGNED NOT NULL,
    `author` INT UNSIGNED NOT NULL,
    `audience` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `open` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `picture` VARCHAR(60) CHARACTER SET ascii NOT NULL DEFAULT '',
    `body` TEXT NOT NULL,
    `paper` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `place` TINYINT UNSIGNED NOT NULL DEFAULT 50,
    `song` CHAR(11) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '',
    `start` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `clip` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `author` (`author`, `id`),
    KEY `open` (`open`, `id`, `author`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_story_seen` (
    `story` BIGINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `heart` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`story`, `uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_songs` (
    `id` CHAR(11) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `title` VARCHAR(120) NOT NULL,
    `artist` VARCHAR(80) NOT NULL,
    `seconds` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `used` INT UNSIGNED NOT NULL,
    `found` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `used` (`used`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `raven_phone_playlists` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner` INT UNSIGNED NOT NULL,
    `name` VARCHAR(60) NOT NULL,
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_playlist_songs` (
    `list` INT UNSIGNED NOT NULL,
    `song` CHAR(11) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `place` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`list`, `song`),
    KEY `song` (`song`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_shops` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uid` INT UNSIGNED NOT NULL,
    `account` VARCHAR(20) NOT NULL,
    `name` VARCHAR(160) NOT NULL,
    `price` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `x` DOUBLE NOT NULL,
    `y` DOUBLE NOT NULL,
    `z` DOUBLE NOT NULL,
    `till` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `uid` (`uid`),
    KEY `till` (`till`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_bill_payers` (
    `uid` INT UNSIGNED NOT NULL,
    `ref` VARCHAR(32) NOT NULL,
    `bill` INT UNSIGNED NOT NULL,
    `amount` BIGINT UNSIGNED NOT NULL,
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`uid`, `ref`),
    KEY `bill` (`bill`),
    KEY `at` (`at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_albums` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner` INT UNSIGNED NOT NULL,
    `name` VARCHAR(160) NOT NULL,
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_album_media` (
    `owner` INT UNSIGNED NOT NULL,
    `album` INT UNSIGNED NOT NULL,
    `media` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`owner`, `album`, `media`),
    KEY `media` (`media`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_trash` (
    `id` INT UNSIGNED NOT NULL,
    `owner` INT UNSIGNED NOT NULL,
    `name` CHAR(12) CHARACTER SET ascii NOT NULL,
    `hidden` CHAR(12) CHARACTER SET ascii NOT NULL,
    `bytes` INT UNSIGNED NOT NULL,
    `width` SMALLINT UNSIGNED NOT NULL,
    `height` SMALLINT UNSIGNED NOT NULL,
    `created` INT UNSIGNED NOT NULL,
    `gone` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `owner` (`owner`, `gone`),
    KEY `name` (`name`),
    KEY `hidden` (`hidden`),
    KEY `gone` (`gone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_unsent` (
    `chat` BIGINT UNSIGNED NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL,
    `body` VARCHAR(560) NOT NULL DEFAULT '',
    `at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`chat`, `id`),
    KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_leftovers` (
    `name` CHAR(12) CHARACTER SET ascii NOT NULL,
    PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_requests` (
    `id` BIGINT UNSIGNED NOT NULL,
    `chat` BIGINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    `service` VARCHAR(24) CHARACTER SET ascii NOT NULL,
    `state` TINYINT UNSIGNED NOT NULL DEFAULT 1,
    `taker` INT UNSIGNED NOT NULL DEFAULT 0,
    `hidden` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `x` DOUBLE NULL,
    `y` DOUBLE NULL,
    `z` DOUBLE NULL,
    `closed` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `state` (`state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_request_writers` (
    `chat` BIGINT UNSIGNED NOT NULL,
    `id` BIGINT UNSIGNED NOT NULL,
    `uid` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`chat`, `id`),
    KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS `raven_phone_work` (
    `uid` INT UNSIGNED NOT NULL,
    `data` VARCHAR(3000) NOT NULL,
    PRIMARY KEY (`uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES
    ('tool_phone', 'Phone', 1);
