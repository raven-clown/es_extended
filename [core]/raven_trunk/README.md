# raven_trunk

Vehicle trunks for this es_extended core, split out of the old raven_garage. The trunk opens inside [raven_inventory](../raven_inventory/README.md), next to the player's own items.

## Features

- Press `H` behind a vehicle to open its trunk. The boot opens while it is in use
- Who can open: the owner, admins, jobs (any vehicle or only unlocked ones), anyone for unlocked vehicles, vehicles nobody owns. Each one can be turned on or off
- Capacity per plate, per model, per vehicle type or a default, by count or by weight, with an optional slot limit
- Whitelist or blacklist of items, weapons and accounts
- Weapons keep their ammo, tint and components
- One player per trunk if you want, and everyone looking at it sees changes at once
- Linked trunk: job and farm scripts can send items straight into a player's parked vehicle
- Remote opening for garages (raven_garage uses it for its trunk button)
- Empty trunks are removed from the database

## Requirements

- This core (`es_extended`)
- [raven_inventory](../raven_inventory/README.md) 1.1.0 or newer
- oxmysql
- raven_garage is optional. Without it, owners are read from `owned_vehicles`

## Install

1. Copy `raven_trunk` into your resources.
2. Add it to `server.cfg` after raven_inventory:

   ```
   ensure raven_inventory
   ensure raven_trunk
   ```

The `raven_trunk` table is created on start. It uses the same `plate`, `items`, `accounts` columns as the old trunk table, so old data keeps working. `sql/raven_trunk.sql` adds the `weapons` column to an old table if you prefer to run it yourself.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Key, distances, who can open, rules, linked trunk item, save interval, log name |
| `config.capacity.lua` | Capacity mode, default, per vehicle type, per model, per plate |
| `config.locale.lua` | Every text shown in the game |
| `functions/config.functions.client.lua` | Hooks: can a trunk open, opened, closed |
| `functions/config.functions.server.lua` | Hooks: who owns a plate, last check before opening, every move |

Capacity is looked up in this order: plate, model spawn name, vehicle type, default. `0` means the vehicle has no trunk.

```lua
Config.Capacity = {
    mode = "count",
    default = 50,
    types = { automobile = 50, bike = 5, boat = 100 },
    models = { burrito3 = 300, pounder = 600 },
    plates = { ["ADMIN 01"] = 1000 },
}
```

## Exports

Server:

| Export | Use |
| --- | --- |
| `openRemote(playerId, plate, { model, type, coords, radius })` | Open a trunk without standing at the vehicle. The player must stay within `radius` of `coords` |
| `close(playerId)` | Close it |
| `getTrunk(plate)` | Copy of `{ items, accounts, weapons }` |
| `addItem(plate, kind, name, amount, extra)` | Add to a trunk. kind is `items`, `accounts` or `weapon` |
| `removeItem(plate, kind, name, amount)` | Remove from a trunk. Returns false when there is not enough |
| `wipe(plate)` | Empty a trunk |
| `movePlate(oldPlate, newPlate)` | Move a trunk after a plate change |
| `forgetOwner(plate)` | Drop the cached owner after a sale or transfer |
| `link(playerId, plate, model, type)` | Link a player to a vehicle's trunk |
| `unlink(playerId)`, `getLink(playerId)` | Remove or read the link |
| `store(playerId, name, count)` | Put items into the linked trunk. What does not fit goes to the player, the rest fires `raven_trunk:overflow`. Returns `toTrunk, given` |
| `flush()` | Write changed trunks now |

Old export names still work: `TrunkFlushAllNow()`, `getVip(playerId)` and `action(playerId, name, count, "add_item")`. They used to live in raven_garage, so change `exports.raven_garage:getVip` and `exports.raven_garage:action` to `exports.raven_trunk:...`.

### Linked trunk

When raven_garage stores a vehicle at a store point with `link = true`, it calls `link` for the player. From then on a job script can do:

```lua
local toTrunk, given = exports.raven_trunk:store(source, "wood", 20)
```

Items go into the trunk only while the player carries `Config.Link.item` and the item is allowed by the rules.

## Security

- The server checks the vehicle entity, the distance, the routing bucket, that the player is on foot, the capacity and the access rules before opening
- Distance and access are checked again on every move and every second; losing the job or admin closes the trunk
- Moves are validated by raven_inventory's storage library
- Actions are rate limited and logged to the core's Discord log as `Trunk`

## Credits

See [CREDITS.md](CREDITS.md).

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
