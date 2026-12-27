<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_alljob</h1>
<p align="center">Gathering jobs by hand, with levels, perks and delivery into your own trunk.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/alljob.webp" width="860" alt="The board of jobs"></p>
<p align="center"><sub>The board of jobs. The names and numbers are samples.</sub></p>

Gathering jobs for raven_core. Walk up to a spot, press E, gather it by hand. Every job has levels that make you faster and luckier, jobs open with a VIP card and with levels in other jobs, and what you gather can go straight into the trunk of your own car parked nearby.

## Features

- Ten jobs out of the box: mine, rice, soy beans, shellfish, seaweed, shrimp, crab, scrap steel, squid and a secret coca field
- Gathering by hand: walk to a spot, press E (players can rebind it), play the animation, X cancels. No helper ped walks for you
- Levels from XP. Each job has its own level, or several jobs share one through a track (shrimp, crab and squid share the Sea level)
- Perks by level: gather faster, more items per gather, a chance of extra items, a higher carry limit for what the job gives, faster walking and sprinting inside the job area, and any value of your own for other scripts (a sell price multiplier, for example)
- Rich spots that only show from a level up and give more
- Jobs open with the VIP card item and with levels in other tracks. A job can stay secret, off the board and the map, until it opens
- Trunk delivery: when the trunk condition hook allows it, gathered items go into the trunk of the player's own vehicle parked within 40 m. What does not fit goes to the player
- A trunk gauge in the work HUD: how full the trunk is, FULL, or why it is not used
- Job board (F7 or `/jobs`): every job with its level, XP bar, rewards ladder, what is missing for locked jobs and a waypoint button
- Booster items (`card_x2`, `card_new`) double the main item

## Requirements

- raven_core 3.7.0 or newer, oxmysql
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer
- [raven_trunk](../raven_trunk/README.md) 1.6.0 or newer for trunk delivery (optional)
- [raven_garage](../raven_garage/README.md) to know who owns a plate (optional, `owned_vehicles` is read without it)
- [raven_logs](../raven_logs/README.md) (optional)
- Item pictures from the replicated convar `raven_item_images`, or `nui://raven_inventory/html/img/items`

## Install

1. Stop any other script for these jobs.
2. Copy `raven_alljob` into your resources and add it to `server.cfg` after raven_trunk and raven_garage:

   ```
   ensure raven_lib
   ensure raven_trunk
   ensure raven_garage
   ensure raven_alljob
   ```

