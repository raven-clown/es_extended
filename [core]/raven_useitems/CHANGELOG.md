# Changelog

All notable changes to raven_useitems. Versions follow [semantic versioning](https://semver.org).

## [2.0.0] - 2026-12-13

Rewritten.

### Changed
- The client starts the animation at once and the server decides. The server checks the item, rate, job, area, target and distance when the use starts, checks again when it ends, and takes the item and applies the effect only once the use time has passed
- A refused or cancelled use stops the animation and keeps the item
- The AED names the downed players around it (at most `Config.ReviveMax`) and the server checks only those, so a use never loops over every player. A second use while one runs is refused before any other check
- Ammo items without a `max` stop at `Config.MaxAmmo`, so a full weapon keeps the item
- Items are listed in `config.items.lua` as data, effects run on the server

### Removed
- The server events `raven_useitems:addInventory`, `raven_useitems:addAmmo` and `raven_useitems:removeInventory`, which anyone could fire to make items, ammo or delete items

### Added
- Uses are logged to raven_logs
- Server exports `isUsing` and `cancel`, client exports `use`, `isBusy` and `cancel`. The old `UseItems`, `IsUse` and `CheckUseItem` still work
