# Changelog

All notable changes to raven_weather. Versions follow [semantic versioning](https://semver.org).

## [1.7.0] - 2026-12-27

### Added
- On a server without raven_core the console says at the start which version runs, what was loaded and whether a newer version is out, next to a small raven. Several scripts share one report. `Config.StartReport` in `config/config.general.lua` turns the raven or the question for updates off, or leaves the script out of the report

### Changed
- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back

## [1.6.1] - 2026-12-26

### Fixed
- An error in the console when the real weather could not be fetched. Now it is a warning that says why, and the last forecast stays as before

## [1.6.0] - 2026-12-24

### Added
- The weather of a real place, Los Angeles as it comes. It rains or snows in the game while it does there. `Config.Real` has the place and which weather becomes which. With `Enabled = false` nothing is asked and everything is as before
- `getForecast()` with every hour of the next seven days, and `GlobalState.raven_degrees`

### Changed
- The cycle waits while the real weather is on. Set `Config.Real.Enabled = false` to keep the cycle or a fixed weather

## [1.5.0] - 2026-12-23

### Changed
- With raven_core 3.7.0 or newer, lines in the server console have a category and a part and are switched in [its `config/console.lua`](../../[core]/raven_core/docs/console.md). Without the core they are plain lines
- What a player changed with a command is a staff line in the console, also while `raven_logs` runs. In a config you already changed, copy `Config.Log` from the new `config.functions.server.lua`

## [1.4.0] - 2026-12-22

### Added
- Messages show in `raven_notify` when it runs without raven_core. With the core nothing changes, it passes them on itself

## [1.3.0] - 2026-12-22

### Changed
- `Config.Notify(text, kind, code)` also gets the kind of the message and the key of its text in `config.locale.lua`
- The server sends the key of a message instead of the text

## [1.2.1] - 2026-12-20

### Removed
- The `[compat]/raven_syns` resource. A script that calls `exports.raven_syns:weatherUpdate` should call `exports.raven_weather:weatherUpdate` or `setWeather` instead. If you copied that folder in, delete it and its `ensure` line

## [1.2.0] - 2026-12-20

### Changed
- Runs without raven_core. Messages use the core's notification when `raven_core` or `es_extended` runs, and the game's own otherwise
- `Config.Notify` and `Config.Log` in `config/functions` replace the built in notification and raven_logs calls
- The weather rules moved to `shared/domain`

### Fixed
- `exports.raven_syns:weatherUpdate` did not work, `provide` does not answer exports. It now works through the small `[compat]/raven_syns` resource, and `provide "raven_syns"` is gone so that resource can start. A script that lists `raven_syns` under `dependencies` needs it too

## [1.1.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name, for notifications. Only the README changed. The `esx:showNotification` event it uses keeps its name

## [1.0.0] - 2026-12-13

First version. Replaces `raven_syns`.

### Added
- Weather, blackout and the clock in one `GlobalState` value, written only on a real change
- Clients work out the time themselves with separate day and night speeds, no periodic broadcast
- Weather blends in only when it changes
- Automatic weather cycle with weighted next weathers and time ranges
- Saved state across restarts
- Fixed time areas and personal weather from raven_syns
- Admin commands behind the `raven_weather.admin` ACE, logged to raven_logs
- Exports, plus the old raven_syns `weatherUpdate`
- raven_admin's World tab uses these exports when raven_weather runs

### Removed
- The `vSync:requestSync` and `vSync:requestSyncSource` events. Anyone could fire the first one and make the server send weather to every player
