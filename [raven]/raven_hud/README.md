<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_hud</h1>
<p align="center">Health, food and voice, dials for every kind of vehicle, a car panel and seat belts.</p>
<p align="center"><a href="#install">Install</a> | <a href="#use">Use</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/hud.webp" width="700" alt="The car panel and the dials in the corner"></p>
<p align="center"><img src="../../docs/media/ui/hud-middle.webp" width="700" alt="The plate below the map and the dials in the middle"></p>
<p align="center"><sub>The car panel with the dials in the corner, and the plate below the map with the dials in the middle. The values are samples.</sub></p>

## Install

It needs `raven_core` and `raven_lib`. Take out any other HUD, speedometer and seat belt script.

```
ensure raven_core
ensure raven_lib
ensure raven_hud
```

These are optional. What needs one of them is not on the screen while it does not run.

| Resource | What it adds |
| --- | --- |
| pma-voice | How far the voice reaches |
| `raven_notify` | Its messages make room for the dials |
| `raven_ambulance` | Tells who is down. Without it the health decides |
| `raven_police` | Nobody works the car panel or the belt in handcuffs |

Nothing here burns fuel. The needle shows what the vehicle has, so it goes down once a fuel script lowers it.

## Use

| Key | Command | What it does |
| --- | --- | --- |
| `M` | `/carpanel` | Opens the car panel while sitting in a car |
| `B` | `/belt` | Closes and opens the seat belt |
| | `/hud`, `/hud corner`, `/hud middle` | The dials in the corner or in the middle |

Players change both keys in the settings of the game.

## On the screen

- The plate below the map: health, armour, stamina, the id, the date and the time in the game. Below 25 percent health the whole plate is red
- Food and water next to it, and air while the player is under water
- How far the voice reaches, and how many police and medics are on duty
- The dials: speed, revs, gear, fuel, engine, lights, turn signals, handbrake, lock and belt. Every tyre has its own mark: white, orange when it is worn, red when it is flat. In the middle layout a line says which one is flat
- Motorbikes show their two tyres, boats a compass, planes and helicopters their height, bicycles only the speed

Everything goes away over the pause menu, on a dark screen and while the player is down. The camera of raven_phone, the panels of raven_skin and the big screens of raven_battleworld take it away as well.

## Car panel

It shows the doors, hood, trunk, windows, seats, tyres, engine and hazard lights, and works them.

- Only who sits in the car can use it, and nobody who is cuffed or down
- The driver works everything. A passenger works the doors and windows of their own side and changes seats. With `reach = "door"` in `Config.Panel` it is only their own door
- Nobody changes seats above `seatSpeed`, and the seat of the driver only changes while the car stands
- The server checks every press again, and how often they come

## Seat belt

- A click says that it is closed or open. The sign is dim while parked, blinks red while driving without it, and is green with it
- Driving faster than `Config.Belt.speed` without it beeps a few times and then stops by itself
- A hard crash without it throws the player through the windscreen, with it never. `throwSpeed` and `throwForce` say how hard
- It opens by itself when the player gets out or changes seats. With `keep = true` it has to be opened before getting out
- Motorbikes, boats, planes and bicycles have none. `Config.Models` says so for single models
- `belt = false` in `Config.Features` takes all of it away, the sign too

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Units, the scale of the fuel, layout, keys, belt, rules of the car panel, the jobs that are counted, volume |
| `config.features.lua` | A switch for every part on the screen, for the map, for the sounds and for what hides the HUD |
| `config.look.lua` | Places, sizes, colors, the values that turn orange and red, and where raven_notify moves to |
| `config.vehicles.lua` | Where the dials end, and models that are something else than their class says |
| `config.events.lua` | Event names of the framework, food and water, and who knows whether somebody is down |
| `config.locale.lua` | Every text |

| Field | What it does |
| --- | --- |
| `Config.Mode` | `default` is `"corner"` or `"middle"`. `lock = true` keeps everybody on it, `remember` keeps the choice of a player |
| `Config.FuelScale` | `"percent"` reads the fuel of the vehicle as 0 to 100, `"tank"` as liters of its own tank |
| `Config.EngineDead` | The engine health at which the bar is empty. Raise it when a damage script stops the engine before 0 |
| `Config.Update` | How often the client looks at the game, in ms, on foot and in a vehicle |
| `Config.Duty`, `Config.DutyEvery` | The jobs that are counted, and how often the server sends the numbers at most |
| `Config.Look.limits` | From where a value turns orange or red |
| `Config.MoveNotify` | The room raven_notify leaves for each layout |

The map has three settings in `Config.Features.map`: `show` is `"always"`, `"vehicle"` or `"never"`, `place` puts it right above the plate and `bars` hides the two bars the game draws below it. With `place = false` the map stays where the game or another script has it.

A mistake in the config is named in the console of the server, and the default is used for it.

## Load

- On foot the client looks at the game four times a second, in a vehicle ten times. The page gets only what changed and moves the needles by itself
- Food and water come with the event raven_core sends anyway
- The server sends two numbers, police and medics, when one of them changed and at most every two seconds
- Nothing runs in every frame, except for keeping the player in the seat with `keep = true` while the belt is closed, and for the mouse while the car panel is open

## Exports

| Export | Side | What it does |
| --- | --- | --- |
| `hide(value, reason)` | client | Takes everything off the screen, `false` brings it back. Several resources can do it at once, it comes back when all of them let go or stopped. `reason` is a name of your own, for a resource with more than one at a time |
| `isShown()` | client | Whether it is on the screen |
| `getMode()`, `setMode(mode)` | client | `"corner"` or `"middle"`. `setMode` answers `false` with `lock = true` |
| `openPanel()`, `closePanel()`, `isPanelOpen()` | client | The car panel |
| `use(action, index)` | client | The same as a press in the panel, with all of its rules. `action` is `"door"`, `"window"`, `"hood"`, `"trunk"`, `"seat"`, `"engine"` or `"hazard"`. Doors and windows count from 0, seats from -1. Answers whether it was sent, and why not |
| `isBelted()`, `setBelt(on)` | client | The seat belt of the player |
| `isBelted(playerId)` | server | What the game of the player said. Good for a look, not for a rule that costs money |
| `getOnDuty()` | server | Police and medics on duty, two numbers. 0 and 0 while `duty` is off |

```lua
exports.raven_hud:hide(true)
exports.raven_hud:hide(false)
```

A restart of raven_hud forgets who was hiding it. A resource that keeps a screen open over a restart calls `hide` again on `onClientResourceStart`.

The windows and hazard lights of a vehicle are in its states `hudWindows`, a mask of the open ones, and `hudHazard`. Other scripts may read them, only the server of raven_hud changes them.

## Hooks

In `config/functions/config.functions.client.lua`: `Notify`, `IsDown`, `IsCuffed`, `WillUse`, `Engine`, `Belted`, `Fuel`, `Hidden` and `MoveNotify`. `Fuel` is the place for a fuel script that keeps its own value, `Engine` for a key script that has to know.

In `config/functions/config.functions.server.lua`: `WillUse` can refuse a press and say why, `Used` and `Belted` tell what happened, `IsDown` and `IsCuffed` answer for the server.

For another voice resource change `config.voice.client.lua`, for another framework the `config.framework` files and `config.events.lua`.

## Building the page

The page is in `web`. `npm ci` and `npm run build` write it to `html`, `npm run dev` opens it in a browser with made up values.
