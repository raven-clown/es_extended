# Changelog

All notable changes to raven_billing. Versions follow [semantic versioning](https://semver.org).

## [1.3.0] - 2026-12-29

### Changed
- A deeper look for the bills, the pad, the office and the staff page: a window with two edges and light from its corners, round buttons and tabs, bars in one plain color. The pad stays paper
- The slip of a payment lets the game show through
- Nothing changes in the config, the exports or the messages to the page. Colors in `custom.css` keep working

## [1.2.4] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.2.3] - 2026-12-26

### Added
- The logs of paid bills, instalments and payments that were finished later have the numbers of the bills, so raven_logs shows them with the bill

## [1.2.2] - 2026-12-26

In a config you already changed:
- Copy `council` of `Config.Agencies` from `config/config.agencies.lua` when you use raven_council

### Added
- The agency `council`, which writes fines. The money goes to `job:council`, an account raven_banking has from 1.7.1 on

## [1.2.1] - 2026-12-25

### Fixed
- While a bill is disputed, whoever wrote it can not cancel, change or clear it. Somebody else decides, like the README says. Without an open dispute nothing changes for them
- Staff needs a loaded character to cancel a disputed bill or to decide about it with a command
- The message about cleared bills does not sound like all of them are gone when one had to stay

## [1.2.0] - 2026-12-25

### Added
- `/billadmin`, a window for staff: finds anybody by name, id, identifier or the number of a bill, also people who are away, and writes, changes, cancels and clears their bills. Every change needs a reason and keeps the name of who made it
- Who writes how many bills in all agencies, and how many of them were cancelled or lowered
- One player can pay the bill of another with the export `payFor`. When it is cancelled or gets cheaper the money goes back to who paid it
- `request` and `config.channels.lua`: a phone does what you allow there and nothing else
- `pay` and `payFor` take a reference. The same one again takes nothing and answers like the first time
- With raven_core 3.11.0 a player who owes something can not hand over or drop the cash that is needed for it, `guard.hand`
- Nobody pays bills of others with money that is needed for their own, `guard.others`
- Exports `change`, `clear`, `find` and `openStaff`, the event `raven_billing:changed` and the hooks `WillChange` and `Changed`
- `raven_billing:paid` names who paid the bill of somebody else

### Changed
- Whoever has to pay a disputed bill or paid something on it can not cancel it with `/cancelbill` either
- The tables of bills and payments get new columns on the first start
- With a config of 1.1.0 the window of staff and the channels stay off. `guard.hand` and `guard.others` are on until you turn them off
- `config.database.lua` and `config.framework.server.lua` of 1.1.0 do not fit any more, take the new ones

### Fixed
- A bill keeps the name and the reason of the last change when cancelling it fails because the agency does not have the money
- A long reason or note from a script is cut and not left out, also in alphabets like Thai
- After a payment that could not be written down nothing is taken until the bills of the player were read again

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
- Somebody who owes money can not hide it in raven_vault 2.14.0 or raven_trunk 1.14.0, and a bank can ask the same way
- Exports `create`, `cancel`, `pay`, `accept`, `getDebt`, `getBills`, `getBill`, `getSources`, `getInfo`, `isBlocked` and `open`, events and hooks
- A phone can show new and cancelled bills itself, then the message of raven_billing is left out
