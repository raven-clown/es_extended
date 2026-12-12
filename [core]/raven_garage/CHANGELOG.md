# Changelog

All notable changes to raven_garage. Versions follow [semantic versioning](https://semver.org).

## [2.0.0] - 2026-12-13

Rewritten for this core.

### Added

- Svelte UI with search, vehicle states and per garage buttons
- Per garage options with prices: repair, refuel, trunk, rename, transfer between garages
- Store points with auto store, unowned vehicle removal, trunk link and an exit spot
- Free pound reasons and police `/impound`
- Garages for boats, aircraft and helicopters through the vehicle type
- Vehicle names
- Hooks in `config/functions/` and one config file per area
- Migration script from `raven_vehicles`

### Changed

- Vehicles live in the standard `owned_vehicles` table
- Vehicles spawn on the server through the core's OneSync helper
- Trunks moved to raven_trunk
- Markers are drawn only near a point, the client no longer runs a loop per garage

### Removed

- The `raven_vehicles` table, jQuery and the old UI
- Server-specific code: gcphone, r5x notifications, nc_discordlogs, ban calls

### Security

- Prices and the VIP discount are decided on the server
- The client can no longer spawn a vehicle or choose where it goes
- Storing checks the driver, the owner and the model
- Pound retrieval checks money and a free spot before removing the old vehicle, so it cannot be duplicated
