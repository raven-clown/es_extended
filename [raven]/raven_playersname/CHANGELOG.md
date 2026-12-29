# Changelog

All notable changes to raven_playersname. Versions follow [semantic versioning](https://semver.org).

## [1.4.0] - 2026-12-29

Nothing in the config is new.

### Changed
- The bars have round ends and a light on their upper half
- The style `"card"` has a light in the color of the name on its upper edge, `"line"` fades to the right, and the id of `"chip"` is round

## [1.3.0] - 2026-12-27

### Added
- On a server without raven_core the console says at the start which version runs, what was loaded and whether a newer version is out, next to a small raven. Several scripts share one report. `Config.StartReport` in `config/config.general.lua` turns the raven or the question for updates off, or leaves the script out of the report

### Changed
- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back

### Fixed
- Without raven_core the script did not start, although nothing in it needs the core. It needs only raven_lib 1.13.0

## [1.2.1] - 2026-12-25

### Changed
- The key that turns the names on and off is `L` instead of `F9`, which now belongs to the poses of raven_hold. The game remembers keys, so players who joined before keep `F9` until they change it in the settings of the game under key bindings, FiveM

## [1.2.0] - 2026-12-23

### Added
- Names that staff hide and what they change for everyone are written to raven_logs, in the category `Config.LogCategory`. Change `Config.Log` in `config.functions.server.lua` to use your own log resource

## [1.1.0] - 2026-12-23

### Changed
- The resource is in the start table of [the console of raven_core](../../[core]/raven_core/docs/console.md), and an error in a hook is printed there
- Needs raven_core 3.7.0

## [1.0.0] - 2026-12-22

First release.

### Added
- Names over heads with the number, job, ping, health, armor, a tag and a mark for who is talking
- Rules by group, job and grade for who sees names, for every part and for whose part shows
- Bars and text drawn by the game, or one of four other styles. Smooth bars or blocks, colors by health, ping, group and job
- `/names` turns names or one part off for the whole server or leaves them to staff, `/hidename` hides one player
- Exports to read names on both sides, and to give a player another name, a tag, a color or no name at all
