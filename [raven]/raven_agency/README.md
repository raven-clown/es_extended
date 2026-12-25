# raven_agency

The jobs people work for together, on raven_core: police, medics, a council, or any other job. The server counts how long everybody is on duty, leaders invite, promote and throw out in one window, also while the other person is away, and everything that happened is written down.

An agency is a job of the framework. Its members are whoever has that job, so there is no second list that can be wrong, and no second job for people off duty.

## Features

- Points where members come on duty and leave it, with a circle on the ground and a key every player can change
- Hours on duty, counted by the server. Leaving the game, changing the character and changing the job end a shift, joining again never counts a second twice, and a crash loses a minute, five at most when you set it that way. While the database does not answer nothing can be written down, so a crash in that time loses what is not in it yet
- Time in one place does not count, and can end the shift
- Items for the time on duty that are taken back afterwards. Off at first
- A window with three pages. The overview has the members, who is on duty, the hours of seven days and the account. The members have their rank, number, hours of this week and when they were on duty last. The history has the last 90 days
- Inviting somebody who stands close, or by server id. They see a card and say yes or no themselves
- Changing the rank, throwing out with a reason and leaving. The first two also work for members who are away
- What each rank may do is set in the config, for all agencies or for each
- The account of the agency with a button that opens the bank. This resource never moves money
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## The server decides

- Every request is checked again on the server: the same agency, the right for it, a rank above the other person, a new rank below the own one, never oneself, and room for one more
- An invitation is looked at again when the answer comes. Two people who say yes at the same moment never get the same last place
- The job of somebody who is away is changed in the database while raven_core holds their character, and only when it still is what was read. Whoever joins in that moment waits for it and comes in with the new job
- Hours come from the server alone, the client never sends any
- A window only gets what the rank may see: how long others worked, the money and the history of others are not sent to somebody without the right. Everybody with `see` gets who is on duty and since when, when each member was on duty last, when they joined and when their rank changed
- The rank is looked at again after everything was read, so whoever is thrown out in that moment gets nothing

## Requirements

- raven_core 3.11.0 or newer with OneSync
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_banking](../raven_banking/README.md) 1.7.0 | What is in the account, and the button to it. Without it the card is gone |
| [raven_phone](../raven_phone/README.md) | The number of each member. Without it the column is gone |
| [raven_notify](../raven_notify/README.md) | Messages and the text at a point |
| [raven_logs](../raven_logs/README.md) | Logs, see below. Without it they go to the Discord logs of the core |

raven_logs has the category `agency` from 1.16.0. In an older one, or in a config you already changed, add this to `Config.Categories` in its `config/config.general.lua`, otherwise the lines are under `default`:

```lua
agency = { webhook = "raven_logs_agency", color = "blue", discord = false, keep = 180 },
```

## Install

1. Put `raven_agency` into your resources and `ensure raven_agency` after raven_core, raven_banking and raven_phone.
2. Its tables are made at the first start. `sql/raven_agency.sql` has them for a server that may not make tables itself.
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
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query, and how the job of somebody who is away is changed |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, and how the framework, the bank and the phone are asked |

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

A rank also has every right of the ranks below it. Nobody gives a rank as high as their own, so the highest one only comes from an admin or from a script.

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
| `getHistory(agency, filter)` | Waits. The newest first: a list of `{ id, at, kind, by, byName, about, aboutName, a, b, reason }`, or `nil`. `filter`: `member` an identifier, `kind` is `"people"` or `"duty"`, `before` the last `id` that was seen |
| `open(playerId, page)` | Opens the window for a player. `page` is `"overview"`, `"members"` or `"history"` |

`getHours` takes two moments of `os.time`. `from` counts and `to` does not, so two spans next to each other never have a second twice. With a target it answers a number, with `nil` for the target it needs `agency` and answers `{ [identifier] = seconds }` without those who have none. A shift that still runs counts up to now. It answers `nil` and why when nobody knows, for example `nil, "database"`: ask again later, it is never `0` by mistake.

```lua
local week = 7 * 86400
local seconds, why = exports.raven_agency:getHours(nil, start, start + week, "police")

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

When only this resource starts again, whoever is on duty begins a new shift and nobody is told that the old one ended. Its hours are kept. Whoever pays for time should ask `getHours` and not add up `shiftEnded`.

```lua
AddEventHandler("raven_agency:shiftEnded", function(agency, identifier, who)
    if agency == "police" then
        print(("%s was on duty for %d minutes"):format(who.name, who.seconds // 60))
    end
end)
```

### Hooks

In `config/functions/`. On the server `WillInvite` can refuse and say why, `Joined`, `RankChanged`, `Left`, `ShiftStarted` and `ShiftEnded` tell what happened. On the client `CanOpen` can refuse, `OnInvited`, `OnOpen` and `OnClose` tell what happened, and `Notify`, `ShowText` and `HideText` do the work.

## Tests

From the root of the repository:

```sh
npm install --prefix tools/loadtest
node tools/unit/run.js "[raven]/raven_agency/tests/members_test.lua"
npm install --prefix "[raven]/raven_agency/web"
node --test "[[]raven]/raven_agency/web/tests/*.test.mjs"
```

`edges_test.lua` changes ranks and jobs while a page is read, `members_test.lua` lets members join and leave the game at every moment of a change, `shifts_test.lua` stops the server in the middle of shifts. `npm run dev` in `web/` shows the window in a browser with made up data: `?page=members`, `history` or `?invite`. `npm run build` writes `html/`.
