<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_minigames</h1>
<p align="center">Twenty four short games a script starts and waits for.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/minigames.webp" width="860" alt="Six of the games: ring, pins, wires, safe, welding and bolts"></p>
<p align="center"><sub>Six of the games: ring, pins, wires, safe, welding and bolts. The names and numbers are samples.</sub></p>

Twenty four short games for the screen. A script starts one, waits, and gets back whether the player won: picking a lock, cracking a safe, breaking into a computer, repairing a car, cooking, fishing. From the client or from the server.

```lua
if exports.raven_minigames:start("lockpick") then
    --@ won
end
```

## Features

- Twenty four games, each drawn as its own thing straight on the picture of the game, without a frame or a background. A plain card is there as a second look
- All with their own keys, rounds, mistakes, time, speed and texts. The words around a game can be left out one by one
- Every game and every look can be switched off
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
| `bar` | Presses when the spanner on a beam is inside the zone | `E` |
| `ring` | Presses the shown key when the needle in a padlock is inside the zone | `W` `A` `S` `D` |
| `twobuttons` | Presses two keys in turn to jack up a car or to pull in a fish, both sink again | `A` `D` |
| `keys` | Enters a row of letters from left to right | letters |
| `hold` | Holds a key and lets go inside the zone | `SPACE` |
| `balance` | Keeps a flask upright that tips to the sides | `A` `D` |
| `memory` | Watches an order and repeats it | arrows |
| `code` | Stops the wheels of a combination lock on the right digits | `E` |
| `pulse` | Presses on every beat that runs through the heart | `SPACE` |
| `stack` | Drops containers from a crane on a tower, what hangs over is lost | `SPACE` |
| `weld` | Follows a seam up and down with the torch | `W` `S` |
| `align` | Turns a compass to a moving sector and keeps it there until it locks | `A` `D` |
| `pressure` | Lets tanks off before they burst, not too early | `1` to `4` |
| `route` | Turns the lines of a circuit board until a signal gets through | mouse, or `W` `A` `S` `D` `SPACE` |
| `wires` | Connects the ends with the same sign | mouse, or `1` to `6` |
| `targets` | Clicks targets before they close | mouse |
| `pins` | Lifts every pin of a lock and lets go on the line, too far breaks the pick | `A` `D` `W` |
| `tension` | Looks for the right angle of a pick and turns the lock, lets go when it shakes | mouse and `D` |
| `dial` | Turns the dial of a safe until a line jumps, then turns back | `A` `D` |
| `drill` | Drills through steel plates and lets the bit cool down in between | `W` |
| `terminal` | Finds the password among words, every try tells how many letters are in the right place | `W` `S` `E` |
| `breach` | Takes the wanted codes from a board, from a row and a column in turn | mouse, or `W` `A` `S` `D` `SPACE` |
| `signal` | Brings the strength and frequency of one wave onto the other | `A` `D` `W` `S` |
| `print` | Slides the slices of a fingerprint until the lines meet | `A` `D` |

Presets that come with it: `lockpick` (`pins`), `hotwire` (`keys`), `safe` (`dial`), `repair` (`bar`), `fishing` (`twobuttons`), `firstaid` (`balance`).

## Requirements

- [raven_lib](../../[core]/raven_lib/README.md) 1.13.0 or newer
- raven_core is optional. With it the lines in the console follow its switches, and a win that was not possible reaches its anti-cheat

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
local won, stats = exports.raven_minigames:start(playerId, "lockpick", { length = 4 })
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
| `time` | from the game | ms for the whole game. `false` for no limit, it still ends after 10 minutes. Without it, more `rounds`, `length` or `hold` than usual bring more time, and a game never gets less than the quickest way to win it takes |
| `delay` | `Config.Delay` | ms to look at the game before it begins |
| `cancel` | `Config.Cancel` | `false` takes giving up away |
| `move` | `Config.Move` | The player can walk meanwhile |
| `look` | `Config.Look.style` | `"scene"` or `"card"` |
| `parts` | `Config.Look.parts` | What stands around the game: `title`, `hint`, `rounds`, `misses`, `time`, `cancel`. `{ hint = false }` leaves one out |
| `left` | `Config.Texts.left` | The words in front of the number of mistakes that are left. Only in the scene, the card shows dots |
| `object` | from the game | `twobuttons` only: `"jack"` or `"reel"`. Only in the scene |
| `words`, `choices` | from the game | `terminal` only: the words, 3 to 10 letters or digits each, and how many there are to choose from. All words of a game are equally long, `length` letters when there are two of that length |
| `sound` | `true` | `false` for silence |
| `anim`, `scenario`, `prop`, `freeze` | | What the player does meanwhile: `anim = { dict, clip, flag }`, `prop = { model, bone, pos, rot }` |

Numbers are kept inside sensible limits, and a mistake in the config is named in the server console at the start.

## Config

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | Position, delay, difficulties, giving up, what ends a game, walking, sounds, look, colours, texts, how the start of a server without raven_core looks in the console (`StartReport`) |
| `config/config.features.lua` | Which games and looks there are |
| `config/config.games.lua` | The defaults of every game |
| `config/config.presets.lua` | Games under your own names |
| `config/config.events.lua` | The event of the framework when a player leaves the character. A game that runs ends then |
| `config/functions/config.functions.client.lua` | `WillStart`, `OnOver`, `PlaySound` |
| `config/functions/config.functions.server.lua` | `WillStart`, `OnOver`, `OnRefused` |
| `config/functions/config.framework.server.lua` | `FrameworkFlag`: a win that was not possible goes to the anti-cheat of raven_core as `minigames`, when it runs |

The server reads the same files, so change them on the server and restart the resource.

### Switching games off

```lua
--@ config/config.features.lua
Config.Features = {
    dial = false,
}
```

`start("dial")` answers `nil` then, and a list of names picks one of the others. A preset can name another game for that case: `safe = { game = "dial", instead = "code" }` keeps working with the name of `safe` and the numbers, keys and hint of `code`. Numbers and keys a script passes for `safe` are left out then too, `difficulty`, `delay`, `label` and the look still count. A switch that is not in the file counts as on. With `scene` or `card` off, every game shows in the other look.

## Build the page

`html/` is ready to use. To change the page:

```
cd web
npm ci
npm run dev
npm run build
```

`npm run dev` shows every game at once in the browser, `?game=ring` plays one, `?note={"look":"card"}` changes a value.

## Tests

```
node tools/unit/run.js "[raven]/raven_minigames/tests/games_test.lua" "[raven]/raven_minigames/tests/main_test.lua"
node --test "[[]raven]/raven_minigames/web/tests/*.test.mjs"
```
