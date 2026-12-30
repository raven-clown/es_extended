# Changelog

All notable changes to raven_notify. Versions follow [semantic versioning](https://semver.org).

## [1.6.1] - 2026-12-30

### Fixed
- Leaving the character closes the announcement form and ends the progress bar and a key that is held. The script that waits gets `false`. Messages, announcements and countdowns go on

### Added
- `config.events.lua` with the event of the framework for it. Without the file the one of raven_core is used

## [1.6.0] - 2026-12-29

Nothing in the config is new. A color for `panel` in `Config.Look.colors` is used as before.

### Changed
- The design `"card"` is new: a lighter panel, light in the color of the message from the corner with its icon, a round icon and bars in one plain color with round ends. On a light color the icon is dark
- The medals of `"medal"` take light in the color of their message
- The announcement form has the look of the other windows
- `accent` of `Config.Look.colors` reaches the glow and the light letters as well

## [1.5.0] - 2026-12-27

### Added
- On a server without raven_core the console says at the start which version runs, what was loaded and whether a newer version is out, next to a small raven. Several scripts share one report. `Config.StartReport` in `config/config.general.lua` turns the raven or the question for updates off, or leaves the script out of the report

### Changed
- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back

### Fixed
- Without raven_core the script did not start, although nothing in it needs the core. It needs only raven_lib 1.13.0
- Messages to a job arrive after raven_core was started again

## [1.4.0] - 2026-12-25

### Added
- Six designs for everything on the screen, chosen with `Config.Look.design`: `"medal"`, `"float"`, `"rail"`, `"type"` and `"shade"` have no panel, `"card"` is the one from before
- `Config.Look.designs` gives a part a design of its own: messages, items, announcements, countdowns, prompts and progress
- `Config.Look.outline`, how dark the edge around texts without a panel is
- A design or part that is written wrong in the config is reported in the console

### Changed
- The config that comes with this version uses `design = "medal"`. A config from before has no design and keeps its panels, `design = "card"` brings them back in a new one
- The corners of the panels are as round as those of the inventory
- The preview in the announcement form shows the design in use, and the form keeps its size with every sender and text

### Fixed
- Messages that close make room softly in the browser of the game too, the ones below jumped
- A ring that is done is full and one that was stopped stands still

## [1.3.1] - 2026-12-24

### Fixed
- The round progress is as wide as its content in the browser of the game too, it was as wide as the bar

## [1.3.0] - 2026-12-23

### Added
- Announcements of players and the console are written to raven_logs, in the category `Config.LogCategory` of `config.panels.lua`. Change `Config.Log` in `config.functions.server.lua` to use your own log resource

## [1.2.0] - 2026-12-23

### Added
- Prompts whose key has to be held: `hold = 1500` lets a line run around the key while it is down
- Export `hold(options)`: shows such a prompt, waits and answers whether the player held the key long enough. Export `holdPrompt(on)` for scripts with a key of their own
- Prompts in the world: `coords` or `entity` with `place = "world"` floats over the place and follows it. `Config.Prompt.place` turns it on for every script that says where it is
- `style = "plain"`: the text and its key without a panel, on the screen and in the world
- `fill = 6000` lets the time run around the key, or under the text when there is no key

### Changed
- A prompt with an `id` or a place that only changes its text stays where it is and does not sound again, so a countdown can use it

## [1.1.1] - 2026-12-23

### Changed
- Animations, props and freezing of progress bars come from raven_lib, shared with raven_minigames. Needs raven_lib 1.4.0

## [1.1.0] - 2026-12-23

### Changed
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md). The start table shows the number of templates
- Needs raven_core 3.7.0

## [1.0.0] - 2026-12-22

### Added
- Messages with a kind, title, text, icon, picture and time in eight positions
- Messages with an id that can be changed or removed later, and messages that stay until they are removed. They close by themselves when the resource that showed them stops
- Items the player gets and loses with picture, name and amount. The same item again adds up
- The same message again adds to a counter instead of filling the screen, and messages over the limit wait for room or replace the oldest
- Announcements as a card or on one line, with a form for staff, senders with their own rights and audience, repeats, and a list the server sends by the clock
- Countdowns as a bar or a ring, with sounds at moments you pick. Players who join later see the time that is left
- Key prompts and progress bars or rings, also with the arguments `esx_textui` and `esx_progressbar` use
- Sounds by name in `config/config.sounds.lua`: game sounds and your own files, looped or at a place in the world, from the client or the server
- Every export works on the client and the server. The server can send to a player, a list, everyone, a job, or everyone around a place
- Texts the server sends often live in `config/config.templates.lua` and travel as a number
- Game colour codes, `<br>` and `<b>` from older scripts are understood. Everything else is shown as text
- Your own kinds with their colour, icon, title, time and sound, and hooks to change, hide, or add to everything that shows
- Hidden while the pause menu is open or a script asks for it, and other margins while the player drives
