-- Copies the old raven_vehicles table into owned_vehicles.
-- target held the garage name for a parked vehicle, '' for a vehicle that was out
-- and 'event' for an event vehicle. Vehicles that were out are left in the impound lot,
-- event vehicles can be taken from it for free (Config.FreePounds.event).
-- Plates already in owned_vehicles are skipped. raven_vehicles is not changed.

ALTER TABLE `owned_vehicles` ADD COLUMN IF NOT EXISTS `name` VARCHAR(50) NULL DEFAULT NULL;

INSERT IGNORE INTO `owned_vehicles` (`owner`, `plate`, `vehicle`, `type`, `stored`, `parking`, `pound`)
SELECT
    `owner`,
    `plate`,
    `vehicle`,
    COALESCE(NULLIF(`type`, ''), 'car'),
    CASE WHEN `target` IS NULL OR `target` IN ('', 'event') THEN 0 ELSE 1 END,
    CASE WHEN `target` IS NULL OR `target` IN ('', 'event') THEN NULL ELSE `target` END,
    CASE WHEN `target` = 'event' THEN 'event' ELSE NULL END
FROM `raven_vehicles`;