The `raven_alljob` table is created on start: one row per character and track with `xp` and `gathered`.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | VIP item, keys, distances, timing checks, level curve, perks, tracks, rich spots, boosters, trunk, save interval, messages (`Notify`), size and colours (`Look`), logs (`LogCategory`, `Logs`) |
| `config.jobs.lua` | Jobs: place, props, items, amounts, bonus items, gather time, XP, gates, animation, tool, blip |
| `config.locale.lua` | Game messages and every text in the board and HUD |
| `config.database.lua` | Every query of this resource |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.*.lua` | How the player, items, money, messages and logs are reached in the framework |
| `functions/config.functions.client.lua` | Hooks: messages, entering and leaving a job area, before, during and after a gather, levels, the board, props |
| `functions/config.functions.server.lua` | Hooks: VIP check, trunk condition, plate owner, before a gather, what a gather gives, after a gather, after a level up |

### Levels and perks

XP to go from level L to L + 1 is `base * L ^ growth` (100, 1.5 and a top level of 30 by default). Level 10 takes about 75 minutes of gathering and level 30 about 20 hours.

Perks are a ladder. Each line applies from its level up and keeps what lower lines set:

```lua
Config.Perks = {
    { level = 1, speed = 1.0, yield = 0, chance = 0, chanceCount = 1, limit = 0, sell = 1.0 },
    { level = 5, speed = 0.9, limit = 5 },       -- 10% faster, a 40 item limit becomes 45
    { level = 8, sprint = 1.15 },               -- sprint 15% faster inside the job area
    { level = 20, chance = 25, chanceCount = 2 }, -- 25% chance of 2 more items
}
```

| Key | Effect |
| --- | --- |
| `speed` | Multiplies the gather time |
| `yield` | Items added to every gather |
| `chance`, `chanceCount` | Percent chance of `chanceCount` more items |
| `limit` | Added to the item limit of what the job gives. The core does not cap items on add, so the job checks this limit itself |
| `move` | Walk and run speed inside the job area, 1.0 to 1.15 |
| `sprint` | Sprint speed inside the job area, 1.0 to 1.49 (the game's own cap, well under the anti-cheat's 14 m/s) |
| anything else | Kept as it is. Other scripts read it with `getPerk` |

A track in `Config.Tracks` or a single job can bring its own `perks` list.

### Tracks

```lua
Config.Tracks = { sea = { label = "Sea" } }
-- in config.jobs.lua
{ id = "shrimp", track = "sea", ... }
```

Jobs with the same `track` earn and spend the same level. A job without a track has a level of its own named by its id. `requires = { sea = 10 }` asks for level 10 in the Sea track.

### Turning parts off

Anything a server does not use is hidden from the board and the HUD.

- `Config.Levels.enabled = false` turns levels off. No XP is given, everyone works with the level 1 perks and spots, `requires` is ignored, and levels, XP bars and the rewards list are hidden. The resource then never touches the database: nothing is loaded when a player joins and nothing is saved. XP already saved stays in the table and counts again when levels are turned back on
- `Config.Trunk.enabled = false` turns trunk delivery off. Everything goes to the player and the trunk section and trunk wording are hidden. `trunk = false` on a job does the same for that job only
- When no job uses `vip`, the VIP card pill is hidden. When no job has a gate (`vip`, `needs`, or `requires` with levels on), the All, Open and Locked tabs are hidden

### Items a job needs

```lua
needs = { "gloves", { item = "tool_blowtorch", breaks = 5 } },
```

The player must hold every listed item to work the job. Missing ones show on the board and the HUD like the other gates. An entry with `breaks` has that percent chance of losing one on each gather, shown in the gain banner. If a needed item is gone when a gather finishes, the gather gives nothing and the next one shows the job as locked.

### Trunk delivery

`Config.Trunk.mode` picks which vehicle takes the items:

| Mode | Vehicle |
| --- | --- |
| `"nearby"` | an owned vehicle parked within `Config.Trunk.radius` metres, in the same routing bucket. The client sends the few closest networked vehicles (the one last driven first) and the server takes the first that passes the rules |
| `"garage"` | an owned vehicle parked in a garage, picked by the player under "Delivery vehicle" in the job board. It can be anywhere: the items wait in its trunk until it comes out. Taking it out stops the delivery |
| `"both"` | the nearby vehicle when one passes the rules, otherwise the one picked in the garage |
| `false` | no trunk |

Rules narrow down which vehicles count. Each rule is a function in `config/functions/config.vehicles.server.lua`, turned on by its name in `Config.Trunk.rules` (every job) or in a job's own `trunk` table:

```lua
Config.Trunk = { mode = "nearby", rules = { block = { "adder" } } }

-- config.jobs.lua
trunk = { mode = "garage", rules = { boat = true, garages = { "pier" } } },   -- boats parked at the pier
trunk = { mode = "both", rules = { bike = true, level = 10 } },                -- motorbikes from level 10
trunk = { rules = { models = { "rebel", "bison" }, block = false } },          -- these models, drop the global block
```

| Rule | Passes when |
| --- | --- |
| `car`, `bike`, `boat`, `air` | the vehicle is a car, a motorbike or bicycle, a boat, a helicopter or plane |
| `types = { ... }` | its type is in the list (`automobile`, `bike`, `boat`, `heli`, `plane`, ...) |
| `models = { ... }` | its model is in the list |
| `block = { ... }` | its model is not in the list |
| `garages = { ... }` | it came out of, or is parked in, one of these garages |
| `from_garage = true` | a nearby vehicle was taken out of a garage, not spawned some other way |
| `vip = true` | the player holds the VIP card |
| `level = n` | the player's job level is n or more |
| `no_rental = true` | it is not rented |
| `plate = "JOB"` | its plate starts with this text |
| `item = "name"` | the player holds this item |

Every rule that is on must pass, and `rule = false` in a job turns off one set in `Config.Trunk.rules`. Add your own by writing `Config.VehicleRules.name = function(vehicle, value, ctx)` in the same file and using `name` in `rules`. A rule returns true to pass, or false and a reason. The HUD shows the locale text `trunk_<reason>`, and the rule name is the reason when none is given. `vehicle` is `{ plate, model, type, garage, stored, renter, where }`, where `where` is `"nearby"` or `"garage"`. `ctx` is `{ player, job, vip, level }`, `player` is the table made in `config.framework.server.lua` (`player.count("item")` and so on).

Garage data comes from `Config.Hooks.GarageOf(plate)` and `Config.Hooks.VehiclesOf(identifier)`, which read raven_garage by default. Point them at another garage script to use that instead. raven_garage does not keep a parked vehicle's type, so for a parked vehicle the type comes from the garage kind (car, boat, aircraft, heli). Motorbikes are told apart once the server has seen that model spawned. A player's pick is kept per job in the resource KVP, so it survives restarts.

Every gather then asks `Config.Hooks.CanUseTrunk(player, job, info)`:

```lua
Config.Hooks.CanUseTrunk = function(player, job, info)
    return info.vip == true -- info = { vip, level, plate, model }
