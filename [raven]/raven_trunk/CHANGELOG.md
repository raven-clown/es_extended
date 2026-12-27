# Changelog

All notable changes to raven_trunk. Versions follow [semantic versioning](https://semver.org).

## [1.14.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.14.0] - 2026-12-25

A config from before works. In one you already changed, copy `WillMove` from the new `config.functions.server.lua` when raven_billing runs on your server.

### Added
- With raven_billing, cash a player needs for their open bills goes into no trunk. Items, black money and taking out stay free. `Config.Features.guard` of raven_billing turns it off, and without raven_billing nothing changes

## [1.13.0] - 2026-12-24

A config from before works, but the vehicles of a gang need the new one: in a config you already changed, copy `GetOwner` and `CanOpen` from the new `config.functions.server.lua`.

### Added
- Vehicles of a gang, with raven_garage 3.4.0: the trunk opens only for the person who took the vehicle out last, and for nobody while it is parked. It closes when somebody else takes the vehicle out or it is parked
- `Config.Access.gangs`: admins and the jobs of `Config.Access.jobs` open the trunk of a gang vehicle too. It is on

### Fixed
- A vehicle that changes its owner while its trunk is still loading does not open for the one before

## [1.12.0] - 2026-12-23

A config from before works. In one you already changed, copy `Config.FrameworkDead` from the new `config.framework.server.lua`, without it only the game of the player checks that they are alive.

### Added
- Logs say who did it, whose trunk it was and which one, so raven_logs 1.9.0 shows them in the history of the player and of the owner, and on the page of the plate
- `Config.FrameworkDead`: the server checks that a player is alive before a trunk opens

## [1.11.0] - 2026-12-23

### Added
- `Config.Capacity.slots` can be set for each plate, model and vehicle type, the way the capacity is. A plain number still counts for every vehicle
- The number of slots a trunk has is shown with how many are used
- A trunk that has no slot left says so, and so does an item the player carries the most of. Both texts are new in `config.locale.lua`
- A capacity of `-1` is a trunk without a limit
- `usage` also returns `slots`, `slotsUsed` and `unlimited`

### Changed
- Needs raven_lib 1.8.0 and raven_inventory 1.15.0

## [1.10.0] - 2026-12-23

### Changed
- The resource is in the start table of [the console of raven_core](../../[core]/raven_core/docs/console.md), and an error in a hook or a failed save is printed there with the reason
- Needs raven_core 3.7.0

## [1.9.0] - 2026-12-22

### Added
- `config.database.lua`: the table and every query of the trunks
- `Config.Hooks.Notify` in `config.functions.client.lua` shows every message, so another notification script goes in one place
- Hooks `WillMove` on both sides, `OnOpened` and `OnClosed` on the server
- `Config.Vehicle`: keep trunks of wrecked, occupied or moving vehicles closed, or only allow vehicles with a boot
- `Config.SpecialRules`: other item rules for some models, types or plates
- `Config.UseWhileDead`, and the locale texts `wrecked`, `occupied` and `moving`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it
- `Config.Logs`: turn one kind of log off

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0
- Copy the new config files together with the code: `config.database.lua` and the new `functions/*.lua`, and add the texts `wrecked`, `occupied` and `moving` to your `config.locale.lua`
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are

## [1.8.0] - 2026-12-20

### Changed
- Every framework and inventory call moved into `config`: `config.events.lua` and `config/functions/config.framework.*.lua`, `config.inventory.client.lua`. Copy these new files together with the code; your own config files need no change
- Trunk rules moved to `shared/domain/trunk.lua`, with tests for them and for the server and client behaviour
- Vehicles behind the player are found with the game's own vehicle list

## [1.7.0] - 2026-12-20

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.0.0. The storage library now loads from `@raven_lib/` (domain, default adapter, engine) instead of `@raven_inventory/lib/storage.lua`, and the manifest depends on raven_lib. The SQL, the `raven_trunk` table and the stored data are the same, nothing to migrate. Start raven_lib before raven_trunk

## [1.6.0] - 2026-12-18

### Changed
- Needs raven_core 3.1.0, which enforces item limits in `addInventoryItem`. When `store` sends overflow to a player and the core refuses it, the amount goes to `raven_trunk:overflow` and is not reported as given
- Needs raven_inventory 1.10.0, whose storage library carries `flushInventory` and resyncs items when the core reloads them (`esx:itemsRefreshed`)

## [1.5.1] - 2026-12-18

### Changed
- Credits and notes no longer name outside projects

## [1.5.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name, and raven_inventory 1.9.0, whose shared storage library calls the core by that name. The core export and the manifest dependency now use `raven_core`

## [1.4.1] - 2026-12-13

### Fixed
- After a cold start the trunk read item weights and labels from the core's item list as it was when the trunk loaded, which is empty until the core finishes its migrations. Weights counted as 0, linked storing refused every item and labels showed raw names until the trunk restarted. Items now come from the shared storage library, which refreshes them on `esx:ready`. Needs raven_inventory 1.7.0 and es_extended 2.9.0
- Stored weapons show one card each with their own ammo, players pick which one to take, and in `count` mode each counts as 1 toward capacity (raven_inventory 1.7.0)

## [1.4.0] - 2026-12-13

### Changed
- Opening a trunk sends counts only and every move, `store` or live refresh sends only the entries that changed (raven_inventory 1.6.0). With 200 item kinds: 11.23 KB to 3.52 KB per open, 11.25 KB to 0.04 KB per move. Needs raven_inventory 1.6.0 and es_extended 2.8.0

## [1.3.0] - 2026-12-13

### Added
- `purge(kind, name, dry?)` takes one item or weapon out of every trunk, saved or loaded, and returns `{ stores, total }`. With `dry` it only counts.

### Fixed
- A trunk that is open on screen now updates at once when another script puts something in or takes it out through `addItem` or `removeItem`. Before, the player saw the old contents until they opened it again.

## [1.2.2] - 2026-12-13

### Changed
- The once a second access check and every item move fetch only the player fields they use from es_extended instead of the whole player.
- The default `CanOpen` hook names the core object `ESX` like every other file and only fetches `isAdmin`.

## [1.2.1] - 2026-12-13

### Fixed

- `forgetOwner(plate)` closes every open session and link on the plate except admin ones, so a trunk does not stay open for someone who gave the vehicle away
- `Config.Hooks.CanOpen` gets `via` and runs again every second while a trunk is open. The default refuses expired shells unless opened from the garage menu

## [1.2.0] - 2026-12-13

### Added

- `takeAll` and `isEmpty` exports
- `openRemote` option `takeOnly` (used for expired vehicles)
- Server event `raven_trunk:moved(playerId, plate, act, kind, name, count)` after every move

### Changed

- Bound items cannot be put in a trunk
- A rented vehicle's trunk cannot be opened by its owner (`raven_garage:isLocked`)

## [1.1.0] - 2026-12-13

### Added

- `Config.Hooks.CanStore` decides who may use the linked trunk, so each server writes its own rule
- `Config.Hooks.IsReal`: a job or unlocked trunk of an owned plate opens only through the vehicle raven_garage spawned, so a copy with a forged plate cannot open it
- `usage` export: used space and capacity for many plates in one query

### Changed

- `Config.Link.item` defaults to nil
- Model capacities match whether a model hash is signed or unsigned

### Fixed

- A link ends when the character logs out or no longer owns the vehicle
- The garage's remote trunk uses the vehicle type for its capacity, like the trunk in the world
- In weight mode a float rounding error no longer sends everything to the player
- Items sent to a linked trunk update every open view of it
- `movePlate` closes open views and moves links to the new plate

### Removed

- The `getVip` and `action` exports that only existed for one job script. Use `link` and `store`

## [1.0.0] - 2026-12-13

First version as its own resource. The trunk used to be part of raven_garage.

### Added

- Access rules for owners, admins, jobs, unlocked and unowned vehicles
- Capacity per plate and per vehicle type, weight mode and slot limits
- Weapons with ammo, tint and components
- One player per trunk, live updates for everyone looking at it
- `openRemote` for garages, `movePlate`, `wipe`, `forgetOwner`
- Hooks in `config/functions/`

### Changed

- Opens in raven_inventory instead of its own UI
- Capacity per model uses spawn names instead of display names
- The linked trunk export is now `store`, the VIP item is checked on the server
- Changed trunks are saved together every few seconds in one query, empty ones are deleted

### Security

- The server checks the vehicle, distance, routing bucket and access before opening, and again on every move and every second
- Capacity is checked on the server
- Amounts must be whole numbers from 1 to 2,147,483,647
