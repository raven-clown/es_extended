# Changelog

All notable changes to raven_useitems. Versions follow [semantic versioning](https://semver.org).

## [2.6.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `tool_fixkit` for `i_repair`, `ammo_shotgun` for `i_ammo_shotgun` and `card_look` for `card_reskin`. Keep your own config when your server has the old names, or rename the items yourself
- The texts of the progress bar are written like the rest of the suite

## [2.6.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [2.6.0] - 2026-12-27

In a config you already changed, copy `card_reskin` from the new `config.items.lua` and `Config.Hooks.Reskin` from the new `config.functions.server.lua`. The effect `reskin` in `config.functions.client.lua` is gone. When another script makes your characters, open it in `Config.Hooks.Reskin`

### Added
- Effect `reskin`: the character creator of [raven_skin](../raven_skin/README.md), or the slider menu of raven_core without it

### Fixed
- `card_reskin` was used up when no menu opened. Now it comes back, and it is not used inside a vehicle

## [2.5.0] - 2026-12-25

### Added
- Items that revive go through [raven_ambulance](../raven_ambulance/README.md) while it runs. Other ambulance scripts are called as before. In a config you already changed, copy `Config.Hooks.Revive` from the new `config.functions.server.lua`

### Changed
- `Config.Hooks.Revive` can return `false` when nobody got up. The use fails and the item comes back, for `revive_near` when it helped nobody

## [2.4.0] - 2026-12-23

### Changed
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md). The start table shows the number of items to use
- Needs raven_core 3.7.0

## [2.3.0] - 2026-12-22

### Added
- `Config.Hooks.Notify` in `config.functions.client.lua` shows every message
- Hooks `WillUse`, `OnStart` and `OnEnd` on the client, `WillUse` and `OnUse` on the server
- `Config.TargetColor`, the arrow over downed players
- `Config.Notify`: how long each message shows, its title, or `false` to hide it

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0, start it before raven_useitems
- Every framework call moved into `config/functions/config.framework.server.lua` and every event name into `config.events.lua`
- Copy the new config files together with the code: `config.events.lua`, `functions/config.framework.server.lua` and the new `functions/config.functions.*.lua`
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are. A check can return a key of the locale file or a text

## [2.2.0] - 2026-12-18

### Changed
- Needs raven_core 3.1.0, which enforces item limits in `addInventoryItem`. A `give` effect the core refuses takes back what it already gave, the used item comes back (with `force`) and the player sees "You cannot carry that much"

## [2.1.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. The core export, `meetsRequirement`, the default `Config.Hooks.ItemGuarded` and the manifest dependency now use `raven_core`, so the item guard keeps blocking without the `es_extended` compat resource

## [2.0.1] - 2026-12-15

### Fixed
- A player es_extended's item guards block (hands up, being searched or robbed) can no longer use items through `raven_useitems:begin` and `raven_useitems:finish`, which skipped `esx:useItem`. Both refuse with the new `guarded` locale key; a refused finish keeps the item and leaves no use open. The check is the new `Config.Hooks.ItemGuarded` and a stopped core or an error never blocks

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
