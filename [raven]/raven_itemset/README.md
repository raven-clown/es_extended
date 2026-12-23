# raven_itemset

Boxes, draws and prize machines for raven_core: everything in it, one of your choice, or a draw by weight. Thirteen looks, guarantees, a fixed number of tickets for the whole server, and prizes there is only one of.

## Features

- Three kinds of sets: all of it, a choice, or a draw
- Thirteen looks for them, every one a screen of its own in the same colours as the bag. Four are in 3D: a loot box, a gate, a coin toss and a capsule machine
- Prizes are items, weapons, money, vehicles, points of other scripts, a draw out of another list, or nothing
- Opened with an item, at a machine in the world, or by another script
- A guarantee after a number of tries. It starts over when luck was faster, or counts on. The chance can grow on the way there, the player can lock the prize they want, and several sets can share the count
- Prizes the server only has some of, down to a single one, and pools where every ticket is there once
- Limits for each player, each job or the whole server: for some hours, every day, week or month, or once ever. All of it survives a restart
- Several at once, with every chance shown to the player, or hidden
- A prize that is too heavy goes past the weight, waits for the player, or stops them before they pay. You choose, for each set and machine
- Machines only a few people can use at once, with a line for the others, and a window that closes when nobody touches it or when the time is up
- Opening hours, dates, jobs, grades and groups
- Animation, props, light, particles and sounds for every machine, and players close by see it

Plain items like food stay in [raven_useitems](../raven_useitems/README.md). This one is for what has prizes in it.

## Safe with many players

- The server draws. A player sends which set they look at and how many, nothing else, and the page only plays what was drawn already
- Paying and drawing is one step. When something can not be taken, everything goes back
- Who closes the game while the picture runs gets the prize anyway, or finds it waiting
- What the server has only a few of is written to the database at once, counted openings together every 15 seconds
- Results travel as numbers, the texts and prizes stay on the client

## Requirements

