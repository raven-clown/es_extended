<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_ambulance</h1>
<p align="center">Down, called, treated and up again, with a dispatch for the medics.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/ambulance.webp" width="860" alt="The dispatch of the medics"></p>
<p align="center">
  <img src="../../docs/media/ui/ambulance-line.webp" width="426" alt="What a player who is down sees">
  <img src="../../docs/media/ui/ambulance-ring.webp" width="426" alt="The panel of an event, with a ring that runs out">
</p>
<p align="center"><sub>The dispatch of the medics, what a player who is down sees, the panel of an event, with a ring that runs out. The names and numbers are samples.</sub></p>

Being down and getting up again on raven_core. The server confirms a death and keeps its time, the player gets a small panel with what they can do, medics treat for a bill and see every call on a map, and every case is written down. Event scripts bring their own buttons and places.

It replaces esx_ambulancejob. Stop that one first.

## Features

- A panel at the bottom of the screen with a heartbeat line, the time until getting up, how many medics are on duty and how far the next one is. A button that has to wait shows its time
- Calling a medic, calling the own gang, moving a body that is stuck, and giving up to wake up at the nearest hospital. A button that can do nothing is not shown
- The camera turns around the body, the world behind it loses its colors
- The time depends on how many medics are on duty. Jobs like the police can have a time of their own
- Leaving, joining again and a restart keep the state and the time
- Two more panels for events: one with a ring that runs out, and one for team fights with how many of the team still stand, how far the nearest one is, who did it and watching the others
- A menu for medics on duty: identity card, bringing back one person or everybody around, health, a saline drip, writing a bill, carrying, and laying bodies down in front
- What a revive costs is chosen from a list, the fee goes out as a bill for the account of the ambulance
- Every case is written down with place, times, medic and fee
- Places where players treat themself while no medic is on duty, off at first
- A dispatch for medics: every call and every colleague on a map, a queue that asks one medic after the other, and small cards on the screen for the answer, the way and the own place in the queue. Whoever called sees their place in the line and who is coming. Off at first
- A price for each part of the map, a page of old cases, what each medic did, and a list of patients to be careful with. Each of them is off at first
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## The server decides

- A death counts when the server reads it from the health of the player. It alone sets `Player(id).state.isDead`, any other value is put back
- Every button is checked again on the server: whether the player is down, the waiting time, the lives, the place
- A treatment is checked at the start and at the end. Items are taken only when it worked, and one person is treated by one medic at a time
- A case of the dispatch never has more medics than it asked for, also when two of them take it in the same moment. Rights, distance and the turn are looked at again when the answer comes
- With zones the price comes from where the patient lies, not from what the medic sends
- A fee is written down with the case before a bill is written. After a crash it goes on where it stopped, once
- raven_core is told before somebody is moved, so its protection does not take it for a teleport

## Requirements

- raven_core 3.11.0 or newer with OneSync
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_menu](../raven_menu/README.md), or another menu for `ESX.UI.Menu.Open("default", ...)` | The menu of medics. Without one it does not open |
| [raven_billing](../raven_billing/README.md) 1.2.0 | Fees as bills. Without it cash is taken, as much as the player has |
| [raven_banking](../raven_banking/README.md) | The account that gets the cash when raven_billing is missing |
| [raven_gangsystem](../raven_gangsystem/README.md) | Calling the gang. Without it the button is gone |
| [raven_hold](../raven_hold/README.md) | Carrying. Without it the entry is gone |
| [raven_notify](../raven_notify/README.md) | Messages, the bar while treating and the text at a place |
| [raven_phone](../raven_phone/README.md) | The number of whoever called, in the dispatch. Without it none is shown. With 1.11.0 calls and messages to 1669 are cases, and medics choose their notifications there |
| [raven_logs](../raven_logs/README.md) | Logs, see below. Without it they go to the Discord logs of the core |

[raven_useitems](../raven_useitems/README.md) 2.5.0 and [raven_admin](../raven_admin/README.md) 1.11.0 bring players back through raven_ambulance by themselves.

raven_logs has the category `ambulance` from 1.15.0. In an older one, or in a config you already changed, add this to `Config.Categories` in its `config/config.general.lua`, otherwise the lines are under `default`:

```lua
ambulance = { webhook = "raven_logs_ambulance", color = "red", discord = false, keep = 90 },
```

## Install

