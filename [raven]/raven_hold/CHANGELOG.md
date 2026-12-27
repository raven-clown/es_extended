# Changelog

All notable changes to raven_hold. Versions follow [semantic versioning](https://semver.org).

## [1.1.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.1.0] - 2026-12-26

A config folder from before works as it is, only raven_police can not walk anybody along then. To have it, copy the pose `escort` from `config.poses.lua`, the text `not_cuffed` from `config.locale.lua` and the hook `IsCuffed` from `config/functions/config.functions.server.lua`.

### Added
- The pose `escort` walks somebody in handcuffs along. raven_police uses it, players do not see it in their list
- `cuffed = true` for a pose: only for somebody in handcuffs, over as soon as they come off, and only the export of the server begins it
- `carried.walk` for a pose: another animation while the carrier moves

### Changed
- The hook `IsCuffed` asks raven_police when it runs

## [1.0.0] - 2026-12-25

### Added
- Four poses: carrying a body, in the arms, piggyback and over the shoulder. More of them, and other places and animations, through `config/config.poses.lua`
- A list of poses on a key, `/carry` with the name of a pose, and a command for the nearest body
- A living player is asked and accepts or refuses with a key. Jobs of the config on duty need no answer
- Bodies can be taken over from who carries them, with a pause in between
- A body stays with its carrier in a vehicle, every other pose ends there
- Who is carried comes along when their carrier is teleported or gets into another dimension
- It ends by itself when one of them dies, wakes up or leaves, when they are too far apart, in cuffs and in places of the config
- An old body can cost its carrier health, off by default
- The server reads distance, death, job, duty, vehicle and dimension by itself, before the question and again with the answer
- The anti-cheat of the core leaves the movement of a carried player alone, only for as long as it lasts
- Every part has a switch in `Config.Features`
- Exports `carry`, `release`, `isCarrying`, `isCarried` and `getCarried` on both sides, hooks `WillCarry`, `Carried` and `Released`
- Export `forbid`: another resource keeps a player out of carrying for as long as it wants, for a match or an event
- Logs for who carried whom
