# Changelog

All notable changes to raven_optimize. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-24

### Added
- Old rows are deleted from the tables in `Config.Clean` on a schedule, a few at a time with a rest in between. A new entry only counts until `try = false`
- `/optimize` in the server console: the tables, counting and deleting now
- Props on players that every client shows for itself, with the exports `attach` and `detach` on the client and the server
