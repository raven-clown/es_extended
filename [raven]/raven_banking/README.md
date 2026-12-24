# raven_banking

The bank of a server on raven_core: a main account for every player, savings accounts with their own number, accounts for couples, families, friends and jobs, ATMs and branches, transfers to players who are not here, and a history of all of it.

## Features

- The `bank` account of the framework is the main account. Pay, fines and every script that uses it work as before, and what they do shows up in its history
- More accounts for every player, with a number, a name and a color. You set the kinds, what they cost and how many a player can have
- Shared accounts: for two who own it together, for a family, or for friends. Every member has rights and limits of their own, and an end if you want one
- Accounts of a job. What somebody may do comes from their grade, the boss can change it in the game, and whoever is fired is out at once
- Deposit, withdraw and transfer, with limits for once and for a day, and fees, for each kind of place or a single one
- An ATM to use with the mouse or the number keys, and a branch with the accounts, the history and everything else in one window
- Transfers by account number, by the server id of a player, to players close by, or to the last ones. Before the money leaves, the player reads whose account it is
- Transfers to somebody who is not here. They get it when they come back
- The ATMs of the map work from the start. `/bankscan` adds the ones of your own maps
- Branches with opening hours, jobs, requirements, props, peds, markers and blips
- The history says when, where, who and what for, and a graph shows the balance of the last 30 days with what came in and went out
- Accounts can be frozen by staff or by jobs you choose: money comes in, nothing goes out
- Every one of these can be turned off, for the whole server, for a kind of place or for a single one
- Exports for other scripts, hooks for your own rules, and logs with every account number

Cards with a PIN and payments on a schedule are not part of this version. There is no billing and no robbery in it either.

## Money does not get lost

- A transfer is written down before the money moves. After a crash the bank goes on where it stopped: the money arrives or goes back, once
- Every row of the history has the balance after it. Once a day all balances are compared with their history, and a difference is an error in the console
- Two moves of one account wait for each other, so pressing twice or from two places does not spend money twice
- The server checks the distance, the rights, the amount and the limits every time, from the database. The window only sends which account and how much

One setting belongs to the database, not to this resource. With `innodb_flush_log_at_trx_commit = 1`, the default of MySQL and MariaDB, a power cut loses nothing either. With `0` or `2` the last second can be gone.

## Requirements

