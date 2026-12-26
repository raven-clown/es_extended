-- A search by name reads this instead of the whole row of every character
ALTER TABLE `users` ADD INDEX IF NOT EXISTS `idx_users_name` (`firstname`, `lastname`);
