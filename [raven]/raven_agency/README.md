<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_agency</h1>
<p align="center">Duty, ranks, members and pay for every job people work in together.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/agency.webp" width="860" alt="The overview of an agency"></p>
<p align="center"><sub>The overview of an agency. The names and numbers are samples.</sub></p>

The jobs people work for together, on raven_core: police, medics, a council, or any other job. The server counts how long everybody is on duty, leaders invite, promote and throw out in one window, also while the other person is away, and everything that happened is written down.

An agency is a job of the framework. Its members are whoever has that job, so there is no second list that can be wrong, and no second job for people off duty.

## Features

- Points where members come on duty and leave it, with a circle on the ground and a key every player can change
- Hours on duty, counted by the server. Leaving the game, changing the character and changing the job end a shift, joining again never counts a second twice, and a crash loses a minute, five at most when you set it that way. While the database does not answer nothing can be written down, so a crash in that time loses what is not in it yet
- Time in one place does not count, and can end the shift
- Items for the time on duty that are taken back afterwards. Off at first
- Pay for the time on duty and for the work, every week, day or month or when a leader presses the button, out of the account of the agency. Off at first, see [Pay](#pay)
- A window with four pages. The overview has the members, who is on duty, the hours of seven days and the account. The members have their rank, number, hours of this week and when they were on duty last. The pay has what everybody gets in this run and got in the last one, and the rules of it. The history has the last 90 days
- Inviting somebody who stands close, or by server id. They see a card and say yes or no themselves
- Changing the rank, throwing out with a reason and leaving. The first two also work for members who are away
- What each rank may do is set in the config, for all agencies or for each
- The account of the agency with a button that opens the bank. Only the pay moves money, through raven_banking
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## The server decides

- Every request is checked again on the server: the same agency, the right for it, a rank above the other person, a new rank below the own one, never oneself, and room for one more
- An invitation is looked at again when the answer comes. Two people who say yes at the same moment never get the same last place
- The job of somebody who is away is changed in the database while raven_core holds their character, and only when it still is what was read. Whoever joins in that moment waits for it and comes in with the new job
- Hours come from the server alone, the client never sends any
- A window only gets what the rank may see: how long others worked, the money and the history of others are not sent to somebody without the right. Everybody with `see` gets who is on duty and since when, when each member was on duty last, when they joined and when their rank changed
- The rank is looked at again after everything was read, so whoever is thrown out in that moment gets nothing
- A run of the pay is written down as a whole before the first money moves, and each line of it has a reference of its own in the bank. Wherever the server stops, the next start goes on at the same line, and nobody is paid twice

## Requirements

- raven_core 3.11.0 or newer with OneSync
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_banking](../raven_banking/README.md) 1.7.0 | What is in the account, the button to it, and the pay. Without it the card is gone, and the pay only shows the sums |
| [raven_phone](../raven_phone/README.md) | The number of each member. Without it the column is gone |
| [raven_notify](../raven_notify/README.md) | Messages and the text at a point |
| [raven_logs](../raven_logs/README.md) | Logs, see below. Without it they go to the Discord logs of the core |

raven_logs has the category `agency` from 1.16.0. In an older one, or in a config you already changed, add this to `Config.Categories` in its `config/config.general.lua`, otherwise the lines are under `default`:

```lua
agency = { webhook = "raven_logs_agency", color = "blue", discord = false, keep = 180 },
```

## Install

1. Put `raven_agency` into your resources and `ensure raven_agency` after raven_core, raven_banking and raven_phone.
2. Its tables are made at the first start, and the ones of 1.0.0 get the new column. `sql/raven_agency.sql` has them for a server that may not make tables itself.
3. Name your agencies in `config/config.agencies.lua`. The name of each is the name of its job. A job that does not exist is left out and named in the console.
4. Give each of these jobs a line in `Config.Duty.Jobs` in `config/server/duty.lua` of raven_core. A job without one is always on duty: it has no points here, and its hours are the whole time its members are in the game.

```lua
Jobs = {
    police = true,
    ambulance = true,
    council = true,
},
```

With `true` the command `/duty` of raven_core works everywhere too. Set `Command = false` there when members should only use the points, or give the job `zones`.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Command and key of the window, the job after leaving, hours, history, messages, logs |
| `config.features.lua` | What is on and what is off |
| `config.agencies.lua` | The agencies: how many members, points, rights of each rank, account, items. `Config.Everyone` counts for all of them |
| `config.duty.lua` | The key and the circle of a point, time without moving, items for the time on duty |
| `config.members.lua` | Invitations and their card, the reason of a kick |
| `config.pay.lua` | When and what is paid, and the most a leader can set |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query, and how the job of somebody who is away is changed |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, and how the framework, the bank, the phone and whoever knows the work are asked |

What is wrong in the config is left out and named in the console at the start. A feature with all of its options off is off. Exports still work while the feature for players is off, so another script can take its place. `html/custom.css` is loaded last, for your own colors and sizes.

