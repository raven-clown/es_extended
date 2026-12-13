# Changelog

All notable changes to raven_vault. Versions follow [semantic versioning](https://semver.org).

## [2.3.0] - 2026-12-13

### Changed
- Opening a vault sends counts only and every move sends only the entries that changed (raven_inventory 1.6.0). With 200 item kinds: 11.23 KB to 3.52 KB per open, 11.25 KB to 0.04 KB per move. Needs raven_inventory 1.6.0 and es_extended 2.7.0

## [2.2.0] - 2026-12-13

### Added
- `purge(kind, name, dry?)` takes one item or weapon out of every vault, saved or loaded, and returns `{ stores, total }`. With `dry` it only counts. Anyone who has a vault open sees the change at once.

## [2.1.1] - 2026-12-13

### Changed
- The once a second access check and every item move fetch only the player fields they use from es_extended instead of the whole player.

## [2.1.0] - 2026-12-13

### Added

- `personalIds` and `fits` exports
- Personal vaults take bound items whose rule allows it, shared vaults never do

## [2.0.0] - 2026-12-13

Rewritten for this core. Vaults now show in raven_inventory.

### Added

- Any number of personal and shared vaults in `config/config.vaults.lua`
- Grade needed to take things out of shared vaults
- Capacity by count or weight, and slot limits
- Several copies of the same weapon, with tint kept
- Admin command to open a player's personal vault
- Hooks in `config/functions/`
- Migration script from the old tables

### Changed

- One table, `raven_vault`, keyed by a readable id (`player:<identifier>`, `society:police`)
- Changed vaults are saved together every few seconds in one query instead of one query per move
- Unused vaults leave memory after ten minutes instead of every vault loading at start
- Markers are drawn only near a vault, props are streamed by distance

### Removed

- Random vault serials and the owner table
- Server-specific code: the fightclub key, raven_core search calls, r5x notifications, nc_discordlogs
- The client `actionItems` and `closevault` exports

### Security

- The server picks the vault and its id. The client only says which location it stands at
- Allowed lists are enforced on the server
- Distance, job and item are checked on every move and every second
- Amounts must be whole numbers from 1 to 2,147,483,647
- Each vault no longer starts its own save thread
