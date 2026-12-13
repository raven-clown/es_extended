# Changelog

All notable changes to raven_admin. Versions follow [semantic versioning](https://semver.org).

## [Unreleased]

- When raven_weather is started, the World tab, `setWeather`, `setTime` and `getWorld` go through raven_weather's exports and raven_admin stops syncing weather and time itself; it takes over again if raven_weather stops

## [1.0.1] - 2026-12-13

### Fixed
- A ban on a staff member no longer stops working when the person who gave it is removed or demoted. The banner's rank is stored on the ban (`by_rank`, added to existing tables on start) and checked instead of their current role. Lifting a ban compares against the same stored rank
- A player who connects while the database is not ready, or while the ban check fails, is checked again after joining and dropped if banned, instead of staying in unchecked

## [1.0.0] - 2026-12-13

### Added
- Staff roles with a rank and permissions, managed from the panel. The first owner comes from an ACE
- `Config.StaffGroups`: admin groups held without a matching role are reset to `user`
- Bans that hold every identifier and hardware ID of the account, checked on connect. A returning player caught by an old identifier is added to the same ban. Hardware IDs block the machine without linking the new account
- Temporary and permanent bans, offline bans and lifting a ban with a reason, with one-click reasons and lengths
- Player search online and offline by name, character, server id, license, Steam, Discord, FiveM id, plate or ban number
- Player profile with Steam or Discord picture, identifiers, hardware ID count, characters, play time, money, job, items and weapons with pictures, vehicles, warnings, notes and bans
- Player actions: go to, bring, send back, watch, freeze, heal, revive, kill, set job, screenshot, warn, note, kick, ban
- Cart giving of items, weapons, money and permanent or timed vehicles to one player, picked players, everyone within a radius or everyone online, with hold to confirm
- Group actions on picked players, a radius or everyone: bring, send back, heal, revive, freeze, unfreeze, move dimension
- Moving a player to another dimension, with the dimension shown on the profile
- Vault and trunk contents for online and offline players, with put in, take out and set to an exact amount
- Money, job, items, weapons (give with ammo, set ammo, take away) and the saved spot of characters that are not in game, written under es_extended's character hold so a login cannot load over them
- Giving to players who are not online, and giving into each player's personal vault
- Removing one item or weapon from every player online and offline, every vault and every trunk, with a count before the hold (`purge` permission)
- Returning picked or lost vehicles to the garage, deleting vehicles, and returning every lost vehicle on the server after a restart
- Themed tooltips, and no movement on click anywhere in the panel
- Self tools: noclip with its own key, god mode, invisible, super jump, fast run, fast swim, endless stamina, names over heads, with anticheat exemptions
- Teleport to marker, copy coordinates, vehicle spawn, repair, tune, clean and delete (hold to delete)
- Announcements, heal everyone, revive everyone
- Weather and time control with blending, frozen time and blackout, kept across restarts
- Panel in the raven_inventory and raven_garage style, with bundled fonts and themed dropdowns
- Every action logged to raven_logs under `admin`
