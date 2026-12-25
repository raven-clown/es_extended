# Changelog

All notable changes to raven_agency. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-26

### Added
- Agencies out of the jobs of the framework, each with its own points, rights, account and number of members
- Points where members come on duty and leave it, and a button for it in the window
- Hours on duty counted by the server. They are written down while a shift runs, so a crash loses a minute, and a character that changes, leaves or joins again never has a second twice
- Time without moving does not count, and can end the shift
- Items for the time on duty, off at first
- A window with an overview, the members and the history of 90 days. Each rank sees what its rights allow
- Invitations the other person answers on a card with two keys
- Changing the rank and throwing out with a reason, also for members who are away, and leaving
- The account of the agency and a button that opens raven_banking, the numbers of raven_phone
- Exports, events and hooks on both sides, and logs in the category `agency`