1. Stop esx_ambulancejob and every other script with a death screen.
2. The job `ambulance` has to be in your `jobs` and `job_grades`. Other names go into `Config.Medics`.
3. Import `sql/items.sql`, or put the names of your own items into `config/config.treatments.lua`.
4. Add it to `server.cfg` after the resources it uses:

   ```
   ensure raven_lib
   ensure raven_core
   ensure raven_billing
   ensure raven_gangsystem
   ensure raven_ambulance
   ```

The tables are made on the first start, or run `sql/raven_ambulance.sql` yourself.

### From 1.1.0

Replace the files and restart. The first start adds the column `changed` to the cases.

Who keeps their own `config` folder has to replace `config/config.database.lua` and `config/functions/config.others.server.lua`, and to put their own changes into the new files again. `billJudged` is new in `config/config.events.lua`.

### From 1.0.0

Replace the files and restart. The first start adds what the tables are missing and takes over the cases that are there. Nothing new is on: turn on `dispatch`, `zones`, `history`, `stats`, `blacklist` and `calm` in `config/config.features.lua`.

Who keeps their own `config` folder has to add `config/config.dispatch.lua`, and to replace `config/config.database.lua`, `config/config.locale.lua` and everything in `config/functions/`. The old ones do not know the new queries and texts. Put your own changes into the new files again.

## Dispatch

`F5` or the menu opens the window for medics on duty. Everything about it is in `config/config.dispatch.lua`.

- A medic enters the queue in the window, or by coming on duty with `join = true`. Who is asked for a case is decided by `pick`: whoever is free the longest, the nearest one, whoever looks after that part of the map, or nobody at all with `"manual"`
- The medic who is asked answers with `E` or `Q`. No answer in 15 seconds counts as a no, the next one is asked and this one goes to the end of the queue
- While somebody of the queue can be asked, the other medics only see the case in the window. When nobody can, all of them get the call
- Everybody who is down close to each other is one case. A medic on the way asks for one more with `H`
- A medic who does not move for three minutes, goes down, leaves or gives up loses the case, and it goes to the next one
- Medics of a high enough grade send others to a case and turn the queue off and on
- `calm` stops somebody from calling for a while who gave up again and again while a medic was on the way
- Who calls or writes to 1669 on raven_phone is a case too, at the place they did it from. When they are down they keep the case they have. `service = false` at `dispatch` turns it off. The medic who goes there calls them back from the case
- Medics choose on the phone what they hear of. Who turned the question of the queue off is skipped

The map is drawn. `picture` puts one of your own in its place.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Who is a medic, hospitals, money, how long cases are kept, messages, logs |
| `config.features.lua` | What is on and what is off |
| `config.death.lua` | How a death is found, the times, giving up, keys, the screen and the camera |
| `config.treatments.lua` | The menu, prices, treatments, carrying, gathering, the places for treating oneself |
| `config.calls.lua` | Waiting time and blips of the calls |
| `config.dispatch.lua` | The dispatch, its keys and cards, the zones and their prices, the pages, the blacklist |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, and how the framework, the bills, the bank, the gangs and carrying are asked |

What is wrong in the config is left out and named in the console at the start. `html/custom.css` is loaded last, for your own colors and sizes.

A script that brings players back without telling raven_ambulance looks like somebody who got up by themself: they are laid down again. Let it call the export `revive`, or set `Config.Death.others` to `"accept"`.

## Exports

On the server. What changes something answers `true`, or `false` and why. Call `revive`, `acceptCase` and what reads old cases in a thread, they may wait.

