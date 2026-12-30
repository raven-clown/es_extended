<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_police</h1>
<p align="center">Handcuffs, cards, cases on a map, charges, jail, warrants and curfews.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/police.webp" width="860" alt="The board of cases"></p>
<p align="center"><sub>The board of cases. The names and numbers are samples.</sub></p>

What officers do on raven_core: handcuffs, identity cards, walking somebody along, searching, vehicles, a board of cases that everything reported ends up on, charges with fines, jail, records and warrants, and curfews. The server decides all of it, and what an officer worked on is written down for their pay.

## Features

- A menu on F6 with everything a job may do. Handcuffs have a key of their own, J
- Handcuffs need a reason: hands up, lying on the ground, or a hit with a stun gun. They stay on after leaving the game and after a restart
- An identity card on the screen with name, job, and the gang or family with its logo
- Walking somebody in handcuffs along, and putting them into a vehicle and out of it
- Searching somebody, looking up whose vehicle it is, and sending it to the pound
- A board on F5 with a map: calls and messages to 191, robberies, thefts and whatever a script reports. The place can be blurred, and the pin never follows the suspect
- A small card for every new case. ALT and its number takes it and marks the way
- Several officers for one case, the first one has it. Whoever goes there calls back who asked for help on the phone. Every player can turn off the cards of some kinds for themselves, here or on the phone
- A result for every case, and a history by kind, person and time
- Charging several people at once, with a fine or a fine and jail. Every officer stars the charges they need often, and the own case is closed with it
- One bill for each person and time, through raven_billing. Without it cash is taken
- Jail in several places with a time each may keep somebody. The time waits while they are away, or runs on if you like that more
- A page of the prisoners, and letting somebody out or taking minutes off with a reason
- Records by name or id: charges, unpaid fines, times in jail. Warrants and watches with a reason and an end
- A curfew around an officer, from 20 to 150 meters and up to 15 at once. Everybody has the circle on the map, the edge can only be seen from close by, and whoever walks in has 15 seconds to leave. It ends by itself after 30 minutes
- A countdown to stop a vehicle: J in a vehicle, and everybody within 20 meters sees the same ten seconds
- Rights of every job by grade in one table
- No officer decides a match of raven_battleworld or an event of another script
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## The server decides

- Every request is checked on the server: the job, the grade, the duty, the distance, the same bucket, and that both stand on their feet. It is checked again when a bar ends and after a hook
- The client never says how long something took, who is in handcuffs or where a case is
- Somebody who asks for something far away is reported to the anti-cheat of the core as `police`
- Reports of a player have a pause for each kind, the same thing reported again close by is one case, and the board has a limit
- Only an officer who was at the place gets a case counted. The same person who reports to the same officer again and again does not count
- An officer only gets the cases while they are on duty, and a client only gets what its grade may see
- What a charge costs and how long it lasts comes from the config. Only other numbers within the limits of the config are taken, and only from a grade that may set them
- A fine is written down before anything moves, with a reference of its own. It is asked for once, also when the server crashes or the database is away in between
- The time in jail is counted and saved by the server. Whoever gets out of the area is put back
- Nobody lets themselves out or changes their own warrant, and nothing in the records can be deleted in the game. Everything has the name of who did it
- A curfew is where the officer stands and as wide as one of the sizes in the config. The game of a player only says that they walked in, and the server looks whether they did
- Without a curfew nothing runs for anybody. With one, whoever is far away looks once in five seconds how far it is, and only from close by more often
- Handcuffs, jail, charges, warrants and closed cases are kept while the database is away, locked or read only, and written when it is back
- Open cases and curfews are only in memory. A restart of the resource or the server ends them, a case without a result, and nobody gets it counted

## Requirements

- raven_core 3.11.0 or newer with OneSync
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run, without one its part is gone:

