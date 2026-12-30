# Changelog

All notable changes to raven_lib. Versions follow [semantic versioning](https://semver.org).

## [1.14.0] - 2026-12-30

### Added
- The storage library knows the items with a number of uses of raven_core 3.22.0: a rule for the main name holds for every piece, the limit of a player counts all of them, and `purge` takes them all out

### Changed
- A move out of the bag stops when the player no longer has the item at that moment

## [1.13.0] - 2026-12-27

### Changed
- raven_lib starts without raven_core. Only the storage library asks the core, and the resources that use it name the core themselves. raven_notify, raven_minigames and raven_playersname run on a server without raven_core this way

## [1.12.0] - 2026-12-24

### Added
- Marks, locks and a wallet: money between a player and a table of a resource that a crash can not lose or double

## [1.11.0] - 2026-12-24

### Added
- Actions: the prop in the hand goes through `raven_optimize` when it runs, so no object is created over the network for it

## [1.10.0] - 2026-12-23

### Added
- Storage: `RavenStorage.log(name, title, message, actor, extra)` says who did it, who it was done to and what it is about
- Storage: `store:fitsWeapon(id, name, rules)`

### Fixed
- Storage: stopping a resource saves everything it still had to save, however much there is
- Storage: a storage that is changed while it gets another id keeps the change

## [1.9.0] - 2026-12-23

### Added
- `shared/domain/limits.lua`: how often something can be done, by day, week, month or once ever, for a player, a job or the server
- `adapters/counters.lua`: what is counted for a player or the server, loaded when it is needed and saved together
- `adapters/places.lua`: points only a few players can use at once, with a line for the others and a time after which a place is given on
- Things: `readPlace` for `people`, `idle`, `time` and `queue`, `over` for options of one point on top of the ones of the config

## [1.8.0] - 2026-12-23

### Added
- Storage: `store:moveMost` moves as much as fits on both sides and says why the rest stayed
- Storage: `store:pass` moves something from one storage straight into another
- Storage: `rules.exact = true` tells a full weight from full slots (`storage_slots`) and a full bag from the limit of the item (`player_limit`). Without it the reasons are the ones from before
- Storage: `rules.later = true` leaves sending the bag to `RavenStorage.settle(player)`, once after many moves
- Storage: `store:isEmpty(id)` and `store:drop(id)`

### Fixed
- Storage: items with a weight like 0.1 fill a storage to its last bit instead of one short
- Storage: an empty storage that could not be removed while the database was away is tried again

## [1.6.0] - 2026-12-23

### Added
- `shared/domain/things.lua`: items, weapons and money of a config, opening hours, jobs, and whether something fits in the bag
- `adapters/effects.lua`: particles, sounds, light, moving props and gestures of a config
- `adapters/spots.lua`: points that move, close, or are away for a while
- `adapters/nearby.lua`: tells the players close by, and nobody else, what a player does
- Points: `hold` on a point and `RavenPoints.holdInput` for keys that have to be held
- Points: `RavenPoints.retext(p, text)` changes the text of a point, `RavenPoints.remove(p)` takes one point away

### Changed
- The text of a point tells raven_notify where the point is, so it can float over it

## [1.5.0] - 2026-12-23

### Added
- Points: `hidden = true` on a point takes it away with its marker, prop and ped until it is `false` again. The blip follows with `RavenPoints.refreshBlips()`
- Points: `RavenPoints.animate(ped, animation)` plays the animation or scenario of a point on a ped

## [1.4.0] - 2026-12-23

### Added
- `adapters/act.lua`: what a player does while something runs, an animation or scenario, a prop in the hand, standing still, and giving all of it back

## [1.3.0] - 2026-12-23

### Changed
- Storage and hooks print through [the console of raven_core](../raven_core/docs/console.md) in a resource that loads it, and as before in one that does not

### Fixed
- A failed save, delete or table of a storage is printed with the reason. Before, it was tried again without a word

## [1.2.0] - 2026-12-22

### Changed
- Points: the prompt goes to `raven_notify` while it runs, before `esx_textui`

## [1.1.0] - 2026-12-22

### Added
- Points: `RavenPoints.entered(p)` and `RavenPoints.exited(p)` run when the player steps into and out of a point, and a point can have its own `onExit` next to `onEnter`. The text is hidden before `exited` runs, so it can show another one
- Points: `showText` and `hideText` also get the point
- `shared/domain/notice.lua`: a message from the server travels as one number and the client looks the text up in the same locale file
- `shared/domain/row.lua`: a table from the server travels without its field names
- `adapters/hooks.lua`: runs the functions in `Config.Hooks`. A mistake in one is printed with its name, a `Will` or `Can` hook that fails stops the action, and a hook that runs afterwards gets its own thread, so waiting in it holds nothing up
- Points: a point can have a `ped` with an animation or scenario and a `title`, a text floating over it
- Points: `RavenPoints.spawned(kind, entity, p)` and `removed` run for every prop and ped, and `RavenPoints.whileDead` lets a dead player use the points

### Changed
- Points: `adapters/points.lua` no longer needs the core. It uses the FiveM key mapping and the esx_textui exports directly
- Points: an error in a replaced text function is printed and no longer stops the points

## [1.0.1] - 2026-12-20

### Changed
- Lives in `[core]` in the repository instead of `[raven]`. The name and the files are the same, so `ensure raven_lib` and every `@raven_lib/` path keep working. If you copy whole folders, delete the old copy in `[raven]`, a server cannot run two resources with the same name

## [1.0.0] - 2026-12-20

### Added
- New resource for the libraries raven resources share. The storage, points, store view and rob rules libraries move here from raven_inventory, with their history and tests
- Storage: every database and ledger call goes through an adapter. `RavenStorage.new({ adapter = { db = {...}, ledger = {...} } })` replaces any of them for one store and keeps the default for the rest. The default (`adapters/storage.lua`) runs the same SQL as before, so tables, columns and stored data do not change
- Storage and points: the pure rules live in `shared/domain/` with no natives, framework, exports or MySQL, and are tested on their own. Framework calls (items, labels, item rules, lock, logs, the player object, the text UI and key mapping) live in `adapters/`
- Storage: a replacement `RavenStorageAdapter` that leaves out `fields` or a `core` or `player` function (item rules, the inventory lock and so on) is refused when `storage.lua` loads, instead of failing open later
- `fxmanifest.lua` serves the client and shared files. The storage files stay on the server
