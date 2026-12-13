# Changelog

All notable changes to raven_fashions. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-13

### Added

- Attached fashion props worn through server side item use, replacing `r5x_fashions`
- Job and grade limits, one item per slot and a total cap
- Props come off when the item is lost or the job or grade changes
- Worn items kept in the character metadata and checked again at login
- Server owned state bag: a client change is reverted and flagged as `statebag`
- One render queue on the client, models loaded together and released, props only for nearby players, re-attached when the ped changes
- `/hidefashion` and `/clearfashion`, server and client exports, `OnChanged` hook
- Old `Config.LIST` item files load unchanged
