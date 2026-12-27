<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_squad</h1>
<p align="center">Members of a job or a team on the map for each other.</p>
<p align="center"><a href="#install">Install</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Shows the members of a job or a team to each other on the map of the game: where they are, where they look, what they drive and who is down.

It has no window and no command. Who sees whom comes from the config and from scripts.

## Install

It needs `raven_core` and `raven_lib`. `raven_playersname` is optional, a name a script gave a player there shows on the map too.

```
ensure raven_core
ensure raven_lib
ensure raven_squad
```

## Squads

Every squad is an entry in `config/squads`. Add files there as you like, all of them are loaded.

```lua
Config.Squads.police = {
    label = "[PD]",
    name = true,
    members = { jobs = { police = 0 }, duty = true },
    viewers = { squads = { "ambulance" } },
    update = 1000,
    blip = { color = 38, heading = "cone" },
    dead = { show = true },
}
```

| Field | What it does |
| --- | --- |
| `label` | Stands in front of the name in the list of the big map |
| `name` | `false` shows only the label |
| `members` | A rule for who is on the squad by themselves. Without it only scripts put players on it |
| `viewers` | A rule for who sees the squad without being on it |
| `seeEachOther` | `false` shows the squad only to viewers |
| `priority` | A player on two squads has one blip, the one of the squad with the higher priority |
| `update` | How often the server looks where the members are, in ms |
| `blip` | Fields that differ from `Config.Blip` |
| `dead` | Fields that differ from `Config.Dead`, for a member who is down |

A rule is `true` for everyone with a character, or a table:

| Field | Who fits |
| --- | --- |
| `jobs = { "mechanic", police = 2 }` | One of these jobs, police from grade 2 up |
| `groups = { "admin" }` | One of these groups. Jobs or groups, one of them is enough |
| `squads = { "police" }` | A member of one of these squads. Only for `viewers` |
| `duty = true` | On top of the others: on duty. A job without duty in the core always is |

## Look

`config.blips.lua` has the look every squad starts with, a squad only names what differs.

| Field | What it does |
| --- | --- |
| `sprites` | A picture for each kind of vehicle: `automobile`, `bike`, `boat`, `heli`, `plane`, `submarine`, `trailer`, `train`. `default` is on foot and every kind that is left out |
| `scale`, `color`, `alpha` | Numbers of the game, see the [list of blips](https://docs.fivem.net/docs/game-references/blips/) |
| `heading` | `"arrow"`, `"cone"`, `"rotate"` turns only the picture, `false` for none |
| `show` | `"both"`, `"map"` or `"radar"` |
| `shortRange` | `true` leaves the blip off the small map when it is far away |

`Config.Dead` also has `show`, `sprite` and `flash`. With `show = false` a member who is down is not sent at all.

The fonts of the game have no Thai and other letters that are not Latin. Set `Config.Font` to a font file your server streams to write such names.

## Load

- The server reads the place of every member itself, players do not send it
- Only players who see a squad get it, and only members in the same dimension with `Config.SameDimension`
- A member is sent again after `Config.MinMove` meters or `Config.MinTurn` degrees, with 10 bytes
- A squad nobody looks at, or with one player alone on it, is not read
- The client moves blips smoothly between two updates and reads members close by from the game

## Exports

All on the server but the last one.

| Export | What it does |
| --- | --- |
| `addMember(squad, playerId)`, `removeMember(squad, playerId)` | Puts a player on a squad or takes them off again. `false` when there is no such squad or player |
| `addViewer(squad, playerId)`, `removeViewer(squad, playerId)` | Lets a player see a squad without being on it |
| `createSquad(name, options)` | A new squad that looks like one of the config: `{ like = "team", label = "[RED]", color = 1 }`. `false` when the name is taken or `like` is unknown |
| `removeSquad(name)` | Removes a squad `createSquad` made |
| `getMembers(squad)` | Player ids |
| `getSquads(playerId)` | Names of the squads a player is on |
| `isMember(squad, playerId)` | `true` or `false` |
| `refresh(playerId)` | Asks the rules again, for the hook `IsMember` |
| `getMembers()` on the client | Everyone on the map of this player: `{ { id, name, squad, label, coords, kind, dead } }` |

```lua
exports.raven_squad:createSquad("arena_red", { like = "team", label = "[RED]", color = 1 })
exports.raven_squad:addMember("arena_red", playerId)
exports.raven_squad:removeSquad("arena_red")
```

Each resource takes back only what it did itself: a police officer a script adds to `police` stays on it when the script removes them. What a resource did ends when it stops, and a player who leaves the server or goes back to the character selection is off every squad. After a restart of raven_squad scripts have to add their players and squads again, `onResourceStart` tells them.

## Hooks

In `config/functions/config.functions.server.lua`: `Name`, `Dead`, `Hidden` (keeps a member off the map), `IsMember` and `OnMember`. In `config.functions.client.lua`: `OnBlip`. For another framework change `config.framework.server.lua` and `config.events.lua`.
