# Changelog

All notable changes to raven_lib. Versions follow [semantic versioning](https://semver.org).

## [1.0.1] - 2026-12-20

### Changed
- Lives in `[core]` in the repository instead of `[raven]`. The name and the files are the same, so `ensure raven_lib` and every `@raven_lib/` path keep working. If you copy whole folders, delete the old copy in `[raven]`, a server cannot run two resources with the same name

## [1.0.0] - 2026-12-20

### Added
- New resource for the libraries raven resources share. The storage, points, store view and rob rules libraries move here from raven_inventory, with their history and tests
- Storage: every database and ledger call goes through an adapter. `RavenStorage.new({ adapter = { db = {...}, ledger = {...} } })` replaces any of them for one store and keeps the default for the rest. The default (`adapters/storage.lua`) runs the same SQL as before, so tables, columns and stored data do not change
- Storage and points: the pure rules live in `shared/domain/` with no natives, framework, exports or MySQL, and are tested on their own. Framework calls (items, labels, item rules, lock, logs, the player object, the text UI and key mapping) live in `adapters/`
- Storage: a replacement `RavenStorageAdapter` that leaves out `fields` or a `core` or `player` function (item rules, the inventory lock and so on) is refused when `storage.lua` loads, instead of failing open later
- `fxmanifest.lua` serves the client and shared files. The storage files stay on the server
