# Changelog

All notable changes to raven_billing. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-24

### Added
- Four kinds of bills: fines, invoices the player accepts first, bills of staff by command, and bills of other scripts
- A pad to write them, with the reasons, the prices and the limits of each agency and grade. Police, a medical service and a workshop come with it
- A window with everything a player owes and what is over: pay all of it, one bill or a part of one, from cash, the bank or a savings account
- When the time of a bill is over the money is taken by itself: when the player joins, when the time ends, shortly after they got money, and now and then. What `Config.Collect.keep` says always stays with them
- A slip in the corner says what was taken and what is left
- What was paid waits before the agency gets it, and a cancelled bill gives it back, also to a player who is away
- `/adminbill` and `/cancelbill` for staff, and cancelling for the right grade of an agency
- Questions for a vault, a trunk and a bank: somebody who owes money can not hide it there
- Exports `create`, `cancel`, `pay`, `accept`, `getDebt`, `getBills`, `isBlocked` and `open`, events and hooks
