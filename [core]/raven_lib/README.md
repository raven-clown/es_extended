<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_lib</h1>
<p align="center">The libraries every raven resource shares, so each rule exists once.</p>
<p align="center"><a href="#install">Install</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Shared Lua libraries for the raven resources. Nothing runs inside raven_lib itself: each resource loads the files it needs into its own scripts with `@raven_lib/...` in its `fxmanifest.lua`, the same way `@oxmysql/lib/MySQL.lua` is loaded.

| Library | Side | Used by |
| --- | --- | --- |
| Storage | server | raven_vault, raven_trunk |
| Points | client | raven_vault, raven_garage, raven_economy, raven_crafting, raven_stealjobs |
| Things | shared | raven_crafting, raven_stealjobs |
| Effects | client | raven_crafting, raven_stealjobs |
| Nearby | server | raven_crafting, raven_stealjobs |
| Spots | server | raven_crafting, raven_stealjobs |
| Store view | client | raven_inventory |
| Rob rules | shared | raven_inventory |
| Messages | shared | every resource with messages |
| Rows | shared | raven_garage, raven_admin |
| Hooks | shared | every resource with `Config.Hooks` |
| Marks | shared | raven_billing |
| Locks | server | raven_billing |
| Wallet | server | raven_billing |

## Requirements

- raven_core: 3.1.0 or newer for the storage library (it relies on `flushInventory` and `esx:itemsRefreshed`). Points, store view and rob rules also work on 3.0.0
- oxmysql, for the storage library's default database adapter
- raven_inventory is optional. The storage library asks `exports.raven_inventory:isLocked` before every move and treats a missing or failing export as "not locked"

## Install

Start it after raven_core and before every resource that loads it:

```
ensure raven_core
ensure raven_lib
ensure raven_inventory
ensure raven_vault
ensure raven_trunk
```

## Layout

| Folder | What lives there | Rules |
| --- | --- | --- |
| `shared/domain/` | Pure rules: amounts, names, whitelist and blacklist, capacity, slots, rate limit, move checks, weapon picks, the client store view, rob checks, point selection | No natives, no `ESX`, `exports`, `MySQL` or `xPlayer`. Tested in `tests/` |
| `adapters/` | The default adapters: every call to MySQL, raven_core, raven_inventory and the player object | Replace them to run on another core or database |
| root (`storage.lua`, `points.lua`) | The engines: cache, batching, events, threads, markers | Natives are fine, the framework only through an adapter |

`tools/arch/check.js` checks the domain rules, and checks the engines for direct use of `ESX`, `xPlayer`, `MySQL` and the core and oxmysql exports. Other exports, such as the lock in raven_inventory, are kept in the adapters by review.

## Storage (server)

Keeps storages in memory and writes changed ones to the database in one batched query every few seconds, on resource stop and before a txAdmin restart. It validates every move: whole amounts, whitelist or blacklist rules, capacity by count or weight, slot limits, `canCarryItem`, weapons with ammo, tint and components, bound items and the player's lock in raven_inventory. Every change is written to the core's item ledger.

Items with a number of uses (raven_core 3.22.0) need nothing here: every number left is a name of its own. A rule for the main name holds for all pieces, the limit of the player counts them together, and `purge` with the main name takes all of them.

Load the three files in this order, after oxmysql:

```lua
server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/storage.lua",
    "@raven_lib/adapters/storage.lua",
    "@raven_lib/storage.lua",
    "server/main.lua",
}
```

```lua
local store = RavenStorage.new({ table = "my_stash", key = "id", event = "my_stash:update" })
local rules = RavenStorage.rules({ items = { type = "blacklist", list = { "weed" } } })
rules.capacity, rules.mode = 100, "weight"

local xPlayer = ESX.GetPlayerFromId(source, RavenStorage.MOVE_FIELDS)
local ok, err, moved = store:move(xPlayer, "stash:1", "put", "items", "bread", 5, rules)
store:broadcast("stash:1")
```

The table is created on start with the key column (`VARCHAR(keySize)`, 100 by default) and `items`, `accounts` and `weapons` columns, each JSON text.

### Moving more than one thing

`store:move` moves all of the amount or nothing. For the rest:

| Function | What it does |
| --- | --- |
| `store:moveMost(player, id, act, kind, name, amount, rules, reason)` | Moves as much as fits. Returns `ok, why, moved`; `why` is also there when a part of it stayed |
| `store:pass(player, from, to, kind, name, amount, rulesFrom, rulesTo, part)` | From one storage into another without the bag. The rules of both count. `part = true` moves what fits |
| `store:isEmpty(id)` | `nil` when it could not be read |
| `store:drop(id)` | Deletes the row of an empty storage nobody has open |

Two fields of the rules go with them:

