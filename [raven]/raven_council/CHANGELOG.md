# Changelog

All notable changes to raven_council. Versions follow [semantic versioning](https://semver.org).

## [1.0.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.0.0] - 2026-12-26

### Added
- The menu of the council on F6 with community service, writing a bill, the page for gangs, the agency, and what raven_police lends it
- Community service: 1 to 100 tasks with a reason, on two beaches. The server picks every spot, keeps the time and counts, and it goes on after leaving the game and after a restart
- No vehicles and no fighting during it, and whoever leaves the place is brought back
- Adding tasks, taking some off, ending it early, and a history of who ordered what
- `police` in `config.features.lua` for police jobs, off at first
- Exports `giveService`, `changeService`, `endService`, `getService`, `getServices`, `getHistory` and `can` on the server, `openMenu`, `openService`, `mayGive` and `getService` on the client
- Events for other scripts, and hooks before and after everything that changes a service
