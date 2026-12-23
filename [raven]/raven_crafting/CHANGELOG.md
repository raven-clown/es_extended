# Changelog

All notable changes to raven_crafting. Versions follow [semantic versioning](https://semver.org).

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
