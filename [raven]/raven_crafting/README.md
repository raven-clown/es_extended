<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_crafting</h1>
<p align="center">Crafting tables with several ways to make a thing, chances, boosters and guarantees.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/crafting.webp" width="860" alt="A workbench"></p>
<p align="center"><sub>A workbench. The names and numbers are samples.</sub></p>

Crafting tables, exchanges and deliveries for raven_core. Several ways to make the same thing, a chance to fail, boosters, protection, a guarantee after enough failures, and ingredients that come from vaults.

## Features

- A window that fits the table: a small panel at the edge for a few recipes, a big picture in the middle for some more, a list with search and categories for many. It shows the chance, what is missing and how many the player can make
- As many tables as you like, each in a file of its own, at as many places as you like, with marker, blip, prop, ped and text in the world
- Items, weapons, money and points of other scripts like experience, both as ingredients and as results, extras with a chance of their own
- Recipes that only tell another script, with a picture, and show whether it worked
- Several methods for one recipe: cheap and risky, or expensive and sure
- Tools that are needed but stay, break when it fails, or turn into something else
- Boosters that raise the chance, protection that saves the tools or everything when it fails, and something back for a failure
- A guarantee: after a number of failures the next one works. Recipes can share the count
- Limits for each player, each job or the whole server: for some hours, every day, week or month, or once ever. Both survive a restart
- Things that are handed out for free, one for each officer for example, and counted again after they leave the job
- Opening hours, dates, and tables that move from place to place
- Ingredients and money from the vaults of [raven_vault](../raven_vault/README.md) or a vault script of your own
- A game of [raven_minigames](../raven_minigames/README.md) before the craft
- Jobs, grades, groups, duty and routing buckets for a table, a recipe or a method
- Animation, prop, light, particles and sounds of its own for every table, and for a craft that works or fails. The prop and the ped of the table move too, and players close by see it
- Tables only a few people can use at once, with a line for the others, and a window that closes when nobody touches it
- Items with a [number of uses](../../[core]/raven_core/docs/item-uses.md) show a bar with what is left. Needs raven_core 3.22.0 or newer, everything else runs with an older one

## Safe with many players

- The server owns the time, the chance and the distance. A player only sends which recipe and how many
- The weight and the item limits are checked before a craft starts, for everything that could come out of it, again on every round, and once more when it is given
- Everything is taken and given in one go. When any part is refused, all of it goes back, also into the vault
- One craft at a time for each player. It stops when they walk away, die, change jobs or may not touch their items
- Counted failures and limits are written together in one query every 15 seconds, only what changed
- Texts, labels and recipes stay on the client, the server sends numbers
- Players close to a table are looked up once every few seconds for all tables together

## Requirements

