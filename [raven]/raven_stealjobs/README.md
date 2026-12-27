<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_stealjobs</h1>
<p align="center">Stealing from bins, machines, cables and whatever else you add.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Stealing jobs for raven_core: bins, vending machines, cables, anything a player can take something from. Every job is one file.

## Features

- Three kinds of places: props that are part of the map by their model, points of your own, and points where a prop or a ped is placed. A placed prop can be gone until it can be used again, and points can move around
- Three cooldowns that go together: for the whole server, for one place, and for the player who did it. Each is a fixed time or another one every time, and jobs can share them
- The text at the place counts the cooldown down, also for who comes later
- One press of the key, a key that has to be held for some time, or a key that has to stay down until the end
- The text floats over the place or stands on the screen, as a card with a panel or plain, for each job
- A bar, the text itself that fills up, or nothing at all while it runs
- Animations, scenarios, props in the hand, moving props, particles, light and sounds for the start, the work, a success and a failure
- A game of [raven_minigames](../raven_minigames/README.md) before or after, or none
- A chance to fail, with something that happens to the player then: a pose, a fall, a wound
- Items that are needed, that can break, or that are used up at the start, at the end, or only when it fails
- Rewards from to, one or some of a list by chance, and extras on top
- Areas where a job is possible, zones where it never is, opening hours, jobs, groups and routing buckets
- A number of officers that have to be on duty, and an alert for them with street, delay, and a blip that is not quite exact

## Safe with many players

- The server owns the time, the distance, the chance, the cooldowns and what comes out. A player only sends which job and which place
- One player at a place at a time, and one theft at a time for each player
- What is taken goes back when a part of it is refused. Without room for the reward a theft does not start
- Cooldowns are in memory. A player asks for the one of a place when they step up to it, nothing is sent to everybody
- Long cooldowns are written together every 30 seconds, only what changed
- The game is asked for the closest prop of a model twice a second, and only on foot in the area of a job
- Texts and labels stay on the client, the server sends numbers

The server does not know the props of the map. It checks that the coords a player sends are next to them, inside the area and outside of blocked zones, but not that a bin stands there. So a job with `models` needs a `cooldown.player`. Without one, or a `cooldown.server`, the player rests for 60 seconds, and the console reminds you.

## Requirements

- raven_core 3.7.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.6.0 or newer
- oxmysql
- Optional: [raven_notify](../raven_notify/README.md) 1.2.0 or newer for the texts, keys to hold, the bar and sounds, raven_minigames 1.0.1 or newer, [raven_logs](../raven_logs/README.md) 1.7.1 or newer, [raven_police](../raven_police/README.md), which has the alerts as cases on its board

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_notify
ensure raven_minigames
ensure raven_stealjobs
```

The table is made on the first start, or run `sql/raven_stealjobs.sql` yourself.

The jobs that come with it, `bins`, `cables` and `vending` in `config/jobs`, are examples. A job with an item your server does not have is turned off, and the console names the item at the start. Move the points of `cables` to where you want them.

## A job

Every `.lua` file in `config/jobs` is loaded. This is a whole one:

```lua
AddJob({
    name = "phonebooth",
    label = "Phone booth",
    models = { "prop_phonebox_01a", "prop_phonebox_04" },
    cooldown = { point = { minutes = 20 }, player = 60 },
    duration = 6000,
    act = "tinker",
    gives = { account = "money", count = { 20, 90 } },
})
```

Every option is explained at the top of `config/jobs/bins.lua`. The most common ones:

### Cooldowns

```lua
cooldown = 600                                      -- this place, 10 minutes
cooldown = { server = 600 }                         -- nobody anywhere
cooldown = { player = { minutes = 5 } }             -- only who did it
cooldown = { server = 30, point = { 600, 900 }, player = 120, group = "bins", onFail = false, onCancel = true }
```

### Places

```lua
models = { "prop_bin_01a" }, area = { coords = vector3(0.0, 0.0, 70.0), radius = 800.0 }     -- props of the map, only there
points = { vector3(10.0, 20.0, 30.0) }                                                       -- a point
points = { { coords = vector3(10.0, 20.0, 30.0), heading = 90.0 } }, object = { model = "prop_elecbox_10", ground = true }, gone = true
points = { ... }, roam = { show = 2, minutes = 30 }                                          -- two of them, others later
```

### Key and text

```lua
hold = 1200                                         -- hold the key this long to start
holding = true                                      -- keep it down until the end
prompt = { place = "world", style = "plain" }       -- floats over the place, without a panel
prompt = { place = "screen", style = "card" }       -- on the screen
show = "prompt"                                     -- the text fills up, "bar" shows the bar, "none" nothing
```

## Config

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | Keys, how texts look, police, distances, saving, logs, messages |
| `config/jobs/*.lua` | The jobs |
| `config/config.effects.lua` | Animations, particles, sounds and light by name |
| `config/config.locale.lua` | Every text |
| `config/config.events.lua` | Event names of the framework |
| `config/config.database.lua` | Every query |
| `config/functions/config.framework.*.lua` | Every call to the framework, and `FrameworkFlag` for the anti-cheat: a start from far away is logged there as `stealjobs` |
| `config/functions/config.functions.server.lua` | Hooks: rules of your own, chance, duration, dispatch, games |
| `config/functions/config.functions.client.lua` | Hooks: messages, texts, bar, inventory, sounds |

`Config.Debug = true` draws the places and zones, and prints the coords of every prop you walk up to.

## Exports

Server:

| Export | What it does | Returns |
| --- | --- | --- |
| `steal(playerId, job, place)` | Starts a theft for a player who stands there, with every check. place is the number of a point or the coords of a prop | `true`, or `false` and why |
| `stop(playerId)` | Ends the theft of a player | `boolean` |
| `getTheft(playerId)` | `{ job, label, coords, point }` | `table` or `nil` |
| `getCooldown(playerId, job, place)` | Seconds until this player can use the place | `number` or `nil` |
| `resetCooldown(playerId, job)` | Starts cooldowns over. Without a player every one, without a job of all jobs | how many |
| `setPolice(count)` | The number of officers for every job, `nil` counts them again | |
| `getPolice()` | The officers of `Config.Police.jobs` | `number` |
| `setEnabled(job, on)` | Turns a job off and on until the resource restarts | `boolean` |
| `moveSpots(job)` | Moves a job with `roam` now | `boolean` |

Client:

| Export | What it does | Returns |
| --- | --- | --- |
| `steal()` | Like the key, at the place the player stands at | `boolean` |
| `stop()` | Gives up, when the job allows it | `boolean` |
| `isStealing()`, `getTheft()` | What runs right now | `boolean`, `table` or `nil` |
| `block(on)` | Takes the key away until every script that took it gave it back | |

## Command

`/stealreset all`, `/stealreset all bins` or `/stealreset 12 bins` starts cooldowns over. For the console and whoever has the ace `command.stealreset`.