- raven_core 3.7.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.7.0 or newer
- oxmysql
- Optional: [raven_garage](../raven_garage/README.md) 3.2.0 or newer for vehicles, [raven_notify](../raven_notify/README.md) for prompts and sounds, [raven_logs](../raven_logs/README.md) 1.7.2 or newer

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_garage
ensure raven_itemset
```

The tables are made on the first start, or run `sql/raven_itemset.sql` yourself.

The sets in `config/sets` and the machines in `config/config.machines.lua` are examples. A set with an item your server does not have is turned off, and the console names the item at the start. An item that opens a set has to be in your items as well, `street_case` for example.

## A set

Every `.lua` file in `config/sets` is loaded. This is a whole one:

```lua
AddSet({
    name = "summer_case",
    label = "Summer case",
    kind = "random",
    style = "reel",
    prizes = {
        { item = "bread", count = 3, weight = 60 },
        { account = "money", count = { 1000, 5000 }, weight = 35, rarity = "rare" },
        { vehicle = "sultan", weight = 5, rarity = "legendary", announce = true },
    },
})
```

The player opens it with the item `summer_case`. `item = "other"` takes another one, `cost = { account = "money", count = 500 }` another price, and `item = false` none at all, for a machine. Every field is explained at the top of `config/sets/boxes.lua`.

### Kinds and looks

| `kind` | What the player gets | `style` |
| --- | --- | --- |
| `all` | Everything in it, or what its `chance` lets through | `box`, `lootbox`, `gate`, `cards`, `scratch` |
| `pick` | What they choose, `pick = 2` of them | `choose` |
| `random` | A draw by `weight`, `rolls = 3` out of one | `reel`, `slot`, `capsule`, `wheel`, `cards`, `scratch`, `sticks`, `board`, `box`, `lootbox`, `gate`, `coin` |

| `style` | What it is |
| --- | --- |
| `box` | A gift box in the middle of the screen, the things inside circle around it. No window at all |
| `lootbox` | 3D: a crate that shakes, bursts open and throws the prizes out |
| `gate` | 3D: a seal turns, a double door opens and the prizes come out of the light |
| `coin` | 3D: the player calls heads or tails, then the coin is tossed |
| `reel` | A band from edge to edge, the prizes roll by and stop at one |
| `slot` | A slot machine with 3 to 5 reels and 1 or 3 rows, `slot = { reels = 5, rows = 3 }` |
| `capsule` | 3D: a machine to turn, a capsule rolls out and opens |
| `wheel` | A wheel as wide as the screen |
| `cards` | A fan of cards, dealt for the player to turn over |
| `scratch` | A ticket the player scratches |
| `sticks` | A cup of sticks, one jumps out and a slip with the fortune unrolls |
| `board` | A wall of numbered tickets for the whole server. Needs `pool` |
| `choose` | The things side by side over the whole screen, the chosen one grows |

In `coin` the side a player calls changes nothing about the chances, the server draws by `weight` like everywhere else. A prize lands on the called side and a `nothing` on the other one, so give the set a blank.

Where the game can not draw 3D, those four show the gift box instead. The 3D is only drawn while the window is open.

### Guarantee

`guarantee = { after = 50, rarity = "legendary" }` gives a legendary prize with the 50th at the latest.

| Field | What it does |
| --- | --- |
| `prizes = { "adder" }` | Names the prizes instead of a rarity |
| `reset = true` | When left out: it starts over when one comes by luck |
| `reset = false` | It counts on, so it comes every 50th for sure, however lucky the player was in between |
| `choose = true` | The player locks the one they want |
| `soft = { from = 40, add = 5 }` | 5 percent more with every try from the 40th on |
| `name = "banner"` | Shares the count with other sets of the same name |
| `hide = true` | Counts, but does not tell the player |

### Only some for the whole server

`stock = 1` in a prize makes it the only one there is. When it is won it is out of the draw for everybody and the window says so. `/itemreset crown all` puts it back.

`pool = true` makes a set of a fixed number of tickets out of the `stock` of every prize. Each one can only be drawn once, so the chances change with every ticket. `pool = { refill = true, last = { item = "trophy" } }` fills it up again and gives something extra for the last one.

### When it does not fit

`Config.WhenFull` is for all of them, `full = "wait"` for a set or a machine:

| | |
| --- | --- |
| `"over"` | The player gets it anyway, past the weight and the limit of the item |
| `"wait"` | What fits goes into the bag, the rest waits in the database until there is room. The player takes it from the window of any set |
| `"check"` | It only opens when the most that could come out would fit. With several prizes at once this is close, not exact. What does not fit after all waits like with `"wait"` |

A vehicle the garage refuses and a weapon the player has already always wait. `instead` in a weapon gives something else to who has it.

### How often and when

```lua
limit = { count = 3, every = "day", at = "06:00" },
open = { from = "20:00", to = "23:00", days = { "fri", "sat" } },
jobs = { police = 2 },
require = { groups = { vip = true } },
```

`limit` counts for the player, `per = "job"` or `per = "server"` for all of them. `{ count = 5, hours = 24 }` starts over 24 hours after the first one, `{ count = 1, ever = true }` never. A list has several.

## A machine

Machines are in `config/config.machines.lua`, with one set or several as tabs:

```lua
AddMachine({
    name = "gachapon",
    label = "Gachapon",
    sets = { "gacha_street", "gacha_crown" },
    points = { { coords = vector3(-1206.35, -1561.62, 4.61), radius = 1.5, heading = 35.0 } },
    people = 1,
    idle = 45,
    object = { model = "prop_gumball_01", ground = true },
    act = "turn",
    effects = { start = "coin", work = "rattle", won = "shine", rare = { "shine", "sparks" } },
})
```

### Turns and time

All of it is off until you write it down.

| Field | What it does |
| --- | --- |
| `people = 1` | How many can use one point at once. The others wait in line by pressing the key and hear their number |
| `queue = { turn = 30, open = true }` | Seconds a free place is kept for the next one, and whether the window opens for them. `queue = false` has no line |
| `idle = 45` | Closes the window after 45 seconds without a click, a key or a move of the mouse. A machine with `people` uses 60 when it says nothing, `false` never closes it |
| `time = 120` | Closes it after two minutes even when the player is busy. `{ seconds = 120, waiting = true }` only counts while somebody waits |

What was paid for is always shown and given first. `Config.Queue` and `Config.Window` are for all machines.

### Pictures in the world

`object`, `ped`, `marker`, `blip` and `title` are what stands there. `act` is what the player does, `effects` what everybody sees and hears at `start`, `work`, `won` and `rare`. The names are in `config.effects.lua`. `roam = { show = 1, minutes = 30 }` moves the machine between its points.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Rarities, window, line, colours, sounds, pictures, vehicles, announcements, limits of requests, saving, logs, messages |
| `config.machines.lua` | Machines in the world |
| `sets/*.lua` | The sets |
| `config.lists.lua` | Prizes several sets share, `list = "tools"` |
| `config.effects.lua` | Animations, lights, particles and sounds by name |
| `config.locale.lua` | Every text |
| `config.events.lua` | Names of the framework events |
| `config.database.lua` | Every query |
| `functions/config.framework.*.lua` | Every call to the framework |
| `functions/config.functions.*.lua` | Hooks: before and after an opening, dead or handcuffed, text, notification, sound |
| `functions/config.vehicles.server.lua` | How a vehicle gets into a garage |
| `functions/config.custom.server.lua` | Points of other scripts |

```lua
Config.Hooks.WillOpen = function(playerId, opening)
    return exports.my_skills:level(playerId) >= 5, "You need level 5 for this"
end

Config.Hooks.Opened = function(playerId, opening, prizes, paid)
    exports.my_quests:progress(playerId, "open_box", opening.count)
end
```

## Window

A set and a machine can have every option of `Config.Window` for themselves, `window = { speed = 2.0, each = true }`. `enable = false` gives the prizes at once and shows them as messages. `instant = true` starts at once when a player uses an item, without showing what is inside first.

`color = "#ffb340"` changes the accent of a set, `look = { scale = 1.1, colors = { ... } }` all of it. `theme = "crown"` puts the class `theme-crown` on the window for your CSS in `html/custom.css`.

Icons for `icon` and `Config.Customs`: `gift`, `coin`, `ticket`, `wheel`, `cards`, `question`, `star`, `heart`, `gem`, `game`, `box`, `bag`, `stack`, `car`, `key`, `pistol`, `shield`, `cash`, `bank`, `dirty`, `food`, `flask`, `medical`, `shirt`, `wrench`, `hammer`, `home`, `users`, `vault`, `lock`, `clock`, `grid`, `repeat`, `info`, `alert`. The address of a picture works too.

Pictures of items come from `raven_inventory`, those of vehicles from `raven_garage`. Other folders are two lines in the server.cfg:

```
setr raven_item_images "nui://my_inventory/html/images"
setr raven_vehicle_images "nui://my_garage/html/images"
```

The page is built from `web` with `npm install` and `npm run build`. You only need that when you change it.

## Command

| Command | What it does |
| --- | --- |
| `/itemreset crown` | Shows what the server still has of the set |
| `/itemreset crown all` | Starts its stock, guarantee and limits over for everybody |
| `/itemreset crown 12` | Starts the guarantee and limits of one player over. An identifier works for a player who is offline |

Give the right to it with `add_ace group.admin command.itemreset allow`. `Config.ResetCommand` renames it, `false` turns it off.

## Exports

### Server

| Export | What it does |
| --- | --- |
| `open(playerId, set, options)` | Opens the window for a player. `{ free = 3 }` lets them open three without paying and without limits |
| `give(playerId, set, count, options)` | Draws and gives it without a price and without the window. `{ show = true }` plays it for them. Returns `{ { kind, name, count }, ... }`, or `nil` when it did not work |
| `addSet(def)` | Adds a set, the same table as in `config/sets`. It goes away when your script stops |
| `removeSet(set)` | Takes such a set away again |
| `setEnabled(set, on)` | Turns a set off and on until the next restart |
| `getSets()` | `{ { name, label, kind, style, enabled }, ... }` |
| `getStock(set)` | What the server still has: `{ { name, key, stock, left }, ... }` |
| `getChances(playerId, set)` | The chances of a player right now: `{ { name, kind, percent }, ... }` |
| `getWaiting(playerId)` | What waits for a player: `{ { kind, name, count }, ... }` |
| `getQueue(machine, point)` | `{ users = { ... }, line = { ... } }` with the player ids at a machine with `people` |
| `reset(set, who)` | Like the command. `who` is a player id, an identifier, or `nil` for everybody. Returns how many counters |

Exports that read counters wait for the database the first time, call them in a thread or an event.

### Client

| Export | What it does |
| --- | --- |
| `open()` | Uses the machine the player stands at. `true` when the request was sent |
| `close()` | Closes the window. What was paid for is given anyway |
| `getOpen()` | Name of the set in the window, `nil` otherwise |
| `block(state)` | `true` takes machines and boxes away, for example in handcuffs. They come back when every script that took them gave them back or stopped |

## Logs

Sent to [raven_logs](../raven_logs/README.md) in the category `itemset`, or to `Config.DiscordLogs` of the core without it.

| Title | When |
| --- | --- |
| `Opened` | A player opened something: what, how many, what it cost and what came out |
| `Big prize` | The same with a prize from `Config.BigFrom` on |
| `Reset` | Stock, guarantee or limits were started over |

The console shows mistakes in the config, prizes that could not be given, and openings from far away from a machine. Switch them in the [console settings of the core](../../[core]/raven_core/docs/console.md).
