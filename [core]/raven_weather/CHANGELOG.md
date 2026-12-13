# Changelog

All notable changes to raven_weather. Versions follow [semantic versioning](https://semver.org).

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
