# Changelog

All notable changes to raven_process. Versions follow [semantic versioning](https://semver.org).

## [1.0.1] - 2026-12-30

### Fixed

- An item with a number of uses from raven_core 3.22.0 is counted with all its pieces in the panel and the furnaces, the way the server counts. In a config you already changed, copy `Config.FrameworkHeld` from the new `config.framework.client.lua`

## [1.0.0] - 2026-12-30

### Added

- Places where raw goods become products, one config file for each, in five ways of working: by hand, round after round, all at once, in furnaces and from station to station
- Recipes with any number of raw goods for any number of products, and several rates of one recipe to choose from, like 3 for 1 or 25 for 9 to 11. What is left over stays with the player
- Products that always come, come in a range, come with a chance, are one of several by weight, come on top as a bonus or are picked by the player
- Tools that may break, things that make it faster, and fuel
- A panel at the point before the work begins: the rates, how many rounds the bag is enough for, and what is left over
- Furnaces of everybody's own that go on while the player or the server is offline
- Chains with stars for each station, and small games of raven_minigames that raise the chance for one more
- Help for people at the same point, levels of raven_alljob, jobs, gangs, police, opening hours and routing buckets
- A panel while somebody works, a window for the furnaces, and effects players close by see and hear
- A count of what everybody makes in an hour, too much goes to the logs
- A switch for every part, hooks, events and exports on both sides
- Six sample places, one of them for the harvests of raven_garden
