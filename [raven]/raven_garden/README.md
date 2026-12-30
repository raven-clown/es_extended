<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_garden</h1>
<p align="center">Plants of the players: seeds, water, fertiliser and harvests.</p>
<p align="center"><a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

A player uses a seed from the bag, the plant grows while it has water, and whoever planted it harvests it. There is no window, only a small plate at the plant.

## Install

It needs `raven_core`, `raven_lib`, `oxmysql` and OneSync.

1. Run `sql/items.sql`, or put the names of your own items into the config. An item the server does not know is told in the console on start.
2. The tables are made on the first start. `sql/raven_garden.sql` has the same ones.
3. Start it after the others it works with:

```
ensure raven_core
ensure raven_lib
ensure raven_garden
```

## How it works

| Step | What happens |
| --- | --- |
| Plant | Use a seed from the bag. It goes into the ground a step in front of the player |
| Water | `E` at the plant. A watering lasts 15 minutes, and a plant grows only while it has water |
| Fertilise | `G` at the plant, once for each plant |
| Harvest | `E` when it is grown |
| Fill the can | Use the can at the sea, a lake or a river, or `E` at a place of `Config.WaterPlaces` |

`X` stops the work. The keys can be changed in the settings of the game.

### Time

Every plant keeps how far it was at a moment, and how much water it had then. Everything after that is worked out when somebody asks, so nothing runs for a plant on the server, and after a restart it stands where it should.

With `offline = true` plants grow on while the server is off, and use up their water. With `false` the time stands still for them until it is back. After a crash up to 15 seconds are missing or too many.

Fertiliser counts from the moment it is given. A plant that runs dry waits. It does not die.

### The watering can

The water stays with its can when it is traded or put into a trunk, and two cans never mix. There are two kinds, and both work next to each other:

- **With a bar in the bag.** Needs raven_core 3.22.0 or newer. Run `sql/items.sql`, set `enabled = true` for `tool_can` in `config/itemuses.lua` of raven_core and sell `tool_can` in your shops. `uses` there is how much fits. When VIPs should fill in the 10 of `Config.Can.vip`, set `uses = 10`: everybody else still fills in `Config.Can.uses`. A new can comes with all of them
- **Without it.** Every use that is left is an item of its own: `tool_wateringcan` is empty, `tool_wateringcan_3` waters three plants. This is what an older core uses, and what you get as long as `tool_can` is off

Cans that players already have go on working after the switch. `was` in the same entry turns them into the new one with the same water in it, in every bag, the next time their player joins.

### What the server decides, and what it has to believe

The server uses the position it knows itself. It checks every request when the work starts and again at the end: alive, free hands, no event, on foot, distance, field, spacing, limits, tool, water, owner, room in the bag, and how often somebody asks. The time of the work goes through the farm checks of the core. Harvests are rolled on the server.

Three things only the game of a player knows, and the server can not check them:

- The material of the ground. It has to be one of `Config.Ground`, but the server has to believe which one it is
- The exact height. It has to be within `Config.Limits.height` of the player
- Natural water. With `natural = false` the can is only filled at `Config.WaterPlaces`, which the server measures

### Crashes

A seed, a fertiliser and a harvest are written down before they move. When the server dies in between, the next start finds out from the saved bag of the player whether it happened, and either finishes it or puts it back. So they are never lost and never there twice. The water in a can is only in the bag: after a crash the last use can be back in the can, or gone.

### Drawing

Plants are never entities of the server. The server sends the plants of the squares around a player once, 29 bytes for each, and after that only what changes. Each game draws the closest ones for itself, 60 at most.

The tool in the hand while watering is a normal networked prop, like in every other resource. `raven_optimize` turns those into local ones when it runs.

The delivered models are props of the game. Any other model works too, also one of a resource of your own.

## Config

`config/config.features.lua` turns every part on or off. `true` takes the defaults, a table changes them.

| Feature | Default | What it does |
| --- | --- | --- |
| `open` | on | Planting on ordinary ground. Off leaves only the fields |
| `zones` | on | The fields and forbidden places of `config/config.zones.lua` |
| `offline` | on | Plants grow while the server is off |
| `rain` | on | Rain waters every plant. Needs `raven_weather` or your own answer in the hook `IsRaining` |
| `fertiliser` | on | The fertilisers |
| `natural` | on | The can is filled in the sea, a lake or a river |
| `places` | on | The places of `Config.WaterPlaces`. The list is empty when delivered |
| `vip` | on | More plants and more uses of the can for who carries the VIP item |
| `help` | on | Others water and fertilise your plants |
| `theft` | off | Others harvest your plants, with `share` of the harvest |
| `levels` | on | Levels of `raven_alljob` |
| `games` | off | A game of `raven_minigames` at the end of the work |
| `plate` | on | The plate at a plant. The keys work without it |
| `effects` | on | Dry plants hang to the side, and a dot shows which are dry or grown |
| `staff` | on | `/garden` |

