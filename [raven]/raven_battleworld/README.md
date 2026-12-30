<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_battleworld</h1>
<p align="center">Matches between two sides that run by themselves, from one to thirty people each.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/battleworld-summary.webp" width="860" alt="The table after a match"></p>
<p align="center">
  <img src="../../docs/media/ui/battleworld.webp" width="284" alt="A room before it starts">
  <img src="../../docs/media/ui/battleworld-fight.webp" width="284" alt="During a round">
  <img src="../../docs/media/ui/battleworld-ranking.webp" width="284" alt="The ranking">
</p>
<p align="center"><sub>The table after a match, a room before it starts, during a round, the ranking. The names and numbers are samples.</sub></p>

Fights between two sides that run by themselves: a room, two bases, rounds with breaks for buffs, a limit for each weapon, a winner. From 1 to 30 people on each side. The server sees every kill itself and writes every match down.

## Features

- Three kinds of matches: a gang against another gang, a gang against people without one, and open rooms where anybody picks a side
- A room is made on one page. It starts with what the config says or what was used the last time, gets a code, asks the members of both sides to join with one key and starts by itself when it is full
- Five arenas to begin with, more in the config. Every match has a world of its own
- Before a round everybody stands in their base with a locker for the vaults of raven_vault. After a round there is time to let buffs run out before anybody is moved. Both sides skip a break when they are ready
- A limit for each weapon and side. Whoever raises one too many has an empty hand, the weapon stays in the bag, and the window shows who that was. Limits can be saved and used again
- Kits: a room hands the same weapons out to everybody, and nobody loses their own
- A schedule for matches later on, planned by the council or opened by the config on days of the week
- Watching a match from outside, a little later than it happens
- Leaders challenge other gangs without the council, and prizes for the winners. Both are off until you turn them on
- A score bar with armour, health and buffs of the own side, a table with everybody, and a small list of who killed whom. All of it in two looks, players choose
- Leaving the arena counts down and then costs health
- Getting up members of the own side, giving a round up, coming back after a lost connection, filling free places in a break
- Full screens for the start and the end of a round, a winner in 3D, the best players in a line, and a summary
- Council mode: flying through a match unseen, and putting it right while it runs, from health to the score
- A chat for the own side and one for the council, which takes reports, answers and goes there
- The best player and small awards, rank points and points of a story in raven_gangsystem
- The best moment of a match, played again with copies of the people who were there
- A history of every match with its rounds, its people and what they fought with. The council can put a result right afterwards
- Rankings of gangs, players and weapons, for a day, a month, a season or for ever, for each kind of match and each arena
- A page for each player: how they compare with everybody else, a line of their last matches, each weapon, whom they meet most
- One line about the result for the members of both gangs, or for everybody
- Other scripts read all of these numbers and add points and numbers of their own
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
| [raven_police](../raven_police/README.md) | Whoever is in handcuffs or in jail can not join, and is taken out of a room before its match starts. The switch is `custody` in `config.features.lua` |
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

## Kits, schedule, watching, challenges and prizes

### Kits

A room can hand out the weapons instead of asking everybody to bring them. The first ones are in `config.kits.lua`. What somebody had of the same weapons is written down before, and is back as it was when they leave the match, also after a crash. A kit can not be given away or thrown away, and is filled up again before each round. A room with a kit has no locker. Items of the own bag can be used as always, so an arena should have no shop and no vault of another script inside of it.

### Schedule

The council plans a match on the page with the schedule, two weeks ahead at most. Ten minutes before its time it becomes a room, both sides are asked to join, and asked again one minute before. It does not start earlier when it is full, and waits ten minutes for people. Matches in `Config.Schedule.every` open by themselves every day or on days of the week. All times are the clock of the server.

### Watching

A match that runs has a button for everybody who is not in one of the two gangs and never was in the match. They stay where they are, and the match is built again on their screen with copies of the people in it, 30 seconds later than it happens. A left or right click goes to the next or the last player, the mouse turns the camera and its wheel brings it closer. Whoever watched a match can not come into it. The one who creates a room can turn this off, and `Config.Spectate.most` limits how many watch at once.

### Challenges

With the feature `challenge` the leader of a gang picks another gang and the rules. A leader of that gang has ten minutes to accept in the window, then the room opens and both sides are called. A gang has one open challenge or room at a time. Leaders can make the weapon limits of the config tighter, not looser, and the other gang sees when more of the rules was changed. These matches give no rank points and count for no story unless `config.challenge.lua` says so.

### Prizes

With the feature `prizes` everybody of the side that won gets what `config.prizes.lua` says, the best player something on top. They count only for matches with rank points, for people who played half of the rounds, and three times a day. A prize is written down in the same step as the result. Whoever left gets it when they come back, and whoever has no room for it once there is some.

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

