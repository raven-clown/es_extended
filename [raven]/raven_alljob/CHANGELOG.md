# Changelog

All notable changes to raven_alljob. Versions follow [semantic versioning](https://semver.org).

## [1.3.1] - 2026-12-18

### Changed
- Docs and notes no longer name outside projects

## [1.3.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. It calls `exports.raven_core` and depends on raven_core

## [1.2.0] - 2026-12-14

### Added
- Trunk modes in `Config.Trunk.mode` and per job: `"nearby"` (a vehicle parked close by), `"garage"` (a vehicle parked in a garage, picked in the job board), `"both"`, or `false`
- Vehicle rules, one function each in `config/functions/config.vehicles.server.lua`: `car`, `bike`, `boat`, `air`, `types`, `models`, `block`, `garages`, `from_garage`, `vip`, `level`, `no_rental`, `plate`, `item`. Turn them on in `Config.Trunk.rules` or a job's `trunk = { rules = { ... } }`, edit them, or add your own
- "Delivery vehicle" in the job board lists the player's parked vehicles that fit the job, with their trunk space
- `Config.Hooks.GarageOf` and `Config.Hooks.VehiclesOf` read garage data (raven_garage by default)
- The HUD says why no vehicle counts (`trunk_<reason>` in the locale) and marks a parked delivery vehicle "In garage"

### Changed
- A job's `trunk` can be a table with its own `mode` and `rules`. `trunk = false` still turns it off

### Fixed
- Opening the job board no longer throws a Svelte update loop error
- Driving or teleporting into a job area no longer leaves the player without a session: the client tries again while it is inside, every 10 seconds while the database is down
- XP is no longer lost when a save fails: failed rows stay marked for the next save, and a leaving player's rows are kept until they are written. A save or load that gets an empty answer from oxmysql counts as failed, and a newer save of a row waits for the older one to finish so they cannot land out of order
- Stopping the resource saves every pending row before it stops, in every batch
- VIP, item and level gates are checked again when a gather finishes, so one VIP card cannot be passed around mid-gather
- A spot is marked as used before the gather waits on the trunk, so it cannot be gathered twice in that moment
- A gather that ends while the player drops still saves its XP, logs a level up and runs `OnLevel` and `OnGather`
- A gather that ends after its session closed no longer leaves the vehicle linked in raven_trunk
- Rows loaded by the job board or the exports are dropped when the player leaves, also after a live restart. After a character switch the exports read the new character straight away
- The gather hint no longer shows or sticks while sitting in a vehicle
- A new session right after the last one sends nearby vehicles again straight away
- Nearby vehicles are sent even when `CanUseTrunk` needs a plate or a model, so such rules can link a vehicle. While `CanUseTrunk` says no they are sent at most every 15 seconds unless the vehicles around change, and not at all while the trunk is off for the job
- Reopening the job board quickly no longer closes it on its own
- The walk speed perk now multiplies with a status slow-down from the core instead of overriding it
- Logging out hides the locked job card and closes the job board
- Spots unlocked at a level without extra yield show as "more spots" in the rewards list, not as rich spots

## [1.1.0] - 2026-12-14

### Added
- `Config.Levels.enabled = false` turns levels off: no XP, level 1 perks and spots, `requires` ignored, and no database reads or writes at all
- `needs` on a job: items the player must hold, each with an optional percent chance to break on every gather
- The board and HUD hide whatever is not in use: levels, trunk, the VIP pill, and the job tabs when no job has a gate

### Changed
- Motion follows the transitions.dev recipes throughout the board and the HUD

## [1.0.0] - 2026-12-14

First version. Replaces the old gathering jobs script.

### Added
- Ten gathering jobs with the places, props and items of the old gathering jobs script, gathered by hand with E. No helper ped
- Levels per job, or shared by several jobs through tracks, saved in the `raven_alljob` table (created on start)
- Perk ladder by level: gather time, items per gather, chance of extra items, carry limit, walk and sprint speed in the job area, and free values for other scripts
- Rich spots that open at a level and give more
- Job gates: VIP card item and levels in other tracks, and secret jobs
- Trunk delivery to the player's own vehicle nearby through raven_trunk's `link` and `store`, decided by `Config.Hooks.CanUseTrunk`, with what does not fit going to the player
- Work HUD with level, XP, gather progress, shift count, trunk gauge, gains and level up banner
- Job board (F7 or `/jobs`) with levels, XP, rewards ladder, missing requirements and waypoints
- Server checks for distance, height, timing, spot level, grow back, one gather at a time and request rate
- Exports `getLevel`, `getPerks`, `getPerk`, `addXp`, `current`, and client `current`, `openBoard`
- Shift summaries, level ups, lost items and suspicious requests logged to raven_logs or the core's Discord log
