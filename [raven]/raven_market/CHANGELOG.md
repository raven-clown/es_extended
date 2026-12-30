# Changelog

All notable changes to raven_market. Versions follow [semantic versioning](https://semver.org).

## [1.2.0] - 2026-12-30

### Added
- Items with a number of uses show the bar with what is left and the picture of the piece. Needs raven_core 3.22.0 or newer, with an older one and for every other item nothing changes

## [1.1.1] - 2026-12-30

### Fixed
- With `Compat.ItemNetEvents` of raven_core an open shop shows the bag as it is after items came or went

## [1.1.0] - 2026-12-29

Works with the config and the pictures you have. A `custom.css` that changes sizes or single parts may need a look, the class names of the page are new. Copy `second`, `things` and `thing` from `config.locale.lua` when you want them.

### Added
- `ui.second` in `config.locale.lua`: a second name next to the title of the shop, the cart and the store, for a server with two languages. Empty by default
- The number of things of a category, of the cart, of the store and of the rewards

### Changed
- New look for the shop, the gang shop, the welfare and the rewards: the window has two edges and light from its corners, a good is taken with the plus on its price, a chosen good is lit, the name of the shop and the button to close stand in the window, and the bag has its bar at the foot of the shop

## [1.0.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `food_water` for `water` and `tool_fixkit` for `repairkit`. Keep your own config when your server has the old names, or rename the items yourself
- The phone in the general store is the one that opens raven_phone
- A good without a picture whose name starts with `food_` is drawn as a drink when it is one

## [1.0.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.0.0] - 2026-12-25

### Added
- A general shop with categories, a search and a cart. Several things are paid at once from cash or the bank, all of them or nothing, with a tax on what comes from the bank
- A gang shop for tickets with items, money, weapons and vehicles, and things that need a higher tier
- The welfare of a gang: its levels, who signed, signing, and taking things out of the store
- The rewards a gang has won, and the ones of players without a gang. What does not fit waits
- Places on the map with ped, prop, marker, blip and key, for everybody, for jobs, for gangs or for types of gangs
- What has a place here is left out of the window of raven_gangsystem 1.7.0
- Exports, events and hooks on both sides, and logs in the category `market`
