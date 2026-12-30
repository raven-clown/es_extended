# Changelog

All notable changes to raven_gameshop. Versions follow [semantic versioning](https://semver.org).

## [1.3.1] - 2026-12-30

### Fixed
- Leaving the character closes the store and the machines and ends a draw that is still playing. They stayed on the screen of the next character

`playerLogout` in `config.events.lua` is the event of the framework for it. A file without it uses the one of raven_core.

## [1.3.0] - 2026-12-30

### Added
- Items with a number of uses show the bar with what is left and the picture of the piece. Needs raven_core 3.22.0 or newer, with an older one and for every other item nothing changes
- In a config you already changed, copy `Config.FrameworkHeld` from the new `config.framework.client.lua` before you give items uses

## [1.2.0] - 2026-12-29

### Changed
- A deeper look for the store, the top up and the sixteen prize machines: round buttons, lit cards, light under every prize in the color of its rarity, bars in one plain color with round ends
- The color of a package or a promotion also reaches the glow and the letters of its button
- Nothing changes in the config, the exports or the messages to the page. A `custom.css` that changes single parts may need a look, some class names are new

## [1.1.3] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `box_starter` for `starter_box` and `med_kit` for `medikit`. Keep your own config when your server has the old names, or rename the items yourself
- Sets, machines, packages and promotions start with their kind: `box_`, `gacha_`, `game_` and `shop_`, `stand_`, `pack_`, `sale_`. The packages with only points stay `points_100` to `points_1000`. The surprise box without an item is `lucky`
- Guarantees, limits and boxes of players are kept under the name of a set, so a server that is running keeps its names

## [1.1.2] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.1.1] - 2026-12-26

### Changed
- The shop has no key of its own any more, F6 is the menu of raven_police. `/gameshop` opens it, and `key` in `config/config.store.lua` gives it a key. Players who joined before keep F6 until they change it in the game settings

## [1.1.0] - 2026-12-25

### Added
- A machine used from far away and a slip that belongs to another player reach the anti-cheat of raven_core 3.11.0 or newer and the live feed of raven_admin as `gameshop`. It is only logged until `Actions` of the core says otherwise. In a config you already changed, copy `Config.FrameworkFlag` from the new `config.framework.server.lua`, without it the console has a line as before

## [1.0.0] - 2026-12-23

### Added
- A store front with sections, banners, packages, and a history of top ups and openings, by command, key, machine or export
- Boxes without an item, `token = true` and `{ box = "name" }`
- Top up, off until you turn it on: packages, promotions, limits and an amount of their own, by PromptPay QR, bank, TrueMoney Wallet, gift link or web shop
- Slips from a picture, a paste or a link, checked by EasySlip, SlipOK, a service of your own or the staff
- `/shoporders` and `/shoppackage`, exports for web shops, and a log for every step of an order
- Sets that give everything, a choice, or a draw by weight, opened with an item, at a machine or by a script
- Sixteen looks: panel, box, reel, slot, wheel, cards, scratch, sticks, board, choose, shop and market, and in 3D lootbox, gate, coin and capsule
- One, two or more ways to pay for a set, a machine or a single prize in a shop: money, items, donate points, points of the exchange
- `once`: a prize a player wins one time only, and points for what comes again
- Shops with offers that change by the hour, day, week or month, prizes that are always there or only for some days, a limit for each prize, and a market with an own offer and discount for every player
- Points and donate points kept by the resource, with exports and `/shoppoints`
- `atMachine` for boxes that only open at a machine or an event
- Items, weapons, money, vehicles, points of other scripts, lists and blanks as prizes, with an amount or a range
- Guarantees that start over or count on, with a chance that grows, a prize the player locks, and a count several sets share
- Prizes with a stock for the whole server, and pools of tickets with something extra for the last one
- Limits for a player, a job or the server, opening hours, dates, jobs, grades and groups
- `full`: past the weight, wait for room, or only with room for everything
- Machines with tabs, a line for the others, `idle` and `time`, props, peds, effects and moving points
- Logs with the place, the price and what is left of it, every prize with its rarity, the discount and the guarantee
- `/shopreset`, exports and hooks for other scripts
- `Config.Window`, `Config.Look`, `Config.Sounds` and own CSS for every set