| Resource | For what |
| --- | --- |
| [raven_hold](../raven_hold/README.md) 1.1.0 | Walking somebody along |
| [raven_inventory](../raven_inventory/README.md) 1.18.0 | Hands up, searching, robberies on the board |
| [raven_garage](../raven_garage/README.md) | Whose vehicle it is, and the pound |
| [raven_keys](../raven_keys/README.md) | Whether a vehicle is locked |
| [raven_phone](../raven_phone/README.md) 1.8.0 | Calls to 191 on the board. With 1.11.0 messages too, and its page for work notifications |
| [raven_stealjobs](../raven_stealjobs/README.md) 1.3.0 | Thefts on the board |
| [raven_gangsystem](../raven_gangsystem/README.md) | The gang or family on the card |
| [raven_agency](../raven_agency/README.md) | An entry in the menu, and pay for cases |
| [raven_billing](../raven_billing/README.md) | Fines as bills |
| [raven_banking](../raven_banking/README.md) | The account cash from fines goes into when raven_billing does not run |
| [raven_ambulance](../raven_ambulance/README.md) | Who is down, and getting up in jail |
| [raven_battleworld](../raven_battleworld/README.md) 1.0.0 | Who is in a match |
| [raven_notify](../raven_notify/README.md) | Messages, bars, and the countdown to stop a vehicle. Without it that is a card of raven_police |
| [raven_logs](../raven_logs/README.md) 1.19.0 | Logs. Without it they go to the Discord logs of the core |

## Install

1. Put `raven_police` into your resources and `ensure raven_police` after the resources above.
2. Its tables are made at the first start. `sql/raven_police.sql` has them for a server that may not make tables itself.
3. Say who may do what in `config/config.jobs.lua`.
4. Give the jobs a line in `Config.Duty.Jobs` in `config/server/duty.lua` of raven_core. A job without one is always on duty.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Menu and its key, limits, messages, logs |
| `config.features.lua` | What is on and what is off |
| `config.jobs.lua` | The rights of every job, and whether they need duty |
| `config.cuffs.lua` | Key, distance, time, what is needed for handcuffs, what does not work in them |
| `config.actions.lua` | The card, walking along, vehicles, searching, the pound |
| `config.board.lua` | The board: times, kinds of cases, results, cards, map, history |
| `config.charges.lua` | The charges and their groups, limits, the bill, cash |
| `config.jail.lua` | Times, clothes, and the places with their area |
| `config.records.lua` | Searching, and how long a warrant lasts |
| `config.curfew.lua` | Sizes, time and look of a curfew, who may stay, and the countdown to stop a vehicle |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, and how the framework and the other resources are asked |

What is wrong in the config is left out and named in the console at the start. An export whose feature is off changes nothing and answers `false`: `setCuffed` needs `cuff`, `addCase` needs `board`, `jail` needs `jail`, `isWanted` needs `wanted` and `startCurfew` needs `curfew`. Warrants are written in the records, so they need `records` as well. `html/custom.css` is loaded last, for your own colors and sizes.

### Rights

| Right | |
| --- | --- |
| `card` | Looking at the identity card of somebody |
| `cuff` | Handcuffs on and off |
| `escort` | Walking somebody in handcuffs along |
| `vehicle` | Putting them into a vehicle and taking them out |
| `search` | Searching. raven_inventory has to know the job as well |
| `owner` | Whose vehicle this is |
| `impound` | Sending a vehicle to the pound |
| `board` | Seeing the cases |
| `take` | Going to a case and closing it |
| `history` | Old cases |
| `charge` | Charging somebody, with a fine and jail |
| `change` | Setting other numbers while charging, as far as `Config.Charge.change` goes |
| `records` | Looking people up |
| `wanted` | Warrants and watches, together with `records` |
| `release` | Letting prisoners out, or giving them less time |
| `curfew` | Opening a curfew, and ending any of them |
| `chase` | The countdown to stop a vehicle |

A grade also has every right of the ones below it. F6 opens this menu for the jobs in `Config.Menu.jobs`. A job with a menu of its own can use `getActions` and `act`.

### Matches and events

