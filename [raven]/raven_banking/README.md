<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_banking</h1>
<p align="center">Accounts, shared money, transfers, ATMs and a history of all of it.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/banking.webp" width="860" alt="The window of a branch"></p>
<p align="center">
  <img src="../../docs/media/ui/banking-atm.webp" width="380" alt="An ATM">
</p>
<p align="center"><sub>The window of a branch, an ATM. The names and numbers are samples.</sub></p>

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
- Payments from a phone or a script of yours, with the rights, the limits and the fee of the bank
- Signs to pay at in front of a shop. The money goes to the account of the job, and everybody at work there hears it
- A receipt for every row of the history
- Envelopes with money for several people, in even or random parts. What nobody took comes back
- Staff place ATMs in the game with `/bankplace`, no file to edit
- A large transfer only leaves after the button was held, or after the PIN was typed
- Players pin who they pay often, with a nickname only they see
- A savings goal for an account, with a bar on its card
- Players choose who may ask them for money and who may send them an envelope
- If you want them: receipts as items, a card to use an ATM, a PIN for an account, a second person who confirms large amounts of a job, paying everybody of a job at once, transfers that repeat, an account for every gang, and a window for staff to find any account, look into it and freeze it
- Every one of these can be turned off, for the whole server, for a kind of place or for a single one
- Exports for other scripts, hooks for your own rules, and logs with every account number

There is no billing and no robbery in it.

## Money does not get lost

- A transfer is written down before the money moves. After a crash the bank goes on where it stopped: the money arrives or goes back, once
- Every row of the history has the balance after it. Once a day all balances are compared with their history, and a difference is an error in the console
- Two moves of one account wait for each other, so pressing twice or from two places does not spend money twice
- The server checks the distance, the rights, the amount and the limits every time, from the database. The window only sends which account and how much

One setting belongs to the database, not to this resource. With `innodb_flush_log_at_trx_commit = 1`, the default of MySQL and MariaDB, a power cut loses nothing either. With `0` or `2` the last second can be gone.

## Requirements

- raven_core 3.8.0 or newer, 3.9.0 for salaries from the account of a job, 3.11.0 so that its anti-cheat hears about use from far away, as `bankingFar`
- [raven_lib](../../[core]/raven_lib/README.md) 1.11.0 or newer
- oxmysql
- Optional: [raven_notify](../raven_notify/README.md) for the text at an ATM, [raven_logs](../raven_logs/README.md) for searching in the logs, [raven_gangsystem](../raven_gangsystem/README.md) for the accounts of gangs, [raven_billing](../raven_billing/README.md) for bills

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
| `config.channels.lua` | What an ATM, a branch, a sign and a phone can do, limits and fees |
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

`config.features.lua` has a switch for typing a number, players close by, the last recipients, server ids, shared accounts, job accounts, freezing, notices, receipts, signs, envelopes, asking before a large transfer, pinned people, savings goals and who may write to whom. What is off has no button, and the server refuses it. A channel or a place can turn off more for itself:

```lua
{ name = "atm", channel = "atm", features = { playerId = false } },
```

Turning off the accounts of friends, jobs or gangs deletes nothing. The accounts and their members are back when it is on again. The same goes for pinned people and goals.

### Before a large transfer

With `confirm` a transfer, an envelope or a transfer that repeats from $50,000 on only leaves after the button was held for a moment. The server checks how long, not the window. Between the accounts of one player it does not ask, unless you set `own = true`.

```lua
confirm = { from = 100000, with = "pin" },
```

