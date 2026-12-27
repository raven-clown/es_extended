# Changelog

All notable changes to raven_fashions. Versions follow [semantic versioning](https://semver.org).

## [2.2.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `wear_backpack` for `fas_example_backpack`. Keep your own config when your server has the old names, or rename the items yourself

## [2.2.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [2.2.0] - 2026-12-23

### Added
- What a player wears after a change is written to raven_logs 1.9.0: `Config.LogCategory`, `Config.Logs` and `Config.FrameworkLog`. In a config you already changed, copy `Config.FrameworkLog` from the new `config.framework.server.lua`

## [2.1.0] - 2026-12-23

### Changed
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md). The start table shows the number of items to wear
- Needs raven_core 3.7.0

## [2.0.0] - 2026-12-22

### Changed
- `Config.Hooks.Notify` moved from the server to `config/functions/config.functions.client.lua` and gets `(text, kind, code)`. If you changed it, move your change there
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0, start it before raven_fashions
- Every framework call moved into `config/functions/config.framework.*.lua` and every event name into `config.events.lua`
- Copy the new config files together with the code: `config.events.lua`, `functions/config.framework.*.lua` and `functions/config.functions.client.lua`
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are

### Added
- Hook `WillWear` on the server: return `false` and a reason to stop a player from putting something on
- `Config.Notify`: how long each message shows, its title, or `false` to hide it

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