While somebody is in a match of raven_battleworld, no officer handcuffs, walks along, seats, searches or charges them, and an officer in a match does none of it to others. A bar that runs ends, an officer who walks them along lets go, and a search that is open closes. `Config.Features.match = false` turns that off. Another script says the same with the export `forbidPolice`, which works either way. It is for what officers do with raven_police: a script that also wants nobody robbed, searched with `/search` or carried calls `forbidRob` of raven_inventory and `forbid` of raven_hold too, as raven_battleworld does. It is over when the match or the event ends, when the resource that said it stops, and when the player leaves the server.

raven_battleworld 1.3.0 takes in nobody who is in handcuffs or in jail. Whoever has handcuffs on when a match or an event begins all the same has them off for that time and `isCuffed` answers `false`. They are back on when it is over, also after leaving the server in the match or a crash, as long as `Config.Cuffs.rejoin` allows. Minutes of `setCuffed` and `Config.Cuffs.free` go on in the match. `setCuffed(playerId, true)` answers `false` and `"target_in_event"`, `setCuffed(playerId, false)` takes them off for good. Looking at an identity card and the export `jail` work as always.

After a restart raven_police asks raven_battleworld again. Other scripts call `forbidPolice` again on `raven_police:ready`.

```lua
exports.raven_police:forbidPolice(playerId, true)
```

## Exports

On the server:

