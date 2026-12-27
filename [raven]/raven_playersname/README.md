<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_playersname</h1>
<p align="center">Names over heads, and who may see which part of whom.</p>
<p align="center"><a href="#install">Install</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/playersname.webp" width="860" alt="Four of the styles"></p>
<p align="center"><sub>Four of the styles. The names and numbers are samples.</sub></p>

Names over the heads of players, with their number, job, ping, health and armor. Every part has its own rules: who sees it, and whose part shows, by group, job and grade.

| Part | What it shows |
| --- | --- |
| `id` | The number of the player on the server |
| `name` | The name of the character, or of the account with `Config.Name = "account"` |
| `job` | The job, written as in `Config.Jobs` |
| `ping` | The ping, in a color of `Config.PingColors` |
| `health`, `armor` | Two bars. The color of the health follows `Config.HealthColors` |
| `talking` | Another color for the name of someone who talks, and a small mark in the styles drawn by the page |
| `tag` | A word such as VIP or Staff, from `Config.AutoTags` or a script |

## Install

It needs `raven_lib`. With raven_core it knows the name, group and job of every player. For another framework change the two `config.framework.*.lua` files.

```
ensure raven_core
ensure raven_lib
ensure raven_notify
ensure raven_playersname
```

`raven_notify` is optional, without it messages show in the feed of the game.

## Who sees what

A rule is `true` (everyone), `false` (nobody) or a table:

| Rule | Who it is for |
| --- | --- |
| `{ groups = { "admin" } }` | Players of these groups |
| `{ jobs = { "ambulance", police = 2 } }` | Players with one of these jobs, police from grade 2 up |
| `{ groups = { "admin" }, jobs = { "police" } }` | One of them is enough |
| `{ sameJob = true }` | Only between two players of the same job |
| `{ except = { jobs = { "unemployed" } } }` | Everyone but these. Also works next to `groups` and `jobs` |

The settings that take a rule:

| Setting | Decides |
| --- | --- |
| `Config.Viewers` | Who sees names at all |
| `Config.Hidden` | Whose name is hidden, and who still sees it |
| `Config.Parts.<part>.see` and `.of` | Who sees a part, and whose part shows |
| `Config.Self`, `Config.ThroughWalls` | The own name, and names through walls |
| `Config.Commands.server.who` and `.hide.who` | Who may use the two staff commands |
| `Config.StartReport` | How the start of a server without raven_core looks in the console |

Some examples:

```lua
-- Nobody but staff sees who is staff
Config.Hidden = { { of = Config.Staff, see = Config.Staff } }

-- Only staff sees the ping, only medics and staff see health, and only of players who are hurt
Config.Parts.ping.see = Config.Staff
Config.Parts.health = { see = { groups = { "admin" }, jobs = { "ambulance" } }, of = true, below = 100 }

-- Colleagues see each other's job, close up
Config.Parts.job = { see = { sameJob = true }, of = true, distance = 6.0 }
```

The rules decide what the screen shows. The name, group and job of every player are in their state on each client, like any script of the core has them, so do not use this to keep a secret. Keep `sv_stateBagStrictMode true` from `server.cfg.example`, so only the server can change them. What scripts and staff set through this resource is in the global state, only the server can write there.

## Commands

| Command | Key | What it does |
| --- | --- | --- |
| `/togglename` | L | Names on or off for this player, or shown while the key is held with `Config.Show = "hold"` |
| `/toggleping` | F11 | Only the ping |
| `/names everyone`, `staff` or `off` | | For the whole server. Staff and the console |
| `/names ping off`, `/names ping on` | | One part for the whole server |
| `/hidename`, `/hidename 12` | | Hides the own name or the one of player 12, again shows it. Staff still sees it, unless `Config.Hidden` hides that player from them |

Names and keys are in `Config.Commands`. Every player can change the keys in the settings of the game, and their choice of names and ping stays after they leave.

## Look

`Config.Look.style` is `"game"` at first: health and armor in a black frame and the text of the game under them, all drawn by the game itself. `"plain"`, `"card"`, `"line"` and `"chip"` have the look of the other raven resources. The bars go above or below the text, smooth or in blocks. `Config.Lines` sets the parts of a line and their order. Sizes, fading, height, the font and every color are in `config.look.lua`.

The fonts of the game have no Thai, Cyrillic, Chinese and so on. In the style `"game"` a name with such letters is written by a page instead, under the same bars. With a font file of your own in `Config.Game.font` the game writes every name.

To see the other four without the game, run `npm install` and `npm run dev` in `web` and open the page. `?style=card&bars=below&blocks` shows one of them.

Those four are drawn by a page into one picture, so every alphabet works and a frame costs one sprite for each name. When the page can not start, the style `"game"` takes over.

At most 32 names show at once, the nearest ones. That is a limit of the game, and other scripts that draw text in the world share it.

## Exports

On the client, `serverId` is the number of a player on the server:

| Export | What it does |
| --- | --- |
| `getName(serverId, kind)` | The name of a player. `kind` is `"character"` or `"account"`, without it you get the name that shows |
| `getPing(serverId)` | The last ping, `nil` when the part never showed for this player |
| `isShown()` | Can this player see names right now. `false` in the pause menu and whenever something hides them |
| `show(value)` | Turns names on or off like the key. With `Config.Show = "hold"` it keeps them on without the key until `show(false)` |
| `hide(value)` | `true` hides all names, for a cutscene. They come back when no resource hides them any more |

On the server:

| Export | What it does |
| --- | --- |
| `getName(playerId, kind)` | The name of a player, `nil` when they are not on the server |
| `set(playerId, options)` | Changes how a player shows for everyone: `name`, `tag`, `color`, `hidden`. `false` takes a field back, a missing one stays. `false` when there is no such player |
| `clear(playerId)` | Takes back everything your resource set |
| `isHidden(playerId)` | Did a script or staff hide this player |
| `getMode()`, `setMode(mode)` | `"everyone"`, `"staff"` or `"off"`. After a restart what staff set with `/names` counts again |
| `setPart(part, on)` | One part for the whole server, also until a restart |

```lua
exports.raven_playersname:set(playerId, { tag = "vip" })
exports.raven_playersname:set(playerId, { name = "Red 4", color = "danger" })
exports.raven_playersname:set(playerId, { hidden = true })
exports.raven_playersname:clear(playerId)
```

Each resource has its own changes. A player stays hidden until every resource that hid them shows them again, and what a resource set goes away when it stops.

## Hooks

In `config/functions/config.functions.client.lua`: `Notify`, `Hidden`, `WillShowName` (change or stop a label), `Health`, `Armor`, `Talking`, `Dead` and `OnToggled`. In `config.functions.server.lua`: `CanUse`, `OnMode` and `OnHide`.
