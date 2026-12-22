# Changelog

All notable changes to raven_notify. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-22

### Added
- Messages with a kind, title, text, icon and time in eight positions, sent from the client or the server
- Messages with an id that can be changed or removed later, and messages that stay until they are removed. They close by themselves when the resource that showed them stops
- Items the player gets and loses with picture, name and amount. The same item again adds up
- The same message again adds to a counter instead of filling the screen, and messages over the limit wait for room or replace the oldest
- Texts the server sends often live in `config/config.templates.lua` and travel as a number
- Game colour codes, `<br>` and `<b>` from older scripts are understood. Everything else is shown as text
- Your own kinds with their colour, icon, title, time and sound, and hooks to change, hide, or add to every message
- Hidden while the pause menu is open or a script asks for it, with the time standing still
