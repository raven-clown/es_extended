<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Anti-cheat</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <b>Anti-cheat</b> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

Configured in `config/server/anticheat.lua`. Every check runs on the server from the state the game syncs (positions, health, armour, weapons, network events). Nothing depends on a client script, so a cheat menu that stops client scripts does not stop the checks.

## Rolling it out

Every check starts as `Action = 'log'`. Run the server for a few days, read the flags, then switch the checks you trust to `'kick'` one at a time:

```lua
Actions = {
    teleport = 'kick',
    weaponEvent = 'kick',
},
```

Keep `speed`, `fly` and `skin` on `log`. They rely on estimates (standing on a moving vehicle someone else drives, or two colluding witnesses).

Flags go to the console (category `cheat`, see [Console output](console.md)), to the `AntiCheat` Discord log, and to the server event `esx:playerFlagged`:

```lua
AddEventHandler("esx:playerFlagged", function(playerId, reason, detail, action)
    -- your own handling here
end)
```

The same player and check are not logged again within `FlagCooldown` ms (10 seconds by default), for secured events per event and check. A flag that carries its own `kick` or `ban` is not held back by it, secured events apply those once per player and event until the player leaves.

## Bans

`'ban'` is the third action next to `'log'` and `'kick'`, for `Action`, for `Actions` and for [secured net events](api.md#secured-net-events). The core hands the player to the `autoBan` export of `BanResource` (default `raven_admin`), which stores the ban with its other bans, by license, identifiers and hardware IDs, and drops the player. Length, the name shown as who gave it, and the resources allowed to ask are in `Config.AutoBan` of raven_admin. raven_admin never bans its own staff this way, it logs a skipped ban instead.

When `BanResource` is not started, or refuses or fails, the player is kicked with `KickMessage` and the console says why the ban became a kick. Another ban system can take the place of raven_admin by exporting `autoBan(playerId, reason, detail)`, returning `true` once it took the ban, and being named in `BanResource`.

Roll bans out like kicks: only for checks you have watched in the logs, never for `speed`, `fly`, `skin`, `fastMelee`, `meleeReach`, `farmEarly` or `farmFar`.

## Many small flags

`Score` adds the flags of a player up. It is for somebody who is flagged for many small things, none of which is enough alone. Off by default:

```lua
Score = { Enabled = true, Action = 'log', Limit = 100, Reasons = 3, Repeat = 2, Minutes = 30 },
```

- Every flag that is written gives points, `Points` sets them for each reason and `Default` for the rest. They fade to nothing within `Minutes`
- The same reason again counts at most `Repeat` times, and `Reasons` different ones are needed. One check that is wrong about a player never fills the score
- Reasons with one cause are in one of the `Groups`. A group counts as one reason and gives at most its `Max`: `client` for what the player's own game or other players tell, `connection` for what lag causes, `hidden` for what a script causes that hides and protects a player
- A flag that already kicks or bans gives no points
- Points belong to the license, so they stay when the player leaves and comes back. They are gone after a restart of the core

The lists in `Points` and `Groups` are built in, the config changes them or adds to them.

At `Limit` the player is reported as `score` with the points of every reason, and the score starts again from zero. `Action` is `'log'` or `'kick'`, there is no ban by score. In `Actions` only `score = false` counts, it keeps the score quiet. `exports.raven_core:getAntiCheatScore(playerId)` returns the points and a table with the points of each reason.

## What happened before a flag

`Trail = { Enabled = true, Rounds = 10 }` keeps what the scan saw of each player in the last rounds: position, health, armour, weapon, vehicle model and dimension. It goes with every flag, so staff can tell a cheat from a mistake. It punishes nobody and is off by default.

With raven_logs the rows are in the data of the log entry as `trail`, oldest first, the last one is the moment of the flag. Without it the newest five are in the Discord log. `exports.raven_core:getAntiCheatTrail(playerId)` returns the same rows at any time:

```lua
{ ago = 3.0, x = 215.3, y = -810.1, z = 30.7, health = 200, armour = 0, weapon = "WEAPON_PISTOL", vehicle = nil, bucket = nil }
```

## Turning a check off

`false` in `Actions` keeps a check quiet: no log, no console line and no action. What the check blocks stays blocked, for example an explosion over the limit. Secured events have their own switch, `'ignore'` in `SecureEvents.Actions` or in the options of the event.

```lua
Actions = {
    minigames = false,
},
```

## Checks

| Group | Checks | Notes |
| --- | --- | --- |
| Movement | `teleport`, `speed`, `fly` | Positions compared between scan rounds. Needs `Strikes` rounds in a row |
| Abilities | `superjump`, `noclip`, `damageModifier` | Read from synced ped state |
| Vitals | `godmode`, `invisible`, `armour`, `health` | `MaxArmour`, `MaxHealth` |
| Weapons | `weapon`, `weaponHit`, `ammo` | Weapon in hand must be in the server loadout. `Whitelist` for weapons other resources hand out. `weaponHit` is off by default, see [Weapons on every hit](#weapons-on-every-hit) |
| Network events | `weaponEvent`, `clearTasks`, `explosion`, `explosiveMelee`, `particle*`, `fire*`, `projectile*`, `damage` | Blocked before other players receive them |
| Melee | `fastMelee`, `meleeReach` | Log only by default, see [Melee](#melee) |
| Other players | `clearTasksPlayer` | Soft task clears aimed at another player's ped. Log only by default |
| Honeypot | `honeypot` | Fake net events only a cheat menu sends, see [Honeypot](#honeypot) |
| Secured events | `secureEvent` | Raised by events other resources registered with `secureEvent`, each picks its own action, see [Secured net events](api.md#secured-net-events) |
| Farming | `farmEarly`, `farmFar`, `farmUnstarted` | Raised by the [farm timing](#farm-timing) API |
| Entities | `entity`, `entitySpam`, `entityLimit`, `entityUnauthorized`, `pedClone`, `vehicle`, `entityModel`, `entityAmbient` | Per type modes `allow`, `authorize`, `block`. The last two are off by default, see [Model lists](#model-lists) and [Random peds and traffic](#random-peds-and-traffic) |
| Appearance | `pedmodel`, `skin`, `skinSubmit`, `skinReport`, `weaponskin`, `weaponskin_self`, `weaponskinReport` | See [Skin and outfits](skin-and-outfits.md) and [Weapon skins](weapon-skins.md) |
| State bags | `statebag` | Client writes to the skin and weapon skin signature state bags are reverted |
| Dimensions | `portal` | Portal use is checked against position and access |
| Raven resources | `crafting`, `gameshop`, `minigames`, `optimize`, `stealjobs`, `billing`, `gangsystem`, `phone` | Raised by the resource with that name through the [`report`](api.md) export. They stay on `log` until `Actions` names them, whatever `Action` says |
| Guesses | `vehicleSpeed`, `godmodeHit`, `cameraFar`, `headNever`, `headWide`, `headOften` | Always a log. Off by default, see [Guesses](#guesses) |
| All together | `score` | Points of the other flags added up. Off by default, see [Many small flags](#many-small-flags) |

The scan visits every player once per `Scan.Interval` (3 seconds), `Scan.Slice` players per frame, so the cost per frame stays flat as the player count grows.

Money and item duplication through client events is not a check you can turn off. Give, drop and use events validate counts, distance, routing bucket and rate limits on every call.

## Teleports your own scripts make

Not flagged: `xPlayer.setCoords`, `xPlayer.setDimension`, every dimension change, admins.

Teleports that a client script does inside the same dimension (events, elevators, house entrances) need one of these:

```lua
-- server side, right before the teleport
exports.raven_core:setAntiCheatExempt(playerId, 10000, 'movement')
```

or a teleport zone. Teleports into or out of these zones are never flagged:

```lua
TeleportZones = {
    { coords = vector3(-1266.0, -3013.0, -48.5), radius = 150.0 },
},
```

Respawns: after the server saw a player dead for at least `RespawnMinDead` ms (default 10 seconds), one long jump within `SpawnGrace` ms is allowed, so a hospital respawn is not flagged. Every other check keeps running. A client that fakes a short death gets nothing, which stops "die, revive, teleport" cheats. If your death script respawns players far away sooner than that, lower `RespawnMinDead` or move them with `xPlayer.setCoords`.

When `MassCount` or more players are teleported to one spot at the same time (a cheater pulling people), they are treated as victims. Nobody is flagged, one combined log is written and `esx:massTeleport` fires with the coordinates and the player list.

`setAntiCheatExempt(playerId, ms, check)` takes one of `'movement'`, `'invisible'`, `'godmode'`, `'vitals'`, `'weapon'`, `'abilities'`, `'pedmodel'`, `'melee'` (fastMelee, meleeReach, headNever, headWide and headOften, for duel or event scripts), `'camera'` (cameraFar), or nothing for every check. `ms = -1` keeps the exemption until cleared, `ms = 0` clears it, the default is 5000.

## Entities your own scripts spawn

With `Mode = 'authorize'` for a type, clients may only create that entity after the server allows it:

```lua
exports.raven_core:authorizeEntity(playerId, 'adder')            -- one vehicle within 15 seconds
exports.raven_core:authorizeEntity(playerId, `prop_box`, 3, 30000) -- three within 30 seconds
```

`Lockdown = 'relaxed'` goes further and stops clients from creating any script entity in the listed routing buckets. Turn it on only after every garage and shop spawns vehicles on the server with `ESX.OneSync.SpawnVehicle`.

### Model lists

`Entities.BlockedModels` is your own list of models nobody may create. `Entities.BlockedSets` turns ready lists on, each with its own switch. All are off by default:

| List | What is in it |
| --- | --- |
| `hugeVehicles` | Planes, airships and the submarine, 35 meters and longer. The game makes some of these itself, they stay away too |
| `hugeScenery` | Ships, dock cranes, big wheels and windmills |
| `trackPieces` | Ramps, loops, tubes, road pieces, building blocks and giant balls of the stunt races, jumps of the arena |

The lists are in `config/server/modelsets.lua`. Change them, or add one of your own and turn it on by its name. A player who tries is reported as `entityModel`, which stays a log until `Actions` names it. Unlike `BlockedModels`, a list lets through what `authorizeEntity` or `allowServerEntity` allowed, so a race script can keep its track.

### Random peds and traffic

`Entities.Ambient` limits random peds and vehicles on servers that have none. It is off by default and only works without random peds and traffic. The core sees that by `onesync_population false` in server.cfg, or by the values of `Config.Multipliers` all being 0. When a script of yours turns them off, set `Ambient.TurnedOff = true`. In every other case the check stays off and the console says so.

A few can still come from the game or from a script that lets go of an entity at once, so `Burst` and `Refill` give each player a quota. What `authorizeEntity` allowed does not count. Over it the player is reported as `entityAmbient`, a log until `Actions` names it. `Block = true` also refuses them. The first 30 seconds after a character is loaded do not count, and neither do dimensions with `population = true`.

### Cleaning up after a cheater

`Entities.CleanUp = true` deletes the peds, vehicles and objects a player's client scripts created when a check kicks or bans that player. It is off by default. A flag that is only logged deletes nothing, and neither does a kick or ban by staff.

These stay: entities made with `ESX.OneSync` or `CreateVehicleServerSetter`, entities allowed with `authorizeEntity`, and vehicles another player sits in.

With `Entities.Ambient` on, the random peds and vehicles of that player go as well. Two things look the same as an entity of the player and go too:

- What a server script creates with `CreateObject`, `CreatePed` or `CreateVehicle`, because the game of a player close by creates it. Allow it right before: `exports.raven_core:allowServerEntity(model)`
- Props of the map the player knocked loose

Leave it off when one of your scripts creates vehicles that players own on their client without `authorizeEntity`.

## Weapons on every hit

`Weapons.OnHit` checks the weapon of every hit. It is off by default:

```lua
OnHit = { Enabled = true, Hits = 3, Window = 30000, Grace = 5000, Block = false },
```

`Hits` hits within `Window` ms with weapons the server loadout does not have report the player as `weaponHit`, a log until `Actions` names it. `Block = true` also cancels the hits from then on. These never count:

- Hits by peds, which come from the game of a player close by
- Vehicle weapons, collisions and fire
- A weapon the server took away less than `Grace` ms ago, and every weapon for that long after a character is loaded
- Bombs and mines that go off after the player has none left
- Weapons in `Whitelist`, admins, and players exempted with `'weapon'`

It does nothing with `Config.CustomInventory`, the core does not know who owns which weapon then.

## Guesses

These checks only tell staff where to look. They are off by default, always a log whatever `Action` and `Actions` say, and give no points for `Score`. `Actions` can silence them with `false`.

| Check | Switch | What it compares |
| --- | --- | --- |
| `vehicleSpeed` | `Movement.Vehicles` | Speed of the driver between scan rounds with `Max` for the type of vehicle, or with `Models` for one model |
| `godmodeHit` | `GodMode.OnHit` | Health and armour of a player under fire. `Shooters` different players with `Hits` hits each over `Span` ms, and nothing changed |
| `cameraFar` | `Camera` | Distance between the camera and the character, `Strikes` rounds in a row over `MaxDistance` |
| `headNever`, `headWide`, `headOften` | `Melee.Heads` | Melee hits of a player with those of everybody else, see [Where melee hits land](#where-melee-hits-land) |

Before you turn them on:

- Tuned cars and custom planes can be faster than the shipped speeds. Raise `Max` or give the model a speed of its own in `Models`
- `godmodeHit` is not for servers where players can not hurt each other. Put safe zones in `Zones`, and exempt players with `'godmode'` while a script protects them or cancels the hits on them
- A script that shows a place far away (a drone, a security camera, an intro) has to say so on the server:

```lua
exports.raven_core:setAntiCheatExempt(playerId, 60000, 'camera') -- before it starts
exports.raven_core:setAntiCheatExempt(playerId, 0, 'camera')     -- when it is over
```

## Melee

Read from the game's `weaponDamageEvent` on the server. Only the weapons in `Melee.Weapons` count, gunfire is never looked at.

Your own versions of these weapons count as well. A weapon in `config/weapons.lua` whose name is one of the list with an underscore and more behind it, such as `WEAPON_BAT_LV1` for `WEAPON_BAT`, is checked like that weapon and compared together with it. A weapon of yours with a name of its own goes into `Melee.Weapons`, and so does every one of them when `config/weapons.lua` does not have it. This works for names in the list, an entry written as a hash stands for itself alone. `Melee.Variants = false` leaves only what is written in the list.

- `fastMelee`: more than `Rate.MaxHits` melee hits within `Rate.Window` ms (5 in 2 seconds by default). A real fast combo lands about 4.
- `meleeReach`: a hit on a ped further away than a punch can reach, which is what a big head or a stretched hitbox gives. The allowed distance is `Reach.MaxDistance` plus both peds' speed times `Reach.LagSeconds`, because the server sees both a little late. `Reach.Strikes` far hits within `Reach.Window` ms raise the flag. An attacker on a vehicle or attached to something gets `Reach.MountedExtra` more meters, and the speed of what they ride counts instead of their own. Admins and players exempted with `'melee'` are not checked, and a group change refreshes the admin answer at once.

Both start as log only. The detail shows the distance and the allowed distance, so you can tune the numbers on your own server. `Block = true` also cancels the hits over the limit. Admins are skipped when `ExemptAdmins` is on.

### Where melee hits land

`Melee.Heads` counts melee hits between players: the body part, how far the attacker and the target are turned away from each other, and the distance. It is off by default and never blocks a hit. Three reasons come out of it, all [guesses](#guesses):

- `headNever`: a player who takes many hits and hardly any on the head, while others with the same number of hits would have taken `Never.Expected`. It takes the hits of `Never.Attackers` different players, more hits of the same one add nothing, also after they came back
- `headWide`: a player whose head hits come from over `Wide.Angle` degrees or `Wide.Distance` meters much more often than those of others
- `headOften`: a player who hits nearly only the head, also from right in front. Judged every `Often.Hits` hits on at least `Often.Victims` different players, more hits on the same one add nothing. Reported when the hits on the rest of the body are a fourth (`Often.Factor`) of what others would have, or fewer. When others would have under 10 there, nobody is reported: with 100 hits that is where nine of ten land on the head, with 30 hits already two of three. Somebody who is very good at it can get there too, so look before you do anything

Every player is compared with all the others on the same weapon. Nobody is judged before others made `Baseline` hits with it, and one player gives a fifth of that at most. For `headNever` the player with the most head hits is left out of it, for `headOften` the one with the most hits on the rest of the body. So it needs at least six people who fight with the same weapon, and nothing happens on an empty server or right after a restart. What was counted about a player stays for at least 6 hours, also when they leave and come back. The detail has the counted number, the expected one and the ping.

`meleestats` in the server console shows the numbers of everybody since the start of the resource:

```
1840 melee hits between players, 402 on the head (22%)
Attacker turned away 0 to 30 degrees: 1507 hits, 24% on the head
Distance 1.0 to 1.5 m: 966 hits, 23% on the head
Body part 20: 402 hits (22%)
```

Read them before you change a value. `Wide.Angle` and `Wide.Distance` belong where only few hits on the head are left. When no hit has body part 20, put the part your server shows for the head in `Parts`. `exports.raven_core:getMeleeStats()` returns the same numbers.

The body part comes from the game of the attacker, and the server sees both players a little late. That is why one hit says nothing and why these can only be a log. Hits without damage, on dead players, from over 10 meters, from or on a vehicle, and hits of players exempted with `'melee'` do not count.

## Task clears on other players

A cheat menu clears another player's tasks to freeze them, pull them out of a vehicle or stop what they are doing. Immediate clears stay under the old `clearTasks` check: blocked by `BlockClearTasks`, and the detail now names the target player. The softer clears aimed at another player's ped are logged as `clearTasksPlayer` with the target's id, and blocked only with `ClearTasks.Block = true`. Soft clears on peds that are not players are normal and ignored.

## Explosions per type

`Events.Explosions.Burst` and `Refill` cap every explosion a player causes. `TypeLimits` adds a quota per explosion type on top, so weapons that only fire a few times a minute in normal play get a tight cap of their own while cars, pumps and barrels keep the shared one. The default set covers grenades, the grenade launcher, sticky and pipe bombs, rockets, tank shells, the explosive bullet type, plane rockets, the railgun and fireworks. An explosion over its type's quota is cancelled and flagged as `explosion` with `too many of this type`.

Leave `TypeLimits` out to use the default set, set it to `false` to turn it off, or list your own `[type] = { Burst, Refill }`. A listed table replaces the default set, so copy the entries you want to keep. Servers with custom weapons that fire faster than these need a higher `Burst` or a shorter `Refill` for their type. The type number is in the detail of every explosion flag.

## Events of the game no script sees

Some events between players never reach a script. The server itself can throw them away. `Events.EngineBlock` lists the ones you do not want, it is empty by default:

```lua
EngineBlock = {
    GIVE_PICKUP_REWARDS_EVENT = true,
},
```

raven_core needs the right to do that in `server.cfg`:

```cfg
add_ace resource.raven_core command.block_net_game_event allow
add_ace resource.raven_core command.unblock_net_game_event allow
```

The second line is for names you take out again. Without it they work again only after the server restarted.

Turn on one name at a time and play on it for a while, a script of yours may need it. The console tells you about a name the game does not have. Names the game can not work without are refused, and a name the core checks on its own gets a warning, because that check sees nothing any more. Nobody is reported for a blocked event, it just does not happen.

## Honeypot

`Honeypot.Events` lists net events no real resource uses, taken from old money exploits that cheat menus still try (`esx_truckerjob:pay` and the like). Anyone who sends one is flagged as `honeypot`, with the event name and the number of arguments.

A name is never armed when a resource with the part before `:` is installed, and stops counting if such a resource starts later. Never list an event that one of your resources handles under another name. Other resources can add their own decoys:

```lua
exports.raven_core:addHoneypot("mybank:giveAll")
```

## Farm timing

Fast farm cheats (IVM) send the "done" event right after "start", or from anywhere on the map. The core keeps the clock on the server instead:

```lua
exports.raven_core:registerFarm("lumber:oak", {
    duration = 8000,                                   -- ms one round takes
    points = { vector3(-552.0, 5348.0, 74.7), vector3(-560.0, 5340.0, 74.5) },
    radius = 3.0,                                      -- default Farm.Radius (5.0)
})

RegisterNetEvent("lumber:start", function()
    local playerId = source
    if exports.raven_core:startFarm(playerId, "lumber:oak") then
        TriggerClientEvent("lumber:play", playerId, 8000)
    end
end)

RegisterNetEvent("lumber:done", function()
    local playerId = source
    if exports.raven_core:claimFarm(playerId, "lumber:oak") then
        ESX.GetPlayerFromId(playerId).addInventoryItem("wood", 1)
    end
end)
```

Keep `source` in a local before the first export call, an export can reset it. Call the farm exports on `raven_core` directly. The compat `es_extended` resource does not forward them, because each round belongs to the resource that calls it.

`startFarm` checks that the player stands within `radius` of one of the points and notes which one. `claimFarm` gives `true` only once per round, only after `duration` ms (less `Farm.Slack` for network jitter), only at the same point and in the same routing bucket. A round left unclaimed for `Farm.MaxWait` ms after it ended runs out. With `OneAtATime` a player runs one round at a time per resource, so a round started by another resource is never dropped. A name registered by a running resource cannot be taken by another one. A second claim within 10 seconds of a paid round, and claims in the first `2 x Farm.MaxWait` ms after raven_core starts, are refused without a `farmUnstarted` flag. Without `points` or `coords` only the time is checked. A one-off round needs no `registerFarm`: pass the same table as the third argument of `startFarm`.

Refusals are always refusals. `Farm.Log` only decides which of them raise a flag (`farmEarly`, `farmFar`, `farmUnstarted`). Farms registered by a resource are removed when it stops, so name them `resource:spot`.

## Modified game files

Paid "CMD" mods change game files: bigger heads and hitboxes, faster animations, stronger weapon meta. Scanning the game folder from a client script never works, because the cheat hides from it. FiveM's pure mode does it properly. Put both lines in `server.cfg`:

```cfg
sv_enforceGameBuild 3095
sv_pureLevel 1
```

`1` refuses modified game files that give an advantage, `2` refuses every modified game file (graphics and lighting too). A client with such files cannot join. Pure mode checks against the enforced build, so keep `sv_enforceGameBuild`. The melee checks above catch what pure mode cannot, such as an injected menu that stretches reach while running.

## Convars set by the core

`Convars` in the config are applied at start. `sv_enableNetworkedPhoneExplosions` is disabled by default. Commented entries such as `sv_filterRequestControl` and `sv_stateBagStrictMode` are worth enabling once you have tested your resources with them. Move them to `server.cfg` once settled.

## Measured

In the 10,000 player load test, 5 cheaters for each of 18 cheat kinds were all detected, 665 money duplication attempts were all refused, 83 of 83 forged state bags were restored, and no legitimate player was flagged. See [Benchmarks](benchmarks.md).
