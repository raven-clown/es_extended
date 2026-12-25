# raven_billing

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
- Staff can write and cancel any bill, an agency its own ones from the grade you choose
- Whoever owes money can not hide it in a vault, a trunk or with a friend
- Every one of these can be turned off
- Exports, events and hooks for other scripts, and logs of everything

## Money does not get lost

- A payment is written down before the money moves, and the player carries its number in the same row as their money. After a crash at any point it is known whether the money left them: it is finished or taken back, once
- Paying in the window at the moment the system takes the money does not pay twice. Everything about one player happens one after the other
- The money of an agency and a refund have a number too. Asking the bank again with the same one does nothing
- A bank that does not answer holds nobody up. The payment waits and is asked again, and the console says so after an hour
- Somebody who is away gets a refund when they come back
- The server checks the distance, the job, the grade, the reason, the price and the limits. The window only sends which reason and how much

## Requirements

- raven_core 3.8.0 or newer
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

The tables are made on the first start, or run `sql/raven_billing.sql` yourself. Bills of another script are not taken over.

Staff need these rights. A group with the ace `command` has them already.

```
add_ace group.admin command.adminbill allow
add_ace group.admin command.cancelbill allow
```

## Commands

| Command | Who | |
| --- | --- | --- |
| `/bills` | everybody | What they owe and what is over |
| `/writebill` | the jobs in `config.agencies.lua` | The pad |
| `/adminbill <player id or identifier> <amount> <reason>` | staff, the console | The money is taken at once, or with the next that comes in |
| `/cancelbill <number> <reason>` | staff, the console, and the grade `cancel` of an agency for its own bills | Removes a bill of any agency. What was paid goes back to the player |

The number stands on every bill and in the logs. Nobody cancels a bill of their own through an agency. The names and keys are in `config.general.lua`.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Commands and keys, items, history, where the windows are, rate limit, logs |
| `config.features.lua` | What is on and what is off |
| `config.agencies.lua` | Who writes bills, with which reasons, up to how much, and the limits |
| `config.collect.lua` | How the money is taken by itself, and what always stays |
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
},
```

`account` is an account of the bank. When there is none yet the money waits, and goes there once there is one. With `account = false` it leaves the game.

### What stays with a player

`Config.Collect.keep` is what cash and main account have together at least after the money was taken by itself. Somebody with less than that keeps all of it, and the rest of the bill waits for the next time they get money. Paying in the window can use everything.

### Hiding money

`guard` in `config.features.lua` has a switch for each way. Giving cash to somebody works by itself: whoever does it while they owe something loses the time they had left.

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

### Another bank

`Config.Bank` in `config.functions.server.lua` has three functions: the accounts of a player, whether an account exists, and changing one. The last one gets a reference, and the same reference again must do nothing and answer like the first time. Its fifth value `again` is true when the reference may have been sent before. Answer `nil` when you do not know what happened to it, then it is asked again. `false` means that no money moved.

## Exports

On the server. A player is a player id, or an identifier also for somebody who is away. What changes something answers `true` and a number, or `false` and a key of `config.locale.lua`.

| Export | |
| --- | --- |
| `create(player, data)` | Writes a bill, answers its number |
| `cancel(bill, reason)` | What was paid goes back, answers how much |
| `pay(player, bill, amount, from)` | `bill` nil pays all of them, `amount` nil what is left. `from` is `"money"`, `"bank"` or the number of an account, nil takes the order of the config. The player has to be here |
| `accept(player, bill, accepted)` | Answers an invoice, `false` declines it |
| `getDebt(player)` | What they have to pay |
| `getBills(player, filter)` | `filter` is `{ state = "open" or "closed", count = 20, before = number }` |
| `getBill(bill)` | One of them, whoever it belongs to. Who may see it is up to you |
| `getSources(player)` | Where they can pay from: `{ { id, name, balance }, ... }`. `id` is `from` in `pay` |
| `getInfo()` | What the config offers, for a window of your own: `{ currency, history, others, pay }`, `pay` is `false` or `{ part, all, choose }` |
| `isBlocked(player, act, amount)` | Whether they may put money into a `"vault"` or `"trunk"` or send it with the `"bank"`, also out of `"savings"`, and a text that says why not |
| `open(player, window)` | `"bills"` or `"pad"` |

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

On the client: `open(name)`, `close()`, `isOpen()`, and `block(true)` to keep the windows closed, for example while somebody is handcuffed.

### Events

On the server. `bill` is a table like the ones of `getBills`.

| Event | |
| --- | --- |
| `raven_billing:created` | `bill` |
| `raven_billing:paid` | `bill, amount, byItself` |
| `raven_billing:overdue` | `bill` |
| `raven_billing:cancelled` | `bill, reason, refund` |

`pay` can answer `pay_waits`: the bank did not say what happened. It is finished or taken back later, and `raven_billing:paid` comes when it was paid. A phone that shows a new or a cancelled bill itself calls `CancelEvent()` in the event, then the message of raven_billing is left out.

### Hooks

In `config/functions/`. `WillIssue`, `WillPay` and `WillCancel` can refuse, `CanCollect` holds back taking money by itself, `Issued`, `Paid` and `Cancelled` tell what happened.

## Tests

```sh
cd ../../tools/loadtest && npm install
node ../unit/run.js "[raven]/raven_billing/tests/money_test.lua"
```

`money_test` stops the server at every step of a payment, a refund and a payout. `random_test` runs tens of thousands of random moves and compares the money before and after.