## Afterwards

The window has a page for the rankings, one for the history and one for the own numbers. A click on somebody opens their page, a click on a match all of it.

Every match is added to the sums of its day, its month and for ever while it is written, so a ranking never has to go through old matches. A ranking is asked for once and then remembered for a minute, however many people look at it. Somebody is in the ranking of players after five matches.

A result can be put right in the history, with a reason, by the council and by nobody who played in it. Winner, rank points, the story, and the numbers of everybody move by the difference. That difference is written down before it is paid, so it is paid once, also after a crash. The page of the match keeps the old score, the reason and the name.

The best moment is the most that somebody did within eight seconds: kills, getting people up, the kill that ended a round, being the last one of a side. The server writes down where people were while they fight, and only people near that moment are in it. `Config.Play.again = false` shows the player in a pose with the order of what they did.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | How the window opens, who is the council, the gangs, worlds, messages, logs |
| `config.features.lua` | What is on and what is off |
| `config.room.lua` | What a new room starts with and how far it can be changed, the breaks, points and stories |
| `config.match.lua` | Rounds, the ring, what counts as a kill, getting up, the locker, the best player, awards, buffs, what is seen of the other side |
| `config.council.lua` | Council mode, putting a match right, the chat and reports |
| `config.history.lua` | The history, the rankings, the page of a player, the best moment, the line about the result, what other scripts add |
| `config.kits.lua` | The kits |
| `config.schedule.lua` | How far ahead matches are planned, when their rooms open, and matches that open by themselves |
| `config.spectate.lua` | How much later a match is shown, how many can watch it, the camera |
| `config.prizes.lua` | What winners and the best player get, and for which matches |
| `config.challenge.lua` | How long an answer takes, how often a gang can challenge, points and stories |
| `config.weapons.lua` | The weapons with their limits |
| `config.arenas.lua` | The arenas |
| `config.screen.lua` | The look, sizes, places, keys, colours, sounds |
| `config.locale.lua` | Every text |
| `config.database.lua`, `config.database.history.lua` | Every query |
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
| `createRoom(options, name)` | The options of the page: `mode` is `"gangs"`, `"citizens"` or `"open"`, `a` and `b` are gang ids, `arena` is a name of `Config.Arenas`, then `size, need, time, field, base, final, weapons, locker, revives, auto, call, friendly, spectate, limits, password`. `weapons` is `"melee"`, `"all"` or `"kit"`, then `kit` is a name of `Config.Kits`. Answers the code |
| `joinRoom(player, code, side)` | Without asking for the password. Only open rooms need the side |
| `leaveRoom(player)` | |
| `cancelRoom(code)` | It does not count. A match that is decided can not be cancelled |
| `pauseMatch(code, on)` | |
| `correct(code, name, who, value, reason)` | What the council can do. For a person `"raise"`, `"spawn"`, `"arm"`, `"bring"`, `"swap"` and `"remove"`, with a player id or an identifier. For the match `"time"` with seconds, `"score"` with `"2:1"`, `"limits"` with `{ WEAPON_BAT = 3 }`, `"replay"` and `"cancel"`. `remove`, `score`, `replay` and `cancel` need a reason, and `swap` when the person is still there |
| `enterCouncil(player, code)`, `leaveCouncil(player)` | They need the same rights as in the window |
| `getCouncil(player)` | The code of the match they look after, or `nil` |
| `getReports(code)` | Open reports `{ id, code, name, side, round, text, by }`, of every match without a code |
| `addSchedule(options, at, note, name)` | A match for later with the options of `createRoom`. `at` is seconds since 1970, so `os.time() + 3600` is in an hour. Answers its id |
| `removeSchedule(id)`, `getSchedule()` | `{ id, at, mode, arena, size, a, b, note, code, every }`, the next one first |
| `spectate(player, code)`, `stopSpectating(player)` | Somebody watches a match from outside, with the same rules as in the window |
| `getSpectated(player)`, `getSpectators(code)` | The code of the match they watch, and the player ids of everybody who watches one |
| `sendChallenge(player, options)` | In the name of a leader, with the options of `createRoom`. Answers the id |
| `acceptChallenge(player, id)`, `declineChallenge(player, id)`, `withdrawChallenge(player, id)` | What the buttons in the window do. `acceptChallenge` answers the code of the room |
| `getChallenges(gangId)` | `{ id, a, b, mode, arena, size, need, by, left }`, of every gang without an id |
| `getPrizes(identifier)` | Prizes they won and do not have yet, `{ code, things, made }` |
| `setBuff(player, name, seconds)` | A name of `Config.Buffs` |
| `clearBuff(player, name)` | |

