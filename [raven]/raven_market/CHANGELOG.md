# Changelog

All notable changes to raven_market. Versions follow [semantic versioning](https://semver.org).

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