- raven_core 3.7.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.9.0 or newer
- oxmysql
- Optional: [raven_notify](../raven_notify/README.md) for the progress bar, prompts and sounds, raven_vault 2.11.0 or newer, raven_minigames 1.0.1 or newer, [raven_logs](../raven_logs/README.md) 1.7.0 or newer

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_vault
ensure raven_minigames
ensure raven_crafting
```

The table is made on the first start, or run `sql/raven_crafting.sql` yourself.

The two tables that come with it, `config/tables/workbench.lua` and `config/tables/armory.lua`, are examples. A recipe with an item your server does not have can not be crafted, and the console names the item at the start.

## A table

Every `.lua` file in `config/tables` is loaded. This is a whole one:

```lua
AddTable({
    name = "kitchen",
    label = "Kitchen",
    points = { { coords = vector3(120.0, -1040.0, 29.3), radius = 1.5 } },
    act = "cook",
    recipes = {
        {
            gives = { item = "burger" },
            uses = { { item = "food_bread" }, { item = "meat", count = 2 } },
        },
    },
})
```

An item is `{ item = "food_bread", count = 2 }`, a weapon `{ weapon = "WEAPON_BAT" }`, money `{ account = "money", count = 500 }`, points of another script `{ custom = "exp", count = 50 }`. A field takes one of them or a list.

### Fields of a recipe

Every field can also stand in one of its `methods`. A method uses what the recipe says when it says nothing, and `false` turns it off for that method. `duration`, `most`, `game`, `act`, `effects`, `verb` and `vaults` can stand in the table too, for all its recipes.

| Field | Meaning |
| --- | --- |
| `name` | Id of the recipe. Left out it is the name of what it makes |
| `label`, `description`, `image`, `hint` | Texts and picture |
| `gives` | What it makes. The first is the recipe itself, the others can have a `chance`. Left out it only does what `send` says, and needs a `label` |
| `send` | Tells another script, see [Other scripts](#other-scripts) |
| `verb` | Words of the button and the messages: `exchange`, `deliver`, `sell`, `wash`, `claim`, `upgrade`, or a text for the button |
| `uses` | Used up every time. Can be left out when there is a `limit`, or with `free = true` |
| `cost` | Money for every craft: `500`, or `{ account = "bank", count = 500 }` |
| `needs` | Has to be there and stays. `onFail = "break"` takes it when the craft fails, `onSuccess = { item = "..." }` turns it into something |
| `chance` | Above 0 up to 100. Left out it always works. `hideChance = true` keeps it secret |
| `boost` | Items the player can add: `{ item = "charm", chance = 10, most = 3 }`. Used up either way |
| `protect` | One item the player can add. A failure then breaks nothing in `needs`, with `savesUses = true` it keeps the ingredients and money too, and there is no `onFail` then |
| `onFail` | What the player gets for a failure |
| `guarantee` | `{ name = "rifles", after = 10 }`: after ten failures the next one works, and uses no booster or protection. The same name shares the count. `reset = true` starts over after every success |
| `limit` | See [Limits](#limits) |
| `open` | See [Time and place](#time-and-place) |
| `duration` | ms one craft takes, 300 at least |
| `most` | The most in a row |
| `game` | `"ring"` or `{ name = "ring", difficulty = "hard" }`. Losing it, or stopping while it is on, is a failure and paid at once, it ends the row and the next craft waits for the time of this one. `lost = "stop"` stops and uses nothing |
| `act`, `effects` | See [What a table does](#what-a-table-does) |
| `vaults` | `{ { source = "raven_vault", vault = "personal" } }` |
| `jobs`, `require` | Who can use it |

`jobs = { police = 2 }` is grade 2 and up, `{ police = { 2, 4 } }` only these grades, `{ police = true }` everyone. `require` is the table raven_core uses: `{ groups = { vip = true }, duty = true }`.

The fields of a table and all the rest are explained at the top of `config/tables/workbench.lua`. A recipe with a mistake is left out, and the console says which one and why.

### Limits

| Limit | Meaning |
| --- | --- |
| `{ count = 5, hours = 24 }` | Five in the 24 hours after the first one. `days`, `hours`, `minutes` and `seconds` |
| `{ count = 5, every = "day", at = "06:00" }` | Five a day, starts over at six. `"hour"`, `"week"` with `on = "mon"`, `"month"` with `on = 1` to `28` |
| `{ count = 1, ever = true }` | Once and never again |
| `per = "server"`, `per = "job"` | Everyone together, or everyone in the job of the player |
| `tries = true` | Counts failures too |
| `name = "..."` | Shares the count with other recipes that use the same time |
| `whileJob = true` | Starts over when the player leaves the jobs that may use the recipe. `whileJob = { "police", "offpolice" }` names them, so going off duty is not leaving |
| `takeBack = true` | With `whileJob`: takes what was made when the player leaves, when they carry it and are online. What could not be taken stays counted, so it does not come back with the job until `resetLimits` or `/craftreset`. Added to a recipe that was in use before, it only knows what is made from then on |
| `owned = true` | Counts only what the player still carries, so a lost one can be made again. What is in a vault or a car is not carried |

A recipe can have a list of them, all have to allow it. One taser for each officer, free:

```lua
{
    gives = { weapon = "WEAPON_STUNGUN" },
    verb = "claim",
    jobs = { police = 0 },
    limit = { count = 1, ever = true, whileJob = true, takeBack = true },
}
```

### Time and place

`open` stands in a table, a recipe or a method: `{ from = "20:00", to = "23:00", days = { "fri", "sat" } }`, or a list of them. `after` and `before` take a date like `"2026-12-24"` or `"2026-12-24 18:00"`. It is the clock of the server.

`roam = { show = 1, minutes = 30, tell = true }` in a table shows one of its `points` at a time and moves it every 30 minutes. `tell` sends a message to everyone. `hide = { closed = true }` takes the points away while the table is closed.

### How many people at once

`people = 1` in a table lets one player use a point of it at a time, `people = 3` three. The others wait in line by pressing the key, and hear their number. When a place is free the next one is told and has 15 seconds to take it, then it goes to the one after them. Walking away leaves the line.

`idle = 45` closes the window after 45 seconds without a click, a key or a move of the mouse, and says so in the last ten. A table with `people` uses 60 when it says nothing, so nobody can keep others waiting. `idle = false` keeps the window open even while others wait. A craft that runs is never cut off and keeps the place until it is done.

`time = 120` closes the window after two minutes even when the player is busy with it, `time = { seconds = 120, waiting = true }` only counts while somebody waits.

`Config.Queue` turns the line off, changes the 15 seconds, or opens the window for the next player at once. A table can have its own with `queue = { turn = 30, open = true }`, or `queue = false` for no line. All of this is off for a table that does not ask for it.

### What a table does

`act` is what the player does while they craft, `effects` is what everybody sees and hears. Both stand in a table, a recipe or a method, and take names of `config.effects.lua` or tables like the ones there:

```lua
act = "hammer",
object = { model = "prop_tool_bench02", ground = true },
effects = {
    work = { object = { move = "press", size = 0.04, speed = 900 }, sound = "nui://my_sounds/press.ogg", loop = true },
    success = { "shine", "thumbs_up" },
    failed = { "broken", "facepalm" },
},
```

| Moment | When |
| --- | --- |
| `start` | A craft begins |
| `work` | From the start until the craft is over |
| `success`, `guaranteed` | It worked. `success` is used when `guaranteed` is left out |
| `failed`, `protected` | It did not. `failed` is used when `protected` is left out |
| `stop` | The player stopped or walked away |

An effect can move the prop of the table (`object`), let its ped do something (`ped`), add a gesture of the player (`anim`), `particles`, a `light`, a `sound` and a shake of the camera. A model with an animation of its own plays it with `object = { dict = "...", clip = "..." }`, every other model can `shake`, `press`, `lift`, `spin` or `sway`. All fields are at the top of `config.effects.lua`. `effects = { work = false }` in a recipe turns off what the table does.

### Other scripts

```lua
{
    name = "lesson",
    label = "Driving lesson",
    image = "licence.png",
    verb = "deliver",
    uses = { custom = "exp", count = 100 },
    send = { export = "my_school:addLesson", args = { "car" }, must = true },
}
```

`send` is an `export`, an `event` on the server or a `clientEvent`, or a list of them. An export and an event get the player id, then `args`, the craft and the outcome. `on` is `"success"`, `"failed"` or `"always"`. With `must = true` the export is asked before anything is given: when it returns `false`, fails, or its resource stops before it answered, the player gets everything back.

`custom` are points another script keeps. Name them in `Config.Customs` and write how to read, take and give them in `config/functions/config.custom.server.lua`.

### The window of a table

| Field | Meaning |
| --- | --- |
| `layout` | `"side"`, `"stage"` or `"grid"`. Left out it is a panel up to 3 recipes, the big picture up to 8 and the list for more. The numbers are in `Config.Window` |
| `position` | Where the panel is: `right`, `left`, `center`, `top-right`, `bottom-right`, `top-left`, `bottom-left` |
| `window` | Any option of `Config.Window` for this table, `{ stay = false, search = false }` |
| `look` | Size and colours, `{ scale = 1.1, colors = { accent = "#ffb340" } }` |
| `text`, `progress`, `nearby` | The text of the key, whether the bar of raven_notify shows, and `false` to keep the effects to the player |
| `icon` | In the corner of the window: a name from the list below or the address of a picture |
| `categories` | Tabs above the recipes |
| `hide = { recipes = true }` | Shows one recipe without the list, for a small table |
| `hide = { categories = true }`, `hide = { all = true }` | No tabs, or no tab for everything |
| `hide = { locked = true }` | Leaves out recipes the player has no access to |
| `theme = "forge"` | Puts the class `theme-forge` on the window. Write its colours in `html/custom.css`, an example is in the file |

Icons for a table, a category and `Config.Customs`: `wrench`, `hammer`, `heart`, `medical`, `pistol`, `food`, `flask`, `shirt`, `gem`, `car`, `key`, `star`, `home`, `users`, `box`, `bag`, `vault`, `shield`, `cash`, `bank`, `dirty`, `lock`, `clock`, `stack`, `grid`, `game`, `repeat`, `info`, `alert`. A category can use the address of a picture too.

### Vaults

The player picks one vault. The list says how many of the ingredients each one completes, with the best on top, and `group = "Family"` in the config puts vaults together. With a single vault it is only a tick. What they carry is used first, the vault gives the rest. When two players want the last of something at the same moment, one of them gets it and the other keeps everything. Tools, boosters, protection and weapons have to be on the player, and what is made always goes to the player. raven_vault treats it like taking things out by hand: its rules, hooks and logs count. A vault that limits how many use it at the same time (`users` in raven_vault) is in use until the craft is over, and a craft does not start while it has no free place.

With `vault = "family"` the list has every family vault the player owns or is a member of. A member needs the `craft` right there, which the owner turns on in the vault, and does not need the right to take things out. The history of the vault shows what was used and by whom.

`config/functions/config.vault.server.lua` holds the vault scripts it can use. Another one is five functions: is it running, which vaults may this player use, what is in it, take, give back. The entry for `nc_vault` follows its manual and has not been run against it.

An ingredient with a [number of uses](../../[core]/raven_core/docs/item-uses.md) has to be in the bag. A vault keeps its pieces under names of their own, so there it counts as missing.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Window, line of waiting players, colours, pictures, key, command, time, distance, rate limit, saving, players close by, logs, look of the messages |
| `config.effects.lua` | Animations, particles, lights, sounds and moves of the props by name |
| `config.locale.lua` | Every text |
| `config.events.lua` | Names of the framework events |
| `config.database.lua` | Every query |
| `functions/config.framework.*.lua` | Every call to the framework |
| `functions/config.functions.*.lua` | Hooks: before and after a craft, chance and time of a player, dead or handcuffed, text, notification, progress, sound |
| `functions/config.vault.server.lua` | Vault scripts |
| `functions/config.custom.server.lua` | Points of other scripts |

Give experience, raise the chance with a skill, or refuse a craft:

```lua
Config.Hooks.Chance = function(playerId, craft, chance)
    return chance + exports.my_skills:level(playerId, "smith")
