# Changelog

All notable changes to raven_keys. Versions follow [semantic versioning](https://semver.org).

## [1.7.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.7.0] - 2026-12-24

### Added
- Vehicles of a gang, with raven_garage 3.4.0: only the person who took one out last locks and unlocks it. Nothing in the config changes

## [1.6.0] - 2026-12-23

### Added
- Keys that are given, taken and used on the car of somebody else are written to raven_logs 1.9.0, with what let them: a given key, a rental or a hook. `Config.LogCategory` and `Config.Logs` choose what, using the own car is off. In a config you already changed, copy `Config.FrameworkLog` from the new `config.framework.server.lua`

## [1.5.0] - 2026-12-23

### Changed
- The resource is in the start table of [the console of raven_core](../../[core]/raven_core/docs/console.md), and an error in a hook is printed there
- Needs raven_core 3.7.0

## [1.4.0] - 2026-12-22

### Added
- `config/functions/config.functions.client.lua`: `Config.Hooks.Notify` shows every message, so another notification script goes in one place
- Hooks `WillToggle` and `OnToggled` on the server
- The feedback settings set the range, the sounds, the horn, the number of blinks, and can be for the player who pressed the key only
- `Config.KeepInside` keeps people in a locked vehicle, `Config.UseWhileDead`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0, start it before raven_keys
- Copy the new config files together with the code: `functions/config.functions.client.lua` and the new `functions/config.framework.server.lua`. `functions/config.framework.client.lua` is gone
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are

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
