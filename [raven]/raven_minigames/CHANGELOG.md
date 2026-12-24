# Changelog

All notable changes to raven_minigames. Versions follow [semantic versioning](https://semver.org).

## [1.1.1] - 2026-12-24

### Fixed
- Zones, arcs, lit pads, placed crates, the seam and the targets use colours the browser of the game knows. It dropped the old ones, so they were missing or had the wrong colour

## [1.1.0] - 2026-12-23

### Added
- A win that was not possible is written to raven_logs, in the category `Config.LogCategory`. Change `Config.Log` in `config.functions.server.lua` to use your own log resource

## [1.0.1] - 2026-12-23

### Fixed
- Restarting raven_minigames no longer counts a running server game as lost, `start` answers `nil`

## [1.0.0] - 2026-12-23

### Added
- Sixteen games: `bar`, `ring`, `twobuttons`, `keys`, `hold`, `balance`, `memory`, `code`, `pulse`, `stack`, `weld`, `align`, `pressure`, `route`, `wires` and `targets`
- `start`, `stop` and `isPlaying` on the client and the server. `start` waits and answers with won or lost, the reason, perfect hits, mistakes and the time
- Presets with settings, texts and an animation under a name of your own
- Difficulties that multiply speed, zone and time
- Animation, scenario, prop and freezing while a game runs
- The server refuses an answer that comes sooner than the game can be won and prints it
- `Minigame` with the arguments older scripts use
- Hooks before a game, after it, for its sounds and for refused answers