| Field | What it does |
| --- | --- |
| `exact = true` | The reason says what is full: `storage_full` or `storage_slots`, `player_full` or `player_limit`. Without it slots are `storage_full` and an item limit is `player_full`, so a resource needs no new texts |
| `later = true` | A move does not send the bag. Call `RavenStorage.settle(player)` once after the last one |

### Options of `RavenStorage.new`

| Option | Default | Meaning |
| --- | --- | --- |
| `table`, `key` | required | Table and key column, letters, digits and `_` only |
| `keySize` | `100` | Length of the key column when the table is created |
| `event` | none | Client event `broadcast` sends to everyone watching a storage |
| `idle` | `600000` | Milliseconds a storage nobody watches stays in memory |
| `dropEmpty` | `false` | Delete the row of a storage that became empty instead of saving it |
| `flushInterval` | `5000` | Milliseconds between batched saves |
| `adapter` | default | `{ db = {...}, ledger = {...} }`, see below |

### Adapters

Each store talks to the database and the ledger only through its adapter. `RavenStorage.new` takes every function you pass in `adapter.db` and `adapter.ledger` and fills the rest from `RavenStorageAdapter` (the default, in `adapters/storage.lua`). A function that is neither given nor in the default stops `new` with an error. Stores without an `adapter` use the default as it is, so they share the same SQL and no resource needs a copy of it.

| `db` function | Called with | Returns |
| --- | --- | --- |
| `ready(cb)` | a function to run once the database is up | |
| `prepare(table, key, keySize)` | on `ready`, to create or upgrade the table | |
| `fetch(table, key, id)` | one storage | the row `{ items, accounts, weapons }` (JSON text) or nil |
| `fetchMany(table, key, ids)` | up to 100 ids | rows `{ id, items, accounts, weapons }` |
| `save(table, key, rows)` | up to 100 rows `{ id, itemsJson, accountsJson, weaponsJson }` | anything; an error keeps the rows for the next save |
| `delete(table, key, ids)` | up to 100 ids, with `dropEmpty` | anything; an error keeps them for the next save |
| `find(table, key, column, name, after, limit)` | `column` is `items` or `weapons`; ids greater than `after` that hold `name` | rows `{ id }`, ordered by id |
| `rename(table, key, oldId, newId)` | moving a storage to a new id | the number of rows changed |

| `ledger` function | Called with |
| --- | --- |
| `holder(entry)` | `{ holder = "table:id", origin, kind, name, delta, after }` for every add, remove, wipe, purge and rename |
| `context(ctx)` | `{ place = "table:id", reason = "put" or "take" }` around a player move, then `{}` |

Errors in `prepare`, `fetch`, `fetchMany`, `save`, `delete`, `find` and both ledger functions are caught. Errors in `ready` and `rename` are passed to the caller.

The default adapter also has two parts shared by every store in the resource:

- `core`: `item(name)`, `weaponLabel(name)`, `accountLabel(name)`, `allowed(kind, name, action, personal)`, `locked(playerId)` and `log(name, title, message)`
- `player`: how a move reads and changes the player object passed to `store:move` (`count`, `canCarry`, `addItem`, `money`, `weapon`, `giveWeapon` and so on). `RavenStorageAdapter.fields` (also `RavenStorage.MOVE_FIELDS`) lists the player fields these need

To run the storage on something else than raven_core and oxmysql, load your own file that sets `RavenStorageAdapter` with the same parts in place of `adapters/storage.lua`. `storage.lua` stops with an error when it loads if `fields` or any `core` or `player` function is missing, so an incomplete replacement never leaves bound items storable or locked players able to move things. `db` and `ledger` are checked at `new`.

## Points (client)

Interaction points: markers drawn only when close, blips, props streamed in and out by distance, the nearest point in range, a text prompt and one key binding.

```lua
client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "client/main.lua",
}
```

```lua
RavenPoints.add({ coords = vector3(0.0, 0.0, 70.0), radius = 1.5, text = "[E] Open", marker = { sprite = 27 } })
RavenPoints.input("my_stash", "Open stash", "E", function(point) end)
```

The default adapter shows the prompt with raven_notify, or esx_textui when raven_notify is not running, and registers the key with the FiveM key mapping, no framework needed. Set `RavenPoints.showText(text, p)` and `RavenPoints.hideText(p)` to use your own prompt, and `RavenPoints.entered(p)` and `RavenPoints.exited(p)` to run code when the player steps into or out of a point.

A point can also have:

| Field | What it is |
| --- | --- |
| `hold` | ms its key has to be held, for `RavenPoints.holdInput` |
| `ped` | `{ model, heading, offset = -1.0, collision, animation }`. `animation` is `{ dict, clip, flag }` or `{ scenario }` |
| `title` | `{ text, distance, offset, scale, font, outline, idle, active }`, a text floating over the point |
| `onEnter`, `onExit` | functions for this point only |