end
```

Return true and the items go into the trunk through raven_trunk's `store` export, which also runs raven_trunk's own `CanStore` hook and item rules. What does not fit in the trunk goes to the player. When neither the trunk nor the inventory has room the gather is refused, the spot stays and no XP is given. A job with `trunk = false` never uses it (the coca field, by default).

The HUD shows the trunk as:

- a gauge with used and total space, amber from 85% and FULL when nothing fits
- the plate, with "In garage" when the items go to a parked vehicle
- "Park your vehicle nearby" when the player may use a trunk but no owned vehicle is close
- why no vehicle counts: a rule that failed ("Use a boat"), no vehicle picked for a garage job, or the picked vehicle is out of the garage
- "Goes to your inventory" when the hook says no, the job has `trunk = false` or raven_trunk is not running

## Your own notifications

Every message goes through `Config.Hooks.Notify` in `config/functions/config.functions.client.lua`. Put your own script there, nothing else has to change:

```lua
Config.Hooks.Notify = function(text, kind, code)
    exports.my_notify:Show(text, kind)
end
```

`code` is the key of the text in `config.locale.lua`. `Config.Notify` sets how long a message shows, or hides one. The server sends only the number of a text, the client reads it from its own `config.locale.lua`.

## Exports

Server:

| Export | Use |
| --- | --- |
| `getLevel(playerId, trackOrJob)` | Level, XP into the level, XP needed for the next |
| `getPerks(playerId, trackOrJob)` | The whole perk table at the player's level, and the level |
| `getPerk(playerId, trackOrJob, key, fallback)` | One perk value, for example `getPerk(src, "mine", "sell", 1.0)` in a shop |
| `addXp(playerId, trackOrJob, amount)` | Give XP from another script. Returns `true, level` |
| `current(playerId)` | The job the player works right now, or nil |

Client:

| Export | Use |
| --- | --- |
| `current()` | The job the player works right now, or nil |
| `openBoard()` | Open the job board |

## Security

- The server decides everything. The client sends a job id, a spot number and a token, never an amount or an item
- Spots are laid out from the job id the same way on the server and every client, so the server knows where each one is without sending it
- A gather starts only inside the job area, within `Config.Reach` (+ `Config.Slack`) of the spot, on foot and alive, on a spot the player's level shows and that has grown back for that player. One gather at a time, one request per `Config.Gap` ms
- It finishes only after the gather time (minus `Config.Grace`) and before `Config.Late`, with the player still at the spot. Early finishes, far starts and locked spots are logged as suspicious
- Gates (VIP card, levels, needed items) are checked when a player enters a job and again on every gather. Dropping the VIP card or a needed item mid-shift ends the shift on the next gather, and needed items are checked once more before a gather pays out
- The trunk is only one the player owns, close by, in the same routing bucket, checked again on every gather
- Item weights, limits and labels are read live from the core, not from a copy taken when the resource started

## Logs

With raven_logs running, logs go to the category in `Config.LogCategory` (`alljob`). Add it to raven_logs' `Config.Categories` to give it its own webhook or retention, otherwise raven_logs files it under its default category. Without raven_logs the same names go to the core's Discord log. `Config.Logs` turns one kind off. Logged are:

- one summary per shift (items, how many went into a trunk, XP, level before and after), written when the player leaves the area or the server
- level ups
- items that fit nowhere
- suspicious requests

A log per gather would be thousands a minute on a full server, so single gathers are not logged.

## Design notes

- Each player has their own spots and grow back timers, so players do not fight over spots and nothing needs to be synced between them
- Players stay in the routing bucket they are in. A world of its own for people who gather belongs into the hooks for entering and leaving a job area
- Every job is VIP only out of the box. Set `vip = false` on a job to open it to everyone
- The secret coca field needs Rice level 10, has no blip and does not use the trunk
- The trunk link is dropped when the player leaves the area, unless another script linked a different plate in the meantime

## UI

Svelte 5 and Vite in `web/`, built into `html/`:

```sh
cd web
npm install
npm run dev     # runs in a browser with mock data and a bar to try every state
npm run build
```

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
