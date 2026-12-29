<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_process</h1>
<p align="center">Places where raw goods become products: by hand, round after round, all at once, in furnaces and from station to station.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/process.webp" width="860" alt="The panel while somebody works"></p>
<p align="center"><sub>Round after round at a mill. The names and numbers are samples.</sub></p>

Rice to flour, scrap to iron, fish to fillet. For recipes with a chance to fail, boosters and limits there is [raven_crafting](../raven_crafting/README.md). This one is for the work somebody does a hundred times in a row.

## Features

Five ways to work, chosen for each place:

| Way | How it feels |
| --- | --- |
| `hand` | One press is one round. A small game can make it a little better |
| `steady` | One press, then round after round until the goods are gone |
| `batch` | One press, everything comes at the end. Who stops earlier gets what is done |
| `furnace` | Fill it, walk away, come back. It goes on while the player or the server is offline |
| `chain` | From station to station, with stars for being quick or for winning a game |

- A place for each file, with as many points as you like, blip, marker, prop, ped and text in the world
- Several raw goods and several products in a recipe, each product with a chance and an amount of its own, items and money
- Several recipes at one point, the arrow keys choose
- Tools that have to be in the bag and may break, things that make it faster, fuel for furnaces
- People at the same point make each other faster, everybody with their own goods
- Levels and experience of [raven_alljob](../raven_alljob/README.md)
- Jobs, grades, groups, duty, gangs, police in the city, opening hours and routing buckets, for a place or a single recipe
- Animation, prop, smoke, sparks, light and sounds for every place, station and recipe. Players close by see and hear it too
- A small panel at the bottom while somebody works, with what is left and what came out, and one window for the furnaces
- Every part can be switched off on its own

<p align="center"><img src="../../docs/media/ui/process-chain.webp" width="430" alt="A chain with three stations"> <img src="../../docs/media/ui/process-furnace.webp" width="430" alt="The window of the furnaces"></p>
<p align="center"><sub>A chain between two stations, and the furnaces of a player.</sub></p>

## Safe with many players

- A player says where, which recipe and how many rounds. Time, chances, amounts and the place are decided by the server
- Raw goods leave the bag in the same moment the product comes in. When any part of it is refused, all of it goes back
- Everything is looked at again in every round: near the point, alive, on foot, hands free, right routing bucket, right job, goods, tools and room in the bag
- One work for each player. Pressing twice is pressing once
- A game that was won only raises the chance for one more
- Furnaces are rows in the database, written down before anything moves. A server that stops in the middle, a database that goes away or a player who leaves changes nothing about what they own
- Furnaces have no loop. What is done is worked out from the time they were filled
- All workers share one timer, and it stands still while nobody works
- Texts, labels and recipes stay on the client, the server sends numbers

## Requirements

