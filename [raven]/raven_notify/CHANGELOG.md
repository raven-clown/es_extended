# Changelog

All notable changes to raven_notify. Versions follow [semantic versioning](https://semver.org).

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
