# Changelog

All notable changes to raven_expire. Versions follow [semantic versioning](https://semver.org).

## [1.2.0] - 2026-12-18

### Added
- `give` takes a fifth argument `force`. With `true` it skips the carry check and the item limit. The `expiregive` command uses it
- Locale `box_partly`, shown when a box gave some rewards but not all

### Changed
- Needs raven_core 3.1.0, which enforces item limits in `addInventoryItem`. A timed item the core refuses is not recorded, so nothing expires that was never given, and the box is handed back when nothing in it could be given (with `force`)
- A timed item lands in the inventory before the expiry list reaches the client (`flushInventory`)

## [1.1.1] - 2026-12-18

### Changed
- Docs and notes no longer name outside projects

## [1.1.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. It calls `exports.raven_core` and depends on raven_core, so the item rules it sets stay owned by raven_expire

## [1.0.3] - 2026-12-13

### Fixed
- The item and weapon name check at start ran before es_extended had loaded items, so a cold boot reported every item as missing. It now runs on `esx:ready`, or right away when the core is already up. Needs es_extended 2.9.0.

## [1.0.2] - 2026-12-13

### Changed
- A sweep returns before touching es_extended when the player has nothing due, which is most players most of the time. When something is due it fetches only the six fields it uses instead of the whole player.
- A restart of raven_expire with players online attaches them by server id instead of copying every player out of es_extended at once.
- Expiry log lines read `name [id] lost item xN (expired)` like the other logs.

## [1.0.1] - 2026-12-13

### Fixed

- A player who leaves in the middle of a sweep no longer keeps an expired item; it is taken on the next login
- Item rules are applied as soon as the resource starts and old ones are cleared first

## [1.0.0] - 2026-12-13

First version. Replaces the old item expiry script and `raven_rented`.

### Added

- Timed items in `pass` and `stack` modes, and timed weapons, all bound to their owner
- Expiry date and time left in the inventory, red near the end
- Box items that give items, weapons and vehicles
- Timed vehicles through raven_garage
- Admin commands `expiregive` and `expirelist`
- Exports for other resources, plus the exports of the old item expiry script
- `sql/migrate_from_undg_and_rented.sql` to move existing data