- raven_core 3.21.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.13.0 or newer
- oxmysql
- Optional: [raven_notify](../raven_notify/README.md) for prompts and sounds, [raven_minigames](../raven_minigames/README.md), raven_alljob, [raven_gangsystem](../raven_gangsystem/README.md), [raven_logs](../raven_logs/README.md) 1.25.0 or newer

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_process
```

The table for the furnaces is made on the first start, or run `sql/raven_process.sql` yourself.

The five places in `config/places` are samples, one for each way. Most of their items are in `examples.sql` of raven_core, `sql/items.sql` has the rest. A recipe with an item your server does not have is off, and the console names the item at the start.

| Sample | Way | What it shows |
| --- | --- | --- |
| `rice_mill.lua` | steady | Two points, two recipes, a level. Explains every option |
| `fish_table.lua` | hand | A tool and a small game |
| `soy_press.lua` | batch | Several products |
| `smelter.lua` | furnace | Three furnaces and fuel |
| `foundry.lua` | chain | Three stations |

## A place

Every `.lua` file in `config/places` is loaded. This is a whole one:

```lua
AddPlace({
    name = "bakery",
    label = "Bakery",
    way = "steady",
    points = { vector3(120.0, -1040.0, 29.3) },
    recipes = {
        {
            name = "bread",
            takes = { { item = "food_flour", count = 2 } },
            gives = { { item = "food_bread", count = { 1, 2 } } },
            duration = 4000,
        },
    },
})
```

An item is `{ item = "food_bread", count = 2 }`, money is `{ account = "money", count = 500 }`. In `gives`, `count = { 1, 3 }` is one to three and `chance = 25` comes out in one of four rounds.

### Fields of a place

| Field | Meaning |
| --- | --- |
| `name`, `label` | The id, and what players read |
| `way` | `hand`, `steady`, `batch`, `furnace` or `chain` |
| `points` | Where it is. A `vector3`, or `{ coords, radius, heading }` |
| `stations` | Only for `chain`: `{ label, icon, points, duration, game, act, effects }` in the order they are done |
| `furnaces` | Only for `furnace`: how many everybody has here, 1 to 6 |
| `recipes` | See below |
| `people` | How many can work at one point at once |
| `helpers` | `{ faster = 10, most = 30 }`: percent for everybody else at the point, and where it ends. `false` turns it off here |
| `jobs`, `require`, `gang`, `police`, `open`, `bucket` | Who can use it, and when |
| `blip`, `marker`, `object`, `ped`, `text`, `radius` | What stands there |
| `log` | `false` writes no logs for this place |
| `enable` | `false` leaves it out |

`jobs = { miner = 2 }` is grade 2 and up, `{ miner = { 1, 3 } }` only these grades, `{ miner = true }` everyone. `require` is the table raven_core uses: `{ groups = { vip = true }, duty = true }`.

### Fields of a recipe

`name`, `label`, `takes` and `gives` belong to the recipe. `jobs` and `require` too, on top of what the place asks for. The rest can stand in the recipe, in its place for all recipes, or in `Config.Defaults` for all places. The recipe comes first.

| Field | Meaning |
| --- | --- |
| `duration` | ms of one round, 500 at least |
| `most` | Rounds in a row |
| `tools` | Have to be in the bag: `{ { item = "tool_hammer", breaks = 2 } }`. `breaks` is the chance in every round |
| `boosts` | Make it faster while they are in the bag: `{ { item = "card_booster", faster = 25 } }`. The best one counts |
| `skill` | A level of raven_alljob: `{ name = "farmer", level = 5, xp = 2, faster = 1, extra = 0.5 }`. `faster` and `extra` are percent for every level |
| `extra` | Chance for one more, for a game that was won or a chain with all stars |
| `game` | `"ring"` or `{ name = "ring", difficulty = "easy" }`. By hand and in a chain |
| `fuel` | Only for furnaces: `{ item = "mat_wood", count = 1, every = 5 }` burns one for every five rounds |
| `act`, `effects` | Names of `config.effects.lua` |

A mistake in a place is written to the console with its name, and only the recipe or the place it is in is left out.

### Furnaces

Everybody has their own at every place, and all points of a place open the same ones. What is done can be taken out at any time, also when the bag only has room for a part of it. Stopping a furnace gives back what was not burnt yet, burnt fuel is gone.

The chances are decided when a furnace is filled, so looking again changes nothing. When a recipe is taken out of the config, the raw goods that are still in a furnace go back to the owner.

### Chains

The goods stay in the bag until the last station, so a player who gives up in the middle has lost nothing. A station has three stars: for winning its game, or without a game for how soon the player came from the one before. `Config.Chain` sets the times.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Keys, defaults, help, chain, distances, limits, logs, size of the panel |
| `config.features.lua` | A switch for every part |
| `config.effects.lua` | What players do, and what is seen and heard |
| `config.locale.lua` | Every text |
| `config.events.lua` | Event names of the framework, and the ones raven_process sends |
| `config.extensions.lua` | Which other scripts are used |
| `config.database.lua` | Every query |
| `places/*.lua` | The places |
| `functions/config.framework.*.lua` | Every call to the framework |
| `functions/config.functions.*.lua` | Hooks: before and after a round, speed, dead or handcuffed, text, notification, sound |

What is off in `Config.Features` is gone from the screen, and the server refuses it too.

Refuse work, or make somebody faster:

```lua
Config.Hooks.WillWork = function(playerId, work)
    if work.place == "smelter" and exports.my_city:isPowerOut() then
        return false, "The power is out"
    end
    return true
end

Config.Hooks.Faster = function(playerId, work, faster)
    return faster + exports.my_skills:level(playerId, "miner")
end
```

### Output

The server counts what everybody makes in an hour. More than `Config.OutputMost` things go to the logs as `High output`, once an hour for each person. Nothing else happens, what to do about it is up to the staff.

### Look

The colors are in `html/custom.css`, and `Config.Scale` sets the size. `hud = false` in `Config.Features` takes the panel away, the work goes on the same. Pictures come from raven_inventory. Another folder is one line in the server.cfg, for every raven resource:

```
setr raven_item_images "nui://my_inventory/html/images"
```

The page is built from `web` with `npm install` and `npm run build`. You only need that when you change it.

## Keys

| Key | What it does |
| --- | --- |
| E | Starts, goes on at the next station, opens the furnaces |
| X | Stops |
| Left, Right | Another recipe |

`Config.Keys` sets them for new players, everybody can change them in the settings of the game.

## Exports

### Client

| Export | What it does |
| --- | --- |
| `start(recipe, rounds)` | Starts at the point the player stands at, or opens its furnaces. Without `recipe` it is the one that is chosen. `true` when the request was sent |
| `next()` | Goes on at the station the player stands at |
| `stop()` | Stops the work |
| `getWork()` | `{ place, recipe, way, rounds, done, station }` while the player works, `nil` otherwise |
| `close()` | Closes the window of the furnaces. `true` when it was open |
| `getOpen()` | Name of the place whose furnaces are open, `nil` otherwise |
| `block(state)` | `true` takes the keys away, for example in handcuffs. They come back when every script that took them gave them back or stopped |

### Server

The player has to stand there, and everything is checked as if they had pressed the key. `false` comes with a key of `config.locale.lua`.

| Export | What it does |
| --- | --- |
| `start(playerId, place, recipe, rounds)` | Starts. Without `rounds` it is as many as possible, without `recipe` the first one |
| `next(playerId)` | Goes on at the next station |
| `stop(playerId)` | Stops |
| `getWork(playerId)` | Like on the client |
| `getFurnaces(playerId, place)` | `{ { slot, recipe, rounds, taken, ready, seconds }, ... }` |
| `fill(playerId, place, slot, recipe, rounds)` | Fills a furnace |
| `take(playerId, place, slot, stop)` | Takes out what is done, with `stop = true` also the rest |
| `getOutput(player)` | How many things somebody made in the last hour. `player` is a server id or an identifier |
| `getPlaces()` | `{ { name, label, way, recipes, working }, ... }` |

`getFurnaces`, `fill` and `take` wait for the database, call them in a thread or an event.

### Events

On the server, with `work = { place, recipe, way, rounds, done }`:

| Event | Values |
| --- | --- |
| `raven_process:started` | `playerId, work` |
| `raven_process:made` | `playerId, work, things` |
| `raven_process:stopped` | `playerId, work, why` |
| `raven_process:filled` | `playerId, work, slot` |
| `raven_process:emptied` | `playerId, work, slot, things` |

## Logs

Sent to [raven_logs](../raven_logs/README.md) in the category `process`, or to `Config.DiscordLogs` of the core without it. `Config.Logs` turns each of them on or off.

| Title | When |
| --- | --- |
| `Processed` | Somebody is done: how many rounds, what went in and what came out |
| `Furnace filled`, `Furnace emptied` | What went in or came out |
| `High output` | More than `Config.OutputMost` things in an hour |
| `Suspicious` | A request the game never sends, or from far away |

Those requests also go to the [anti-cheat of the core](../../[core]/raven_core/docs/anticheat.md): a log until its `Actions` say otherwise. The console shows mistakes in the config and furnaces the database could not write.
