# Changelog

All notable changes to raven_keys. Versions follow [semantic versioning](https://semver.org).

## [1.3.0] - 2026-12-20

### Added
- `Config.Extensions.garage`: `owned_vehicles` takes owners from the `owned_vehicles` table, so the key works with another garage script. In this mode a key opens only a vehicle of the saved model that the owner's game or the server spawned, and the owner is read again before the key is given
- `Config.Framework`: `esx` runs on ESX Legacy

### Changed
- Framework, notification and database calls moved into `config/`, pure rules into `shared/domain/`, the garage link into `bridge/`. If you edited `server/rights.lua`, it is now `shared/domain/rights.lua`

### Fixed
- A vehicle deleted while its key is being checked is no longer locked

## [1.2.1] - 2026-12-18

### Changed
- Credits and notes no longer name outside projects

## [1.2.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. The core export, the manifest dependency and the `Config.Hooks.CanUse` example now use `raven_core`

## [1.1.0] - 2026-12-13

### Added
- Client export `togglePlate(plate)` locks or unlocks one vehicle by plate when it is within reach, and says `<plate> is not close enough` otherwise. raven_inventory uses it for keys placed on the hotbar
- Locale key `far`

## [1.0.0] - 2026-12-13

First version. Replaces the old vehicle key script.

### Added
- U locks or unlocks the nearest vehicle the player holds a key for, within 8 m
- Keys from raven_garage owners and renters, keys given by export, and a hook for job vehicles
- Owner and renter keys open only the entity raven_garage issued for the plate, so a changed plate text or a copied car does not open
- The server locks through the `raven_lock` vehicle state bag and the door lock native
- Remote sound and light flash for players nearby, key fob animation for the player
- Exports `giveKey`, `removeKey`, `hasKey`, `setLocked`, `isLocked`, and client `block` and `toggle`
