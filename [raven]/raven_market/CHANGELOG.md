# Changelog

All notable changes to raven_market. Versions follow [semantic versioning](https://semver.org).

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
