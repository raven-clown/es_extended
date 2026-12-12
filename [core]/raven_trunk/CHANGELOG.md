# Changelog

All notable changes to raven_trunk. Versions follow [semantic versioning](https://semver.org).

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
