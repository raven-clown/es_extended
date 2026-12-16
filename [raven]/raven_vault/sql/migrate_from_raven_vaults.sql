-- Copies vaults from the old raven_vaults_owner / raven_vaults_inventory tables into raven_vault.
-- Run raven_vault.sql first. The old tables are left untouched.
-- Personal vaults become "player:<identifier>". Shared vaults keep the job mapping below,
-- edit it if your old vault ids differ.

INSERT INTO `raven_vault` (`id`, `items`, `accounts`, `weapons`)
SELECT CONCAT('player:', o.`identifier`), i.`items`, i.`accounts`, i.`loadout`
FROM `raven_vaults_owner` o
JOIN `raven_vaults_inventory` i ON i.`vault_id` = o.`serial`
ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`);

INSERT INTO `raven_vault` (`id`, `items`, `accounts`, `weapons`)
SELECT CASE i.`vault_id`
		WHEN 'raven' THEN 'society:police'
		WHEN 'nox' THEN 'society:council'
		WHEN 'moor' THEN 'society:ambulance'
		WHEN 'admin' THEN 'society:admin'
	END, i.`items`, i.`accounts`, i.`loadout`
FROM `raven_vaults_inventory` i
WHERE i.`vault_id` IN ('raven', 'nox', 'moor', 'admin')
ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`);