With `"pin"` the player types the PIN of the account. That needs the switch `pin` below, and an account without a PIN is held instead. Wrong ones count like at an ATM. It is off for the channel `phone` until your phone can ask, see [For a phone](#for-a-phone).

### Pinned people, goals and who may write

- `favorites`: the pin next to a name keeps that person at the top of the list. `most` is how many one player can have
- `goal`: whoever may change the settings of an account sets an amount, and the card shows how far it is. Every kind has it but the main account, `kinds = { "personal" }` limits it. It holds no money back
- `privacy`: in the settings of the main account a player picks everybody, the people they know, or nobody, once for being asked for money and once for envelopes. They know somebody they paid before, pinned, or share an account with. The bank itself asks nobody for money, so the choice only shows while `needs` runs, which is raven_phone. For another phone write its name there

### Things that start turned off

These nine are `false` until you want them. `true` takes the defaults, a table changes them, and every option is explained in `config.features.lua`.

| Switch | What it does |
| --- | --- |
| `card` | An ATM opens only for a player who carries a card. It is an item of your server, `bank_card` by default, so add it and sell it in a shop first. The bank hands none out |
| `pin` | An ATM asks for the PIN of an account before it shows anything. The PIN is set at a branch. After 3 wrong tries every ATM is closed for that account for 15 minutes, a new PIN at a branch opens it again. Keep `digits` the same at every place, after a change everybody sets a new PIN. The database only has a hash of it |
| `approve` | A large withdrawal or transfer from the account of a job waits for a second person. The money stays in the account until they confirm it at a branch. Nobody confirms their own or more than they could take out themselves, and after 24 hours it is over. An account it holds for can not be closed with that much in it, and a bill of that size can not be paid from it. Accounts of gangs have limits for each rank instead |
| `payAll` | Whoever manages the account of a job pays everybody of that job at once: who is on duty, who is on the server, or all of them. After a crash it goes on where it stopped, and nobody is paid twice. It counts as a transfer for every limit, but costs no fee. Who left the job in the meantime gets nothing |
| `schedule` | A transfer that repeats every day, week or month. The first one goes out right away. Dates that went by while the server was off are paid once, and after 3 dates in a row without a payment it stops |
| `admin` | The window of staff, for whoever has the ace. See below |
| `salary` | The salaries of a job with an account come out of that account. See below |
| `slipItem` | A button on every receipt at an ATM or a branch prints it as an item, `bank_slip` by default. Add it to your items first. Using it opens the receipts a player carries, the newest first. Handing the item to somebody hands over the newest receipt. After 14 days nothing can be read any more, and `most` is how many the bank remembers for one player |
| `gang` | Every gang of raven_gangsystem gets an account. See [Accounts of a gang](#accounts-of-a-gang) |

```lua
card = true,
pin = { digits = 6, must = true },
approve = { from = 100000, shared = true },
```

### Salaries

raven_core makes the money of every salary from nothing. With `salary` the police are paid by the police: the money leaves the account of the job, the first one when it has several, and shows in its history. The amount, the time and the bonuses stay in `config/server/paycheck.lua` of raven_core, and so do items. A job without an account in `config.accounts.lua` is paid as before.

```lua
salary = { short = "part", jobs = { "police", "ambulance" } },
```

`short` is for an account with too little money, a frozen one, and while the bank is stopped:

| | Too little money | Frozen | Bank stopped |
| --- | --- | --- | --- |
| `"core"` | Paid in full as before, not from the account | The same | Paid as before |
| `"part"` | The player gets what is left | Nothing | Nothing |
| `"none"` | Nothing | Nothing | Nothing |

What was not paid is not owed later. When the database does not answer nobody loses anything, every salary is written down with the player and tried again after a few minutes. When you turn the switch off, or take a job out of `jobs`, the ones that were begun are still paid, in full and not from the account. One that waited for more than 29 days, because the player was away, can not be looked up any more. It is not paid and the console says so. Limits and a second person are for what players do, a salary asks neither.

raven_core only knows that the bank is stopped when the bank ran before. If it can not start at all after a start of the server, salaries are paid as before.

Put enough money into the accounts before you turn it on with `"part"` or `"none"`, a new account is empty.

### Signs to pay at

A place with `pays` is a sign. Players pay with the key, or scan it with a phone from a few meters away. With `amount` it takes only that amount, without it the player types one:

```lua
{
    name = "carwash",
    channel = "sign",
    label = "Car wash",
    pays = "job:mechanic",
    amount = 250,
    points = vector3(26.5, -1392.0, 29.4),
},
```

The config has one more as an example, with `enable = false`. How far a phone reaches and who hears a payment is in `Config.Features.signs`.

### Phones

The channel `phone` has the limits and the fee for everything that comes through the exports, and `transfer = false` there turns payments off. At a sign the limits, the fee and the accounts are those of the sign. An envelope counts in the limit of the day like a transfer. [raven_phone](../raven_phone/README.md) is not needed, any script can use the exports.

### Envelopes

The money leaves the account of the sender at once and waits at the bank. The parts are fixed at that moment, so nobody can get more by being fast or by asking again. After `hours` the rest goes back to the account it came from, also when the server was off in between. When that account is closed, its owner gets it. With `dates` they are only there in a season. Turn them off, and nobody makes a new one, while the ones that are out still work.

The bank has no window for them. A phone or a script of yours shows them, and decides who may open one, for example everybody in a chat.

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

### Accounts of a gang

With `gang = true` and raven_gangsystem on the server, the bank makes an account for a gang when one of its members first looks at their accounts. It is called like the gang. Who sees it, puts money in, takes money out, pays bills from it and changes its settings is chosen for each rank in the window of the gang. The bank asks again for every request, so whoever is out of the gang is out of the account at once.

The kind `gang` in `config.accounts.lua` has the rest:

```lua
gangs = {
    limits = { [1] = {}, [2] = { day = 500000 }, [3] = { once = 50000, day = 200000 } },
    types = { "gang", "family" },
    rest = "leader",
    days = 30,
},
```

`limits` is what one member takes out, and bills count too. 1 is the leader, and a rank that is not in the list has the limits of the closest one above it. `types` limits the accounts to some types of gangs.

While a gang that was disbanded can still come back, nobody gets at the money. When it is gone for good, what is left goes to whoever led it last and the account closes. `rest = "job:police"` or the number of an account sends it there, `false` leaves it where it is. A frozen account waits until it is free again. `days` is for a gang that disappeared while the bank was stopped, keep it longer than the days a gang can be brought back. The console says when that time starts. A gang whose type you took out of raven_gangsystem looks the same, so put the type back within these days or set `rest = false` before.

Transfers that repeat rest while the gang is disbanded and go on when it is back. While raven_gangsystem is stopped or still loading they wait, and nothing happens to the money of a gang. With the switch `gang` off they stop for good at their next date.

Another gang script goes into `config/functions/config.gangs.server.lua`, nothing else has to change for it. Mind the difference between `false`, there is no such gang, and `nil`, it can not be said right now.

### Freezing an account

```
add_ace group.admin command.bankfreeze allow
add_ace group.admin command.bankunfreeze allow
```

`/bankfreeze 110-0-33211-3 Tax debt` or `/bankfreeze 12 Tax debt` for the main account of the player with the id 12, and `/bankunfreeze` with the same number. Jobs that can do it too are in `Config.Freeze`. Fines and what other scripts take still work.

### The window of staff

It is off until you set `admin = true` in `config.features.lua`. Then whoever has the ace gets it, also a group with the ace `command` for everything:

```
add_ace group.admin command.bankadmin allow
```

`/bankadmin` opens it from anywhere. Search for the number of an account or a part of it, for the name, the ID or the identifier of a player, for the name of an account or for a job. Before you type it shows every account that is frozen. An account has its balance, also when the owner is not here, its members or grades, the money of the last days, the history and the events.

It freezes accounts and lets them go again, and freezing needs a reason that the owner reads. It does not change a balance, a member or a right. The ace is checked for every request, and it is enough for freezing there, `command.bankfreeze` is only for the command. Who looked into which account and who froze it is in the logs.

`Config.AdminCommand` renames the command or takes it away. The ace has the name of the command, so with another name give that one. `admin` can be a table with the rest: `freeze = false` for staff who only look, `looks = false` to leave the looks out of the logs, `most` for the accounts one search shows. Another admin menu can open the window with the export `openAdmin`.

### ATMs of an added map

The server does not see the props of a map, so it only accepts ATMs it knows. Give yourself the right in the server.cfg, walk to the ATMs and use the command:

```
add_ace group.admin command.bankscan allow
```

Every ATM prop close by that is new is saved, and everybody can use it at once. With `Config.Strict = false` every ATM prop works without that, see the comment in `config.general.lua`.

### ATMs anywhere

```
add_ace group.admin command.bankplace allow
```

`/bankplace` shows an ATM where you look. Turn it, move it up or down, pick another model and place it. Everybody sees it at once, and it is still there after a restart. `/bankplace remove` takes the closest one away, also one that came from `/bankscan`. Keys and distances are in `Config.Placing`.

## Exports

On the server. An account is its number, `"main:" .. identifier` for a main account, `"job:police"` for the first account of a job, or `"gang:12"` for the gang with the id 12. A player is a player id or an identifier.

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
| `can(player, account, right)` | Whether a player may do that right now, and what they can take out at once and a day. `"bill"` as the right is paying bills from it |
| `setMember(account, player, options)` | Adds a member or changes them, `options` is `{ set, rights, once, day, days }` |
| `removeMember(account, player)` | Takes them out |
| `freeze(account, reason)` | Nothing leaves it through the bank any more, `false` as the reason ends that |
| `getHistory(account, options)` | The newest rows, `options` is `{ count, before }`. With `player` and `channel` only what that player may read |
| `open(playerId, channel)` | Opens the window anywhere, for a ped or menu of your own |
| `openAdmin(playerId)` | Opens the window of staff. The player needs the ace of the command all the same |
| `findAccounts(text)` | What staff find with the same text, `nil` for every frozen account: `{ number, kind, name, owner, person, balance, frozen, closed, source }` |

What moves money answers `true` and the number of the payment, or `false` and why:

- a key of `config.locale.lua`, such as `no_money` or `bad_number`
- `database`, it gave no answer in time. The payment can still have been written, so ask again with the same `ref` before you do anything else
- `offline`, the owner of the main account is not here
- `ref_used`, the same `ref` was already used for another amount, account or player. Pay with the number from `lookup` then, the id of a player says nothing any more once they left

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

### For a phone

These act for a player, with their rights and limits. `channel` is `"phone"` when you leave it out. They answer `false` and why when the bank says no, also `not_ready` while it starts.

| Export | What it does |
| --- | --- |
| `getInfo(channel)` | Currency, format of a number, longest note, limits, and what is on |
| `getAccounts(player, { channel })` | Shared, job and gang accounts too, with `role`, `rights`, `once`, `day`, `frozen` and `goal`. `bill = true` says that they may pay bills from it. Without the right to see it there is no balance |
| `getRecent(player, channel)` | Who got their last transfers: `{ number, person }` |
| `lookup(player, to, options)` | Whose account it is, before the money leaves: `{ number, person, own, fee }`. `options` is `{ from, amount, channel }`, or with `sign` like in `pay` that sign |
| `pay(player, from, to, amount, options)` | Sends money. `options` is `{ note, ref, channel, sign }`. `sign` is the `place` of `getSign`, or `true` for the closest one. Answers `true`, the number of the payment, whether it is pending, the fee, and the row in the history |
| `getSign(player)` | The sign they can scan from where they are. Pay there with `sign = place` and without `to`, so it is the one they saw |
| `getSlip(account, row, player, channel)` | A receipt that others may read: short names, the end of the numbers, never a balance |
| `makeEnvelope(player, from, amount, options)` | `options` is `{ shares, random, wish, design, ref, channel }`. Answers `true`, its id, whether it is pending, and the fee |
| `openEnvelope(player, id)` | Answers `true`, what was in it, and `true` when they had opened it before |
| `getEnvelope(id, player)` | What to draw: `state`, `amount`, `shares`, `left`, `wish`, `design`, `person`, `mine`, `people` |
| `getApprovals(player, channel)` | What waits for a second person and what they asked for themself |
| `answerApproval(player, id, yes, channel)` | Confirms it, or refuses it with `false`. Whoever asked can only take it back |
| `addSchedule(player, from, to, amount, options)` | Pays now and again on every date. `options` is `{ every, times, note, channel }`, and `every` is `"daily"`, `"weekly"` or `"monthly"` |
| `stopSchedule(player, id, channel)` | Ends one |
| `getSchedules(player, account, channel)` | The ones of an account |
| `getFavorites(player, channel)` | Who they pinned: `{ number, person, name }`, `name` is the nickname |
| `setFavorite(player, number, name, channel)` | Pins somebody or changes the nickname, `false` as the name takes them off |
| `setGoal(player, account, amount, channel)` | What they save for in an account, `0` for nothing |
| `getPrivacy(player)`, `setPrivacy(player, { ask, envelope })` | Who may write to them, each `"all"`, `"known"` or `"none"` |
| `accepts(player, to, what)` | Whether `to` wants a request (`"ask"`) or an envelope (`"envelope"`) from a player. `to` is a player id or an identifier. Ask it before you show either, `false, "not_wanted"` is a no |

When your phone can ask before a large transfer, set `features = { confirm = true }` in the channel `phone`. `getInfo` says in `features.confirm` from which amount on. `pay`, `makeEnvelope` and `addSchedule` then answer `false, "confirm"` and what to do: `{ with = "hold", seconds }` or `{ with = "pin", digits }`. Nothing moved. Call it again with `confirm = true` after the player held your button that long, or with `confirm = "1234"`. `confirm = false` in the first call makes sure that it only asks, also for a small amount.

With `approve` on, `pay` can answer `false, "approval_asked"`: nothing went wrong, the payment waits for a second person. An envelope can not wait, so `makeEnvelope` answers `approval_transfer` for such an amount.

`to` is a number, `"main:" .. identifier`, `"job:police"`, or `{ id = 12 }` for the id of a player. Wrong numbers and ids that a player types count, after a few of them they have to wait. Look up yourself whether a player is allowed to open an envelope at all, the bank does not know your chats.

### Paying a bill

```lua
local ok, id, extra = exports.raven_banking:payBill(playerId, account, 1200, { ref = "bill-88", note = "Car repair", channel = "phone" })
```

It takes the money out of an account of `getAccounts` with `bill = true` for a player who is here, and leaves the rest to your script: whose bill it is, whether it is still open, and who gets the money. There is no fee and nothing to confirm. What one member may take out of an account at once and a day counts.

`ref` can not be left out. The same call with the same `ref` takes nothing a second time and answers like the first one, so ask again after `database` or a restart. After `true` comes the number of the payment, and a third `true` when the bank is still working on it. After `false` comes why, a key of `config.locale.lua` as everywhere. Three answers are worth a text of your own: `no_right`, they may not pay bills from it, `ask_owner`, the money does not go out and they may not see the balance, and `approval_transfer`, with `approve` on this much needs a second person and a bill can not wait for one. A `ref` belongs to the player who paid with it, for everybody else it is `ref_used`.

### When money moves

`raven_banking:changed` is a server event for every change of an account:

```lua
AddEventHandler("raven_banking:changed", function(change)
    if change.amount > 0 and not change.own and showOnPhone(change) then
        CancelEvent()
    end
end)
```

It has `{ id, at, account, owner, identifier, kind, amount, fee, after, note, number, person, own, players }`. `amount` is below 0 when money left. `own` says that the owner did it themself. `players` are the ids of everybody here who may see the balance. `CancelEvent()` keeps the bank from showing its own message, call it before anything that waits.

## Hooks

`config/functions/config.functions.server.lua` has the rules that hold: `WillOpen`, `WillMove`, `WillCreate`, `WillClose`, `WillInvite` and `WillPrint` can say no with a reason, `Fee` changes what it costs, `CanBeSeen` hides somebody from the list of players close by. `Opened`, `Closed`, `Moved`, `Created`, `Joined` and `ClosedAccount` run afterwards.

`WillMove` asks raven_billing out of the box, while it runs, whether somebody with open bills may send money out of their main account or their savings to others. Between their own accounts it goes as before. Transfers that repeat out of savings to somebody else wait for the player then, see `WaitsForOwner`. If you keep your old file, copy both over.

`config/functions/config.gangs.server.lua` asks the gangs who is in them and what a member may do.

`config/functions/config.functions.client.lua` has the notification, the text at an ATM, and `Opened` and `Closed` for an animation.

## Logs

Deposits, withdrawals, transfers, opened, closed and frozen accounts, changes of members and what staff looked into go to raven_logs under `banking`, or to the Discord logs of the core. Each kind can be turned off in `Config.Logs`. The money history of raven_logs also says which account the money of a player went into or came out of, `Config.Trace = false` leaves that out. For Discord, set `raven_logs_banking` in the server.cfg.

The console shows cheats, payments that went on after a crash, and balances that are wrong.

## Building the window

`html` is built already. To change it:

```
cd web
npm install
npm run build
```
