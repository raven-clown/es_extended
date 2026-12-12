# Anti-cheat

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

Flags go to the console, to the `AntiCheat` Discord log, and to the server event `esx:playerFlagged`:

```lua
AddEventHandler("esx:playerFlagged", function(playerId, reason, detail)
    -- your own ban system here
end)
```

The same player and check are not logged again within `FlagCooldown` ms (10 seconds by default).

## Checks

| Group | Checks | Notes |
| --- | --- | --- |
| Movement | `teleport`, `speed`, `fly` | Positions compared between scan rounds. Needs `Strikes` rounds in a row |
| Abilities | `superjump`, `noclip`, `damageModifier` | Read from synced ped state |
| Vitals | `godmode`, `invisible`, `armour`, `health` | `MaxArmour`, `MaxHealth` |
| Weapons | `weapon`, `ammo` | Weapon in hand must be in the server loadout. `Whitelist` for weapons other resources hand out |
| Network events | `weaponEvent`, `clearTasks`, `explosion`, `explosiveMelee`, `particle*`, `fire*`, `projectile*`, `damage` | Blocked before other players receive them |
| Entities | `entity`, `entitySpam`, `entityLimit`, `entityUnauthorized`, `pedClone`, `vehicle` | Per type modes `allow`, `authorize`, `block` |
| Appearance | `pedmodel`, `skin`, `skinSubmit`, `skinReport`, `weaponskin`, `weaponskin_self`, `weaponskinReport` | See [Skin and outfits](skin-and-outfits.md) and [Weapon skins](weapon-skins.md) |
| State bags | `statebag` | Client writes to the skin and weapon skin signature state bags are reverted |
| Dimensions | `portal` | Portal use is checked against position and access |

The scan visits every player once per `Scan.Interval` (3 seconds), `Scan.Slice` players per frame, so the cost per frame stays flat as the player count grows.

Money and item duplication through client events is not a check you can turn off. Give, drop and use events validate counts, distance, routing bucket and rate limits on every call.

## Teleports your own scripts make

Not flagged: `xPlayer.setCoords`, `xPlayer.setDimension`, every dimension change, admins.

Teleports that a client script does inside the same dimension (events, elevators, house entrances) need one of these:

```lua
-- server side, right before the teleport
exports.es_extended:setAntiCheatExempt(playerId, 10000, 'movement')
```

or a teleport zone. Teleports into or out of these zones are never flagged:

```lua
TeleportZones = {
    { coords = vector3(-1266.0, -3013.0, -48.5), radius = 150.0 },
},
```

Respawns: after the server saw a player dead for at least `RespawnMinDead` ms (default 10 seconds), one long jump within `SpawnGrace` ms is allowed, so a hospital respawn is not flagged. Every other check keeps running. A client that fakes a short death gets nothing, which stops "die, revive, teleport" cheats. If your death script respawns players far away sooner than that, lower `RespawnMinDead` or move them with `xPlayer.setCoords`.

When `MassCount` or more players are teleported to one spot at the same time (a cheater pulling people), they are treated as victims. Nobody is flagged, one combined log is written and `esx:massTeleport` fires with the coordinates and the player list.

`setAntiCheatExempt(playerId, ms, check)` takes one of `'movement'`, `'invisible'`, `'godmode'`, `'vitals'`, `'weapon'`, `'abilities'`, `'pedmodel'`, or nothing for every scan check. `ms = -1` keeps the exemption until cleared, `ms = 0` clears it, the default is 5000.

## Entities your own scripts spawn

With `Mode = 'authorize'` for a type, clients may only create that entity after the server allows it:

```lua
exports.es_extended:authorizeEntity(playerId, 'adder')            -- one vehicle within 15 seconds
exports.es_extended:authorizeEntity(playerId, `prop_box`, 3, 30000) -- three within 30 seconds
```

`Lockdown = 'relaxed'` goes further and stops clients from creating any script entity in the listed routing buckets. Turn it on only after every garage and shop spawns vehicles on the server with `ESX.OneSync.SpawnVehicle`.

## Convars set by the core

`Convars` in the config are applied at start. `sv_enableNetworkedPhoneExplosions` is disabled by default. Commented entries such as `sv_filterRequestControl` and `sv_stateBagStrictMode` are worth enabling once you have tested your resources with them. Move them to `server.cfg` once settled.

## Measured

In the 10,000 player load test, 5 cheaters for each of 18 cheat kinds were all detected, 665 money duplication attempts were all refused, 83 of 83 forged state bags were restored, and no legitimate player was flagged. See [Benchmarks](benchmarks.md).
