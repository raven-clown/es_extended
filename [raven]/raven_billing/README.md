<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_billing</h1>
<p align="center">Fines and invoices for every agency, paid in a window or taken when their time is over.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/billing.webp" width="420" alt="The bills of a player"></p>
<p align="center"><sub>The bills of a player. The names and numbers are samples.</sub></p>

Bills for a server on raven_core: fines, invoices, bills of staff and of other scripts. Players pay them in a window, and what nobody pays is taken by itself when its time is over.

## Features

- One system for every agency. The police writes fines, the medical service and the workshop write invoices, and you add your own in one file
- A fine can not be refused. An invoice waits until the player accepts it, and is gone when they do not answer
- A pad to write a bill: who is close by, the reasons of the agency with their prices, a reason of your own, a note
- The most a grade can write, limits for each hour and a break before the same reason again, against bills for fun
- "My bills" shows what has to be paid, who wrote it and where, and what is over. Pay everything, one bill, or a part of one, from cash, the main account or a savings account
- The time of a bill only runs while the player is on the server, and only after they saw it
- After that the money is taken by itself, first cash, then the bank, then savings. An amount you choose always stays with them
- A slip in the corner says how much was taken from where, what is still owed and what is left
- What was paid waits before the agency gets it, until two days after the player saw the bill, so a cancelled one can give it back
- A window for staff with the bills of anybody, also of people who are away: write, change the amount, cancel, clear all debts, and who writes how many bills in every agency. Each change needs a reason and keeps the name of who made it
- An agency cancels its own bills from the grade you choose
- One player can pay a bill of another, and gets the money back when it is cancelled
- A player can say once that a bill is wrong. A leader of the agency decides, never the one who wrote it: the bill stays, costs less or is gone, and what was paid too much goes back
- A large debt can be paid in instalments, the first one at once
- A window for the leaders of an agency: disputes, who does not pay, what came in day by day, and who writes how many bills
- Whoever owes money can not hide it in a vault, a trunk or with a friend
- Whoever does not pay for days can lose more: no vehicle out of the garage, no trade in shops, a fee for each day, and the agency hears when they come to the server. These four are off until you turn them on
- Every one of these can be turned off
- Exports, events and hooks for other scripts, a guarded way in for a phone, and logs of everything

## Money does not get lost

- A payment is written down before the money moves, and the player carries its number in the same row as their money. After a crash at any point it is known whether the money left them: it is finished or taken back, once
- Paying in the window at the moment the system takes the money does not pay twice. Everything about one player happens one after the other
- The money of an agency and a refund have a number too. Asking the bank again with the same one does nothing
- A bank that does not answer holds nobody up. The payment waits and is asked again, and the console says so after an hour
- Somebody who is away gets a refund when they come back
- When a bill gets cheaper, what still waits here goes back first. Only the rest is asked from the agency, and when it does not have that much nothing changes and the judge is told. When the bank takes long to answer, both hear it as soon as it did
- The server checks the distance, the job, the grade, the reason, the price and the limits. The window only sends which reason and how much

## Requirements