### Rights

| Right | |
| --- | --- |
| `see` | The window: the overview, the members, and who is on duty since when |
| `hours` | How long the others worked this week, this month and in all. Everybody sees their own time |
| `invite` | Asking somebody to join |
| `rank` | Changing the rank of somebody below |
| `kick` | Throwing out somebody below |
| `money` | What is in the account, as long as the bank lets them see it too |
| `log` | The history of everybody |
| `pay` | The pay of everybody, paying now, a bonus or a deduction for somebody below, and the rules. Everybody sees their own pay |

A rank also has every right of the ranks below it. Nobody gives a rank as high as their own, so the highest one only comes from an admin or from a script.

## Pay

`Config.Features.pay = true` turns it on for every agency. `pay = false` in `config.agencies.lua` leaves one out, a table there changes single rules for it.

raven_core pays jobs as well. Set `police = false` in `Config.Paycheck.Rules` in its `config/server/paycheck.lua` for every agency that is paid here, otherwise they get both. The console says so once when it happens.

What a member gets in a run:

| Part | |
| --- | --- |
| Share | A percent of every bill that was paid for their work. Whoever took it first gets the larger part of it, the others the rest |
| Case bonus | For every piece of work, and on top for being there fast |
| Salary | For every hour on duty, by the rank they had in that hour. Time without moving does not count |
| Kept | A percent of all that which stays in the account. The config says of which parts |
| By hand | A bonus or a deduction of a leader, with a reason. It is never cut |

- A bill that is paid later counts in the run in which it was paid. One that is paid back takes off what was given for it
- When the account does not have enough, everybody gets the same part, and the rest comes with the next run. The account never goes below zero
- What a leader changes in the rules counts from the next run on, and is in the history
- Nobody has to be in the game to be paid. Whoever was thrown out still gets what they earned
- A server that was off at the time pays at its next start, once
- While the bank, the database or the resource with the work does not answer, nothing is paid, and it is tried again until it works. It is the pay up to the moment it was due, no matter how late
- When the bank or the account is taken away for good in the middle of a run, it is given up after a day. The rest comes with the next run, and the console names the one line nobody can be sure of
- Without raven_banking, for an agency with `account = false`, and for a job that has no account there (the console says so), the sums stay on the page of the last run and a leader pays by hand
- What one member can get by hand, and what can be taken off, has a limit between two times to pay. Paying in between does not start it again
- A leader can only give something to whoever is in the list of this run. The export `addPay` can for every member

### Work

What the members did comes from another resource, `work = { resource = "raven_ambulance", export = "getWork" }` in `config.agencies.lua`. Without one, and while that resource is not on the server, only the time on duty is paid. The export is asked with two moments of `os.time` and answers a list, or `nil` when it does not know:

```lua
exports("getWork", function(since, to)
    return {
        {
            id = 4182,             -- a whole number that never stands for other work
            at = 1798218089,       -- when it was finished
            paid = 2000,           -- everything that was paid for it up to now, 0 when it was paid back
            about = "char1:abc",   -- the patient or the suspect. They get nothing for it when they are in the crew themselves
            crew = {               -- who did it, whoever took it is the first
                { member = "char1:def", name = "Kit Arden", counts = true, seconds = 95 },
            },
        },
    }
end)
```

- The list has what was finished and what had its `paid` changed, from `since` up to `to`. `since` counts and `to` does not
- Being asked for the same time again is normal. What was counted is written down for each `id`, so nothing counts twice
- `counts = false` gives no bonus, only the share. `seconds` is the time until they were there, without it there is no bonus for being fast

## Exports

On the server. `agency` is always the name of the job. A `target` is a player id as a number or the identifier of a character as a string, so it can be somebody who is away. What changes something answers `true`, or `false` and why. Everything marked with "waits" asks the database, call it in a thread.

