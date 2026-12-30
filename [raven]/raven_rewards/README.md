<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_rewards</h1>
<p align="center">Rewards for the time online today, a calendar of days and hours, and a bonus for days in a row.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/rewards.webp" width="860" alt="The calendar with the time online today"></p>
<p align="center"><sub>The calendar, the time online today and the days in a row. The names and numbers are samples.</sub></p>

Rewards for players on raven_core who are there: for hours on one day, for days and hours in a round of the calendar, and for days in a row. The server counts the time and hands everything out.

## Features

- Rewards for the time online today, at any hours and minutes you set. They begin again every day
- A calendar with one cell for each reward. A cell counts days somebody was there, or hours in the round
- Two tracks: a normal one for everybody, and a premium one for an item, a group, your own rule, or some days another script gave
- A bonus for days in a row. How many missed days are forgiven is up to you
- A reward is items, money, weapons, vehicles for good or for some days, or the points of another script, also several together
- Counted for the account, so another character gets nothing twice, or for each character
- The hour a new day begins, the time zone, and a round of a month, a week or any number of days
- Standing still can be left out of the time. As shipped, all the time online counts
- One button takes everything that is ready
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## Given once

- Each reward is written down before anything is handed out, and the database lets it in once. Many clicks, two characters of one account or a crash in the middle give it once
- A bag without room refuses the reward and nothing is lost. It can be taken as soon as there is room, on the same day for the ones of today
- A reward with a vehicle or points is refused while their script is not running. When it stops in the middle, the rest follows by itself
- After a crash everything that was on its way is looked at again when the player comes back. Points are the exception: when nobody can say whether they arrived they are not given a second time, and the console says so. `again = true` in `config.custom.server.lua` is for scripts that can tell

What was not taken is gone with its day, its round or its days in a row.

## Requirements

- raven_core 3.8.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_garage](../raven_garage/README.md) 3.4.0 | Vehicles as a reward. Without it such a reward can not be taken |
| [raven_gameshop](../raven_gameshop/README.md) | Points as a reward |
| [raven_notify](../raven_notify/README.md) | Messages |
| [raven_logs](../raven_logs/README.md) 1.25.0 | Logs. Without it they go to the Discord logs of the core |

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_garage
ensure raven_rewards
```

The tables are made on the first start, or run `sql/raven_rewards.sql` yourself. Set what there is to get in `config/config.rewards.lua`.

Players open the window with `/rewards`. A key can be set in `Config.Open`, and everybody can choose one in the settings of the game.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | How it opens, account or character, the day, the round, premium, garage, pictures, the look, rate limit, logs |
| `config.features.lua` | What is on and what is off |
| `config.rewards.lua` | Every reward |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, things of other scripts, and how the framework and the garage are asked |

What is wrong in the config is left out and named in the console at the start. `html/custom.css` is loaded last, for your own colors and sizes.

### Rewards

```lua
Config.Today = {
    { minutes = 30, give = { item = "food_bread", count = 5 } },
    { hours = 2, give = { account = "money", count = 1000 } },
}

Config.Calendar = {
    normal = {
        { days = 1, give = { item = "food_bread", count = 5 } },
        { hours = 10, give = { { account = "bank", count = 2500 }, { custom = "points", count = 50 } } },
    },
    premium = {
        { days = 7, give = { vehicle = "sultan", days = 3 } },
    },
}
```

`days = 7` is the seventh day somebody was there in this round, whichever it is, so a missed day costs nothing but time. Only the bonus for days in a row wants them one after the other.

A reward is known by its hours or days. What it gives can be changed at any time: whoever took it has taken it, and what is on its way arrives as it was. A new entry can be taken at once by whoever reached it already.

### Days and rounds

A day begins at `Config.Day.cut` in `Config.Day.zone`. Somebody who is online while a new day begins is there on both days. `least` is how many minutes make a day count.

When the clock of the server goes back, nobody loses a day and no day counts twice.

Changing `Config.Round` on a running server starts the calendar over, the time already collected in the days of the new round counts. Changing `Config.Owner` starts everybody from the beginning.

### Premium

One of these is enough: `Config.Premium.item`, `Config.Premium.groups`, the hook `Premium` in `config.functions.server.lua`, or days given with an export:

```lua
exports.raven_rewards:givePremium(source, 30)
```

Whoever gets premium in the middle of a round can take what they reached before as well.

### Things of another script

Name it in `Config.Customs`, write how to give it in `config/functions/config.custom.server.lua`, and use it with `give = { custom = "points", count = 50 }`. The points of raven_gameshop are there as an example.

### Standing still

`Config.Features.idle = { minutes = 10, meters = 2 }` stops the time of whoever did not move for ten minutes. The window says so. Without it nothing looks at where players are.

## Exports

On the server. What changes something answers `true`, or `false` and a key of `config.locale.lua`.

| Export | |
| --- | --- |
| `open(playerId)` | Opens the window |
| `getProgress(playerId)` | `{ seconds, left, days, played, streak, premium, still }`, nil without a character |
| `getToday(playerId)` | `{ { minutes, premium, state, things }, ... }`, `state` is `"open"`, `"ready"`, `"waits"` or `"taken"` |
| `claim(playerId, kind, need)` | Takes a reward for the player, everything counts as if they did it. `kind` is `"today"` with `{ minutes = 60 }`, `"calendar"` with `{ days = 3 }` or `{ hours = 10 }` and `premium = true` for the second track, or `"streak"` with `{ days = 7 }` |
| `getRewards()` | Every reward of the config |
| `hasPremium(playerId)` | |
| `givePremium(who, days)` | Premium for some days, on top of what is left. `who` is a player id, or the owner as the table has it |
| `takePremium(who)` | Takes away what `givePremium` gave |

On the client:

| Export | |
| --- | --- |
| `open()`, `close()`, `isOpen()` | |
| `block(true)` | Keeps the window closed for your script until `block(false)`, or until your script stops |

## Events

On the server:

```lua
AddEventHandler("raven_rewards:claimed", function(playerId, what)
    print(playerId, what.kind, what.things[1].name)
end)
```

`raven_rewards:premium` (owner, till) tells when premium was given, or taken away with `false`.

## Hooks

`WillClaim`, `Claimed`, `Premium` and `IsDead` in `config.functions.server.lua`, `Notify`, `CanOpen`, `Opened`, `Closed` and `Took` in `config.functions.client.lua`. `WillClaim` can refuse and say why.

## For many players

One loop writes down the time of everybody, every five minutes and up to a few hundred people in one query. Nothing is sent to anybody who has the window closed, and an open window counts on by itself.

2,000 simulated players: 130 queries in an hour, and 2,000 rewards taken at the same moment in 0.6 seconds of Lua.

## Tests

```
node tools/unit/run.js "[raven]/raven_rewards/tests/domain_test.lua"
node --test '[[]raven]/raven_rewards/web/tests/*.test.mjs'
```

The page: `npm ci` and `npm run dev` in `web/`, it shows sample data in a normal browser. `npx vite build` writes `html/`.