| Export | |
| --- | --- |
| `isDown(player)` | |
| `getDown(player)` | `nil` or `{ id, playerId, identifier, name, since, till, left, kind, coords, cause, killer, called, mode }`. `killer` is a player id. It is `nil` when nobody did it, for example after a fall, fire, drowning, a car without a driver or their own weapon, when the game does not name the source, when that player already left, and for a death from before a restart |
| `revive(player, options)` | Brings somebody back. `options`: `by` a player id, `how` is `"admin"`, `"item"` or `"script"`, `health` and `armour` in percent, `at` a vector4, `place` a text for the case |
| `heal(player, options)` | For somebody who is not down. `health` in percent on top, `armour` in percent |
| `setMode(player, mode)` | The buttons and places of an event, see below |
| `clearMode(player)` | Only clears a mode of the resource that calls it |
| `countMedics()` | Medics on duty |
| `isMedic(player)` | |
| `call(player, who)` | Calls `"medic"` or `"gang"` for a player who is down |
| `getCases()` | The cases of the dispatch, the one that waits the longest first: `{ id, patients, medics, coords, called, zone, want, note }` |
| `acceptCase(player, id)` | Gives a case to a medic, as if they had taken it out of the list |
| `leaveCase(player, id)` | The medic does not go there any more. Without `id` it is whichever they have. `true`, or `false` and why |
| `openService(request)` | A case for a request on a phone, `{ ref, playerId, name, phone, coords, bucket }`. The same `ref` again is the same case, and somebody who is down has the one they are in. Its id and the player ids of the medics who go there already, or `false` and why |
| `addCase(case)` | A case without a player who is down, `{ name, coords, seconds, note, bucket }`. Answers its id. After `seconds` it is over by itself |
| `closeCase(id, player)` | Ends a case of `addCase`. With a player it counts for that medic |
| `getHistory(filter)` | Old cases, the newest first. `filter`: `medic`, `patient`, `zone`, `from`, `to`, `how`, `failed`, `limit` |
| `getMedicStats(medic, from, to)` | What a medic did between two days: `{ cases, arrive, finish, skips, duty, fees }`. `medic` is a player id or an identifier |
| `countCases(from, to, medic)` | How many cases count for each medic, for a bonus or a wage: a list of `{ medic, name, cases, treated }`, the most cases first. See below |
| `getWork(since, to)` | Each case with its crew and what was paid for it, for a script that pays wages. See below |

```lua
exports.raven_ambulance:revive(source, { how = "script", health = 100, at = vector4(298.6, -584.6, 43.2, 70.0) })

local id = exports.raven_ambulance:addCase({ name = "Car crash", coords = vector3(215.0, -810.0, 30.7), seconds = 600 })
exports.raven_ambulance:closeCase(id, medicId)
```

`countCases` takes two moments of `os.time`. `from` counts and `to` does not, so two spans next to each other never have a case twice. `medic` is an identifier, without it everybody is in the list. `cases` are those the medic was at, `treated` those of them they treated. The same medic and patient again within `Config.Cases.again` minutes do not count. It waits until every case from before `to` is written down and answers `nil, "database"` when that takes too long, ask again later then. `from` has to be inside of `Config.Cases.days`, older cases are deleted.

```lua
local week = 7 * 86400
local rows, why = exports.raven_ambulance:countCases(start, start + week)
```

`getWork` answers the cases that ended, or whose payment changed, from `since` up to `to`. `since` counts and `to` does not, and `to` can not be later than now.

```lua
{
    id = 4182,              -- the case, never used again for another one
    at = 1798218089,        -- when it ended
    paid = 2000,            -- all that was paid for it so far, 0 after a cancelled bill
    about = "char1:abc",    -- the patient, "" for a case of a script
    crew = {                -- the one who took it first
        { member = "char1:def", name = "Kit Arden", counts = true, seconds = 95 },
    },
}
```

- A case comes again when its bill is paid later, costs something else or is cancelled. `paid` is the whole sum each time, so write down how much of each `id` you have counted and take the difference
- Ask from the `to` of the last answer on, then nothing is missed. After `nil, "database"` it is not sure what is in the table: pay nothing and ask again later with the same `since`
- `counts` is false for the same medic and patient again within `Config.Cases.again` minutes. `seconds` is the time from taking the case to arriving, nil when nobody measured it
- Who never arrived and who treated themself is not in the crew. A case without a crew is not in the list
- What was paid while raven_ambulance or the database was away is caught up afterwards. Those cases come in the answer for the time in which that happened. After a start every bill that is not paid yet is compared with raven_billing, and the paid ones of the last `Config.Settle.days` days. An older one that was cancelled while raven_ambulance was not running stays as it was
- A case is deleted after `Config.Cases.days` days. Whatever is paid for it later is not in any answer

On the client: `isDown()`, `openMenu()`, `openDispatch()` and `getNotices()`, which has the notifications a medic can turn off on a phone, `"down"` and `"queue"`. The state bag `isDead` of a player can be read everywhere.

### Events of your own

`setMode` works before a player goes down and while they are down. With a mode the normal calls, giving up and the normal time are replaced by its buttons.

