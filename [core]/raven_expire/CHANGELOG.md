# Changelog

All notable changes to raven_expire. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-13

First version. Replaces `Undg_itemexpired` and `raven_rented`.

### Added

- Timed items in `pass` and `stack` modes, and timed weapons, all bound to their owner
- Expiry date and time left in the inventory, red near the end
- Box items that give items, weapons and vehicles
- Timed vehicles through raven_garage
- Admin commands `expiregive` and `expirelist`
- Exports for other resources, plus the old `Undg_itemexpired` ones
- `sql/migrate_from_undg_and_rented.sql` to move existing data
