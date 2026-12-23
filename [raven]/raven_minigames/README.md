# raven_minigames

Sixteen short games for the screen. A script starts one, waits, and gets back whether the player won: picking a lock, repairing a car, cooking, fishing. From the client or from the server.

```lua
if exports.raven_minigames:start("lockpick") then
    --@ won
end
```

## Features

- Sixteen games in one look, all with their own keys, rounds, mistakes, time, speed and texts
- Presets: a game with its settings, texts and animation under a name of your own
- Four difficulties, add as many as you like
- The answer has more than won or lost: why it ended, how many hits were perfect, how many mistakes, how long it took
- Animation, scenario, prop and freezing the player while the game runs, given back when it ends
- The player can give up, and a game ends when the player dies, falls or takes damage. All of that can be switched
- From the server only numbers travel, texts stay on the client. The server refuses an answer that comes sooner than the game can be won or with too many mistakes
- Nothing hangs: a game ends when the script that started it stops, the player leaves or the page does not answer
- Sounds from the game or from [raven_notify](../raven_notify/README.md)
- No thread runs and the page draws nothing while no game is on

## Games

| Name | What the player does | Default keys |
| --- | --- | --- |
| `bar` | Presses when the marker is inside the zone of a bar | `E` |
| `ring` | Presses the shown key when the needle is inside the zone of a ring | `W` `A` `S` `D` |
| `twobuttons` | Presses two keys in turn to fill a bar that drains | `A` `D` |
| `keys` | Enters a row of letters from left to right | letters |
| `hold` | Holds a key and lets go inside the zone | `SPACE` |
| `balance` | Keeps a needle inside the zone that something pulls away | `A` `D` |
| `memory` | Watches an order and repeats it | arrows |
| `code` | Stops running digits on the right one | `E` |
| `pulse` | Presses on every beat that runs over the mark | `SPACE` |
| `stack` | Drops sliding crates on a tower, what hangs over is cut off | `SPACE` |
| `weld` | Follows a seam up and down with the torch | `W` `S` |
| `align` | Turns a needle into a moving sector and keeps it there until it locks | `A` `D` |
| `pressure` | Lets tanks off before they burst, not too early | `1` to `4` |
| `route` | Turns tiles until a signal gets through | mouse, or `W` `A` `S` `D` `SPACE` |
| `wires` | Connects the ends with the same sign | mouse, or `1` to `6` |
| `targets` | Clicks targets before they close | mouse |

Presets that come with it: `lockpick`, `hotwire`, `safe`, `repair`, `fishing`, `firstaid`.

## Requirements

- [raven_lib](../../[core]/raven_lib/README.md) 1.4.0 or newer
- raven_core 3.7.0 or newer for the console lines

## Install

```
ensure raven_lib
ensure raven_minigames
```

To try the games set `Config.TestCommand = "minigame"` and use `/minigame ring hard`.

## Exports

### Client

```lua
local won, stats = exports.raven_minigames:start("ring", { rounds = 3, difficulty = "hard" })
```

`won` is `true`, `false`, or `nil` when the game could not start: another one is on, the player is dead, the name is not in the config, a hook refused it, or the page of the player is not loaded yet. On the server also when raven_minigames is restarted during the game. The call waits, so use it in a thread or an event.

| Export | What it does |
| --- | --- |
| `start(name, options)` | Starts a game or preset and waits. `name` can be a list, one of it is picked |
| `stop()` | Ends the game as lost |
| `isPlaying()` | `true` while a game is on |
| `Minigame(name, options)` | For older scripts, answers only `true` or `false`. Options: `text`, `speed`, `success` (hits needed), `failed` (the mistake that loses), `position` |

`stats`:

| Field | Meaning |
| --- | --- |
| `reason` | `won`, `lost`, `time`, `cancel`, `stopped`, and on the server also `refused` |
| `perfect` | Rounds won in the middle of the zone or without a flaw |
| `misses` | Mistakes |
| `time` | ms from the start to the end |

### Server

The same with the player in front:

```lua
local won, stats = exports.raven_minigames:start(playerId, "lockpick", { rounds = 5 })
```

Start a game on the server when its answer gives something. The player's game still decides whether it was won, so keep your own checks for distance, items and time between tries.

### Options

Every value of a game in `config.games.lua` can be an option, and so can these:

| Option | Default | Meaning |
| --- | --- | --- |
| `difficulty` | `Config.Difficulty` | A name in `Config.Difficulties` |
| `label`, `hint`, `icon` | from the game | Texts and icon. `icon` is a name from the list of [raven_notify](../raven_notify/README.md#messages) or the address of a picture. `label = false` hides it |
| `color` | `accent` | `accent`, `success`, `warning`, `danger` or `"#ff8800"` |
| `position` | `Config.Position` | `"top-left"` to `"bottom-right"`, or `"random"` |
| `keys` | from the game | `"E"` or a list. Letters, digits, `SPACE`, `ENTER`, `UP`, `DOWN`, `LEFT`, `RIGHT` and more |
| `rounds` | from the game | Rounds to win |
| `misses` | from the game | Mistakes that are forgiven. 0 means the first one loses |
| `time` | from the game | ms for the whole game. `false` for no limit, it still ends after 10 minutes. Without it, more `rounds`, `length` or `hold` than usual bring more time, and a game never gets less than it takes to win |
| `delay` | `Config.Delay` | ms to look at the game before it begins |
| `cancel` | `Config.Cancel` | `false` takes giving up away |
| `move` | `Config.Move` | The player can walk meanwhile |
| `sound` | `true` | `false` for silence |
| `anim`, `scenario`, `prop`, `freeze` | | What the player does meanwhile: `anim = { dict, clip, flag }`, `prop = { model, bone, pos, rot }` |

Numbers are kept inside sensible limits, and a mistake in the config is named in the server console at the start.

## Config

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | Position, delay, difficulties, giving up, what ends a game, walking, sounds, colours, texts |
| `config/config.games.lua` | The defaults of every game |
| `config/config.presets.lua` | Games under your own names |
| `config/functions/config.functions.client.lua` | `WillStart`, `OnOver`, `PlaySound` |
| `config/functions/config.functions.server.lua` | `WillStart`, `OnOver`, `OnRefused` |

The server reads the same files, so change them on the server and restart the resource.

## Build the page

`html/` is ready to use. To change the page:

```
cd web
npm ci
npm run dev
npm run build
```

`npm run dev` shows every game at once in the browser, `?game=ring` plays one.

## Tests

```
node tools/unit/run.js "[raven]/raven_minigames/tests/games_test.lua" "[raven]/raven_minigames/tests/main_test.lua"
node --test "[[]raven]/raven_minigames/web/tests/*.test.mjs"
```