- raven_core 3.8.0 or newer. From 3.11.0 on it asks before a player hands over cash, see [Hiding money](#hiding-money)
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql
- Optional: [raven_banking](../raven_banking/README.md) for the accounts of agencies and savings, [raven_notify](../raven_notify/README.md), [raven_logs](../raven_logs/README.md)

Without a bank players pay with cash and their main account, and the money of the agencies waits in raven_billing.

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_banking
ensure raven_billing
```

The tables are made on the first start, or run `sql/raven_billing.sql` yourself. Bills of another script are not taken over. A newer version adds its columns by itself.

Coming from 1.0.0 with your own config: disputes, instalments, the window of the leaders and everything about debtors stay off until `config.features.lua` names them, and the new texts have to be in your `config.locale.lua`. Coming from 1.1.0 the same goes for `channels` and `staff`. `guard.hand` and `guard.others` are on unless your config turns them off. `config/config.database.lua` and `config/functions/config.framework.server.lua` have to be the new ones, put your own changes in again.

Staff need these rights. A group with the ace `command` has them already.

```
add_ace group.admin command.adminbill allow
add_ace group.admin command.cancelbill allow
add_ace group.admin command.judgebill allow
add_ace group.admin command.billadmin allow
```

## Commands

| Command | Who | |
| --- | --- | --- |
| `/bills` | everybody | What they owe and what is over |
| `/writebill` | the jobs in `config.agencies.lua` | The pad |
| `/billoffice` | the grade `office` of an agency | Disputes, debtors, income and writers |
| `/billadmin` | staff | The window with the bills of anybody |
| `/adminbill <player id or identifier> <amount> <reason>` | staff, the console | The money is taken at once, or with the next that comes in |
| `/cancelbill <number> <reason>` | staff, the console, and the grade `cancel` of an agency for its own bills | Removes a bill of any agency. What was paid goes back to the player |
| `/judgebill` | staff, the console | The disputes nobody decided yet |
| `/judgebill <number> <keep, cancel or the new amount> <reason>` | staff, the console | Decides about one of them |

The number stands on every bill and in the logs. Nobody cancels a bill of their own through an agency. The names and keys are in `config.general.lua`.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Commands and keys, items, history, where the windows are, rate limit, logs |
| `config.features.lua` | What is on and what is off |
| `config.agencies.lua` | Who writes bills, with which reasons, up to how much, and the limits |
| `config.collect.lua` | How the money is taken by itself, and what always stays |
| `config.channels.lua` | What a phone or another script may do for a player |
| `config.places.lua` | Places on the map that open a window |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, the bank, and how the framework is asked for players and money |

What is wrong in the config is left out and named in the console at the start. `html/custom.css` is loaded last, for your own colors and sizes.

### An agency of your own

The name is the name of the job:

```lua
taxi = {
    label = "Taxi",
    kinds = { "invoice" },
    distance = 10.0,
    grades = { [0] = 5000 },
    templates = {
        { code = "ride", label = "Ride", min = 100, max = 3000 },
        { code = "waiting", label = "Waiting", amount = 200 },
    },
    account = "job:taxi",
    cancel = 2,
    judge = 2,      -- decides about disputes, the same as cancel when it is left out
    office = 2,     -- opens the window of the leaders, the same as cancel when it is left out
},
```

`account` is an account of the bank. When there is none yet the money waits, and goes there once there is one. With `account = false` it leaves the game.

### What stays with a player

`Config.Collect.keep` is what cash and main account have together at least after the money was taken by itself. Somebody with less than that keeps all of it, and the rest of the bill waits for the next time they get money. Paying in the window can use everything.

### Hiding money

`guard` in `config.features.lua` has a switch for each way. raven_core 3.11.0 and newer asks before a player hands cash to somebody or drops it, and says no while less than the debt would stay with them. With an older one it can not be stopped, but whoever does it loses the time they had left. Paying the bill of somebody else is held back the same way, their own come first.

[raven_vault](../raven_vault/README.md) 2.14.0 and [raven_trunk](../raven_trunk/README.md) 1.14.0 ask by themselves before cash goes in. Black money and items stay free, and so does cash as long as the rest covers what is owed. With an older one, or a config of your own, copy `Config.Hooks.WillMove` from their new `config.functions.server.lua`.

A bank asks the same way. For raven_banking put this into its `config.functions.server.lua`:

```lua
Config.Hooks.WillMove = function(playerId, action, account, amount, target)
    --@ Money of an agency is not theirs. What leaves savings is not in cash and main account
    if action == "transfer" and account.kind ~= "agency" and GetResourceState("raven_billing") == "started" then
        local ok, blocked, text = pcall(function()
            return exports.raven_billing:isBlocked(playerId, account.kind == "main" and "bank" or "savings", amount)
        end)
        if ok and blocked then
            return false, text
        end
    end
    return true
end
```

### The window of staff

`/billadmin` finds people by their name, player id, identifier or the number of a bill, also when they are away. Whoever never had a bill is found by their player id while they are here. `staff` in `config.features.lua` has a switch for each thing it can do:

- `write` a bill, in the name of staff or of an agency
- `edit` the amount. When less is left than what was paid, the rest goes back. A bill that is paid can only get cheaper
- `cancel` a bill, everything that was paid goes back to who paid it
- `clear` everything somebody still owes. What was paid stays paid
- `writers` shows who wrote how many bills in the last 30 days, and how many of them were cancelled or lowered

The right for the command is checked again with every click. While a bill is disputed, whoever wrote it or has to pay it can not change, cancel or clear it, and whoever paid something on it can not cancel it or make it cheaper, staff neither. The same goes for `/cancelbill`. When `clear` leaves such a bill out, it stays in the list.

### Disputes

A player has `dispute.hours` after they saw a bill to say what is wrong with it, once for each bill, also when it is paid already. The money is still taken meanwhile, and it stays here at least that long, and until somebody decided. Nobody decides about a bill they wrote or have to pay, staff neither. Only the console and other scripts can. After `dispute.staff` hours without an answer only staff can decide, and bills without an agency go to staff at once.

### Instalments

Only for more than `plan.least`, for all bills together or for one that is large enough alone. The first part is paid at once and the others follow every `plan.hours`, by themselves. Bills in instalments are not overdue. When one can not be paid the agreement ends and everything is due.

### Who does not pay

A day counts when the player was in the game while a bill was overdue. `debtors`, `garage`, `shops`, `arrive` and `late` in `config.features.lua` start after the number of days you choose, and are over once the player paid or pays in instalments.

`garage` and `shops` answer other scripts. For raven_garage put this into its `config.functions.server.lua`:

```lua
Config.Hooks.CanUse = function(playerId, kind, def)
    if kind == "garage" and GetResourceState("raven_billing") == "started" then
        local ok, blocked = pcall(function()
            return exports.raven_billing:isBlocked(playerId, "garage")
        end)
        return not (ok and blocked)
    end
    return true
end
```

The garage only says that they have no access, so tell them why yourself when you like. For raven_economy put this before the last `return true` of `Config.Hooks.CanTrade`:

```lua
if GetResourceState("raven_billing") == "started" then
    local ok, blocked, text = pcall(function()
        return exports.raven_billing:isBlocked(playerId, "shops", shop.id)
    end)
    if ok and blocked then
        return false, text
    end
end
```

### Another bank

`Config.Bank` in `config.functions.server.lua` has three functions: the accounts of a player, whether an account exists, and changing one. The first one answers `nil` when the bank can not say it right now, then instalments go on and the missed one is spread over the others. The last one gets a reference, and the same reference again must do nothing and answer like the first time. Its fifth value `again` is true when the reference may have been sent before. Answer `nil` when you do not know what happened to it, then it is asked again. `false` means that no money moved.

## Exports

On the server. A player is a player id, or an identifier also for somebody who is away. What changes something answers `true` and a number, or `false` and a key of `config.locale.lua`.

| Export | |
| --- | --- |
| `create(player, data)` | Writes a bill, answers its number |
| `cancel(bill, reason)` | What was paid goes back, answers how much |
| `change(bill, amount, reason)` | Another amount. More only while it is open, less also when it is paid. Answers what goes back |
| `clear(player, reason)` | Nothing of what they owe has to be paid any more, what was paid stays paid. Answers how much that was, 100 bills at once at most |
| `find(text)` | People by a name, player id, identifier or the number of a bill: `{ { player, name, source, count, owed, bill }, ... }` |
| `pay(player, bill, amount, from, ref)` | `bill` nil pays all of them, `amount` nil what is left. `from` is `"money"`, `"bank"` or the number of an account, nil takes the order of the config. The player has to be here. The same `ref` again takes nothing and answers like the first time, for at least 30 days |
| `payFor(payer, bill, amount, from, ref)` | A player who is here pays the bill of somebody else, who may be away. What goes back later goes to the payer |
| `dispute(player, bill, text)` | Says that a bill is wrong. The player has to be here |
| `judge(bill, verdict, amount, reason)` | Decides about it like staff does: `"keep"`, `"lower"` with the new amount, or `"cancel"`. Answers what goes back |
| `plan(player, bill, count, from)` | Pays the first of several instalments, `bill` nil is everything they owe. The player has to be here |
| `getPlan(player)` | `{ left, next, amount, owed, bills }`, nil when there are none |
| `accept(player, bill, accepted)` | Answers an invoice, `false` declines it |
| `getDebt(player)` | What they have to pay |
| `getBills(player, filter)` | `filter` is `{ state = "open" or "closed", count = 20, before = number }` |
| `getBill(bill)` | One of them, whoever it belongs to. Who may see it is up to you |
| `getSources(player)` | Where they can pay from: `{ { id, name, balance }, ... }`. `id` is `from` in `pay` |
| `getInfo(channel)` | What the config offers, for a window of your own. With the name of a channel only what that one may do, `false` when there is no such channel: `{ currency, history, others, pay, dispute, plan }`. `pay` is `false` or `{ part, all, choose }`, `dispute` is `false` or `{ hours, letters }`, `plan` is `false` or `{ least, most, hours }` |
| `isBlocked(player, act, amount)` | Whether they may put money into a `"vault"` or `"trunk"` or send it with the `"bank"`, also out of `"savings"`, or hand it over (`"hand"`), whether they get no vehicle (`"garage"`) or can not trade (`"shops"`, `amount` is the id of the shop), and a text that says why not |
| `keepsDebt(player, account, amount)` | The same question as the core asks it before cash is handed over or dropped, see [Hiding money](#hiding-money) |
| `request(player, channel, action, data)` | The way in for a phone, see [A phone](#a-phone) |
| `open(player, window)` | `"bills"`, `"pad"` or `"office"` |
| `openStaff(player)` | The window of staff, only for whoever has the right for its command |

```lua
local ok, number = exports.raven_billing:create(source, {
    amount = 1500,
    reason = "Rent for May",
    agency = "mechanic",    -- who gets the money, nobody when left out
    minutes = 60,           -- until it is taken by itself
    accept = true,          -- the player can decline it
    ref = "rent:may:12",    -- the same one again writes nothing and answers like the first time
})
```

### A phone

A phone sends what the player tapped, and that can be anything. Give it to `request` as it came: it only does what `config.channels.lua` allows for the channel, only with the bills of this player, and checks everything in `data`.

```lua
local ok, result = exports.raven_billing:request(source, "phone", "pay", { bill = 4182, from = "bank", ref = "a number of this payment" })
```

| Action | `data` | Answers |
| --- | --- | --- |
| `info` | | What the channel may do, like `getInfo("phone")` |
| `bills` | `{ state, count, before }` | Like `getBills` |
| `sources` | | Like `getSources` |
| `pay` | `{ bill, amount, from, ref }` | What was paid. With `others` also the bill of somebody else |
| `plan` | `{ bill, count, from }` | What the first instalment was |
| `dispute` | `{ bill, text }` | |
| `answer` | `{ bill, accept }` | |

After `false` with `pay_waits` or `database` ask again with the same `ref`, then nobody pays twice. In `request` a `ref` only counts for the player who sent it. How often a player may ask is up to your phone.

On the client: `open(name)`, `close()`, `isOpen()`, and `block(true)` to keep the windows closed, for example while somebody is handcuffed.

### Events

On the server. `bill` is a table like the ones of `getBills`.

| Event | |
| --- | --- |
| `raven_billing:created` | `bill` |
| `raven_billing:paid` | `bill, amount, byItself, payer`. `payer` is the identifier of whoever paid the bill of somebody else |
| `raven_billing:overdue` | `bill` |
| `raven_billing:cancelled` | `bill, reason, refund` |
| `raven_billing:changed` | `bill, was, reason, refund`. `was` is the amount before |
| `raven_billing:disputed` | `bill, text` |
| `raven_billing:judged` | `bill, verdict, text, refund` |

`pay` can answer `pay_waits`: the bank did not say what happened. It is finished or taken back later, and `raven_billing:paid` comes when it was paid. A phone that shows a new or a cancelled bill itself calls `CancelEvent()` in the event, then the message of raven_billing is left out.

### Hooks

In `config/functions/`. `WillIssue`, `WillPay`, `WillPlan`, `WillDispute`, `WillJudge`, `WillChange` and `WillCancel` can refuse, `CanCollect` holds back taking money by itself, `Issued`, `Paid`, `Disputed`, `Judged`, `Changed` and `Cancelled` tell what happened.

## Tests

```sh
cd ../../tools/loadtest && npm install
node ../unit/run.js "[raven]/raven_billing/tests/money_test.lua"
```

The files that start with `money` stop the server at every step of a payment, an instalment, a decision, a refund and a payout. The ones that start with `random` run tens of thousands of random moves, also with a failing bank and with crashes, and compare the money before and after.
