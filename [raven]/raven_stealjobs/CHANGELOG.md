# Changelog

All notable changes to raven_stealjobs. Versions follow [semantic versioning](https://semver.org).

## [1.3.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `mat_copper` for `copper` and `tool_lockpick` for `lockpick`. Keep your own config when your server has the old names, or rename the items yourself

## [1.3.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.3.0] - 2026-12-26

### Added
- While raven_police runs, an alert is a case on its board and not a message to every officer. In a config you already changed, copy `Config.Hooks.Alert` from the new `config.functions.server.lua`, without it alerts work as before

## [1.2.0] - 2026-12-25

### Added
- Wanting to steal from far away reaches the anti-cheat of raven_core 3.11.0 or newer and the live feed of raven_admin as `stealjobs`. It is only logged until `Actions` of the core says otherwise. In a config you already changed, copy `Config.FrameworkFlag` from the new `config.framework.server.lua`, without it the console has a line as before

## [1.1.0] - 2026-12-23

### Added
- Log `Suspicious` when somebody wants to steal from far away. `Config.Logs` turns it off

## [1.0.0] - 2026-12-23

### Added
- Stealing from props of the map, from points, and from props placed there
- Cooldowns for the whole server, for one place and for one player, alone or together, shared between jobs with a group, and kept over a restart
- A key to press, to hold for a time, or to keep down until the end
- The text floats over the place or stands on the screen, as a card or plain
- A bar, a text that fills up, or nothing while it runs, with a minigame when you want one
- Police that have to be there, and an alert with a street and a blip for them
