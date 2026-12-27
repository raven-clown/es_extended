# Changelog

All notable changes to raven_optimize. Versions follow [semantic versioning](https://semver.org).

## [1.1.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.1.0] - 2026-12-25

### Added
- Props that are not allowed reach the anti-cheat of raven_core 3.11.0 or newer and the live feed of raven_admin as `optimize`. It is only logged until `Actions` of the core says otherwise. `config/functions/config.framework.server.lua` is the place to use another anti-cheat

## [1.0.0] - 2026-12-24

### Added
- Old rows are deleted from the tables in `Config.Clean` on a schedule, a few at a time with a rest in between. A new entry only counts until `try = false`
- `/optimize` in the server console: the tables, counting and deleting now
- Props on players that every client shows for itself, with the exports `attach` and `detach` on the client and the server
