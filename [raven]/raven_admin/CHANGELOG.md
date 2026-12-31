# Changelog

All notable changes to raven_admin. Versions follow [semantic versioning](https://semver.org).

## [1.15.4] - 2026-12-31

### Fixed
- A vehicle spawned while watching a player comes to where the staff member stood before, with them in it, and the watch is over. It appeared under the map
- A vehicle from the panel is in the dimension of the staff member who spawned it. It was always in the main one
- Go to, bring, send back, the marker and commands such as `/goto`, `/bring` and `/tp` end the watch of the staff member they move, who then stays at the new place. The watch pulled them back under the watched player
- Nearby players, groups near by and the sweep of vehicles measure from the player who is watched, and count watching staff at their own place
- The button that copies the coordinates gives the place of before while watching

The commands need raven_core 3.24.0. A config with its own `config.framework.server.lua` needs the new `Config.FrameworkKeepPlace` for them, a `config.events.lua` without `playerMoved` uses the event of raven_core.

## [1.15.3] - 2026-12-30

### Fixed
- Send back takes a staff member who was moved while watching a player to where they stood before the watch. It was the place under the watched player
- Bring, go to and placing an offline character use the place from before too when the staff member in question is watching somebody
- A staff member who was brought into another dimension while watching comes back to their own at the end, one who was moved to a dimension stays in it

## [1.15.2] - 2026-12-30

### Fixed
- A staff member who leaves, or is saved, while watching a player comes back where they stood before. The place under the watched player was saved. Needs raven_core 3.23.0, with an older one it stays as it was
- Watching ends when the role changes or raven_admin stops, and the body and the dimension of before come back
- Watching the next player is refused until the staff member is back at their own place, a moment after the last watch ended

A config with its own `config.framework.server.lua` needs `Config.FrameworkKeepPlace` from the new one for the first point.

## [1.15.1] - 2026-12-30

### Fixed
- Leaving the character closes the staff panel and ends watching a player, on the screen and on the server. Both went on during the selection of the characters

`playerLogout` and `playerDropped` in `config.events.lua` are the events of the framework for it. A file without them uses the ones of raven_core.

## [1.15.0] - 2026-12-30

### Added
- Items with a number of uses show the bar with what is left and the picture of the piece. Needs raven_core 3.22.0 or newer, with an older one and for every other item nothing changes
- The list for giving has the main name of such an item, which gives a full one. The pieces a player holds have their label and picture in the profile

## [1.14.0] - 2026-12-29

### Changed
- A deeper look for the staff panel: a window with two edges and light from its corners, round buttons, tabs and fields, lit cards and chosen rows
- The announcement, the signs of the tools and the sign of watching let the game show through. Every bar is one plain color with round ends
- The accent, success, warning and danger colors of `Config.Look` also reach the tinted parts and the letters on lit buttons. Counts and check marks on a dark accent are white
- Nothing changes in the config, the exports or the messages to the page

## [1.13.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.13.0] - 2026-12-26

### Added
- The clothes menu of [raven_skin](../raven_skin/README.md) opens from the profile of a player, on their outfit, and from the Tools tab. Both buttons are gone while it does not run. Another script goes into `Config.Clothes` in `functions/config.resources.server.lua`
- Permissions `clothes`, `clothes.lock`, `clothes.copy` and `clothes.give`. In a config you already changed, add them to the roles that should have them, and copy `Config.Clothes` from the new `config.resources.server.lua`
- Export `can(playerId, permission, target)` for scripts that want to use the roles of the panel

## [1.12.0] - 2026-12-26

### Added
- City tab on the profile: phone number, gang, hours on duty, shop points, bank accounts, open bills, police record, and what holds the character right now. Parts are turned off in `Config.City`, other scripts are put into `functions/config.city.server.lua`
- Take off handcuffs, let out of jail, end community service, take out of a match, end carrying (`city.free`), and cancel or clear bills (`city.bills`). Jail, service and bills of their own character stay out of reach for staff
- Permissions `city`, `city.free` and `city.bills`. In a config you already changed, add them to the roles that should have them: without `city` the tab is not shown. Whoever has `city` sees everything in it, also bank accounts and the police record

## [1.11.0] - 2026-12-25

### Added
- Staff revives go through [raven_ambulance](../raven_ambulance/README.md) while it runs, so its screen closes and the case is written down. In a config you already changed, copy `Config.Hooks.Revive` from the new `config.functions.server.lua`

## [1.10.0] - 2026-12-23

### Added
- `Config.Bans.Wait`, `LetIn` and `Closed`: how long somebody who joins waits for the database, whether they come in when bans can not be read, and what they are told
- `Config.AnnounceCooldown`
- Actions on cars, jobs, vaults and trunks are found on their page in raven_logs 1.9.0, and actions on a character who is away in their history

### Fixed
- With several bans that match somebody, one that does not hold for them no longer hides another that does
- A ban whose identifiers could not be saved is reported as not given
- Giving to many players skips those who left or changed character meanwhile, and says so

## [1.9.0] - 2026-12-23

### Changed
- Every staff action has a line in the server console, also while `raven_logs` runs. In a config you already changed, copy `Config.FrameworkLog` from the new `config.framework.server.lua`
- A ban by the protection has a line with what became of it: banned, only kicked, or skipped for staff
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md)
- Needs raven_core 3.7.0

