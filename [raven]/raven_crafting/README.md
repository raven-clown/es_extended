# raven_crafting

Crafting tables for raven_core. Several ways to make the same thing, a chance to fail, boosters, protection, a guarantee after enough failures, and ingredients that come from vaults.

## Features

- A window with search, categories, pictures, the chance, what is missing and how many the player can make. It has its own look for every table if you want one
- As many tables as you like, each in a file of its own, at as many places as you like, with marker, blip, prop, ped and text in the world
- Items, weapons and money both as ingredients and as results, extras with a chance of their own
- Several methods for one recipe: cheap and risky, or expensive and sure
- Tools that are needed but stay, break when it fails, or turn into something else
- Boosters that raise the chance, protection that saves the tools or everything when it fails, and something back for a failure
- A guarantee: after a number of failures the next one works. Recipes can share the count
- Limits for each player, for example 5 a day. Both survive a restart
- Ingredients and money from the vaults of [raven_vault](../raven_vault/README.md) or a vault script of your own
- A game of [raven_minigames](../raven_minigames/README.md) before the craft
- Jobs, grades, groups, duty and routing buckets for a table, a recipe or a method
- Animation, scenario, prop, particles and sounds, seen by players close by as well

## Safe with many players

- The server owns the time, the chance and the distance. A player only sends which recipe and how many
- Everything is taken and given in one go. When any part is refused, all of it goes back, also into the vault
- One craft at a time for each player. It stops when they walk away, die, change jobs or may not touch their items
- Counted failures and limits are written together in one query every 15 seconds, only what changed
- Texts, labels and recipes stay on the client, the server sends numbers
- Players close to a table are looked up once every few seconds for all tables together

## Requirements

- raven_core 3.7.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.4.0 or newer
- oxmysql
- Optional: [raven_notify](../raven_notify/README.md) for the progress bar, prompts and sounds, raven_vault 2.10.0 or newer, raven_minigames 1.0.1 or newer, [raven_logs](../raven_logs/README.md) 1.7.0 or newer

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
            uses = { { item = "bread" }, { item = "meat", count = 2 } },
        },
    },
})
```

An item is `{ item = "bread", count = 2 }`, a weapon `{ weapon = "WEAPON_BAT" }`, money `{ account = "money", count = 500 }`. A field takes one of them or a list.

### Fields of a recipe

Every field can also stand in one of its `methods`. A method uses what the recipe says when it says nothing, and `false` turns it off for that method. `duration`, `most`, `game`, `act`, `effects` and `vaults` can stand in the table too, for all its recipes.

| Field | Meaning |
| --- | --- |
| `name` | Id of the recipe. Left out it is the name of what it makes |
| `label`, `description`, `image`, `hint` | Texts and picture |
| `gives` | What it makes. The first is the recipe itself, the others can have a `chance` |
| `uses` | Used up every time |
| `cost` | Money for every craft: `500`, or `{ account = "bank", count = 500 }` |
| `needs` | Has to be there and stays. `onFail = "break"` takes it when the craft fails, `onSuccess = { item = "..." }` turns it into something |
| `chance` | Above 0 up to 100. Left out it always works. `hideChance = true` keeps it secret |
| `boost` | Items the player can add: `{ item = "charm", chance = 10, most = 3 }`. Used up either way |
| `protect` | One item the player can add. A failure then breaks nothing in `needs`, with `savesUses = true` it keeps the ingredients and money too, and there is no `onFail` then |
| `onFail` | What the player gets for a failure |
| `guarantee` | `{ name = "rifles", after = 10 }`: after ten failures the next one works, and uses no booster or protection. The same name shares the count. `reset = true` starts over after every success |
| `limit` | `{ count = 5, hours = 24 }` with `days`, `hours`, `minutes` or `seconds`. `tries = true` counts failures, `name` shares it with other recipes |
| `duration` | ms one craft takes, 300 at least |
| `most` | The most in a row |
| `game` | `"ring"` or `{ name = "ring", difficulty = "hard" }`. Losing it, or stopping while it is on, is a failure and paid at once, it ends the row and the next craft waits for the time of this one. `lost = "stop"` stops and uses nothing |
| `act`, `effects` | Names of `config.effects.lua`, or tables like the ones there |
| `vaults` | `{ { source = "raven_vault", vault = "personal" } }` |
| `jobs`, `require` | Who can use it |

`jobs = { police = 2 }` is grade 2 and up, `{ police = { 2, 4 } }` only these grades, `{ police = true }` everyone. `require` is the table raven_core uses: `{ groups = { vip = true }, duty = true }`.

The fields of a table and all the rest are explained at the top of `config/tables/workbench.lua`. A recipe with a mistake is left out, and the console says which one and why.

### The window of a table

| Field | Meaning |
| --- | --- |
| `categories` | Tabs above the recipes |
| `hide = { recipes = true }` | Shows one recipe without the list, for a small table |
| `hide = { categories = true }`, `hide = { all = true }` | No tabs, or no tab for everything |
| `hide = { locked = true }` | Leaves out recipes the player has no access to |
| `theme = "forge"` | Puts the class `theme-forge` on the window. Write its colours in `html/custom.css`, an example is in the file |

### Vaults

The player picks a vault. What they carry is used first, the vault gives the rest. Tools, boosters, protection and weapons have to be on the player, and what is made always goes to the player. raven_vault treats it like taking things out by hand: its rules, hooks and logs count.

`config/functions/config.vault.server.lua` holds the vault scripts it can use. Another one is five functions: is it running, which vaults may this player use, what is in it, take, give back. The entry for `nc_vault` follows its manual and has not been run against it.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Window, colours, pictures, key, command, time, distance, rate limit, saving, players close by, logs, look of the messages |
| `config.effects.lua` | Animations, particles and sounds by name |
| `config.locale.lua` | Every text |
| `config.events.lua` | Names of the framework events |
| `config.database.lua` | Every query |
| `functions/config.framework.*.lua` | Every call to the framework |
| `functions/config.functions.*.lua` | Hooks: before and after a craft, chance and time of a player, dead or handcuffed, text, notification, progress, sound |
| `functions/config.vault.server.lua` | Vault scripts |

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

`Config.Window` sets how the window behaves: whether it stays open during a craft, closes when something was made, opens on the recipe the player looked at last, and from how many recipes on it has a search. While a recipe starts with a game the window hides and comes back after it. When a player closes it during a craft, the bar of raven_notify shows the rest.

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

A table without `points` can only be used through the server export. The exports for counters wait for the database the first time, call them in a thread or an event.

## Logs

Sent to [raven_logs](../raven_logs/README.md) in the category `crafting`, or to `Config.DiscordLogs` of the core without it.

| Title | When |
| --- | --- |
| `Crafted` | A player is done: what, how many, how many failed, and everything that came out of a vault |
| `Counter changed` | Another script changed a guarantee |

The console shows mistakes in the config, things that could not go back to a player or vault, and starts from far away from a table. Switch them in the [console settings of the core](../../[core]/raven_core/docs/console.md).
