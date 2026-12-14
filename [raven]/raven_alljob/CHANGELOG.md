# Changelog

All notable changes to raven_alljob. Versions follow [semantic versioning](https://semver.org).

## [1.1.0] - 2026-12-14

### Added
- `Config.Levels.enabled = false` turns levels off: no XP, level 1 perks and spots, `requires` ignored, and no database reads or writes at all
- `needs` on a job: items the player must hold, each with an optional percent chance to break on every gather
- The board and HUD hide whatever is not in use: levels, trunk, the VIP pill, and the job tabs when no job has a gate

### Changed
- Motion follows the transitions.dev recipes throughout the board and the HUD

## [1.0.0] - 2026-12-14

First version. Replaces `r5x_alljob`.

### Added
- Ten gathering jobs with the places, props and items of `r5x_alljob`, gathered by hand with E. No helper ped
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
