# Changelog

All notable changes to raven_ambulance. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-25

### Added
- Being down is decided by the server from the health it reads itself. It sets `isDead` of the player and keeps the time, also over leaving, joining again and a restart
- A small panel at the bottom of the screen with a heartbeat line, the time until getting up, how many medics are on duty, how far the next one is, and buttons for calling a medic, calling the own gang, moving a stuck body and giving up
- Two more panels for events, a ring and one for team fights. Another script brings its own buttons, places, lives and waiting times with `setMode`
- The time depends on how many medics are on duty, and gets shorter when they go off duty
- A menu for medics: identity card, bringing back one or everybody around, health, a saline drip, writing a bill, carrying, and laying bodies down in front
- Fees go out as bills of raven_billing for the account of the ambulance, or are taken in cash without it. A fee is written down first and never charged twice
- Every case is written down: who, where, how long, who helped, and what became of the fee
- Places where players treat themself while no medic is there, off at first
- Exports, events and hooks on both sides, and logs in the category `ambulance`