end

Config.Hooks.Crafted = function(playerId, craft, outcome, given, taken)
    exports.my_skills:add(playerId, "smith", 5)
end
```

## Window

`Config.Window` sets how the window behaves: whether it stays open during a craft, closes when something was made, opens on the recipe the player looked at last, and from how many recipes on it has a search. While a recipe starts with a game the window hides, and it comes back when the whole craft is done. When a player closes it during a craft, the bar of raven_notify shows the rest.

`enable = false` turns it off. The command and the exports still work, so you can build a window of your own.

Pictures come from `raven_inventory`. Another folder is one line in the server.cfg, for every raven resource:

```
setr raven_item_images "nui://my_inventory/html/images"
```

The page is built from `web` with `npm install` and `npm run build`. You only need that when you change it.

## Command

| Command | What it does |
| --- | --- |
| `/craft` | Opens the table you stand at. Without the window it lists what the table makes and the vaults you can use there |
| `/craft bread 5` | Crafts five of it |
| `/craft bread 5 1` | Takes what you do not carry from the first vault of the list |
| `/craft` while you craft | Stops it |

`Config.Command = false` turns it off.

`/craftreset all kitchen burger` starts the limits of a recipe over, `/craftreset 12 kitchen` those of one player for the whole table. Give the right to it with `add_ace group.admin command.craftreset allow`. `Config.ResetCommand` renames it.

## Exports

### Client

| Export | What it does |
| --- | --- |
| `craft(recipe, options)` | Crafts at the table the player stands at. Options: `method` (name or number), `count`, `boost = { [1] = 2 }`, `protect = 1`, `vault = 1`. `true` when the request was sent |
| `stop()` | Stops the craft. What is made stays |
| `getCraft()` | `{ table, recipe, method, count, round }` while the player crafts, `nil` otherwise |
| `open()` | Opens the table the player stands at. `true` when the request was sent |
| `close()` | Closes the window. A craft goes on. `true` when it was open |
| `getOpen()` | Name of the table that is open, `nil` otherwise |
| `block(state)` | `true` takes the key away, for example in handcuffs. It comes back when every script that took it gave it back or stopped |

### Server

| Export | What it does |
| --- | --- |
| `craft(playerId, table, recipe, options)` | Starts a craft wherever the player is. Everything but the distance is checked. Options: `method`, `count`, `boost`, `protect`. Returns `true`, or `false` and a key of `config.locale.lua` |
| `stop(playerId)` | Stops the craft |
| `getCraft(playerId)` | Like on the client, with `remote = true` when a script started it |
| `getPoints(who, name)` | Failures counted for a guarantee. `who` is a player id or an identifier, also of a player who is offline |
| `setPoints(who, name, points)` | Sets them |
| `addPoints(who, name, points)` | Adds some, or takes some with a number below 0 |
| `getLimits(playerId, table, recipe)` | Every limit as `{ recipe, method, name, per, count, used, left }`. `left` is the seconds until it starts over, `-1` for never |
| `resetLimits(who, table, recipe)` | Starts them over. `who` is a player id, an identifier or `nil` for everybody. Returns how many |
| `isOpen(table, recipe, method)` | Whether it can be used now, and the seconds until that changes |
| `getQueue(table, point)` | `{ users = { ... }, line = { ... } }` with the player ids at a table with `people`. `point` is `1` when it is left out |
| `getSpots(table)`, `moveSpots(table)` | The points of a table with `roam` that are there now, and moving it at once |

A table without `points` can only be used through the server export. The exports for counters wait for the database the first time, call them in a thread or an event.

## Logs

Sent to [raven_logs](../raven_logs/README.md) in the category `crafting`, or to `Config.DiscordLogs` of the core without it.

| Title | When |
| --- | --- |
| `Crafted` | A player is done: what, how many, how many failed, and everything that came out of a vault |
| `Counter changed` | Another script changed a guarantee |
| `Limits reset` | Limits were started over by a command or a script |
| `Taken back` | A player left a job and gave something back |

The console shows mistakes in the config, things that could not go back to a player or vault, and starts from far away from a table when nobody else was told. Those starts go to the [anti-cheat of the core](../../[core]/raven_core/docs/anticheat.md) as `crafting`: a log until its `Actions` say otherwise. Switch the lines in the [console settings of the core](../../[core]/raven_core/docs/console.md).
