# Changelog

All notable changes to raven_minigames. Versions follow [semantic versioning](https://semver.org).

## [1.6.1] - 2026-12-30

### Fixed
- Leaving the character ends the game that runs. The script that waits gets a loss with the reason `stopped`

### Added
- `config.events.lua` with the event of the framework for it. Without the file the one of raven_core is used

## [1.6.0] - 2026-12-29

### Changed
- A deeper look for the games on a card: two edges, light from the corner, a card that lets the game show through, round keys and tiles
- Every bar is one plain color with round ends, on the card and beside the drawings
- The success, warning and danger colors of `Config.Look` also reach the tinted parts
- Nothing changes in the config, the exports or the messages to the page

### Fixed
- On a card the chosen tile of the route game left its place on the board

## [1.5.0] - 2026-12-27

### Added
- On a server without raven_core the console says at the start which version runs, what was loaded and whether a newer version is out, next to a small raven. Several scripts share one report. `Config.StartReport` in `config/config.general.lua` turns the raven or the question for updates off, or leaves the script out of the report

### Changed
- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back

### Fixed
- Without raven_core the script did not start, although nothing in it needs the core. It needs only raven_lib 1.13.0
- The line about a win that came too fast has the times in it

## [1.4.0] - 2026-12-25

### Added
- A win that was not possible reaches the anti-cheat of raven_core 3.11.0 or newer, when it runs, and the live feed of raven_admin as `minigames`. It is only logged until `Actions` of the core says otherwise. `config/functions/config.framework.server.lua` is the place to use another anti-cheat
- `Config.Log` gets `flagged`, true when the anti-cheat was told, and then leaves the log to it

## [1.3.0] - 2026-12-25

### Added
- Four games for locks and safes: `pins` lifts the pins of a lock to the line, `tension` finds the angle for a pick and turns the lock, `dial` turns the dial of a safe to its numbers, `drill` goes through steel plates before the bit gets too hot
- Four games for computers: `terminal` finds a password from the letters that are in the right place, `breach` takes codes from a board by row and by column, `signal` brings one wave onto the other, `print` puts the slices of a fingerprint back together
- A switch for each of them in `config/config.features.lua`
- `words` and `choices` for `terminal`: your own words and how many there are to choose from
- New texts in `Config.Texts`: `heat`, `strength`, `frequency`, `tryIt`, `inPlace` and `wanted`

### Changed
- The preset `lockpick` plays `pins` and `safe` plays `dial`. With those switched off they play `ring` and `code`. To keep the old ones for good set `game = "ring"`, and `game = "code"` with `length = 5`, in `config/config.presets.lua`
- `rounds` for `lockpick` and `safe` now means whole locks and whole combinations. `rounds = 5` was five hits of a needle and is five locks of five pins now, so look at scripts that pass it, or `success` with `Minigame`. `length` sets the number of pins

## [1.2.0] - 2026-12-25

### Added
- A new look for all sixteen games. Every game draws its own thing straight on the picture of the game, without a frame or a background: a padlock with discs, a spanner on a beam, a car on a jack, a gauge on a pipe, a crane with containers, a circuit board, a cable that was cut and more
- `Config.Look.style`: `"scene"` for the new look, `"card"` for the one before. A game, a preset and a script can choose their own with `look`
- `Config.Look.parts` leaves out the title, the hint, the rounds, the mistakes, the time or the key that gives up, for all games or for one
- `config/config.features.lua` turns single games and looks off. A preset can name a game that plays `instead` when its own is off
- `twobuttons` can show a car on a jack or a fish on a line, with `object = "jack"` or `"reel"`
- `left` changes the words in front of the number of mistakes for one game

### Changed
- The new look is on after the update. `style = "card"` brings the old one back
- New lines in the config: `Config.Texts.left` and `seconds`, and `object = "reel"` in the preset `fishing`. An older config works without them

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
