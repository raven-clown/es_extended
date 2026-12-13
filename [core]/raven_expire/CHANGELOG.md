# Changelog

All notable changes to raven_expire. Versions follow [semantic versioning](https://semver.org).

## [1.0.1] - 2026-12-13

### Fixed

- A player who leaves in the middle of a sweep no longer keeps an expired item; it is taken on the next login
- Item rules are applied as soon as the resource starts and old ones are cleared first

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
