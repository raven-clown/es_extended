# Changelog

All notable changes to raven_expire. Versions follow [semantic versioning](https://semver.org).

## [2.2.3] - 2026-12-30

### Changed
- An item that runs out and has a number of uses is found in a vault whatever is left in it. In a config you already changed, copy `Config.FrameworkItemBase` from the new `config.framework.server.lua`, without it only the exact name is found as before

## [2.2.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `box_vip_7d` for `doo_vip_7`, `card_new` for `card_newplayer` and `card_booster` for `fas_booster`. Keep your own config when your server has the old names, or rename the items yourself
- An item only runs out while its name is in `config.items.lua`. When players have cards with an old name, leave `card_newplayer`, `card_premium_v2` and `fas_booster` in that list until the last one has run out
- Whoever moves from the old expiry script keeps the old names in `config.items.lua`, see the top of the SQL file

## [2.2.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [2.2.0] - 2026-12-23

In a config you already changed, copy `canCarryAll` and `Config.FrameworkLog` from the new `config.framework.server.lua`. Without `canCarryAll` boxes are checked item by item as before.

### Changed
- What was given and what expired is in the history of the player in raven_logs 1.9.0, a car also on the page of its plate

### Fixed
- A box checks that everything in it fits together before it is opened
- An item or weapon always has its end time saved, also when the player leaves at that moment
- Items put into a vault while their time is checked are counted

## [2.1.0] - 2026-12-23

### Changed
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md). The start table shows the number of items and weapons that expire
- Needs raven_core 3.7.0

### Fixed
- A weapon the core does not know was printed twice at start. In a config you already changed, copy `Config.FrameworkWeaponExists` from the new `config.framework.server.lua`

## [2.0.0] - 2026-12-22

### Changed
- `Config.Hooks.Notify` moved from the server to `config/functions/config.functions.client.lua` and gets `(text, kind, code)`. If you changed it, move your change there
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0, start it before raven_expire
- Every framework call moved into `config/functions/config.framework.*.lua`, every event name into `config.events.lua` and every query into `config.database.lua`
- Copy the new config files together with the code: `config.database.lua`, `config.events.lua`, `functions/config.framework.*.lua` and `functions/config.functions.client.lua`, and add the text `received_items` to your `config.locale.lua`
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are

### Added
- Hook `WillOpenBox`: return `false` and a reason to keep a box closed
- `Config.AdminGroup`, and the locale text `received_items`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it
- `Config.Logs`: turn one kind of log off, or give it a colour

## [1.2.0] - 2026-12-18

### Added
- `give` takes a fifth argument `force`. With `true` it skips the carry check and the item limit. The `expiregive` command uses it
- Locale `box_partly`, shown when a box gave some rewards but not all

### Changed
- Needs raven_core 3.1.0, which enforces item limits in `addInventoryItem`. A timed item the core refuses is not recorded, so nothing expires that was never given, and the box is handed back when nothing in it could be given (with `force`)
- A timed item lands in the inventory before the expiry list reaches the client (`flushInventory`)

## [1.1.1] - 2026-12-18

### Changed
- Docs and notes no longer name outside projects

## [1.1.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. It calls `exports.raven_core` and depends on raven_core, so the item rules it sets stay owned by raven_expire

## [1.0.3] - 2026-12-13

### Fixed
- The item and weapon name check at start ran before es_extended had loaded items, so a cold boot reported every item as missing. It now runs on `esx:ready`, or right away when the core is already up. Needs es_extended 2.9.0.

## [1.0.2] - 2026-12-13

### Changed
- A sweep returns before touching es_extended when the player has nothing due, which is most players most of the time. When something is due it fetches only the six fields it uses instead of the whole player.
- A restart of raven_expire with players online attaches them by server id instead of copying every player out of es_extended at once.
- Expiry log lines read `name [id] lost item xN (expired)` like the other logs.

## [1.0.1] - 2026-12-13

### Fixed

- A player who leaves in the middle of a sweep no longer keeps an expired item; it is taken on the next login
- Item rules are applied as soon as the resource starts and old ones are cleared first

## [1.0.0] - 2026-12-13

First version. Replaces the old item expiry script and `raven_rented`.

### Added

- Timed items in `pass` and `stack` modes, and timed weapons, all bound to their owner
- Expiry date and time left in the inventory, red near the end
- Box items that give items, weapons and vehicles
- Timed vehicles through raven_garage
- Admin commands `expiregive` and `expirelist`
- Exports for other resources, plus the exports of the old item expiry script
- `sql/migrate_from_undg_and_rented.sql` to move existing data