## [1.8.1] - 2026-12-22

### Changed
- The names of the self tool take the place of the ones from `raven_playersname` while they are on. In a config you already changed, copy `OnTool` from the new `config.functions.client.lua`

## [1.8.0] - 2026-12-22

### Added
- A clock counts down on every screen before a restart, `Config.Restarts.Countdown` minutes before it (5 by default, `false` for none), and goes away when the restart is cancelled or moved. It needs `raven_notify`, or your own script in the new server hook `RestartCountdown`

### Changed
- Announcements and restart warnings show through `raven_notify` while it runs, with the name of the staff member. Without it the banner of the panel shows them as before
- The hook `Announce` gets a fourth argument, `true` when the server itself says it

## [1.7.0] - 2026-12-22

### Added
- `config/functions/config.functions.client.lua`: `Notify` and `Announce` show every message and announcement, `CanOpen`, `Opened`, `Closed`, `OnTool`, `OnHeal`, `OnRevive` and `OnVehicle`
- `config/functions/config.functions.server.lua`: `WillAction` can stop any action of the panel and say why, `OnAction` runs after it, and there are hooks for bans, reports, duty and restarts
- `config/functions/config.resources.server.lua`: how the panel talks to the garage, vault and trunk resources and gives a vehicle key. Point it at other resources there
- `Config.Tools`: noclip speeds, how far names show and their colours, run and swim speed. `Config.SpectateStopControl`, `Config.FrozenControls` and `Config.VehicleKeyHours`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it
- `Config.Look`: size and colours of the panel
- `Config.Logs`: turn one kind of log off by its title

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0, start it before raven_admin
- Every framework call moved into `config/functions/config.framework.*.lua`, every event name into `config.events.lua` and every query of the character and vehicle tables into `config.database.lua`
- Copy the new config files together with the code: `config.database.lua`, `config.events.lua` and the `functions` folder
- `Config.Revive` moved to `Config.Hooks.Revive`. An old `Config.Revive` in your `config.general.lua` still works
- `Locale.Warned` holds `%s` where the words of the staff member go. An old text without it gets them at the end
- The client builds roles, permissions, limits and reasons from its own config, and keeps the item, weapon, account and job lists between openings. The server sends them again only when they changed
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are
- Notifications now have a type: warnings and refused reports are `error`, received items and a sent report are `success`. They were all `info`
- Without raven_logs, skipped bans of staff and caught ban evasions are printed to the server console too

### Fixed
- On a database where `users` or `owned_vehicles` has another collation than the tables of raven_admin (MariaDB 11.5 and newer by default), taking a role away left the group on the characters and the search by plate found nothing

## [1.6.0] - 2026-12-20

### Added
- Server export `autoBan(playerId, reason, detail?)` for raven_core 3.4.0, which calls it for anti-cheat checks and secured events set to `'ban'`. The ban is stored like a panel ban, by license, identifiers and hardware IDs, with `Config.AutoBan.By` as who gave it, and the player is dropped. It returns `true` once it took the ban, or `false` and `"denied"`, `"off"`, `"offline"` or `"license"`, and the core kicks instead
- `Config.AutoBan`: `Enabled`, `Hours` (0 = permanent), `By`, `Resources` (who may ask, default `raven_core`) and `KickMessage` for when the ban can not be written
- Staff are never banned this way, the log shows a skipped auto ban. One player is acted on once until they leave, so repeated requests make one ban or one log line
- Freezing from the panel now also calls raven_core's `setFrozen`, so secured events of other resources refuse a frozen player. When raven_admin starts, also after raven_core was restarted, players the panel still shows as frozen are told to the core again. With an older core the freeze works as before

## [1.5.0] - 2026-12-18

### Changed
- Needs raven_core 3.1.0, which enforces item limits in `addInventoryItem`. Giving items from the panel and setting an item count on a player in game pass `force`, so staff can go past an item limit
- A player given items from the panel gets them in the inventory before the received notice (`flushInventory`)
- The item catalog of the panel is rebuilt when the core reloads items (`esx:itemsRefreshed`) instead of up to a minute later

## [1.4.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. It calls `exports.raven_core`, checks that raven_core is started before it sets anticheat exempts, and depends on raven_core
- The panel names raven_core in the anticheat feed hint and in the error for an old core

## [1.3.0] - 2026-12-16

### Changed
- Staff vehicle plates come from es_extended's new `generatePlate` export, so they look like real plates (`STF 123`, `STF 1234`) and never match a plate another script handed out, an owned vehicle or a vehicle in the world. `Config.VehiclePlate` now holds 3 or 4 letters and defaults to `STF`. Needs es_extended 2.10.0; with an older core the spawn is refused with "This needs the latest es_extended"
- The plate code of 1.2.1 (`server/lib/plate.lua`) is gone

## [1.2.1] - 2026-12-16

