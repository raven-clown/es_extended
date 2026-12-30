# Changelog

All notable changes to raven_menu. Versions follow [semantic versioning](https://semver.org).

## [1.1.2] - 2026-12-30

### Fixed
- The console no longer says at the start that `Config.EventRoute` is unknown. Nothing else was wrong with it

## [1.1.1] - 2026-12-30

### Fixed
- Leaving the character closes every menu, field and table a script left open, and gives the mouse back

### Added
- `config.events.lua` with the event of the framework for it. Without the file the one of raven_core is used

## [1.1.0] - 2026-12-29

Nothing in the config is new. A `custom.css` with the colors of the example keeps working, one that changes single parts may need a look.

### Changed
- New look: a menu has no panel behind it any more. Each row is a strip the game shows through, the chosen one is lit, and the keys stand in a small strip below. A list and a field keep their window, with two edges and light from the corners
- The bar of a slider is one plain color with round ends
- The small texts are lighter and keep a dark edge, so they stay readable over a bright street

## [1.0.2] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.0.1] - 2026-12-25

### Fixed
- Long texts with many unfinished tags, or with many tags inside of each other, are read as quickly as any other text of their length

### Changed
- A tag that never ends stays as text and the next one counts: `<a <b>x</b>` shows `<a ` and a bold x. Only an unfinished script, style, iframe, svg, template or noscript takes the rest of the text with it

## [1.0.0] - 2026-12-25

### Added
- The three menus of `ESX.UI.Menu.Open` in one resource: rows, a field to type in, a table with buttons. Scripts work without a change, and it stands in for esx_menu_default, esx_menu_dialog and esx_menu_list
- Keys that every player can change, held keys keep going and get faster
- `right` and `rightStyle` for a text or a price at the end of a row
- `buttons` for the columns of a table that may have buttons, so a text that players write stays text
- Refreshing a menu only sends the rows that are different, and only the rows on the screen are built
- Place, width, title and rows for the menus of one script from the config
- Hooks `WillOpen`, `Opened`, `Closed` and `PlaySound`, exports `isOpen`, `getOpen` and `press`
- Own colours in `html/custom.css`
