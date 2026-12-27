<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_hold</h1>
<p align="center">Carrying other players: bodies, and living people who said yes.</p>
<p align="center"><a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Carrying other players: bodies, and living people who said yes. Four poses to begin with, more through the config. The server alone knows who carries whom.

## Install

It needs `raven_core` and `raven_lib`.

```
ensure raven_core
ensure raven_lib
ensure raven_hold
```

| Optional | What it adds |
| --- | --- |
| A resource with the menu `default` of ESX, such as `raven_menu` | The list of poses. Without it `/carry` takes the name of a pose |
| `raven_notify` | The question with its two keys on the screen. Without it the question is a message, the keys work the same |
| `raven_ambulance` | Who is down comes from its export `isDown` and its state `isDead`, another one goes into `Config.DeadState`. Without it the health the server sees decides |
| `raven_police` | Who is in handcuffs, and officers who walk them along with the pose `escort` |
| `raven_logs` | Who carried whom. A category it does not know goes to its default one, so add `hold = { webhook = "raven_logs_hold", color = "blue", discord = false, keep = 30 }` to `Config.Categories` there to keep these lines out of Discord |

Take out any other script for carrying players.

## Use

| Key | Command | What it does |
| --- | --- | --- |
| `F9` | `/carry` | The list of poses for the nearest player. While you carry somebody it puts them down, while you are carried it lets you go |
| | `/carry piggyback` | The same with the name of a pose, without the list |
| none | `/carrybody` | Picks up the nearest body and puts it down again |
| `E`, `Q` | `/carryaccept`, `/carryrefuse` | The answer to somebody who wants to carry you |

Players change the keys in the settings of the game. `raven_playersname` had `F9` for the names before 1.2.1, and players who joined back then keep it there until they change it.

| Pose | Name | For |
| --- | --- | --- |
| Carry a body | `body` | The dead. It stays with its carrier in a vehicle |
| Carry in your arms | `arms` | The living |
| Piggyback | `piggyback` | The living |
| Over the shoulder | `shoulder` | The living |
| none, it is not in the list | `escort` | Somebody in handcuffs. Only a script begins it. It ends when the handcuffs come off, and who is walked along can not get off |

## Rules

- A living player is asked and has 6 seconds. No answer is a no, and the same player can not ask again right away
- `Config.Jobs` (police, ambulance and council) carry the living without a question while they are on duty
- A body can be taken from who carries it, with a pause of 5 seconds in between. Not while the carrier sits in a vehicle
- Carrying ends by itself when the carrier dies, goes in cuffs or leaves, when the body wakes up or a living player dies, when the two are too far apart, in a place of `config.zones.lua`, when another resource forbids it, and in a vehicle for every pose but the body
- Who is carried can get off by themself while they are alive
- When the carrier is teleported or gets into another dimension, who is carried comes along. They are put down where they are when they may not enter that dimension by themself, or when it is full. The core knows that only for the dimensions of its own config, a script with buckets of its own calls `forbid` or `release` for whoever may bring nobody. It does not work the other way round: a script that moves only who is carried ends it

The server reads distance, death, vehicle, dimension, job and duty on its own, once before the question and again with the answer. While somebody is carried it tells the anti-cheat of the core to leave the movement of that player alone. That is said again every second while the two are together, and runs out a few seconds after it is over.

## Config

`config/config.features.lua` turns every part on or off. `true` takes the defaults, a table changes them, `false` is refused by the server as well.

| Feature | Default | Options |
| --- | --- | --- |
| `menu`, `quick` | on | The list, and `/carrybody` |
| `bodies` | on | Carrying the dead |
| `living` | on | `seconds = 6` to answer, `again = 10` seconds before the next question to the same player |
| `jobs` | on | `Config.Jobs` ask nobody |
| `free` | on | `forced = true`: also who was not asked can get off |
| `takeover` | on | `pause = 5` seconds, `jobs = true`: also from `Config.Jobs` |
| `vehicle` | on | Getting into a vehicle with a body |
| `follow` | on | Coming along when the carrier is teleported or changes the dimension. Off puts them down |
| `zones` | on | The places of `config.zones.lua` |
| `rot` | off | An old body costs its carrier health: `after = 600` seconds since the death, `every = 2` seconds, `loss = 5`, `least = 110`, `shake = true`. `Config.Jobs` are left alone |

`config/config.general.lua` has the keys, `Config.Jobs` with grades (`{ "ambulance", police = 2 }`), the distances and how often the server looks, the blocked controls, messages and logs.

