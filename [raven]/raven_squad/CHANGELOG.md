# Changelog

All notable changes to raven_squad. Versions follow [semantic versioning](https://semver.org).

## [1.1.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.1.0] - 2026-12-25

### Added
- The squad `gang` in `config/squads/teams.lua`, which raven_gangsystem 1.5.0 makes its squads from. In a config you already changed copy it over

## [1.0.0] - 2026-12-23

### Added
- Members of a job see each other on the map, with their name, heading, vehicle and who is down
- Rules by job, grade, group and duty for who is on a squad, and for who sees it without being on it
- Squads that scripts make for gangs, events and teams, which end with the script
- Look, label, priority and update time for every squad
- The server reads the places itself and sends 10 bytes for a member who moved, only to players who see that squad in the same dimension
