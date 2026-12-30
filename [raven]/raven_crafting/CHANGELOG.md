# Changelog

All notable changes to raven_crafting. Versions follow [semantic versioning](https://semver.org).

## [1.7.1] - 2026-12-30

### Fixed
- Leaving the character closes the table and ends the craft on the screen: the bar, the animation and the sounds stop, and `Stopped` runs with what was made until then. The window stayed open and a message about the craft came up over the selection of the characters
- The server ends the craft before the character is saved, gives back what it held in a vault and lets the next one in line at the table

`playerLogout` and `playerDropped` in `config.events.lua` are the events of the framework for it. A file without them uses the ones of raven_core.

## [1.7.0] - 2026-12-30

### Added
- Items with a number of uses show the bar with what is left and the picture of the piece. Needs raven_core 3.22.0 or newer, with an older one and for every other item nothing changes
- In a config you already changed, copy `Config.FrameworkHeld` from the new `config.framework.client.lua` before you give items uses

An ingredient with a number of uses has to be in the bag. A vault stores its pieces under names of their own, so it does not count there.

## [1.6.0] - 2026-12-29

### Changed
- A deeper look for the three kinds of tables and the list of vaults: a window with two edges and light from its corners, round buttons, lit recipes, a red card for what is missing, bars in one plain color with round ends
- Nothing changes in the config, the exports or the messages to the page. A `custom.css` that changes single parts may need a look, some class names are new

## [1.5.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `tool_fixkit` for `fixkit` and `mat_iron` for `iron`. The guarantee of the repair kit is called `tool_fixkit` and counts from the start again. Keep your own config when your server has the old names, or rename the items yourself

## [1.5.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.5.0] - 2026-12-25

### Added
- Asking for a table from far away reaches the anti-cheat of raven_core 3.11.0 or newer and the live feed of raven_admin as `crafting`. It is only logged until `Actions` of the core says otherwise. In a config you already changed, copy `Config.FrameworkFlag` from the new `config.framework.server.lua`, without it the console has a line as before

## [1.4.0] - 2026-12-23

### Added
- Log `Suspicious` when a table is asked for from far away. `Config.Logs` turns it off
- A craft that took from a vault is on the page of that vault in raven_logs 1.9.0. In a config you already changed, copy `Config.FrameworkLog` from the new `config.framework.server.lua`

## [1.3.0] - 2026-12-23

### Added
- `time`: seconds until the window of a table closes even when the player is busy with it, or only while somebody waits
- `queue`, `window`, `look`, `text`, `progress` and `nearby` for a single table
- `hide = true` in a guarantee counts without telling the player

### Changed
- Limits and what is counted for a player come from raven_lib, shared with raven_gameshop. Needs raven_lib 1.9.0

## [1.2.0] - 2026-12-23

### Added
- Vaults a player created and vaults shared with them can be used at the tables, when the owner gave them the `craft` right in raven_vault. The workbench lists family vaults now
- A craft that takes from a vault counts as using it until it is over, for vaults that limit how many use them at once. A source in `Config.VaultSources` can have `hold` and `release` for that, one without them works as before

### Changed
- `config.vault.server.lua` asks raven_vault 2.11.0 for every vault of a kind. A copy from before works and uses the one vault it used before

## [1.0.1] - 2026-12-23

### Changed
- Effects, players close by, moving tables and the rules for items, hours and jobs come from raven_lib, shared with raven_stealjobs. Needs raven_lib 1.6.0
- The text of a table tells raven_notify where the table is, so it can float over it: `Config.Prompt.place = "world"` in raven_notify 1.2.0

## [1.0.0] - 2026-12-23

### Added
- The window: recipes with pictures and categories, search, a filter for what is ready, methods, chance, boosters, protection, guarantee, limits, and where the ingredients come from
- Three layouts: a panel at the edge, a big picture in the middle, or the whole list. The number of recipes picks one, or `layout` and `position` of the table
- One vault out of many: grouped, with how many ingredients each one completes
- Points of other scripts as ingredients and results, and `send` to tell or ask another script
- Recipes that give nothing by themselves, and recipes that take nothing
- Limits for a job or the whole server, by day, week or month, or once ever, several for one recipe
- Limits that start over when a player leaves the job, with `takeBack`, or count only what they still carry
- Tables only a few players can use at once, with `people`, a line for the others and the export `getQueue`
- A window that closes by itself when nobody touches it, with `idle`
- Effects for the whole time of a craft, for the prop and the ped of a table, with light, repeated sounds and a shake of the camera. Every table, recipe and method can have its own, one or a list
- Opening hours and dates for tables, recipes and methods, and tables that move
- Words for exchanging, handing in, selling, cleaning money, claiming and upgrading
- `/craftreset` and the exports `getLimits`, `resetLimits`, `isOpen`, `getSpots` and `moveSpots`
- Progress and results in the window, one after the other for several crafts
- `Config.Window`, `Config.Look`, `Config.ImagePath` and `Config.AccountIcons`
- A look for every table with `theme` and `html/custom.css`
- Client exports `open`, `close` and `getOpen`, and the hook `Closed`

### Changed
- The player turns to the prop or ped of the table while they craft. `face = false` in an act keeps them as they stand
- The key and `/craft` open the window. `Config.Window.enable = false` keeps the list and the messages of 0.9.0
- Needs raven_lib 1.5.0
- A new character does not take over the counts of a deleted one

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
