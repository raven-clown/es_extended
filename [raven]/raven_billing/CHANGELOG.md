# Changelog

All notable changes to raven_billing. Versions follow [semantic versioning](https://semver.org).

## [1.1.0] - 2026-12-25

### Added
- Disputes: a player says once that a bill is wrong, and a leader of the agency who did not write it decides. It stays, costs less or is gone. What was paid too much goes back, also to a player who is away
- `/judgebill` for disputes that wait for staff
- Instalments for a large debt, the first one at once and the others by themselves
- `/billoffice`, a window for the leaders of an agency: disputes, debtors, income day by day and who writes how many bills
- Days with an overdue bill are counted while the player is in the game, for the list of debtors and for four penalties that are off by default: no vehicle, no trade in shops, a fee for each day, and a message to the agency when the player comes
- Exports `dispute`, `judge`, `plan` and `getPlan`, events `raven_billing:disputed` and `raven_billing:judged`, and the hooks `WillDispute`, `WillJudge`, `WillPlan`, `Disputed` and `Judged`
- `isBlocked` also answers `garage` and `shops`, and `getInfo` what is possible with disputes and instalments

### Changed
- The database gets new columns and a table on the first start
- With a config of 1.0.0 everything above stays off

## [1.0.0] - 2026-12-25

### Added
- Four kinds of bills: fines, invoices the player accepts first, bills of staff by command, and bills of other scripts
- A pad to write them, with the reasons, the prices and the limits of each agency and grade. Police, a medical service and a workshop come with it
- A window with everything a player owes and what is over: pay all of it, one bill or a part of one, from cash, the bank or a savings account
- When the time of a bill is over the money is taken by itself: when the player joins, when the time ends, shortly after they got money, and now and then. What `Config.Collect.keep` says always stays with them
- A slip in the corner says what was taken and what is left
- What was paid waits before the agency gets it, and a cancelled bill gives it back, also to a player who is away
- `/adminbill` and `/cancelbill` for staff, and cancelling for the right grade of an agency
- Somebody who owes money can not hide it in raven_vault 2.13.0 or raven_trunk 1.14.0, and a bank can ask the same way
- Exports `create`, `cancel`, `pay`, `accept`, `getDebt`, `getBills`, `getBill`, `getSources`, `getInfo`, `isBlocked` and `open`, events and hooks
- A phone can show new and cancelled bills itself, then the message of raven_billing is left out
