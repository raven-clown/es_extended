<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_fashions</h1>
<p align="center">Wings, rings, bags and badges worn on the body through items.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Props worn on the body (rings, wings, bags, badges) for raven_core. Clothes and hats stay on the core skin system; this resource only handles props attached to the ped.

## Features

- A prop goes on only when its item is used, and the server decides:
  - the player must hold the item
  - the item can be limited to jobs and grades
  - one item per slot (a new item in a taken slot replaces the old one) and at most `Config.MaxWorn` items in total
  - using a worn item again takes it off
- A worn prop comes off by itself when the item leaves the inventory (given, dropped, stored, sold or removed by a script), or when the job or grade no longer allows it
- What a player wears is kept in the character metadata (`fashions`) and put back on at the next login, after the same checks
- The worn list travels in one small player state bag (`fsh`, a sorted list of item numbers). Only the server writes it. A client that changes it gets the server value back (an empty list before its character is loaded) and is flagged as `statebag` through the raven_core anti-cheat, which lands in raven_logs. The first 5 changes in 10 seconds are reverted at once, later ones at most once a second, so a client that keeps writing cannot make the server broadcast faster than that. Set `statebag = "kick"` in `Config.AntiCheat.Actions` of raven_core to drop such a client. Keep `sv_stateBagStrictMode true` (as in `server.cfg.example`) so client writes are refused before they reach other players
- Client side:
  - one queue for all rendering, and at most one pending job per player, so a burst of changes renders once
  - every model an item needs is requested at once and released when the props exist
  - props are made only for players within `Config.Distance` meters, and removed past `Config.Distance + Config.Margin`
  - only players in the local scope are tracked, checked once every `Config.ScanInterval` ms, never every frame
  - when a ped changes (model change, respawn), the same props are attached to the new ped instead of being taken off
  - props follow the ped's visibility
- `/hidefashion` hides what a player wears from everyone without taking it off, `/clearfashion` takes everything off. Both share the `Config.UseCooldown` of item use

## Requirements

- raven_core 3.7.0 or newer, for item use, metadata, the anti-cheat flag and the `esx:ready` event
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer
- raven_logs (optional) to keep the flags

## Install

1. Stop any other script that puts props on players.
2. Copy the old `configs` folders into `config/items`. Files that write `Config.LIST['name'] = {...}` work unchanged.
3. Add it to `server.cfg` after the core:

   ```
   ensure raven_core
   ensure raven_lib
   ensure raven_fashions
   ```

The resource `provide`s `r5x_fashions`, so the old client export `exports.r5x_fashions:toggle()` keeps working.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Item cap, distances, scan interval, model load timeout, use cooldown, state bag and metadata keys, commands, messages (`Notify`), logs (`LogCategory`, `Logs`) |
| `items/*.lua` | Wearable items |
| `config.locale.lua` | Messages |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.*.lua` | How the player, items, money, messages and logs are reached in the framework |
| `functions/config.functions.client.lua` | Hooks: messages |
| `functions/config.functions.server.lua` | Hooks: before and after a player changes what they wear |

An item entry:

```lua
Config.Items["wear_police_wings"] = {
    {
        Model = "wing_left",
        Bone = 24818,
        Pos = vec3(0.0, -0.1, 0.1),
        Rot = vec3(0.0, 90.0, 0.0),
        SoftPin = true,
        RotOrder = 0,
        FixRot = true,
    },
    {
        Model = "wing_right",
        Bone = 24818,
        Pos = vec3(0.0, -0.1, -0.1),
        Rot = vec3(0.0, 90.0, 0.0),
    },
    Slot = "back",
    Jobs = { police = 2 },
    Label = "Police wings",
}
```

- One prop table, or a list of them for an item that attaches several props
- `Slot`: items with the same slot replace each other. Without a slot an item has a slot of its own
- `Jobs`: `{ police = 2 }` grade 2 and up, `{ ambulance = { 3, 4 } }` only those grades, `{ "council", "mayor" }` any grade. Without `Jobs` anyone may wear it
- `Label`: name in messages, the item label is used when it is missing

Every entry key must be an item in the items table; the server prints a warning for any that is not.

## Exports

Server:

| Export | Use |
| --- | --- |
| `getWorn(playerId)` | List of worn item names |
| `isWearing(playerId, name)` | true when that item is worn |
| `isHidden(playerId)` | true while the player hides what they wear |
| `wear(playerId, name)` | Put an item on with the same checks as using it. Returns `ok, reason` (`missing`, `job`, `cap`, `unknown`, `wearing`, `offline`) |
| `takeOff(playerId, name)` | Take one item off |
| `takeOffAll(playerId)` | Take everything off |
| `setHidden(playerId, hidden)` | Hide or show for everyone |
| `items()` | Every wearable item name |

Client:

| Export | Use |
| --- | --- |
| `setVisible(state)` | Hide or show every prop on this screen only, for example during a photo |
| `toggle(state)` | Same as the old `r5x_fashions` export: no argument flips it |
| `isVisible()` | Whether props show on this screen |

## Hooks

| Hook | When |
| --- | --- |
| `Config.Hooks.Notify(text, kind, code)` | Client: every message. Put another notification script here. `code` is the key of the text in `config.locale.lua` |
| `Config.Hooks.WillWear(playerId, name, reason)` | Before a player puts something on. Return `false` and a text or a locale key to stop it |
| `Config.Hooks.OnChanged(playerId, worn, hidden, reason)` | After the worn list or the hidden switch changes. `reason` is `use`, `lost`, `job`, `load`, `clear`, `export` or `hide` |

## Tests

```sh
cd tools/unit
node run.js "../../[raven]/raven_fashions/tests/rules_test.lua"
node run.js "../../[raven]/raven_fashions/tests/server_test.lua"
```

`rules_test.lua` covers the wear, prune and state bag rules. `server_test.lua` runs `server/main.lua` against stubbed natives: item use, job change, item loss, login, logout, restart, the command cooldown and forged state bags.
