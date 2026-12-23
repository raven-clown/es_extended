# Changelog

All notable changes to raven_crafting. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-23

### Added
- The window: recipes with pictures and categories, search, a filter for what is ready, methods, chance, boosters, protection, guarantee, limits, and where the ingredients come from
- Progress and results in the window, one after the other for several crafts
- `Config.Window`, `Config.Look`, `Config.ImagePath` and `Config.AccountIcons`
- A look for every table with `theme` and `html/custom.css`
- Client exports `open`, `close` and `getOpen`, and the hook `Closed`

### Changed
- The key and `/craft` open the window. `Config.Window.enable = false` keeps the list and the messages of 0.9.0

## [0.9.0] - 2026-12-23

The crafting system. The window comes with 1.0.0.

### Added
- Crafting tables in files of their own, with marker, blip, prop, ped and text in the world
- Recipes with several methods, items, weapons and money, extras with a chance
- Chance, boosters, protection, something back for a failure, and tools that break or turn into something else
- A guarantee after a number of failures and limits for each player, saved in the database
- Ingredients and money from vaults: raven_vault, nc_vault, or your own through five functions
- A minigame before a craft
- Animations, particles and sounds that players close by see and hear
- Server exports `craft`, `stop`, `getCraft`, `getPoints`, `setPoints` and `addPoints`, client exports `craft`, `stop`, `getCraft` and `block`
- `/craft` to list and craft at a table
- Hooks before and after a craft, for the chance, the time, the game and every message
