# raven_police

What officers do on the street, on raven_core: handcuffs, identity cards, walking somebody along, searching, vehicles, and a board of cases that everything reported ends up on. The server decides all of it, and what an officer worked on is written down for their pay.

## Features

- A menu on F6 with everything a job may do. Handcuffs have a key of their own, J
- Handcuffs need a reason: hands up, lying on the ground, or a hit with a stun gun. They stay on after leaving the game and after a restart
- An identity card on the screen with name, job, and the gang or family with its logo
- Walking somebody in handcuffs along, and putting them into a vehicle and out of it
- Searching somebody, looking up whose vehicle it is, and sending it to the pound
- A board on F5 with a map: calls to 191, robberies, thefts and whatever a script reports. The place can be blurred, and the pin never follows the suspect
- A small card for every new case. ALT and its number takes it and marks the way
- Several officers for one case, the first one has it. Every player can turn off the cards of some kinds for themselves
- A result for every case, and a history by kind, person and time
- Rights of every job by grade in one table
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## The server decides

- Every request is checked on the server: the job, the grade, the duty, the distance, the same bucket, and that both stand on their feet. It is checked again when a bar ends and after a hook
- The client never says how long something took, who is in handcuffs or where a case is
- Somebody who asks for something far away is reported to the anti-cheat of the core as `police`
- Reports of a player have a pause for each kind, the same thing reported again close by is one case, and the board has a limit
- Only an officer who was at the place gets a case counted. The same person who reports to the same officer again and again does not count
- An officer only gets the cases while they are on duty, and a client only gets what its grade may see
- Handcuffs and closed cases are kept while the database is away, locked or read only, and written when it is back
- Open cases are only in memory. A restart of the resource or the server ends them without a result, and nobody gets them counted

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
| [raven_phone](../raven_phone/README.md) 1.8.0 | Calls to 191 on the board |
| [raven_stealjobs](../raven_stealjobs/README.md) 1.3.0 | Thefts on the board |
| [raven_gangsystem](../raven_gangsystem/README.md) | The gang or family on the card |
| [raven_agency](../raven_agency/README.md) | An entry in the menu, and pay for cases |
| [raven_ambulance](../raven_ambulance/README.md) | Who is down |
| [raven_notify](../raven_notify/README.md) | Messages and bars |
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
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, and how the framework and the other resources are asked |

What is wrong in the config is left out and named in the console at the start. Exports still work while the feature for players is off, except that `setCuffed` puts no handcuffs on without `cuff`. `html/custom.css` is loaded last, for your own colors and sizes.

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

A grade also has every right of the ones below it. F6 opens this menu for the jobs in `Config.Menu.jobs`. A job with a menu of its own can use `getActions` and `act`.

## Exports

On the server:

| Export | |
| --- | --- |
| `countPolice()` | Officers on duty who can take a case |
| `hasRight(playerId, right)` | Whether a player may do something now, one of the rights above |
| `isCuffed(playerId)` | |
| `setCuffed(playerId, on, options)` | Handcuffs on or off at once. `options`: `by` the player id of an officer, `minutes` until they come off by themselves. `true`, or `false` and why |
| `addCase(kind, coords, options)` | Reports something. The id of the case, or `false` and why. When it was reported already it is the id of that case |
| `closeCase(id, result)` | `result` is `"caught"`, `"fined"`, `"nobody"`, `"false"` or `"script"` |
| `getCases()` | The open cases |
| `getHistory(filter)` | Waits for the database. Old cases, the newest first. `filter`: `kind`, `officer`, `by`, `result`, `from`, `to`, `limit` |
| `getWork(since, to)` | Waits for the database. What was worked on between two moments of `os.time`, for the pay of raven_agency. `nil` and why when it is not sure, ask again then |

`kind` is an `id` of `Config.Kinds`. The options of `addCase` are all optional: `by` the player id of who reports, `name`, `phone`, `title`, `note`, `weapon` as a hash, `blur` in meters and `bucket`.

```lua
local id, why = exports.raven_police:addCase("other", GetEntityCoords(ped), { title = "Alarm in the jewelry store", blur = 15 })
```

`getWork` answers a list of `{ id, at, paid, about, crew = { { member, name, counts, seconds } } }`. `paid` is always 0 for a case.

On the client:

| Export | |
| --- | --- |
| `getActions()` | What the player may do now, in the order of the menu: `{ { id, label }, ... }` |
| `act(id)` | Does one of them: `card`, `cuff`, `escort`, `vehicle`, `search`, `owner`, `impound` or `board` |
| `openMenu()`, `openBoard()` | |
| `isCuffed()` | Whether the own player is in handcuffs |

### Events

On the server. A case is what `getCases` answers for one.

| Event | |
| --- | --- |
| `raven_police:ready` | Everything is loaded |
| `raven_police:cuffed` | `playerId, on, by`. `by` is the player id of the officer or `nil` |
| `raven_police:caseAdded` | `case` |
| `raven_police:caseTaken`, `raven_police:caseLeft` | `case, playerId` |
| `raven_police:caseClosed` | `case`, as in `getHistory` |

On the client `raven_police:state` says with `true` or `false` that the own player got handcuffs or lost them.

### Hooks

In `config/functions/`. On the server `WillCuff`, `WillAct` and `WillTake` can refuse and say why. `Cuffed`, `Acted`, `CaseAdded`, `CaseTaken` and `CaseClosed` tell what happened. `IsDead`, `HandsUp`, `IsLocked` and `Photo` answer a question. On the client `CanOpenMenu` can refuse, `OnCuffed` and `NewCase` tell what happened, and `Notify`, `Progress`, `StopProgress`, `OpenAgency` and `HasAgency` do the work.

## Tests

From the root of the repository:

```sh
npm install --prefix tools/loadtest
node tools/unit/run.js "[raven]/raven_police/tests/cases_test.lua"
npm install --prefix "[raven]/raven_police/web"
node --test "[[]raven]/raven_police/web/tests/*.test.mjs"
```

`npm run dev` in `web/` shows the window in a browser with made up data: `?screen=board`, `alerts` or `card`. `npm run build` writes `html/`.
