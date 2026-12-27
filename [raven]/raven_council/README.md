<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_council</h1>
<p align="center">The menu of the city council, and community service that goes on after leaving the game.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

The menu of the city council, and community service: somebody picks up rubbish on a beach until they are done, also after leaving the game and after a restart of the server.

There is no window of its own. The menu is drawn by raven_menu, messages and texts by raven_notify, and the page for gangs is the one of raven_gangsystem.

## Features

- One menu on F6 for whoever is in the council and on duty
- In it: the card, searching, escorting and the curfew of raven_police, writing a bill, the page for gangs, and the agency. A line is only there while its resource runs
- Community service of 1 to 100 tasks with a reason, for somebody who stands close or by server id, on one of the places in the config
- The server picks another spot each time, for each player on their own
- No vehicles, punching or shooting until it is done, and whoever leaves the place is brought back
- A text on the screen says what to do and how much is left, with an arrow, the rubbish itself and a mark on the map
- The council adds tasks, takes some off and ends it early, and a history says who ordered what
- The police can use it as well, for example instead of jail. Off at first
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## The server decides

- The client only says that the key was pressed. The server knows the spot, looks at where the player is before the task and all through it, and keeps the time. The number of finished tasks never comes from a client
- Whoever is at the next spot sooner than anybody can run there does not get it counted
- Dying, a vehicle, walking away and stopping end a task, and it does not count
- The job, the grade and duty are looked at for every request, and again after a hook was asked
- Two of the council at the same moment give it once, the second one reads that there is one already
- Nobody gives, changes or ends their own, also not that of their other character
- The anti-cheat of raven_core is told before the server moves somebody, until they were outside `Config.Watch.strikes` times without staying. It also hears of requests the menu never sends

## Requirements

- raven_core 3.11.0 or newer with OneSync
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_menu](../raven_menu/README.md) | Draws the menu. Any other resource that draws the menus of `ESX.UI.Menu` works too |
| [raven_notify](../raven_notify/README.md) | Messages, the text during community service and the bar of a task |
| raven_police | The card, searching, escorting and the curfew. What the council may use there is in its own config |
| [raven_billing](../raven_billing/README.md) 1.2.2 | Writing a bill |
| [raven_banking](../raven_banking/README.md) 1.7.1 | The account the bills of the council go to |
| [raven_gangsystem](../raven_gangsystem/README.md) | The page for gangs |
| [raven_agency](../raven_agency/README.md) | Duty and members |
| [raven_hold](../raven_hold/README.md) | Nobody carries somebody with community service away |
| [raven_logs](../raven_logs/README.md) | Logs. Without it they go to the Discord logs of the core |

raven_banking, raven_billing and raven_logs know the council from the versions 1.7.1, 1.2.2 and 1.17.0. In a config you already changed, copy the entry `council` from the new one.

## Install

1. Put `raven_council` into your resources and `ensure raven_council` after raven_core and raven_menu.
2. Its tables are made at the first start. `sql/raven_council.sql` has them for a server that may not make tables itself.
3. Make the job `council` with its grades before raven_banking starts, it gives an account only to jobs that are there. Or name another job in `config/config.council.lua`. For duty it needs a line in `Config.Duty.Jobs` in `config/server/duty.lua` of raven_core. A job without one is always on duty.
4. Walk over your beach once and look whether the spots in `config/config.places.lua` fit your map.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Command and key of the menu, its lines and their order, messages, history, logs |
| `config.features.lua` | What is on and what is off |
| `config.council.lua` | Which jobs are the council, which are the police, and what each grade may do |
| `config.service.lua` | How many tasks, the reason, how long a task takes, the rubbish, how the server watches |
| `config.places.lua` | Where it is done: the place, how far somebody may go, and the spots |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, messages, and how the framework and the other resources are asked |

What is wrong in the config is left out and named in the console at the start.

### Rights