### Fixed
- Every staff-spawned vehicle had the plate `STAFF`, so the raven_keys key from one spawn opened every other staff vehicle, and any vehicle that carried that plate. `Config.VehiclePlate` is now the start of the plate and random characters fill it to 8, skipping plates already handed out and plates in `owned_vehicles`. The log line shows the plate. When no free plate turns up the spawn is refused and the console says why

## [1.2.0] - 2026-12-16

### Added
- The convar `raven_item_images` overrides `Config.ItemImages` when it holds a `nui://` or `https://` path, the same convar raven_inventory reads
- A vehicle spawned from the self tools comes with a raven_keys key for 6 hours when raven_keys is started

### Changed
- The panel uses its own dark glass token set: a see-through outer ring, panels at about 72% and lightly tinted cards, with menus and dialogs kept solid. It no longer copies `ui/tokens.css`
- The player list and profiles show skeleton rows while they load, and views open and close on the shared curve. Reduced motion is respected

## [1.1.1] - 2026-12-13

### Changed
- When raven_weather is started, the World tab, `setWeather`, `setTime` and `getWorld` go through raven_weather's exports and raven_admin stops syncing weather and time itself; it takes over again if raven_weather stops

## [1.1.0] - 2026-12-13

### Added
- Impound for picked vehicles (`vehicle.impound`)
- Moving picked vehicles to another owner by server ID or character identifier, with a check of who gets them before the hold (`vehicle.owner`)
- Clearing abandoned vehicles within a radius: owned ones go back to their garage, the rest are deleted, and occupied, attached or hitched ones are skipped (`vehicle.sweep`, `Limits.SweepRadius`)
- Name and character name history, and linked accounts by shared identifier or hardware ID (`players.history`, table `raven_admin_names`)
- Player reports with `/report`, a staff notice, claim, go to, bring and an answer on close (`reports`, `Config.Reports`, table `raven_admin_reports`)
- Duty clock in the panel header and time on duty per staff member over a day, week or month (table `raven_admin_duty`)
- Audit list of staff actions from raven_logs, with search by text, staff or player (`audit`)
- Scheduled restarts from `Config.Restarts.Times` or planned from the panel, with warnings, a save of every player and a clean shutdown (`restart`)
- Live anticheat feed from es_extended's `esx:playerFlagged`, with folded repeats, actions per row and a handled mark shared by staff (`anticheat`, `Config.Feed`)
- Saved screenshots of a player from raven_logs can be opened again from the profile
- Index on `raven_admin_players.ip`, added to existing tables on start

## [1.0.1] - 2026-12-13

### Fixed
- A ban on a staff member no longer stops working when the person who gave it is removed or demoted. The banner's rank is stored on the ban (`by_rank`, added to existing tables on start) and checked instead of their current role. Lifting a ban compares against the same stored rank
- A player who connects while the database is not ready, or while the ban check fails, is checked again after joining and dropped if banned, instead of staying in unchecked

## [1.0.0] - 2026-12-13

### Added
- Staff roles with a rank and permissions, managed from the panel. The first owner comes from an ACE
- `Config.StaffGroups`: admin groups held without a matching role are reset to `user`
- Bans that hold every identifier and hardware ID of the account, checked on connect. A returning player caught by an old identifier is added to the same ban. Hardware IDs block the machine without linking the new account
- Temporary and permanent bans, offline bans and lifting a ban with a reason, with one-click reasons and lengths
- Player search online and offline by name, character, server id, license, Steam, Discord, FiveM id, plate or ban number
- Player profile with Steam or Discord picture, identifiers, hardware ID count, characters, play time, money, job, items and weapons with pictures, vehicles, warnings, notes and bans
- Player actions: go to, bring, send back, watch, freeze, heal, revive, kill, set job, screenshot, warn, note, kick, ban
- Cart giving of items, weapons, money and permanent or timed vehicles to one player, picked players, everyone within a radius or everyone online, with hold to confirm
- Group actions on picked players, a radius or everyone: bring, send back, heal, revive, freeze, unfreeze, move dimension
- Moving a player to another dimension, with the dimension shown on the profile
- Vault and trunk contents for online and offline players, with put in, take out and set to an exact amount
- Money, job, items, weapons (give with ammo, set ammo, take away) and the saved spot of characters that are not in game, written under es_extended's character hold so a login cannot load over them
- Giving to players who are not online, and giving into each player's personal vault
- Removing one item or weapon from every player online and offline, every vault and every trunk, with a count before the hold (`purge` permission)
- Returning picked or lost vehicles to the garage, deleting vehicles, and returning every lost vehicle on the server after a restart
- Themed tooltips, and no movement on click anywhere in the panel
- Self tools: noclip with its own key, god mode, invisible, super jump, fast run, fast swim, endless stamina, names over heads, with anticheat exemptions
- Teleport to marker, copy coordinates, vehicle spawn, repair, tune, clean and delete (hold to delete)
- Announcements, heal everyone, revive everyone
- Weather and time control with blending, frozen time and blackout, kept across restarts
- Panel in the raven_inventory and raven_garage style, with bundled fonts and themed dropdowns
- Every action logged to raven_logs under `admin`