| File | What is in it |
| --- | --- |
| `config/config.plants.lua` | What grows: seed, time, water, models of each stage, harvest, xp |
| `config/config.tools.lua` | The can, how long water lasts, places to fill it, fertilisers |
| `config/config.zones.lua` | The ground plants grow on, fields with their own rules, places where nobody plants |
| `config/config.general.lua` | Keys, limits, VIP, levels, the time of each work, drawing, saving, staff, messages and logs |
| `config/config.look.lua` | Size, colors and parts of the plate, and the dots |
| `config/config.locale.lua` | The texts |
| `config/config.events.lua` | Event names, for another framework |

A person has 5 plants, 7 with the VIP item, a metre between two plants, and at most 80 plants stand within 25 metres. All of that is `Config.Limits`, `Config.Vip` and `Config.Levels`.

The levels are those of the job in `Config.Levels.track`. Delivered it is `rice`, the farming job of `raven_alljob`, so both share one level.

For the number of a ground set `Config.ShowGround = true` and use `/gardenground`.

A mistake in a config file is told in the server console on start, and the default takes its place.

### Staff

| Command | What it does |
| --- | --- |
| `/garden look` | Whose plant this is and how far it is |
| `/garden look 12` | How many plants player 12 has |
| `/garden remove`, `/garden remove 20` | The closest plant, or all within 20 metres |
| `/garden restore`, `/garden restore 20` | Puts back what staff removed here, for 7 days |

While `raven_admin` runs, its permission `world` decides, otherwise the groups in `Config.Staff.rights`. Each of the three has its own right.

## Works with

All of them are optional, and the garden goes on when one is missing or restarts.

| Resource | For what |
| --- | --- |
| `raven_notify` | Messages and the bar of the work. Without it the plate shows the work |
| `raven_inventory` | A bag that is locked waits |
| `raven_weather` | Rain |
| `raven_alljob` | Levels and xp |
| `raven_minigames` | `games` |
| `raven_admin` | The rights of staff |
| `raven_logs` | Everything planted, fertilised, harvested, removed and restored |
| `raven_police`, `raven_ambulance`, `raven_battleworld` | Nobody works with cuffs on, on the ground or in a match |

## Exports

Server:

| Export | What it does |
| --- | --- |
| `isReady()` | `true` once the plants are there |
| `getPlant(id)` | `{ id, kind, label, owner, name, coords, percent, grown, water, left, fertiliser, field, age }`, water, left and age in seconds, left -1 while it is dry |
| `getPlants(who)` | All plants of a player id or an identifier |
| `countPlants(who)` | How many, and how many they may have |
| `getNear(coords, radius)` | Plants up to 200 metres around a place |
| `getWork(playerId)` | `plant`, `water`, `feed`, `harvest`, `refill` or `nil` |
| `stopWork(playerId)` | Ends it, nothing is used up |
| `water(id, seconds)` | Waters a plant, a full watering without `seconds` |
| `fertilise(id, item)` | Gives it a fertiliser that has none |
| `remove(id)`, `restore(id)` | As staff do it |

Client, for the player themself. The server checks each of them like a key:

| Export | What it does |
| --- | --- |
| `getTarget()` | The plant the player stands at |
| `getNear(radius)` | The plants around the player |
| `plant(kind)`, `water()`, `fertilise(item)`, `harvest()`, `refill()` | Starts the work, `true` when the server was asked |
| `getWork()`, `stopWork()` | What the player does, and stopping it |

```lua
for _, plant in ipairs(exports.raven_garden:getPlants(source)) do
    if plant.grown then
        print(plant.label, plant.coords)
    end
end
```

The events `raven_garden:planted`, `raven_garden:watered`, `raven_garden:fertilised` and `raven_garden:harvested` tell other resources of the server afterwards, each with the player id and the plant. `raven_garden:removed` has the plant and who did it.

## Hooks

`config/functions/config.functions.server.lua`

| Hook | When |
| --- | --- |
| `WillPlant`, `WillWater`, `WillFertilise`, `WillHarvest` | Before it happens. `false` stops it, and a text says why |
| `Planted`, `Watered`, `Fertilised`, `Harvested`, `Refilled`, `Removed` | Afterwards |
| `Most`, `Yield` | Change how many plants a player has, or how large a harvest is |
| `IsRaining`, `Level`, `AddXp`, `IsDead`, `ItemGuarded`, `InEvent`, `PlayGame`, `StopGame` | Where the neighbours are asked. Change them for other resources |

`config/functions/config.functions.client.lua`

| Hook | When |
| --- | --- |
| `Notify` | Shows a message |
| `Progress`, `StopProgress` | The bar of the work |
| `PlateHidden` | `true` keeps the plate away |
| `WillWork`, `WorkEnded` | Before the server is asked, and when it is over |

`config/functions/config.framework.server.lua` and `config/functions/config.framework.client.lua` have everything that asks the framework, `config/config.database.lua` every query.

## Tests

```shell
node tools/unit/run.js "[raven]/raven_garden/tests/server_test.lua"
node --test '[[]raven]/raven_garden/web/tests/*.test.mjs'
```

`tests/crash_test.lua` cuts the power before and after every write of a seed, a fertiliser and a harvest. After a change in `web`, run `npm ci` once and `npx vite build` there.
