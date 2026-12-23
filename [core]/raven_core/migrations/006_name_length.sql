-- Databases from before this core may have 16 letters here, a new character may have 32. Wide enough that nothing already there is cut
ALTER TABLE `users` MODIFY COLUMN `firstname` VARCHAR(255) NULL DEFAULT NULL;

ALTER TABLE `users` MODIFY COLUMN `lastname` VARCHAR(255) NULL DEFAULT NULL;
