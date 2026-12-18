# Changelog

All notable changes to raven_fashions. Versions follow [semantic versioning](https://semver.org).

## [1.1.1] - 2026-12-18

### Changed
- Docs and notes no longer name outside projects

## [1.1.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. It calls `exports.raven_core` for metadata, anticheat flags and the ready check, and depends on raven_core

## [1.0.1] - 2026-12-13

### Fixed

- On a cold boot every fashion item was reported as missing from the items table, because the check ran before es_extended had loaded items. It now runs when es_extended fires `esx:ready`, or right away when the core is already up. Needs es_extended 2.9.0

## [1.0.0] - 2026-12-13

### Added

- Attached fashion props worn through server side item use, replacing the old fashion props script
- Job and grade limits, one item per slot and a total cap
- Props come off when the item is lost or the job or grade changes
- Worn items kept in the character metadata and checked again at login
- Server owned state bag: a client change is reverted and flagged as `statebag`
- One render queue on the client, models loaded together and released, props only for nearby players, re-attached when the ped changes
- `/hidefashion` and `/clearfashion`, server and client exports, `OnChanged` hook
- Old `Config.LIST` item files load unchanged
