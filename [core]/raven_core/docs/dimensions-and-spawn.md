<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Dimensions and spawn</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <b>Dimensions</b> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

Configured in `config/dimensions.lua`.

## Dimensions

A dimension is a named routing bucket. The core is the single broker for buckets, so resources stop fighting over `SetPlayerRoutingBucket`.

```lua
Config.Dimensions.List = {
    main = { bucket = 0, label = 'Main' },
    event = { bucket = 100, label = 'Event', max = 64, population = false },
    police_training = { bucket = 101, access = { jobs = { police = 0 }, duty = true } },
    apartment = { instanced = true, range = { 10000, 19999 }, max = 8, population = false, hidden = true },
}
```

| Field | Meaning |
| --- | --- |
| `bucket` | Routing bucket number |
| `instanced` | One bucket per room key, taken from `range` and returned when the room empties |
| `max` | Player limit (per room when instanced) |
| `population` | `false` turns off ambient peds and traffic |
| `lockdown` | Entity lockdown mode for this bucket |
| `access` | Entry conditions, same format as outfit `require` |
| `hidden` | Not listed by `getAvailableDimensions` |

Moving players:

```lua
xPlayer.setDimension('event')
exports.raven_core:setDimension(playerId, 'apartment', { key = 'player' })
```

Every move goes through `canEnterDimension`, is exempt from the teleport check, and fires `esx:dimensionChanged` on the server and the client.

`Vehicles` decides what happens to a player in a vehicle: `'follow'` moves the vehicle and every passenger, `'block'` refuses the move, `'leave'` moves only the player.

## Portals

Walk-in points that move players between dimensions. The server checks the player's position against the portal before moving them, so a client cannot use a portal from across the map.

```lua
Portals = {
    { id = 'event_in', coords = vector3(215.8, -810.1, 30.7), radius = 3.0, from = 'main', to = 'event', key = 38, label = 'Press ~INPUT_CONTEXT~ to enter the event' },
}
```

## Spawn spreading

After a restart hundreds of players join at once. If they all appear on one spot their clients stall while streaming each other. `Config.Spawn` spreads them out.

- `Points` with `max` per point. New characters and players without a saved position go to the least crowded point (`Mode = 'balanced'`) or a random one that is not full.
- `LastPosition`: returning players spawn where they logged out. If more than `Max` players are within `Radius`, they are placed in an overflow dimension instead.
- `Overflow`: temporary buckets from `Range`, `PerInstance` players each. Players move back to the main dimension on their own once they walk `LeaveDistance` meters away.

The crowd check uses a 64 meter grid rebuilt at most every 3 seconds, so the cost of a login does not grow with the number of players online. In the 10,000 player test this took login handling from a p95 of 3,397 ms down to 36 ms.
