# Changelog

All notable changes to raven_alljob. Versions follow [semantic versioning](https://semver.org).

## [2.2.0] - 2026-12-29

### Changed
- A deeper look for the board of jobs: a window with two edges and light from its corners, round buttons, lit cards, bars in one plain color with round ends
- The cards on the screen let the game show through. `window` of `Config.Look` still sets their color
- The success, warning and danger colors of `Config.Look` also reach the tinted parts
- Nothing changes in the config, the exports or the messages to the page.

## [2.1.5] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `mat_stone` for `work_stone` and `card_new` for `card_newplayer`. Keep your own config when your server has the old names, or rename the items yourself
- The job with the soy beans says so. The ids of the jobs are the same as before, the experience of players is kept under them

## [2.1.4] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [2.1.3] - 2026-12-26

### Fixed
- The key hint and the level up banner are in the middle of the screen in the browser of the game

## [2.1.2] - 2026-12-24

### Changed
- A vehicle that is with a gang in raven_garage 3.4.0 is not used as a job trunk, the way a rented one is not. In a config you already changed, copy `garageRow` from the new `config.functions.server.lua`

## [2.1.1] - 2026-12-23

### Changed
- A level given to a character who is away is in their history of raven_logs 1.9.0

## [2.1.0] - 2026-12-23

### Changed
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md). The start table shows the number of jobs
- Needs raven_core 3.7.0

## [2.0.1] - 2026-12-22

### Fixed
- Plates have a maximum length before they are cleaned

## [2.0.0] - 2026-12-22

### Changed
- The hooks `HasVip` and `CanUseTrunk` get the player table of `config.framework.server.lua` instead of xPlayer, and a vehicle rule finds it in `ctx.player`. If you changed one: `xPlayer.getInventoryItem("card").count` is now `player.count("card")`
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0, start it before raven_alljob
- Every framework call moved into `config/functions/config.framework.*.lua`, every event name into `config.events.lua` and every query into `config.database.lua`
- Copy the new config files together with the code: `config.database.lua`, `config.events.lua`, `functions/config.framework.*.lua` and `functions/config.functions.client.lua`
- The client builds the job board, the labels and the spots from its own config. The server sends numbers: XP, what is locked and which spots are waiting
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are

### Added
- `config/functions/config.functions.client.lua`: `Config.Hooks.Notify` shows every message, next to the other client hooks
- Server hooks `WillGather` (stop a gather and say why) and `GatherItems` (change what it gives)
- `Config.CancelDistance` and `Config.LevelSound`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it
- `Config.Look`: size and colours of the window
- `Config.Logs`: turn one kind of log off, or give it a colour

## [1.4.0] - 2026-12-18

### Changed
- Needs raven_core 3.1.0, which enforces item limits in `addInventoryItem`. The limit perk still lets a player carry past the item limit: that part of a gather is added with `force`
- A gather the core refuses to add counts as lost in the result and the log instead of as given
- When the trunk call fails, the player gets only what fits their weight and item limit (with the limit perk), and the rest counts as lost
- The item list resyncs when the core reloads items (`esx:itemsRefreshed`), so a changed limit or weight applies without a restart. `esx:ready` still resyncs too
- Trunk delivery needs raven_trunk 1.6.0

### Fixed
- A bonus that names the main item counts what the first part of the gather already planned for the player, so the two never go past the item limit (plus the perk) together
- The player's share is fitted to the inventory as it is when the gather is handed out, so a share given earlier in the same gather (for example after a failed trunk call) can not push a forced add past the limit plus the perk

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