- raven_core 3.8.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.11.0 or newer
- oxmysql
- Optional: [raven_notify](../raven_notify/README.md) for the text at an ATM, [raven_logs](../raven_logs/README.md) for searching in the logs

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_banking
```

The tables are made on the first start, or run `sql/raven_banking.sql` yourself. Stop another bank script first, two of them at one ATM get in each other's way.

Every player gets the number of their main account the first time they join. Money they have in the bank stays where it is.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Key, currency, format of a number, history, recipients, logs |
| `config.features.lua` | What is on and what is off |
| `config.accounts.lua` | Kinds of accounts, their price and colors, who shares them, jobs |
| `config.rights.lua` | Sets of rights, invitations, who can freeze |
| `config.channels.lua` | What an ATM and a branch can do, limits and fees |
| `config.places.lua` | Where they are, opening hours, jobs, props and peds |
| `config.atms.lua` | The ATMs of the game map |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework |
| `functions/` | Hooks, notifications, and how the framework is asked for players and money |

A place names a channel and can change single fields of it:

```lua
{
    name = "vinewood",
    channel = "branch",
    label = "Vinewood branch",
    points = vector3(236.5, 217.5, 106.3),
    hours = { from = "08:00", to = "20:00" },
    withdraw = { most = 20000, fee = { flat = 50 } },
},
```

What is wrong in the config is left out and named in the console at the start. An action with a mistake in its limit is turned off, it never runs without the limit.

`html/custom.css` is loaded last, for your own colors and sizes.

### Turning things off

`config.features.lua` has a switch for typing a number, players close by, the last recipients, server ids, shared accounts, job accounts, freezing and notices. What is off has no button, and the server refuses it. A channel or a place can turn off more for itself:

```lua
{ name = "atm", channel = "atm", features = { playerId = false } },
```

Turning off shared or job accounts deletes nothing. The accounts and their members are back when it is on again.

### Shared accounts

A kind with `share` can have members. The ones that come with it are `couple`, `family` and `shared`, change them or add your own. The owner invites somebody and picks what they may do:

| Right | |
| --- | --- |
| `see` | Reads the balance |
| `history` | Reads what everybody did. Without it only their own rows |
| `deposit`, `withdraw`, `transfer` | |
| `people` | Invites, changes and removes members. Only the owner can give it |
| `settings` | Name, color and the notice |

Nobody can give more than they have, not a right and not a limit. `Config.RightSets` has the sets on the buttons. With `equal = true` two people own it together: both can do everything, and closing it can need both and give each of them half.

### Accounts of a job

`jobs` in the kind `agency` says which job has an account and what its grades may do. The first account is made at the start. Whoever has `people` can open more, invite others and change what the lower grades may do, up to `give`. That one right only comes from the config, so nobody gives themselves the account in the game. With `duty = true` money only leaves while they are on duty.

### Freezing an account

```
add_ace group.admin command.bankfreeze allow
add_ace group.admin command.bankunfreeze allow
```

`/bankfreeze 110-0-33211-3 Tax debt` or `/bankfreeze 12 Tax debt` for the main account of the player with the id 12, and `/bankunfreeze` with the same number. Jobs that can do it too are in `Config.Freeze`. Fines and what other scripts take still work.

### ATMs of an added map

The server does not see the props of a map, so it only accepts ATMs it knows. Give yourself the right in the server.cfg, walk to the ATMs and use the command:

```
add_ace group.admin command.bankscan allow
```

Every ATM prop close by that is new is saved, and everybody can use it at once. With `Config.Strict = false` every ATM prop works without that, see the comment in `config.general.lua`.

## Exports

On the server. An account is its number, `"main:" .. identifier` for a main account, or `"job:police"` for the first account of a job. A player is a player id or an identifier.

```lua
local ok, why = exports.raven_banking:add(number, 500, { note = "Refund", ref = "order-1042" })
```

| Export | What it does |
| --- | --- |
| `getAccounts(player)` | The accounts of a player: `{ id, number, kind, owner, name, balance }` |
| `getAccount(account)` | One of them |
| `getBalance(account)` | What is in it, `nil` for the main account of somebody who is not here |
| `add(account, amount, options)` | Puts money in. The owner of a main account who is not here gets it later |
| `remove(account, amount, options)` | Takes money out. A main account only while its owner is here |
| `transfer(from, to, amount, options)` | From one to the other, without fee and limit |
| `create(player, kind, options)` | Opens an account without its price. `options` is `{ name, color }` |
| `close(account)` | Closes an empty one |
| `can(player, account, right)` | Whether a player may do that right now, and what they can take out at once and a day |
| `setMember(account, player, options)` | Adds a member or changes them, `options` is `{ set, rights, once, day, days }` |
| `removeMember(account, player)` | Takes them out |
| `freeze(account, reason)` | Nothing leaves it through the bank any more, `false` as the reason ends that |
| `getHistory(account, options)` | The newest rows, `options` is `{ count, before }` |
| `open(playerId, channel)` | Opens the window anywhere, for a ped or menu of your own |

What moves money answers `true` and the number of the payment, or `false` and why:

- a key of `config.locale.lua`, such as `no_money`, `bad_number` or `database`
- `offline`, the owner of the main account is not here
- `ref_used`, the same `ref` was already used for something else

A third `true` says that the money left, and the bank is still working on the rest.

With a `ref` the same call can come twice, after a restart for example, and counts once. Every resource has its own, and they are kept for 30 days.

Calls that move money wait for the database, so use them in a thread or an event.

On the client:

| Export | What it does |
| --- | --- |
| `open()` | Uses the ATM or counter the player stands at |
| `close()` | Closes the window |
| `isOpen()` | Whether it is open |
| `block(state)` | Keeps it closed until you give it free or your resource stops |

## Hooks

`config/functions/config.functions.server.lua` has the rules that hold: `WillOpen`, `WillMove`, `WillCreate`, `WillClose` and `WillInvite` can say no with a reason, `Fee` changes what it costs, `CanBeSeen` hides somebody from the list of players close by. `Opened`, `Closed`, `Moved`, `Created`, `Joined` and `ClosedAccount` run afterwards.

`config/functions/config.functions.client.lua` has the notification, the text at an ATM, and `Opened` and `Closed` for an animation.

## Logs

Deposits, withdrawals, transfers, opened, closed and frozen accounts and changes of members go to raven_logs under `banking`, or to the Discord logs of the core. Each kind can be turned off in `Config.Logs`. For Discord, set `raven_logs_banking` in the server.cfg.

The console shows cheats, payments that went on after a crash, and balances that are wrong.

## Building the window

`html` is built already. To change it:

```
cd web
npm install
npm run build
```