| Export | |
| --- | --- |
| `countPolice()` | Officers on duty who can take a case |
| `hasRight(playerId, right)` | Whether a player may do something now, one of the rights above |
| `isCuffed(playerId)` | |
| `setCuffed(playerId, on, options)` | Handcuffs on or off at once. `options`: `by` the player id of an officer, `minutes` until they come off by themselves. `true`, or `false` and why |
| `forbidPolice(playerId, on)` | Nobody does anything to this player with raven_police, and they do it to nobody, until the same resource says `false`. See [Matches and events](#matches-and-events). `false` when there is no such player |
| `addCase(kind, coords, options)` | Reports something. The id of the case, or `false` and why. When it was reported already it is the id of that case |
| `closeCase(id, result)` | `result` is `"caught"`, `"fined"`, `"nobody"`, `"false"` or `"script"` |
| `takeCase(playerId, id)`, `leaveCase(playerId, id)` | An officer goes to a case or does not go there any more, as if they had done it on the board. `true`, or `false` and why. Without `id` they leave whichever they have |
| `finishCase(playerId, id, result)` | The officer who took it first says how it ended. `result` is one of `Config.Board.results` |
| `openService(service, request)` | A case for a request on a phone: `service` is the one in `Config.Kinds`, `request` is `{ ref, playerId, name, phone, coords, bucket }`. The same `ref` again is the same case. Its id, the player ids of who goes there already, the results it can have and, for a new case, `{ key, players }` with who got its card, or `false` and why |
| `getCases()` | The open cases |
| `getHistory(filter)` | Waits for the database. Old cases, the newest first. `filter`: `kind`, `officer`, `by`, `result`, `from`, `to`, `limit` |
| `jail(player, minutes, options)` | Puts somebody into jail or gives them more time there. `options`: `charges` with codes of `Config.Charges`, `place` with a name of `Config.Prisons`, `by` the player id of an officer, `note`. The minutes that were added, or `false` and why |
| `release(player, options)` | Lets somebody out. `options`: `minutes` for only so many less, `reason`, `by`. `false` when they are not in jail, and for less than one minute |
| `isJailed(player)`, `getJailTime(player)` | The time is in seconds |
| `isWanted(player)` | `"warrant"`, `"watch"` or `false` |
| `getRecord(player)` | Waits for the database. `{ identifier, name, times, jailed, fines, owed, left, wanted, records }` |
| `inCurfew(coords, bucket)` | The curfew a place lies in, or `false`. Without `bucket` in all of them |
| `getCurfews()` | `{ { id, coords, radius, name, bucket, at, till, by, byName }, ... }`. `name` is `nil` when it is called like its street |
| `startCurfew(coords, radius, options)` | 5 to 1000 meters. `options`: `name`, `minutes`, `bucket`, `by`. Its id, or `false` and why |
| `stopCurfew(id)` | `false` when there is none |
| `getWork(since, to)` | Waits for the database. What was worked on between two moments of `os.time`, for the pay of raven_agency. `nil` and why when it is not sure, ask again then |

`kind` is an `id` of `Config.Kinds`. The options of `addCase` are all optional: `by` the player id of who reports, `name`, `phone`, `title`, `note`, `weapon` as a hash, `blur` in meters and `bucket`.

```lua
local id, why = exports.raven_police:addCase("other", GetEntityCoords(ped), { title = "Alarm in the jewelry store", blur = 15 })
```

`getWork` answers a list of `{ id, at, paid, about, crew = { { member, name, counts, seconds } } }`. `paid` is always 0 for a case. A charge is an entry of its own with `counts` false for the officers of the case it belongs to, or for the one who charged. It comes when it was written and again whenever its fine was paid, in parts or as a whole. `paid` is everything that was paid of it up to now, 0 when nothing was or when it was paid back, so the same `id` takes the place of the one before and is not added to it.

On the client:

| Export | |
| --- | --- |
| `getActions()` | What the player may do now, in the order of the menu: `{ { id, label }, ... }` |
| `act(id)` | Does one of them: `card`, `cuff`, `escort`, `vehicle`, `search`, `owner`, `impound`, `curfew` or `board` |
| `openMenu()`, `openBoard()` | |
| `getKinds()` | The kinds of cases the own player gets cards for while on duty: `{ { id, label }, ... }` |
| `isCuffed()` | Whether the own player is in handcuffs |
| `isJailed()`, `getJailTime()` | The own player. The time is in seconds |
| `inCurfew()` | The name of the curfew the own player is in, or `false`. It only goes by the place: the game knows neither routing buckets nor who may stay, ask the server for that |

### Events

On the server. A case is what `getCases` answers for one.

| Event | |
| --- | --- |
| `raven_police:ready` | Everything is loaded |
| `raven_police:cuffed` | `playerId, on, by`. `by` is the player id of the officer or `nil` |
| `raven_police:caseAdded` | `case` |
| `raven_police:caseTaken`, `raven_police:caseLeft` | `case, playerId` |
| `raven_police:caseClosed` | `case`, as in `getHistory` |
| `raven_police:charged` | `record, playerId`. `record` is one of the records of `getRecord` |
| `raven_police:jailed` | `identifier, playerId, minutes, by` |
| `raven_police:released` | `identifier, playerId, how, by`. `how` is `"time"`, `"officer"` or `"script"` |
| `raven_police:wanted` | `entry, on`. `entry` is `{ kind, identifier, name, reason, at, till, by, byName }` |
| `raven_police:curfew` | `area, on, playerId`. `area` is what `getCurfews` answers for one |

On the client `raven_police:state` says with `true` or `false` that the own player got handcuffs or lost them, `raven_police:prisoner` that they went to jail or left it, and `raven_police:inCurfew` has the name of the curfew they walked into, or `false`.

### Hooks

In `config/functions/`. On the server `WillCuff`, `WillAct`, `WillTake`, `WillCharge`, `WillJail` and `WillCurfew` can refuse and say why. `Cuffed`, `Acted`, `CaseAdded`, `CaseTaken`, `CaseClosed`, `Charged`, `Jailed`, `Released`, `Wanted` and `Curfew` tell what happened. `IsDead`, `HandsUp`, `IsLocked` and `Photo` answer a question. On the client `CanOpenMenu` can refuse, `OnCuffed`, `OnJailed`, `OnCurfew` and `NewCase` tell what happened, and `Notify`, `Progress`, `StopProgress`, `Countdown`, `StopCountdown`, `OpenAgency` and `HasAgency` do the work.

## Tests

From the root of the repository:

```sh
npm install --prefix tools/loadtest
node tools/unit/run.js "[raven]/raven_police/tests/cases_test.lua"
npm install --prefix "[raven]/raven_police/web"
node --test "[[]raven]/raven_police/web/tests/*.test.mjs"
```

`npm run dev` in `web/` shows the window in a browser with made up data: `?screen=board`, `alerts`, `card`, `jail`, `curfew` or `chase`, and `view=charge`, `prisoners` or `records`. `npm run build` writes `html/`.