| Right | |
| --- | --- |
| `menu` | The menu of the council |
| `see` | Who has community service and how much is left |
| `give` | Giving it |
| `change` | Adding tasks and taking some off |
| `cancel` | Ending it early, also by taking all of it off |
| `log` | The history |

A grade also has every right of the grades below it.

### For the police

Turn on `police` in `config.features.lua` and set the grades in `Config.Police`. They open community service with the command `/service`, or from a menu of another script:

```lua
-- client
if exports.raven_council:mayGive() then
    exports.raven_council:openService()
end

-- server, with the rules of the menu for the officer
local ok, why = exports.raven_council:giveService(targetId, 30, "Speeding", { by = source })
```

Whoever is in jail is not brought to the beach until they are out, as long as the jail has the export `isJailed` of raven_police. For another one see `Config.IsHeld` in `config.others.server.lua`.

## Exports

On the server. A `target` is a player id as a number, or the identifier of a character as a string, so it can be somebody who is away. What changes something answers `true`, or `false` and why: a key of `config.locale.lua`, or the text of a hook. Everything marked with "waits" asks hooks or the database, call it in a thread. Until `raven_council:ready` they answer `false, "not_ready"`.

| Export | |
| --- | --- |
| `giveService(target, count, reason, options)` | Waits. `options.by` is the player id of who orders it, held to the rules of the menu. Without it the script may do everything. `options.place` is the name of a place, without it any of them |
| `changeService(target, count, options)` | Waits. Adds tasks, or takes some off with a number below 0. All of them ends it. `options.by` as above |
| `endService(target, options)` | Waits. `options.by` as above |
| `getService(target)` | The service, or `nil` |
| `getServices()` | A list of everybody who has one, also of who is away |
| `getHistory(filter)` | Waits. The newest first: a list of `{ id, service, at, kind, about, aboutName, by, byName, count, reason }`, or `nil` when the database does not answer. `kind` is `"given"`, `"added"`, `"removed"`, `"cancelled"` or `"done"`. `filter`: `target`, `before` the last `id` that was seen, `limit` up to 100 |
| `can(playerId, right)` | Whether a player may do something right now, one of the rights above |

A service is `{ id, identifier, name, playerId, total, done, left, reason, place, by, byName, at }`. `playerId` is `nil` while they are away, `by` is `nil` when a script gave it.

On the client: `openMenu()`, `openService()`, `mayGive()`, and `getService()` with `{ left, total, coords }` of this player or `nil`.

### Events

On the server. `order` is `{ by, byName, count }`.

| Event | |
| --- | --- |
| `raven_council:ready` | Everything is loaded |
| `raven_council:given` | `service, order` |
| `raven_council:changed` | `service, order`. `count` is below 0 when tasks were taken off |
| `raven_council:taskDone` | `service`, after each task |
| `raven_council:ended` | `service, order, how`. `how` is `"done"` or `"cancelled"` |

### Hooks

In `config/functions/config.functions.server.lua`: `WillGive` and `WillChange` can refuse, `Given`, `Changed` and `Done` tell afterwards, and `IsAway` keeps somebody from being brought back while your own script has them somewhere else. On the client `Notify`, `ShowText`, `HideText`, `Progress` and `StopProgress` draw everything, `CanOpenMenu` can keep the menu closed, `OnService` and `OnServiceEnd` tell when it begins and ends.

## When something goes wrong

- Every open service is read once at the start and kept in memory. Each change is written right away, one after the other. While the database is away everybody goes on, and what happened is written when it is back
- A crash loses what was not written yet, usually nothing
- Without the tables nobody can give service, and nothing is guessed. It is tried again until it works
- A place that is not in the config any more becomes the first one that is

## Load

- Nothing runs for players without community service, on the server and on the client
- With it one loop on the server looks at all of them every 2 seconds. A task that runs looks at its player twice a second
- Messages are numbers, the texts stay on the client

## Tests

```shell
node tools/unit/run.js "[raven]/raven_council/tests/work_test.lua"
```

`tests/world.lua` is a server in memory with players who walk, drive, die and leave, and a database that can fail at every step.