`RavenPoints.spawned(kind, entity, p)` and `RavenPoints.removed(kind, entity, p)` run for every prop and ped, `kind` is `"object"` or `"ped"`. `RavenPoints.whileDead = true` lets a dead player use the points. `p.hidden = true` on a point that `add` returned takes it away with its marker, prop and ped until it is `false` again, call `RavenPoints.refreshBlips()` after it when the point has a blip. `RavenPoints.animate(ped, animation)` plays an animation or scenario on a ped, in the form `ped` takes.

`RavenPoints.holdInput(name, label, key, onPress, onRelease)` takes the place of `input` for points with `hold`: `onPress(p)` runs once the key was down that long and the player still stands there, at once for a point without `hold`. `onRelease(p)` runs when the key comes up after that. The prompt shows how far it is through `RavenPoints.holding(on, p)`, which a resource can replace.

`RavenPoints.retext(p, text)` changes the text of a point, `nil` takes it away. `RavenPoints.remove(p)` takes one point away with its prop and ped.

## Things (shared)

`shared/domain/things.lua` reads what configs have in common. Every reader takes `say(text, ...)`, which it calls with what is wrong.

| Function | Use |
| --- | --- |
| `thing(raw, say, customs)`, `things(raw, say, what, customs)` | `{ item = "bread", count = 2 }`, `{ weapon = "WEAPON_PISTOL", ammo = 24 }`, `{ account = "money", count = 500 }` as `{ kind, name, count, ammo, label }` |
| `readOpen(raw, say)`, `open(slots, now)` | Opening hours with days and dates, and whether they are open now and for how long |
| `jobOk(jobs, job, grade)` | `{ police = 2 }` is grade 2 and up, `{ police = { 2, 4 } }` only these, `true` everyone |
| `fits(own, gives, held, room)` | Whether the player can carry what comes out once what goes in is gone |
| `readGame`, `readRoam`, `named`, `checkEffect` | Minigames, moving points and effects of a config |
| `secondsOf`, `clockOf`, `dateOf`, `percent`, `whole`, `listOf`, `before` | Small readers |

## Limits (shared)

`shared/domain/limits.lua` reads how often something can be done: `{ count = 5, hours = 24 }`, `{ count = 1, every = "day", at = "06:00" }` or `{ count = 1, ever = true }`, with `per = "player"`, `"job"` or `"server"`. Load it after `things.lua`.

| Function | Use |
| --- | --- |
| `read(raw, say, own)` | The limit of a config, `own` is its name when it has none |
| `used(limit, used, since, now)` | How much of it is used now, since when, and the seconds until it starts over: 0 when it can be used, -1 when it never does |
| `owner(limit, identifier, job)` | Who it counts for |

## Places (server)

`adapters/places.lua` lets only a few players use a point at once: `RavenPlaces.enter(playerId, entry, point, open)` answers whether it is free, or the number in the line, `leave(playerId)` gives the place on, `touch(playerId, entry, point)` starts the idle time over, `list(entry, point)` is who uses it and who waits. The resource fills in `busy`, `near`, `tell`, `turn`, `late` and `gone`. An entry gets `people`, `idle`, `time` and `queue` from `RavenThings.readPlace`.

## Counters (server)

`adapters/counters.lua` keeps numbers for a player or for the server: `RavenCounters.of(owner)` loads them the first time and waits for the database, `get(entry, name)` and `set(entry, name, points, since)` do not wait, `forget(name, owner)` starts one over. `start()` makes the table and saves what changed every `Config.SaveInterval`, `flush()` saves now. The resource brings the queries: `Config.DatabaseReady`, `DatabaseCreate`, `DatabaseLoad`, `DatabaseSave`, `DatabaseClean` and `DatabaseForget`, raven_crafting shows how.

## Effects (client)

`RavenEffects.play(effect, spot, hold)` plays an effect of a config: particles, a sound, light, the prop and the ped of a place, a gesture of the player. `spot = { ped, point, own }`, `hold` keeps it going until `stop()` of what it returns. Load it after `points.lua`. It needs the hooks `PlaySound` and `StopSound`. raven_crafting lists every field in its `config.effects.lua`.

## Nearby (server)

`RavenNearby.send(event, playerId, key, coords, ...)` sends an event to the players near a place, without the one it is about. It uses `Config.Nearby = { enable, distance, most, refresh }` of the resource and reads the positions of all players once for every place in use.

## Spots (server)

`RavenSpots.start(entries)` keeps track of which points are there. An entry has `index`, `name` and `points`, and one or more of `roam = { show, seconds }`, `open` with `hide = { closed = true }`, and `gone = true`. `RavenSpots.at(entry, point)` tells whether a point can be used, `list(entry)` which ones, `move(entry)` moves it now, `away(entry, point, seconds)` takes a point away for a while and `back(entry)` brings them back. Clients read `GlobalState[resource name]`: `{ [index as text] = { point, ... } }`. It runs the hook `Moved(name, points)`.

