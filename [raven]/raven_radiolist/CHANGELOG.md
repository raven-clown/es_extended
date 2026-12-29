# Changelog

All notable changes to raven_radiolist. Versions follow [semantic versioning](https://semver.org).

## [1.2.0] - 2026-12-29

Your `config.look.lua` stays as it is. For the lighter panel of this version set `opacity = 0.62`, `radius = 16` and `muted = "#b2b8c7"`.

### Changed
- New look for the radio and the list: two edges, light from a corner, round buttons to change the channel, and whoever talks is lit
- The number on the channel and the choices in the radio are pills
- A new config starts with `opacity = 0.62`, `radius = 16` and a lighter `muted`
- `muted` colors the count of players and the key caps, `text` the number of the channel and the button to leave

### Fixed
- Everything in the color of the accent follows `accent` of the config, however the color is written

## [1.1.2] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.1.1] - 2026-12-26

### Fixed
- The voice resource is not asked for every channel at the start while it is not running

## [1.1.0] - 2026-12-25

### Changed
- The channels 900 to 949 are private in `config/config.channels.lua`, raven_gangsystem 1.5.0 gives one to every gang. Take the line out when you have no gangs. In a config you already changed copy it over

### Fixed
- `allowChannel` with `false` also takes a player off when the same script put them on the channel with `setChannel`

## [1.0.0] - 2026-12-24

### Added
- A radio for pma-voice: open it with a key, type the channel, press Enter. `/radio 5` does the same without it
- Buttons for the named channels a player may use, the last channel is remembered
- Channels for jobs, grades and groups, checked by the server. Another job takes a player off the channel
- Optional item for the radio
- A list of who is on the channel, with the job, the server id and who talks: everyone, only who talks, or hidden
- The name in the game or the name on Steam
- Place, size, colors, rows and columns in the config
- Rules for players nobody sees in the list, for players without a list and for channels without one
- Exports to put a player on a channel and to let them use a restricted one
- Logs for who joins and leaves a channel