| Export | |
| --- | --- |
| `invite(playerId, targetId, options)` | Waits. Asks a player to join. `playerId` is who asks and is held to the rules of the window. With `nil` the script asks: `options.agency` is needed then, `options.grade` is the rank they start with. `true` means that they were asked, `raven_agency:joined` tells that they said yes |
| `setRank(target, grade, options)` | Waits. `options.by` is the player id of who does it, held to the rules of the window. Without it the script may do everything |
| `kick(target, options)` | Waits. `options.by` as above, `options.reason` is needed with it |
| `quit(playerId)` | Waits. The player leaves their agency |
| `setDuty(playerId, on)` | On duty or off it. A place and the time between two changes do not count for a script |
| `getMembers(agency)` | Waits. A list of `{ identifier, name, grade, playerId, onDuty }`, `playerId` is `nil` for whoever is away. `nil` when the database does not answer |
| `getOnDuty(agency)` | A list of `{ playerId, identifier, name, grade, since, seconds }`, the longest first. `seconds` is what counts of the shift up to now |
| `getHours(target, from, to, agency)` | Waits. Seconds on duty between two moments, see below |
| `hasRight(playerId, right)` | Whether a player may do something in their agency, one of the rights above |
| `getHistory(agency, filter)` | Waits. The newest first: a list of `{ id, at, kind, by, byName, about, aboutName, a, b, reason }`, or `nil`. `filter`: `member` an identifier, `kind` is `"people"`, `"duty"` or `"pay"`, `before` the last `id` that was seen |
| `open(playerId, page)` | Opens the window for a player. `page` is `"overview"`, `"members"`, `"pay"` or `"history"` |
| `getPay(agency, last)` | Waits. What everybody would get if it was paid now, or with `last = true` what the last run gave: `{ from, till, income, cases, need, lines }`. A line is `{ identifier, name, cases, share, bonus, seconds, salary, extra, carried, cut, total, pay }` and in the last run `paid`, `true` when the bank has it. `nil` when nobody knows, or without a run |
| `payNow(agency, options)` | Waits. Pays up to now. `true` means that the run is written down, the money goes out after it. `options.by` as above |
| `addPay(target, amount, options)` | Waits. A bonus in the next run, below 0 a deduction. `options.by` as above, `options.reason` is needed with it |
| `setPayRules(agency, changes, options)` | Waits. Other rules from the next run on: `{ share, perCase, bonus, fund, salary = { [grade] = amount } }`, only what is another one. `options.by` as above |

`getHours` takes two moments of `os.time`. `from` counts and `to` does not, so two spans next to each other never have a second twice. With a target it answers a number, with `nil` for the target it needs `agency` and answers `{ [identifier] = seconds }` without those who have none. A shift that still runs counts up to now. It answers `nil` when nobody knows, for example while the database is away: ask again later, it is never `0` by mistake.

```lua
local week = 7 * 86400
local seconds = exports.raven_agency:getHours(nil, start, start + week, "police")

local ok, why = exports.raven_agency:setRank("char1:abc", 3, { by = source })
```

On the client: `open(page)`, `close()`, `isOpen()` and `setDuty(on)`, which is held to the same rules as the key at a point.

`GlobalState.raven_agency` is `{ [agency] = true }` for every agency whose job has duty.

### Events

On the server. `identifier` is the character, `who` is `{ playerId, name, grade }` and what the table says. `playerId` is `nil` for somebody who is away.

| Event | |
| --- | --- |
| `raven_agency:ready` | Everything is loaded. Before it, exports answer `nil`, `false` or an empty list |
| `raven_agency:joined` | `agency, identifier, who`. `by` is the identifier of who asked them, `nil` for an admin or a script |
| `raven_agency:rankChanged` | `agency, identifier, who`. `before` is the old grade, `by` |
| `raven_agency:left` | `agency, identifier, who`. `how` is `"kicked"`, `"quit"`, or `"changed"` when an admin or a script gave them another job or they said yes to another agency, `by`, `reason` |
| `raven_agency:shiftStarted` | `agency, identifier, who`. `shift` is its number, `since` |
| `raven_agency:shiftEnded` | `agency, identifier, who`. `shift`, `since`, `till`, `seconds` is what counts of it, `why` is `"off"`, `"gone"`, `"left"` or `"idle"` |
| `raven_agency:paid` | `agency, identifier, who`. `amount`, `run` is the number of the run. The bank has it. After a crash in exactly this moment it can come twice for the same `run` |

When only this resource starts again, whoever is on duty begins a new shift and nobody is told that the old one ended. Its hours are kept. Whoever pays for time should ask `getHours` and not add up `shiftEnded`.

```lua
AddEventHandler("raven_agency:shiftEnded", function(agency, identifier, who)
    if agency == "police" then
        print(("%s was on duty for %d minutes"):format(who.name, who.seconds // 60))
    end
end)
```

### Hooks

In `config/functions/`. On the server `WillInvite` and `WillPay` can refuse and say why, `Joined`, `RankChanged`, `Left`, `ShiftStarted`, `ShiftEnded` and `Paid` tell what happened. On the client `CanOpen` can refuse, `OnInvited`, `OnOpen` and `OnClose` tell what happened, and `Notify`, `ShowText` and `HideText` do the work.

## Tests

From the root of the repository:

```sh
npm install --prefix tools/loadtest
node tools/unit/run.js "[raven]/raven_agency/tests/members_test.lua"
npm install --prefix "[raven]/raven_agency/web"
node --test "[[]raven]/raven_agency/web/tests/*.test.mjs"
```

`edges_test.lua` changes ranks and jobs while a page is read, `members_test.lua` lets members join and leave the game at every moment of a change, `shifts_test.lua` stops the server in the middle of shifts, `pay_crash_test.lua` at every step of a run. `npm run dev` in `web/` shows the window in a browser with made up data: `?page=members`, `pay`, `history` or `?invite`. `npm run build` writes `html/`.