### Poses

`config/config.poses.lua`. A pose of your own is one more entry:

```lua
{
    key = "drag",
    label = "Drag",
    who = "dead",
    distance = 2.0,
    hands = true,
    blocked = { 21 },
    carrier = { dict = "my_dict", clip = "my_clip", flag = 49 },
    carried = { dict = "my_dict", clip = "my_other_clip", flag = 33, pos = vector3(0.0, -0.8, 0.0), rot = vector3(0.0, 0.0, 0.0) },
},
```

| Field | What it does |
| --- | --- |
| `key`, `label` | The name for commands and exports, and the text. Without `label` it is `pose_<key>` in `config.locale.lua` |
| `who` | `"dead"`, `"alive"` or `"any"` |
| `distance` | Metres to the other player |
| `hands` | `true`: no weapons, punching or cover for the carrier |
| `blocked` | More controls that do nothing for the carrier |
| `vehicle` | `true`: a body goes along in a vehicle. `{ bone, pos, rot }` puts it in another place in there |
| `cuffed` | `true`: only for somebody in handcuffs, begun by the export of the server alone |
| `carrier`, `carried` | The animations, and where the carried player is. `bone` is a bone id of the carrier, without it the middle of the carrier. `carried.walk = { dict, clip, flag }` is played while the carrier moves |
| `enabled` | `false` leaves the pose out |

A mistake in a config file is told in the console on start, and that entry is left out or takes its default.

## Exports

| Export | Side | What it does |
| --- | --- | --- |
| `carry(playerId, targetId, pose, options)` | server | All rules count, and a living player is asked. `true` when it began, `true, "asked"` while the answer is to come, `false` and why otherwise. Without `pose` it is the first one that fits. `options = { force = true }` leaves out the question and the pause between two carriers |
| `release(playerId)` | server | Ends it from either side. `false` when there was nothing to end |
| `forbid(playerId, on)` | server | `true` keeps a player from carrying and from being carried, also for scripts and with `force`, and ends what they are in at once. `false` takes it back. Every resource has its own word: the player is free when none is left. It is gone when that resource stops or the player leaves the server. `false` when there is no such player |
| `isCarrying(playerId)` | server | `true` or `false` |
| `isCarried(playerId)` | server | `true` and the id of the carrier, or `false` |
| `getCarried(playerId)` | server | The id of who this player carries and the pose, `nil` for nobody |
| `carry(targetId, pose)` | client | Asks the server like the menu does. `false` and why when it was not even sent |
| `release()`, `isCarrying()`, `isCarried()`, `getCarried()` | client | The same for this player |

```lua
local done, why = exports.raven_hold:carry(source, targetId, "body")
if done and why ~= "asked" then
    -- they carry the body now
end
```

An event or a match calls `forbid` for its players before it moves them anywhere, otherwise who they carry comes along, and takes it back at the end. A script that wants to teleport only the carrier calls `release` before it. After a restart of `raven_hold` it has to say it again.

A script that moves a player who is carried calls `release` first. Who was carried and is suddenly far away right after it is written down by the anti-cheat of the core as `hold`, unless a script ended it. `Config.Limits.report = 0` turns these reports off. One that plays an animation on players who are down leaves it out while `isCarried()` is `true` on their client.

## Hooks

`config/functions/config.functions.server.lua`

| Hook | When |
| --- | --- |
| `WillCarry(playerId, targetId, what)` | Before the question and again before it begins, also for scripts. Return `false`, and a text or a key of the locale that says why |
| `Carried(playerId, targetId, what)` | Somebody is carried now |
| `Released(playerId, targetId, what)` | It is over, `what.reason` says why |
| `IsDead(playerId)`, `IsCuffed(playerId)`, `Name(playerId, person)` | Where the server finds these. `IsCuffed` asks `raven_police`, connect other cuffs there |

`config/functions/config.functions.client.lua` has `WillCarry`, `Carried`, `Released`, `IsDead`, `Notify`, `ShowQuestion` and `HideQuestion`. For another framework change the `config.framework` files and `config.events.lua`.

## Load

- One loop on the server looks at everyone who carries somebody, once a second. Without them nothing runs
- On the client only the two players who take part run anything
- Players and poses travel as numbers, texts stay on the client. Only the name in a question is sent

## Tests

```sh
node tools/unit/run.js "[raven]/raven_hold/tests/server_test.lua" "[raven]/raven_hold/tests/client_test.lua" "[raven]/raven_hold/tests/domain_test.lua"
```