```lua
exports.raven_ambulance:setMode(playerId, {
    name = "airdrop",           -- comes back in the events
    label = "Airdrop",          -- on the screen
    style = "ring",             -- "ring" or "battle"
    lives = 3,                  -- respawns, nil has no limit
    actions = {
        { id = "back", kind = "respawn", wait = 5, at = vector4(1200.0, -3100.0, 5.9, 90.0), health = 100, armour = 50 },
        { id = "help", kind = "help" },
        { id = "vote", kind = "custom", label = "Next round", count = { 3, 8 } },
        { id = "go", kind = "leave", hold = 2 },
    },
    team = { 1, 2, 3 },         -- player ids, for who is alive and who is called for help
})
```

| Field | |
| --- | --- |
| `ends` | Seconds until the event is over, for the clock on the screen |
| `watch` | `true` lets a player look at teammates who stand |
| `killer` | `true` shows who did it, with weapon and health |
| `treat` | `false` keeps medics and items away. Staff can always help |
| `call` | `true` lets players call a medic |
| `expire` | `true`: players also get up when the normal time is over |
| `save` | `false`: not kept over leaving and a restart |
| `record` | `false`: not written down as a case |

An action has a `kind`: `"respawn"` and `"leave"` move the player, `"help"` calls the team, `"custom"` only tells your script. There are 6 actions at most.

| Field of an action | |
| --- | --- |
| `id` | Your name for it, comes back in `raven_ambulance:chose` |
| `label`, `note` | The text on the button, and a short one next to it |
| `key` | Another key of `Config.Keys` than the usual one of its kind |
| `wait` | Seconds after the death until it works |
| `hold` | Seconds the key is held |
| `on` | `false` hides it and refuses it |
| `at` | Where the player gets up. `"respawn"` without it is on the spot, `"leave"` at the nearest hospital |
| `health`, `armour` | Percent after getting up |
| `fee` | What it costs, as a bill or in cash like every other fee |
| `count` | `{ 3, 8 }`: how many already chose it, for a vote. Set the mode again when it changes |

Setting a mode with the same `name` again only updates the screen: used lives and the waiting time stay. A mode belongs to the resource that set it and is gone when that resource stops or the player leaves.

### Events

On the server.

| Event | |
| --- | --- |
| `raven_ambulance:ready` | Every player is known again after a start. Set your modes here |
| `raven_ambulance:downed` | `playerId, down` |
| `raven_ambulance:revived` | `playerId, how, by, down`. `how` is `medic`, `group`, `expired`, `giveup`, `respawn`, `leave`, `admin`, `item`, `script` or `accepted` |
| `raven_ambulance:expired` | `playerId, down`. The time was over, `revived` comes right after it |
| `raven_ambulance:called` | `playerId, who, down` |
| `raven_ambulance:chose` | `playerId, mode, action, kind`. A button of a mode, after it happened |
| `raven_ambulance:treated` | `medicId, playerId, what` |
| `raven_ambulance:taken` | `medicId, case`. A medic is on the way, `case` is what `getCases` answers for one |
| `raven_ambulance:arrived` | `medicId, id` |
| `raven_ambulance:released` | `medicId, id, why`. `why` is `stalled`, `down`, `left` or `gave_up` |
| `raven_ambulance:closed` | `case`, after it is written down. The same as one of `getHistory` |

Somebody who leaves the server while down sends no `revived`. On the client `raven_ambulance:state` tells with `true` or `false` that the own player went down or got up.

### Hooks

In `config/functions/`. On the server `WillRevive`, `WillCall`, `WillTreat` and `WillTake` can refuse and say why, `Downed`, `Revived`, `Expired`, `Chose`, `Treated`, `Taken` and `CaseClosed` tell what happened. On the client `CanOpenMenu` can refuse, `OnDown`, `OnUp` and `OnAsked` tell what happened, and `Notify`, `ShowText`, `HideText`, `Progress`, `StopProgress`, `CanBill` and `WriteBill` do the work.

## Tests

```sh
cd ../../tools/loadtest && npm install
node ../unit/run.js "[raven]/raven_ambulance/tests/treat_test.lua"
cd "../../[raven]/raven_ambulance/web" && npm install && node --test
```

`fees_test.lua` stops the server at every step of a fee. `npm run dev` in `web/` shows the panels in a browser with made up data: `?screen=line`, `ring`, `battle` or `desk`. `npm run build` writes `html/`.
