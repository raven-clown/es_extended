# Changelog

All notable changes to raven_garden. Versions follow [semantic versioning](https://semver.org).

## [1.1.0] - 2026-12-30

### Added
- `Config.Can.item`: the watering can as one item with a bar, `tool_can`, on the items with a number of uses of raven_core 3.22.0. Turn it on there and sell `tool_can`, see the README

### Changed
- Cans the players have go on working, also next to the new one and with an older raven_core

Nothing changes until `tool_can` is turned on in raven_core. A `config/functions/config.framework.server.lua` or `config.framework.client.lua` of your own goes on with the old cans, for the new one copy `pieces` and `level` of the player, `FrameworkUses`, `FrameworkUsable` and `FrameworkBag` from the new ones.

## [1.0.0] - 2026-12-29

### Added
- Seeds are planted from the bag. Water, fertiliser and the harvest go through a key at the plant
- A plant grows only while it has water, and how far it is follows from the time. Nothing runs for a plant on the server
- After a restart every plant is where it should be. Growing while the server is off is a switch
- Rain of raven_weather waters every plant
- Fertilisers that make a plant faster or the harvest larger, one for each plant
- A watering can that carries its water with it, filled in the sea, a lake, a river or at places of your own
- Plants for each person, for each place and for each field, and more of them with a VIP item and with the levels of raven_alljob
- Fields with their own rules, and places where nobody plants
- Only the owner harvests until `theft` is on
- Plants are drawn by each player for themself, the closest ones only. They get taller with each stage, and a dot shows from a few steps away which are dry or grown
- One small plate at the plant: name, growth, water, fertiliser, the time left and the keys
- Staff look at, remove and restore plants with `/garden`
- Exports on both sides and hooks for every action
