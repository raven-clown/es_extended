# Changelog

All notable changes to raven_voice. Versions follow [semantic versioning](https://semver.org).

## [1.1.0] - 2026-12-30

### Added
- The hook `ChannelText` in `config.functions.client.lua` says how a radio channel is written on the plate. A room of raven_radiolist shows its frequency. Without the hook the plate shows the number as before

## [1.0.0] - 2026-12-29

### Added
- Takes the place of pma-voice 7.0.1: its exports, events, states and convars answer as before, and both running at once is told in the console
- The server can be the only one that puts players on a radio channel or in a call
- A key to turn the own microphone off
- Volumes for the radio, calls and the clicks, each on its own, kept on the computer of the player
- Clicks made by the page, with their pitch and length in the config
- A small plate with the range, the channel, the call and the microphone, which stays away while raven_hud shows the range
- `/muteply` keeps its time over a restart and when the player leaves and comes back, and players stay on their channels
- Hooks before and after every change, limits for what a game may ask, and a switch for every part

### Changed
- More than 2,048 players can talk, and the voice channel of a player who leaves always goes back
- A channel sends who came and who left instead of one message for each pair of players
- The voice server hears of players near by only when something changed
- The key for the range is `Z`
- A range a script set, a radio turned off and a voice state hold after the connection to the voice server was lost
