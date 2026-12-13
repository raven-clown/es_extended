# Changelog

All notable changes to this core. Versions follow [semantic versioning](https://semver.org).

## [2.4.0] - 2026-12-13

### Added
- `esx_playerSavedEvent` convar. Set it to 0 to stop firing `esx:playerSaved` with the whole xPlayer after every save when no resource listens to it. The default stays 1.

### Changed
- `ESX.Streaming.Request*` checks every frame instead of every 500 ms, so a model or animation that loads in 50 ms is used 50 ms later, not 500 ms later.
- Resources that load `@es_extended/imports.lua` read `ESX.GetPlayerData()` and `ESX.IsPlayerLoaded()` from their own synced copy once the player is loaded, instead of copying the whole PlayerData out of es_extended on every call.
- `ESX.OneSync.SpawnVehicle` stops at the first player in range when it checks for a nearby owner, instead of building a list of every player.
- A save that is skipped because nothing changed no longer encodes the metadata JSON a second time.

## [2.3.1] - 2026-12-13

### Fixed

- Item rules are no longer dropped when the resource that set them stops, so restarting raven_expire never opens a window to give bound items away
- `clearItemRules` export removes the calling resource's rules on purpose

## [2.3.0] - 2026-12-13

### Added

- Item rules: per item or weapon, whether it may be given or dropped and where it may be stored (`none`, `personal` or `any`). Set with `ESX.SetItemRules` or `exports.es_extended:setItemRules`, read with `getItemRules` and `itemAllowed`, shared to clients in `GlobalState["esx:itemRules"]`
- Giving and dropping in the core check the rules

## [2.2.1] - 2026-12-13

### Fixed

- `ESX.OneSync.SpawnVehicle` deletes the vehicle it created when it gives up waiting for a network owner, so a failed spawn no longer leaves a free car in the world.

## [2.2.0] - 2026-12-12

### Added

- QuickSave: players whose money, items, weapons, job or group change are written to the database within about 5 seconds, batched and rate limited (`Config.Database.QuickSave`). In a simulated power loss at 2,048 fight-heavy players, the most any player lost dropped from 359 seconds of play to 5.2 seconds, and money that would have rolled back to players dropped from 8.1 million to 89 thousand.
- A failed player save is queued again for QuickSave instead of waiting for the next periodic save.
- `Core.GetUnsavedSince(playerId)` and `Core.GetPendingSaves()` for monitoring how much unsaved state is in memory.
- Database migrations in `migrations/`, applied at start and tracked in `esx_migrations` (`Config.Database.AutoMigrate`).
- English documentation in `docs/`, this changelog, security policy and the GPL-3.0 license text.
- `server.cfg.example` at the repository root: every setting the core needs, with a comment on each line.
- Measurement tools in the repository's `tools/` folder (SQL benchmark and server load test).

### Changed

- Project name strings are now `es_extended` everywhere (manifest, startup line, connection messages, Discord footer).
- Config comments are in English.
- The `use` rate limit default is now 10 in a burst, one more every 100 ms, so fights that use 3 to 4 items every half second are not throttled.
- Login loads the user row with one query instead of two.
- Spawn crowd checks use a 64 meter grid instead of scanning every online player per login.
- Command suggestions sent to regular players contain only the commands they can use (6.3 KB down to 0.7 KB per login).

### Fixed

- Server-authorized `setCoords` could be flagged as a teleport when a scan round took longer than the exemption.
- Death followed by a respawn could be flagged as a teleport when the death notice and the health sync arrived in different scan rounds.
- Unknown server callback names flooded the console. Each name is now printed once.
- Weapons missing from `config/weapons.lua` were dropped at login and erased by the next save. They are now kept in the database and a warning is printed.

### Security

- A client could fake a death by setting its own health to zero, then revive to get 15 seconds without movement checks. A respawn now allows a single long jump, only after the server saw the player dead for `RespawnMinDead` ms (default 10 seconds), and every other check keeps running. In the load test the fake death teleport went from undetected to flagged, with no flags on normal players. Servers that respawn players far away sooner than that should lower `RespawnMinDead` or move them with `xPlayer.setCoords`, which is always exempt.
- Weapon skin reports now use the same protections as appearance reports: witnesses are counted by identifier, one witness can report at most `MaxTargets` players in 10 minutes (more flags the witness with `weaponskinReport`), and the first confirmed round only resyncs the target before `Action` can run.
- `/playtime` was registered twice.
- `xVehicle.setProps` passed its query parameters in the wrong form.

## [2.1.0]

Base of this fork: ESX Legacy with the skin system, special ranks, dimensions with portals and spawn overflow, status system, playtime and last login, server-side anti-cheat, negative balances, duty, paychecks, Discord logs and weapon skins.
