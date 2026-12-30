<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_travel</h1>
<p align="center">Pick a place from a picture and go there.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/travel.webp" width="700" alt="The destinations of a zone"></p>
<p align="center"><sub>One zone with its destinations. The names and numbers are samples.</sub></p>

Fast travel for raven_core. Players step up to a point on the map, pick a destination and are there after a short countdown. The server checks everything and moves them.

## Features

- Destinations in zones, each with a picture, a name and a line of text. Without a picture one of eight scenes is drawn
- For each destination: a price, a time until it can be used again, opening hours, jobs with grades and duty, gangs and types of gangs, a level, an item that is needed or used up, and a dimension
- Several landing places, used in turn so not everybody lands on one spot
- Points on the map with their own zones, key, marker, blip, ped or prop
- Away from the points as well when you want it, or only when another script opens it
- A countdown that ends when the player is hurt, walks away or stops it
- A vehicle comes along with everybody in it, stays behind, or is not allowed, as each destination says
- Not while somebody is down, handcuffed, in jail, carried, in a match, in community service, wanted or just out of a fight. Each of these has its own switch
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs

## What the server decides

A player sends the number of a destination and nothing else. The server looks where they stand and asks every rule, when they set off and again when they leave. It takes the price and moves them in one step, and tells the anti-cheat of the core before it does.

Whoever is not there after nine seconds gets the price back, stands where they were before and can go again after a minute. The price also goes back to a player who leaves the server on the way, and after a crash it is given back when they return.

## Requirements

- raven_core 3.8.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_police](../raven_police/README.md) | Handcuffs, jail and warrants |
| [raven_hold](../raven_hold/README.md) | Who is carried, and who carries |
| [raven_battleworld](../raven_battleworld/README.md) | Who is in a match or watches one |
| [raven_council](../raven_council/README.md) | Community service |
| [raven_gangsystem](../raven_gangsystem/README.md) | `gangs` and `types` |
| [raven_alljob](../raven_alljob/README.md) | `level` |
| [raven_inventory](../raven_inventory/README.md) | Nobody pays while they are searched |
| [raven_notify](../raven_notify/README.md) | Messages, and the text at a point |
| [raven_logs](../raven_logs/README.md) 1.26.0 | Logs. Without it they go to the Discord logs of the core |

Other scripts can take their place in `config/functions/config.state.server.lua`.

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_travel
```

Set the destinations in `config/config.destinations.lua` and the points in `config/config.points.lua`. The ones that come with it are examples. Stand on each landing place once before you open it to players.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Keys, who pays, pictures, the look, when somebody has arrived, rate limit, logs |
| `config.features.lua` | What is on and what is off |
| `config.destinations.lua` | Zones and destinations |
| `config.points.lua` | Where it opens on the map |
| `config.locale.lua` | Every text |
| `config.events.lua` | Event names of your framework |
| `functions/` | Hooks, notifications, what other scripts say about a player, and how the framework is asked |

What is wrong in the config is left out and named in the console at the start. A mistake in a rule such as `jobs` keeps everybody out until it is right. `html/custom.css` is loaded last, for your own colors and sizes.

### A destination

```lua
{
    name = "sandy",
    label = "Sandy Shores",
    text = "Dust and wide roads",
    image = "sandy",
    scene = "desert",
    to = { vector4(1848.6, 3683.7, 34.3, 210.0), vector4(1852.1, 3680.2, 34.3, 210.0) },
    cars = vector4(1861.0, 3672.0, 33.8, 210.0),
    price = 400,
    wait = 180,
    vehicle = "with",
    open = { from = "20:00", to = "23:00", days = { "fri", "sat" } },
    jobs = { taxi = 0 },
    item = { name = "ticket", count = 1, take = true },
}
```

Whoever can not go there reads why on the card. `hidden = true` takes the card away for them instead.

### Pictures

`image = "sandy"` is `images/sandy.webp` in this resource. A picture of about 480 x 300 is enough. Restart the resource after you added one, the game only serves files it knew at the start. An address of your own works as well. Until a picture is there, or when it does not load, the scene is shown: `city`, `beach`, `harbor`, `mountain`, `airport`, `desert`, `arena` or `house`.

### Vehicles

With `vehicle = "with"` only the driver can start. Everybody in the vehicle has to be allowed to go there, and only the driver pays and needs the item. With `vehicle = "leave"` the player goes alone. Without it they have to get out first.

## Exports

On the server. What changes something answers `true`, or `false` and a key of `config.locale.lua`.

| Export | |
| --- | --- |
| `open(playerId)` | Opens the window away from the points, for two minutes |
| `travel(playerId, name, options)` | Sends somebody to a destination, with the rules and the countdown. `{ free = true }` costs nothing, not even an item that would be used up, and does not begin the time until it can be used again |
| `stop(playerId)` | Ends the countdown |
| `getJourney(playerId)` | Name of the destination they are on the way to |
| `block(playerId, true)` | Keeps somebody from travelling until `block(playerId, false)`, or until your script stops |
| `getBlock(playerId)` | Why somebody can not travel now, nil when they can |
| `getDestinations(playerId)` | Every destination. With a player, what they see and why they can not go |

On the client:

| Export | |
| --- | --- |
| `open()`, `close()`, `isOpen()` | |
| `isAnywhere()` | Whether the window can be opened away from the points |
| `getJourney()`, `stop()` | |
| `block(true)` | Keeps the window closed for your script until `block(false)`, or until your script stops |

## Events

On the server:

```lua
AddEventHandler("raven_travel:arrived", function(playerId, name, price)
    print(playerId, name, price)
end)
```

`raven_travel:left` (playerId, name) when the countdown begins, and `raven_travel:stopped` (playerId, name, why) when somebody does not arrive.

## Hooks

`WillTravel` and `Travelled` in `config.functions.server.lua`, `Notify`, `ShowText`, `HideText`, `CanOpen`, `Opened`, `Closed`, `Leaving` and `Arrived` in `config.functions.client.lua`. `WillTravel` can refuse and say why.

## For many players

One loop looks at everybody who is on the way, and there is none while nobody is. The window gets one number for each destination, names and pictures are on the client.

2,000 simulated players who set off in the same moment: about 30 ms to begin and 230 ms for the whole countdown and the way of all of them.

## Tests

```
node tools/unit/run.js "[raven]/raven_travel/tests/trips_test.lua"
node --test '[[]raven]/raven_travel/web/tests/*.test.mjs'
```

The page: `npm ci` and `npm run dev` in `web/`, it shows sample data in a normal browser. `npx vite build` writes `html/`.
