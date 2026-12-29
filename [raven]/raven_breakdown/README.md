<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_breakdown</h1>
<p align="center">Cars that take a crash in the engine, lose power and break down.</p>
<p align="center"><a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

A crash costs the engine health, a bad engine pulls less, and at the end the car stands on the road until somebody repairs it. As long as somebody drives it, a crash does not set it on fire. A soft top speed for each car model is part of it. There is no window and no command.

## Install

It needs `raven_core` and `raven_lib`.

```
ensure raven_core
ensure raven_lib
ensure raven_breakdown
```

Take out any other script that changes the engine health after a crash, the power of cars or their top speed. Two of them at once count every crash twice.

## What happens

- While somebody drives, their own game compares the health of engine, body and tank with a moment ago. The largest of the three losses, times its number and the number of the vehicle class, comes off the engine
- Below 900 the engine pulls less, in steps. At 100 it is dead: the car rolls out and does not start any more
- One hard crash that would kill a good engine leaves it running for 4 seconds. Getting out before that ends it at once
- Once a dead car stands, everyone in it gets out, and the driver is told once. Whoever sits down in it again can stay
- Above its top speed the engine pulls less and less until the car is back under it
- The tank is kept above 700, where it does not leak, and a class set to `false` is left to the game. That is bicycles, helicopters, planes and trains
- An empty car belongs to the game again. Somebody who shoots at it can still set it on fire

### Repairs

Every rise in health counts, full or partial, whichever script does it. As soon as the engine is above `Config.Health.floor` the car starts again. The repair kit of `raven_useitems`, the repair in the garage, the staff panel and the repair command of the core all work.

The first 2 seconds after sitting down count no crash. A garage puts the old damage of a car on it a moment after it spawned, and that would look like one.

## Config

`config/config.features.lua` turns every part on or off. `true` takes the defaults, a table changes them.

| Feature | Default | What it does |
| --- | --- | --- |
| `crash` | on | `engine = 10`, `body = 10`, `tank = 16`: what one lost point of each costs the engine, before the class. A loss under `ignore = 0.5` is wear and stays as it is |
| `dents`, `shots` | on, `factor = 0.1` | How easily the body bends and how much bullets do, times what the car has by itself |
| `impacts` | off, `factor = 0.5` | How much the game itself takes for a crash |
| `power` | on | `from = 900`, `least = 0.4` of the power just before the end, in `steps = 8` |
| `topspeed` | on | The limits of `config/config.speeds.lua` |
| `stall` | on | An engine at the floor is dead |
| `sputter` | on | `left = 40` health after one hard crash, gone after `seconds = 4` |
| `cascade` | off | Under `below = 360` a running engine loses `loss = 3` health each second |
| `limp` | off | The car crawls instead of dying: `power = 0.15`, `speed = 15` km/h |
| `leave` | on | Out of a dead car that stands for `after = 1` second. `boats = true` also sends people into the water |
| `notice` | on | The message to the driver |
| `overturned` | off | A car on its side or roof can not be rocked back |
| `punctures` | off | A flat tyre about every `minutes = 120` of driving |
| `pads` | off | Softer `throttle = 1.6` and `brake = 1.6` for controllers, 1 is what the game does |

| File | What is in it |
| --- | --- |
| `config/config.classes.lua` | A number for each class of the game, 0.3 for cars and 0.01 for boats. `false` leaves a class to the game |
| `config/config.speeds.lua` | The top speed of each model and of all the others, and how fast the power goes away above it |
| `config/config.general.lua` | The floor of engine and tank, how often the car is looked at, the look of the messages |
| `config/config.locale.lua` | The texts |
| `config/config.events.lua` | Event names, for another framework |

A mistake in a config file is told in the server console on start, and the default takes its place.

## Exports

| Export | Side | What it does |
| --- | --- | --- |
| `isBroken(vehicle)` | client, server | `true` while the engine is dead. The server does not know the class of a vehicle and goes by the engine alone |
| `pause(vehicle, on)` | client, server | `true` leaves the vehicle to the game, `false` takes that back. On the client it counts for this player, on the server for everyone. Each resource has its own word, and it is over when that resource stops or the vehicle is gone. `false` when there is no such vehicle |
| `isPaused(vehicle)` | client, server | `true` or `false` |

`vehicle` is the handle on the side that asks.

```lua
exports.raven_breakdown:pause(vehicle, true)
```

## Hooks

`config/functions/config.functions.client.lua`

| Hook | When |
| --- | --- |
| `WillDamage(vehicle, loss)` | Before a crash goes into the engine. `false` leaves it with what the game took, for a safe zone for example |
| `WillLeave(vehicle)` | Before this player gets out of a dead car. `false` lets them sit |
| `BrokeDown(vehicle, limping)`, `Repaired(vehicle)` | Afterwards, on the client of the driver |
| `Notify(text, kind, code)` | Shows the message. It goes to `esx:showNotification`, which `raven_notify` takes over when it runs |

## What the server can not do

The game works out crashes on the computer of the driver, and so does this resource. The server can not enforce it: somebody who cheats can keep their engine whole or drive faster. Neither money nor items hang on it.

## Load

- On foot nothing runs, on nobody's client. Sitting down and getting out are events of the core
- A driver has one look every 250 ms, every 100 ms while an engine runs out. A passenger has one a second
- Health is only written when it changes, the handling only when the power goes down a step
- Something runs every frame only above the top speed, on a roof with `overturned`, and with a controller and `pads`. The game forgets these every frame
- The server has no loop, and nothing is sent over the network for the damage. Only a pause from the server is a state on that one vehicle

## Tests

```sh
node tools/unit/run.js "[raven]/raven_breakdown/tests/domain_test.lua" "[raven]/raven_breakdown/tests/client_test.lua" "[raven]/raven_breakdown/tests/server_test.lua"
```