These read what is written down. `player` is a player id or an identifier, so nobody has to be online. `period` is `"day"`, `"month"`, `"season"` or `"ever"`, and for ever without one. They answer `nil` when the database does not.

| Export | |
| --- | --- |
| `getStats(player, period)` | `{ matches, wins, losses, rate, kills, deaths, assists, kda, revives, revived, damage, rounds, first, clutch, mvps, best, heads, points, extra }` |
| `getAverages(player, period)` | For one round `{ kills, damage, assists, revives, survived, first }` |
| `getWeapon(player, weapon, period)` | `{ weapon, kills, rounds, deaths, damage, heads, matches, share }`, or a list of all without a weapon |
| `getWeaponRanking(weapon, period, limit)` | Who kills most with it |
| `getRanking(kind, period, limit)` | `"gangs"`, or players by `"points"`, `"kda"`, `"kills"`, `"rate"`, `"revives"`, `"mvps"` or a number of your own |
| `getMatch(code)` | One match that is over, with its rounds and people |
| `getMatches(player, limit)` | Their last matches, 50 at most |
| `amendMatch(code, scoreA, scoreB, reason)` | Puts a result right that is over |

And these add something. Give a `ref` that is different for each thing you count: the same one again answers `true, "counted"` and adds nothing.

| Export | |
| --- | --- |
| `addPoints(player, amount, reason, ref)`, `removePoints(...)` | Points of your script. They are kept apart from those of matches, and count in the ranking by points unless `Config.Ranking.extra` is off |
| `addGangPoints(gangId, amount, reason, ref)` | Rank points in raven_gangsystem |
| `registerStat(name, label)` | A number of your own on the page of every player, and one more way to sort them. Call it each time your script starts |
| `addStat(player, name, amount, ref)` | Adds to it, below 0 takes away |

```lua
exports.raven_battleworld:registerStat("flags", "Flags")
exports.raven_battleworld:addStat(source, "flags", 1, "flags:" .. eventId .. ":" .. source)
```

```lua
local code, why = exports.raven_battleworld:createRoom({ mode = "gangs", a = 3, b = 7, arena = "airport", size = 10, limits = { WEAPON_WRENCH = 3, WEAPON_BAT = 5 } })
```

On the client: `isInMatch()`, `getMatch()`, `getCouncil()`, `getSpectated()`, `spectate(code)`, `stopSpectating()`, `open(view)`, `close()` and `setLook(look)`. `view` is `"rooms"`, `"challenge"`, `"schedule"`, `"ranking"`, `"history"` or `"person"`.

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
| `raven_battleworld:amended` | `code, scoreA, scoreB, by, reason`, a match that is over |
| `raven_battleworld:prized` | `identifier, code, things`, they have it now. `things` are `{ kind, name, count }`, kind 1 is an item and 2 is money |
| `raven_battleworld:spectator` | `playerId, code, on` |
| `raven_battleworld:entered` | `playerId, code, side` |
| `raven_battleworld:left` | `playerId, code` |

### Hooks

In `config/functions/`. On the server `CanOpen`, `WillCreate`, `WillPlan`, `WillChallenge`, `WillPrize`, `CanJoin`, `CanSpectate` and `WillAmend` can refuse and say why, `IsCouncil` answers who belongs to the council, and `Created`, `Entered`, `Left`, `Started`, `Died`, `RoundOver`, `Over`, `Cancelled`, `Watching`, `Reported`, `Corrected`, `Amended`, `Planned`, `Challenged`, `ChallengeAnswered`, `Prized` and `Spectating` tell what happened. On the client `CanOpen` can refuse, `Entered`, `Left`, `BigScreen`, `Spectating` and `RoundOver` tell what happened, and `Notify`, `ShowText` and `HideText` do the work.

## Tests

```sh
cd ../../tools/loadtest && npm install
node ../unit/run.js "[raven]/raven_battleworld/tests/match_test.lua"
cd "../../[raven]/raven_battleworld/web" && npm install && node --test
```

`load_test.lua` has 60 people in one match while 2,000 are on the server, and another one with 50 who watch it. `npm run dev` in `web/` shows the page in a browser with made up data: `?screen=base`, `round`, `fight`, `field`, `win`, `lose`, `draw`, `winner`, `victory` or `summary` with `&size=30` and `&look=slant`, `?screen=fight&watch` for council mode, `&chat=council` for the chat, `?screen=play&play` for the best moment, `?screen=fight&stands` for watching, and `?window=rooms`, `schedule`, `create`, `limits`, `lobby`, `ranking`, `history` or `person`. `npm run build` writes `html/`.
