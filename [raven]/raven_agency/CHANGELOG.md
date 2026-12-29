# Changelog

All notable changes to raven_agency. Versions follow [semantic versioning](https://semver.org).

## [1.2.0] - 2026-12-29

### Changed
- A deeper look for the window of an agency, its lists, menus and dialogs: two edges and light from the corners, round buttons, lit cards, bars in one plain color with round ends
- Nothing changes in the config, the exports or the messages to the page. Colors in `custom.css` keep working

## [1.1.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.1.0] - 2026-12-26

### Added
- Pay for all agencies, off at first: a share of the bills, a bonus for each case, a salary for the time on duty by rank, and a part of it that stays in the account. Every day, week or month, or when a leader presses the button
- A page for it in the window: this run and the last one, the pay of each member with everything it is made of, a bonus or a deduction with a reason, and the rules
- Rules a leader can change from the next run on, with limits in the config
- `work` in the config of an agency: the export of another resource that tells what its members did
- The right `pay`, the exports `getPay`, `payNow`, `addPay` and `setPayRules`, the event `raven_agency:paid`, and the hooks `WillPay` and `Paid`
- A filter for the pay in the history

### Changed
- A shift has a line of its own for each rank, so an hour is paid by the rank it was worked with. The table of 1.0.0 gets the column by itself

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
