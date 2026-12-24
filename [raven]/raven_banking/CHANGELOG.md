# Changelog

All notable changes to raven_banking. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-24

### Added
- The `bank` account of the framework as the main account, with a number for every player
- Kinds of further accounts with a price, a limit, jobs and requirements, each with a name and a color
- Deposit, withdraw and transfer, with limits for once and for a day, and fees, by channel or place
- Transfers by number, to players close by and to the last ones, also to somebody who is not here
- Payments that go on after a crash or a restart, once
- A window for the ATM and one for the branch
- A history with the balance after every row, the place, the person and a note, also for what other scripts do to the main account
- A graph of the balance over the last 30 days, with what came in and went out on each day
- The ATMs of the game map, eight branches, and `/bankscan` for added maps
- Places with opening hours, jobs, requirements, dimensions, props, peds, markers and blips
- Exports for accounts, balances, payments and history, with `ref` for calls that may come twice
- Hooks before and after every action, and for the fee
- Logs, and a daily comparison of every balance with its history