## Actions (client)

What the ped of the player does while a bar or a game runs. Everything is given back with `stop`.

```lua
--@ fxmanifest.lua
client_scripts { "@raven_lib/adapters/act.lua" }

local act = RavenAct.start({
    anim = { dict = "mini@repair", clip = "fixing_a_ped", flag = 49 },
    prop = { model = "prop_tool_wrench", bone = 57005 },
    freeze = true,
}, -1)
act.stop()
```

`scenario = "WORLD_HUMAN_HAMMERING"` takes the place of `anim`. The second argument is how many ms the animation runs, `-1` until `stop`. `act.stop(true)` also ends what the ped did before.

When `raven_optimize` runs and has the model in `Config.Models`, the prop goes through it and every client shows it for itself. Otherwise it is an object of the network, as before.

## Messages (shared)

A message from the server travels as one number instead of a sentence. Both sides load the same locale file, the server sends the place of the text in it and the client looks it up.

```lua
-- shared_scripts: "@raven_lib/shared/domain/notice.lua", then your locale file
local notice = RavenNotice.new(Config.Locale)

-- server
TriggerClientEvent("my_script:notify", playerId, notice.pack("no_money", "error", 500))

-- client
RegisterNetEvent("my_script:notify", function(...)
    local text, kind, key = notice.read(...)
end)
```

`kind` is `"success"`, `"error"` or `"info"`. The values after it fill the `%s` of the text. A key that is not in the locale file is sent and shown as it is.

## Rows (shared)

`RavenRow.new(fields, enums)` sends a table without its field names. Both sides build the same row; `pack` and `unpack` do one table, `packAll` and `unpackAll` a list. Add new fields at the end.

```lua
local row = RavenRow.new({ "plate", "fuel", "state" }, { state = { "parked", "out" } })
row.unpack(row.pack({ plate = "ABC 123", fuel = 40, state = "out" }))
```

## Hooks (shared)

Runs the functions in `Config.Hooks`, so a mistake in one never stops the resource.

| Function | Use |
| --- | --- |
| `RavenHooks.allow(name, ...)` | `Will` and `Can` hooks. Returns `true`, or `false` and the reason. A hook that fails stops the action, a missing one allows it |
| `RavenHooks.run(name, ...)` | Hooks that run after something happened. They start at once in a thread of their own, so a hook that waits holds nothing up |
| `RavenHooks.blocks(name, ...)` | Hooks that answer `true` to hold something back. A hook that fails counts as `true`, a missing one as `false` |
| `RavenHooks.ask(name, fallback, ...)` | Hooks that answer with a value. `fallback` is used when the hook is missing, fails or returns nil |

## Marks, locks and wallet (server)

For a resource that takes money from a player and writes in a table of its own what it was for. No single query does both, so a crash in between would lose the money or take it twice. Each payment gets a number, and the player carries that number in the same row as the money until the payment is finished.

```lua
server_scripts {
    "@raven_lib/shared/domain/marks.lua",
    "@raven_lib/adapters/locks.lua",
    "@raven_lib/adapters/wallet.lua",
}
```

1. Write the payment with the state `RavenMarks.BEGUN` and a number from `RavenMarks.stamp(last, os.time())`
2. `wallet.touch(player, { { "money", -500 } }, number, "Bill")` takes the money and marks the player, or does neither
3. `wallet.saved(identifier, number)` saves the player and answers `true` once the row in the database has the mark
4. Finish the payment in the table, then `wallet.unmark(identifier, number)`

After a crash `RavenMarks.next(number, state, player, age, patience)` answers for every payment that is not finished whether to go on, to cancel it, to give the money, or to wait for the player. A payment to a player is `OWED` and carries the number below zero, `RavenMarks.given(number)`.

`RavenWallet.new(options)` needs `player(identifier)`, `save(playerId)` and `saved(identifier)`, described at the top of `adapters/wallet.lua`. `RavenLocks.new().run(keys, fn, ...)` lets one after the other in, for example with the identifier as the key. Several keys are always taken in the same order, so two never wait for each other forever.

## Store view (client)

`StoreView.apply`, `source`, `diff` and `index` keep a client copy of a storage from the full and partial payloads the storage library sends. Load `@raven_lib/shared/domain/storeview.lua` in `client_scripts`.

## Rob rules (shared)

`RobRules` holds the rob and search checks raven_inventory runs on both sides. Load `@raven_lib/shared/domain/robrules.lua` in `shared_scripts`.

## Tests

```sh
cd ../../tools/loadtest && npm install
node ../unit/run.js
```
