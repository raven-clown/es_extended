# Changelog

All notable changes to raven_banking. Versions follow [semantic versioning](https://semver.org).

## [1.8.0] - 2026-12-29

### Changed
- A deeper look for the branch, the ATM, the sign and the staff page: a window with two edges and light from its corners, round buttons, keys and tabs
- An account card glows at its rim in the color its owner picked, and the bar of a savings goal is one plain color
- Nothing changes in the config, the exports or the messages to the page. Colors in `custom.css` keep working

## [1.7.4] - 2026-12-27

### Changed
- The example of a sign is called `sign_mechanic`

## [1.7.3] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.7.2] - 2026-12-26

In a config you already changed:
- Copy `Config.FrameworkTrace` from `config/functions/config.framework.server.lua`

### Added
- The money history of raven_logs shows which account the money of a player went into or came out of. `Config.Trace = false` leaves it out. Fees are told on their own, and so is what a script puts into an account that is not a main account
- The log of a transfer names the account and the owner on the other side, and a change of members the player it was about

## [1.7.1] - 2026-12-26

In a config you already changed:
- Copy `council` of `agency.jobs` from `config/config.accounts.lua` when you use raven_council

### Added
- An account for the job `council`. Its limits are the ones of the ambulance

## [1.7.0] - 2026-12-25

### Added
- `gang`: an account for every gang of raven_gangsystem. Who sees it, puts money in, takes money out, pays bills from it and sets it up is chosen for each rank in the gang, and the bank asks again every time. Limits for each rank and the types of gangs are in `config.accounts.lua`
- A gang that is gone for good: what is left goes to its last leader, to an account you name, or stays. While it can still come back the money waits for it
- Export `payBill` takes the money for a bill out of an account a player may pay from, once for each `ref`. `getAccounts` for a phone says with `bill` which ones these are, and `can` knows the right `"bill"`
- `config/functions/config.gangs.server.lua` for another gang script
- `"gang:12"` as an account in every export

### Changed
- Use of a place from far away is reported to the anti-cheat of raven_core 3.11.0 as `bankingFar`, once a minute for each player. It only logs it, unless its `Actions` say something else. With an older core the line in the console stays
- The switch `gang` is off until you turn it on, so an update changes nothing
- The hook `WillMove` also gets the action `"bill"`, and asks raven_billing while it runs whether somebody with open bills may send money out of their main account or their savings to others. Transfers that repeat out of savings to somebody else wait for the player while raven_billing runs, with the new hook `WaitsForOwner`. If you keep your old `config.functions.server.lua`, copy both over
- An old `config.accounts.lua` has no kind for gangs. Copy `gang` over before you turn the switch on

### Fixed
- A transfer that repeats could go out twice for one date, when the database failed right after it and the player then stayed away for more than a month
- Transfers that repeat start a minute after the bank, so other resources can have a say in the ones that are due at a start
- The last account in the list stayed faded after choosing it when there were many
- The overview showed $0 for a moment while the numbers of an account were on their way

## [1.6.0] - 2026-12-25

### Added
- `confirm`: a transfer or an envelope from $50,000 on only leaves after the button was held, or after the PIN of the account was typed. The amount, the way and the seconds are in the config
- `favorites`: players pin who they pay often and give them a nickname. Pinned people are at the top of the list
- `goal`: an amount to save for, with a bar on the card of the account
- `privacy`: players choose who may ask them for money and who may send them an envelope. It shows while raven_phone runs
- `slipItem`: receipts as items, printed at an ATM or a branch. Off until you turn it on, and the item has to be added first
- Exports `getFavorites`, `setFavorite`, `setGoal`, `getPrivacy`, `setPrivacy` and `accepts`. `getAccounts` has `goal`, and `pay`, `makeEnvelope` and `addSchedule` take `confirm`
- Hook `WillPrint`

### Changed
- `confirm`, `favorites`, `goal` and `privacy` are on. With `confirm = false` large transfers leave with one click as before. For the channel `phone` it is off until the phone can ask
- Scripts of yours that call `pay`, `makeEnvelope` or `addSchedule` with another channel than `phone` get `false, "confirm"` from $50,000 on. Answer it, or set `features = { confirm = false }` in that channel. If you keep your old `config.channels.lua`, do the same for `phone`
- New tables and columns are made on the first start

### Fixed
- The reference of a transfer that waits for a second person can not be used for another payment any more

## [1.5.0] - 2026-12-24

### Added
- `salary`: the salaries of jobs that have an account come out of that account. How much and how often stays in raven_core, jobs without an account are paid as before. Every salary is in the history of the account and paid once, also after a crash or while the database does not answer
- `short` says what happens when the account has too little money or is frozen, or while the bank is stopped: paid as before, paid as far as the money goes, or not paid. `jobs` limits it to some jobs

### Changed
- The switch is off until you turn it on, so an update changes nothing. It needs raven_core 3.9.0, with an older one salaries stay as they are and the console says so

## [1.4.0] - 2026-12-24

### Added
- `admin`: `/bankadmin` opens a window for staff with the ace `command.bankadmin`. It finds any account by its number or a part of it, by the name, the ID or the identifier of the owner, by the name of the account or by a job, and shows every frozen one before you type
- For each account it shows the balance, also of a player who is away, the owner, the members or grades and what they may do, the money of the last days, the whole history and the events
- Freezing and unfreezing from there. Freezing needs a reason, the owner reads it
- `freeze = false` in the switch only lets staff look, `looks` and `most` are for the logs and the length of a list
- Every look into an account and every freeze is in the logs with who did it
- Exports `openAdmin` and `findAccounts`

### Changed
- The switch `admin` is off until you turn it on, so an update changes nothing. A group that has the ace `command` for everything gets the window as soon as it is on

## [1.3.0] - 2026-12-24

### Added
- `/bankplace` places an ATM in the game and `/bankplace remove` takes it away. Everybody sees it at once and it is there after a restart
- `card`: an ATM opens only for a player who carries a card
- `pin`: a PIN for an account, asked by every ATM and set at a branch
- `approve`: a large withdrawal or transfer from the account of a job waits until a second person confirms it
- `payAll`: whoever manages the account of a job pays everybody of that job at once
- `schedule`: transfers that repeat every day, week or month
- Exports `getApprovals`, `answerApproval`, `addSchedule`, `stopSchedule` and `getSchedules`

### Changed
- The five switches are off until you turn them on, so an update changes nothing for your players
- New tables for approvals, payrolls and schedules, and new columns for PINs and placed ATMs. They are made on the first start

## [1.2.0] - 2026-12-24

### Added
- Payments for a phone or a script of yours: exports `getInfo`, `getRecent`, `lookup` and `pay`, with the rights, the limits and the fee of the channel `phone`
- The event `raven_banking:changed` for every change of an account. A script that shows the message itself keeps the bank from showing its own
- Signs to pay at in front of a shop, with an amount of their own if you want one. Everybody at work there hears a payment, and a phone can scan them with `getSign`
- A receipt for every row of the history, in the window and with `getSlip`
- Envelopes with money for several people: `makeEnvelope`, `openEnvelope` and `getEnvelope`. What nobody took comes back
- Channels `phone` and `sign`, and the switches `slip`, `signs` and `envelope`

### Changed
- `getAccounts` can list shared and job accounts for a channel, and `getHistory` can answer for a player with their rights
- A payment that comes again with its `ref` has to be the same one, with the same amount and accounts
- The tables `raven_banking_envelopes` and `raven_banking_parts` are made on the first start

### Fixed
- Money that waited for a player stayed away until they joined again when the database did not answer while they came
- After an error of the database the same `ref` could say that a payment was made although no money had left

## [1.1.0] - 2026-12-24

### Added
- Accounts with members: one for two who own it together, one for a family and one for friends. Members have rights, limits for once and for a day, and an end
- Accounts of jobs, with rights and limits by grade that the boss can change in the game
- Invitations, leaving, giving an account to somebody else, and closing an account of two with both of them
- A list of the members with what they paid in and took out, and a list of what happened to the account
- Transfers and invitations by the server id of a player
- Freezing accounts with `/bankfreeze` and `/bankunfreeze`, for staff and for jobs
- A notice when a large amount left a shared account
- `config.features.lua` with a switch for each of these, for the server, a channel or a place
- `config.rights.lua` with the sets of rights
- Exports `can`, `setMember`, `removeMember` and `freeze`, and `"job:police"` as an account
- Hooks `WillInvite` and `Joined`

### Changed
- Accounts, rights and limits are read from the database for every request
- Tables of 1.0.0 get their new columns on the first start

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
