# raven_battleworld

Fights between two sides that run by themselves: a room, two bases, rounds with breaks for buffs, a limit for each weapon, a winner. From 1 to 30 people on each side. The server sees every kill itself and writes every match down.

## Features

- Three kinds of matches: a gang against another gang, a gang against people without one, and open rooms where anybody picks a side
- A room is made on one page. It starts with what the config says or what was used the last time, gets a code, asks the members of both sides to join with one key and starts by itself when it is full
- Five arenas to begin with, more in the config. Every match has a world of its own
- Before a round everybody stands in their base with a locker for the vaults of raven_vault. After a round there is time to let buffs run out before anybody is moved. Both sides skip a break when they are ready
- A limit for each weapon and side. Whoever raises one too many has an empty hand, the weapon stays in the bag, and the window shows who that was. Limits can be saved and used again
- A score bar with armour, health and buffs of the own side, a table with everybody, and a small list of who killed whom. All of it in two looks, players choose
- Leaving the arena counts down and then costs health
- Getting up members of the own side, giving a round up, coming back after a lost connection, filling free places in a break
- Full screens for the start and the end of a round, a winner in 3D, the best players in a line, and a summary
- Council mode: flying through a match unseen, and putting it right while it runs, from health to the score
- A chat for the own side and one for the council, which takes reports, answers and goes there
- The best player and small awards, rank points and points of a story in raven_gangsystem
- Every match, kill and weapon is in the database, also what each player did on each day
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## The server decides

- Damage is the health the server sees going away, given to whoever hit that player before. A client never says that it killed somebody
- A hit counts between two sides of the same match, during a round, with a weapon the room allows and the hand really holds, and from as near as that weapon reaches
- What is in the hand is looked at by the server. The game of a player only says in which order weapons were raised
- Who may join, which side they are on, the locker, getting somebody up and every button are checked again when they are used
- Where people were before a match is written down before they are moved. After a crash they are back there when they join
- A match is written as a whole or not at all, and points have a number of their own, so they are given once, also after a crash

## Requirements

- raven_core 3.11.0 or newer with OneSync
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_gangsystem](../raven_gangsystem/README.md) 1.8.0 | Gangs, their logos, rank points and stories. Without it there are only open rooms |
| [raven_ambulance](../raven_ambulance/README.md) 1.0.0 | The screen of somebody who is down, with asking for help and giving the round up. Without it they see what your framework shows, the match gets them up after the round, and a round can not be given up |
| [raven_vault](../raven_vault/README.md) | The locker in the base. Without it there is none |
| [raven_inventory](../raven_inventory/README.md) 1.17.0 | Nobody is robbed during a match, the key of the table is free, and the pictures of weapons. Without pictures the page draws its own |
| [raven_hold](../raven_hold/README.md) | Nobody is carried during a match |
| [raven_notify](../raven_notify/README.md) | Messages |
| [raven_logs](../raven_logs/README.md) 1.18.0 | Logs. Without it they go to the Discord logs of the core |

## Install

Add it to `server.cfg` after the resources it uses:

```
ensure raven_lib
ensure raven_core
ensure raven_gangsystem
ensure raven_ambulance
ensure raven_vault
ensure raven_battleworld
```

The tables are made on the first start, or run `sql/raven_battleworld.sql` yourself.

Then set who creates rooms in `Config.Council`, and look at the arenas in the game before the first match: the places in `config/config.arenas.lua` are a beginning, a map of your own needs its own.

## How a match runs

`/battle` opens the window. A key and places on the map can be added in `Config.Open`.

1. The council creates a room. Members of both sides get a card and join with `Y`, or in the window.
2. A full room counts down. After five minutes it starts with enough people, or it is closed.
3. Base: a minute with the locker. `F5` says that you are ready.
4. ROUND, three seconds, and the fight. A round ends when one side has nobody left, or after its time: then the side with more people standing wins, then the one with more health. Otherwise it is a draw and played again, twice at most.
5. A minute on the field, so buffs run out where everybody is. `G` goes to the base early.
6. The first side with enough rounds wins. The winner, the line of the best and the summary follow, then everybody is back where they were before.

`TAB` shows the table while it is held. Every key can be changed by the player in the settings of the game.

A side that is empty when a round starts has lost the match. Nobody gets points then.

## When something goes wrong

`U` opens the chat. One tab is for the own side, the other one for the council. A report has the match, the round and the place with it. Everybody of the council who is free gets a card, the first one with `Y` has it and is there at once. A report nobody took is shown again after a minute, and one whose taker leaves council mode is free again. The council can turn reports off in the window.

Players can help themselves too, with the buttons over the line they write in:

- Stuck: back to the base, once in a match, and not within ten seconds of a hit
- A pause of two minutes, or the round again. The heads of both sides have to agree within a minute. That is the leader of the gang, or whoever joined first

The council comes into a match from its page or from a report. In council mode nobody sees, hits or targets them, and they hit nobody. Members of one of the two gangs can not do that, unless `Config.Council.ownGang` says so. Being unseen and untouched is told to the anti-cheat of the core for these players and this time only.

What can be put right:

| | |
| --- | --- |
| For one person | Getting up and full health, the base, weapons that got lost, until that player opens a locker, bringing somebody back who dropped out, a substitute, taking them out |
| For the match | A pause, time, the score, the round again without its kills, weapon limits from the next round on, cancelling |

A weapon counts as lost when it goes missing during a round, whatever is put away or given to somebody in a break does not.

The score, a round again, a substitute, taking somebody out and cancelling need a reason. Both sides read what was done, and the match keeps it with the name.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | How the window opens, who is the council, the gangs, worlds, messages, logs |
| `config.features.lua` | What is on and what is off |
| `config.room.lua` | What a new room starts with and how far it can be changed, the breaks, points and stories |
| `config.match.lua` | Rounds, the ring, what counts as a kill, getting up, the locker, the best player, awards, buffs, what is seen of the other side |
| `config.council.lua` | Council mode, putting a match right, the chat and reports |
| `config.weapons.lua` | The weapons with their limits |
| `config.arenas.lua` | The arenas |
| `config.screen.lua` | The look, sizes, places, keys, colours, sounds |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, and how the framework, the gangs, the medics, the bag and the vaults are asked |

What is wrong in the config is left out or replaced, and named in the console at the start. `html/custom.css` is loaded last, for your own colours.

### Weapons

A room with melee weapons allows only the melee weapons of `Config.Weapons`. `also` names other weapons that are the same one, a skin for example. With `Config.Lock.merge` they share one limit.

### Looks

`Config.Look` is what everybody starts with: `"theme"`, the quiet plates of the bag and the garage, or `"slant"`, slanted plates in the colours of the gangs. With `Config.LookChoice` players pick the other one in the window.

### Buffs

The items in `Config.Buffs` start the time of a buff when they are used. A script that gives buffs itself calls `setBuff`. raven_battleworld only shows them, it does not make anybody faster or stronger.

## Exports

On the server. What changes something answers `false` and why when it did not work. Call them in a thread, some of them wait for the database.

| Export | |
| --- | --- |
| `isInMatch(player)` | `true` while a match has them, not in a room that still waits |
| `getRoom(who)` | By player id or code. `nil` or `{ code, state, mode, arena, size, need, a, b, scoreA, scoreB, round, side, alive, people }` |
| `getRooms()` | Every room |
| `createRoom(options, name)` | The options of the page: `mode` is `"gangs"`, `"citizens"` or `"open"`, `a` and `b` are gang ids, `arena` is a name of `Config.Arenas`, then `size, need, time, field, base, final, weapons, locker, revives, auto, call, friendly, limits, password`. Answers the code |
| `joinRoom(player, code, side)` | Without asking for the password. Only open rooms need the side |
| `leaveRoom(player)` | |
| `cancelRoom(code)` | It does not count. A match that is decided can not be cancelled |
| `pauseMatch(code, on)` | |
| `correct(code, name, who, value, reason)` | What the council can do. For a person `"raise"`, `"spawn"`, `"arm"`, `"bring"`, `"swap"` and `"remove"`, with a player id or an identifier. For the match `"time"` with seconds, `"score"` with `"2:1"`, `"limits"` with `{ WEAPON_BAT = 3 }`, `"replay"` and `"cancel"`. `remove`, `score`, `replay` and `cancel` need a reason, and `swap` when the person is still there |
| `enterCouncil(player, code)`, `leaveCouncil(player)` | They need the same rights as in the window |
| `getCouncil(player)` | The code of the match they look after, or `nil` |
| `getReports(code)` | Open reports `{ id, code, name, side, round, text, by }`, of every match without a code |
| `setBuff(player, name, seconds)` | A name of `Config.Buffs` |
| `clearBuff(player, name)` | |

```lua
local code, why = exports.raven_battleworld:createRoom({ mode = "gangs", a = 3, b = 7, arena = "airport", size = 10, limits = { WEAPON_WRENCH = 3, WEAPON_BAT = 5 } })
```

On the client: `isInMatch()`, `getMatch()`, `getCouncil()`, `open()`, `close()` and `setLook(look)`.

### Events

On the server. `side` is 1 or 2, 0 is nobody.

| Event | |
| --- | --- |
| `raven_battleworld:ready` | The tables were read, rooms can be made |
| `raven_battleworld:started` | `code, match` |
| `raven_battleworld:roundStart` | `code, round` |
| `raven_battleworld:died` | `code, { round, killer, victim, weapon, head, distance }`, killer and victim are player ids. `killer` is `nil` when nobody did it |
| `raven_battleworld:roundOver` | `code, round, side` |
| `raven_battleworld:over` | `code, side, scoreA, scoreB` |
| `raven_battleworld:cancelled` | `code` |
| `raven_battleworld:replay` | `code, round`, its kills do not count |
| `raven_battleworld:council` | `playerId, code, on` |
| `raven_battleworld:reported` | `playerId, code, id, text` |
| `raven_battleworld:corrected` | `code, name, by, playerId, reason` |
| `raven_battleworld:entered` | `playerId, code, side` |
| `raven_battleworld:left` | `playerId, code` |

### Hooks

In `config/functions/`. On the server `CanOpen`, `WillCreate` and `CanJoin` can refuse and say why, `IsCouncil` answers who belongs to the council, and `Created`, `Entered`, `Left`, `Started`, `Died`, `RoundOver`, `Over`, `Cancelled`, `Watching`, `Reported` and `Corrected` tell what happened. On the client `CanOpen` can refuse, `Entered`, `Left`, `BigScreen` and `RoundOver` tell what happened, and `Notify`, `ShowText` and `HideText` do the work.

## Tests

```sh
cd ../../tools/loadtest && npm install
node ../unit/run.js "[raven]/raven_battleworld/tests/match_test.lua"
cd "../../[raven]/raven_battleworld/web" && npm install && node --test
```

`load_test.lua` has 60 people in one match while 2,000 are on the server. `npm run dev` in `web/` shows the page in a browser with made up data: `?screen=base`, `round`, `fight`, `field`, `win`, `lose`, `draw`, `winner`, `victory` or `summary` with `&size=30` and `&look=slant`, `?screen=fight&watch` for council mode, `&chat=council` for the chat, and `?window=rooms`, `create`, `limits` or `lobby`. `npm run build` writes `html/`.
