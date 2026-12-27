<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_trunk</h1>
<p align="center">Vehicle trunks that open next to the bag.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/inventory-trunk.webp" width="860" alt="A trunk next to the bag"></p>
<p align="center"><sub>A trunk next to the bag. The names and numbers are samples.</sub></p>

Vehicle trunks for raven_core. The trunk opens inside [raven_inventory](../raven_inventory/README.md), next to the player's own items.

## Features

- Press `H` behind a vehicle to open its trunk. The boot opens while it is in use
- A vehicle of a gang (raven_garage 3.4.0) opens for the person who took it out last, and for admins and jobs while `Config.Access.gangs` is on
- Who can open: the owner, admins, jobs (any vehicle or only unlocked ones), anyone for unlocked vehicles, vehicles nobody owns. Each one can be turned on or off
- Capacity per plate, per model, per vehicle type or a default, by count or by weight
- Slot limit per plate, model, vehicle type or a default, shown with how many slots are used
- Whitelist or blacklist of items, weapons and accounts
- Weapons keep their ammo, tint and components
- One player per trunk if you want, and everyone looking at it sees changes at once
- Linked trunk: job and farm scripts can send items straight into a player's parked vehicle
- Remote opening for garages (raven_garage uses it for its trunk button)
- Empty trunks are removed from the database

## Requirements

- This core (`raven_core` 3.7.0 or newer)
- [raven_lib](../../[core]/raven_lib/README.md) 1.8.0 or newer (the storage library)
- [raven_inventory](../raven_inventory/README.md) 1.15.0 or newer
- oxmysql
- raven_garage is optional. Without it, owners are read from `owned_vehicles`

## Install

1. Copy `raven_trunk` into your resources.
2. Add it to `server.cfg` after raven_lib and raven_inventory:

   ```
   ensure raven_lib
   ensure raven_inventory
   ensure raven_trunk
   ```

The `raven_trunk` table is created on start. It uses the same `plate`, `items`, `accounts` columns as the old trunk table, so old data keeps working. `sql/raven_trunk.sql` adds the `weapons` column to an old table if you prefer to run it yourself.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Key, distances, who can open, which vehicles have a trunk (`Vehicle`), rules, other rules for some vehicles (`SpecialRules`), linked trunk item, save interval, messages (`Notify`), logs (`LogName`, `Logs`) |
| `config.capacity.lua` | Capacity mode, default, per vehicle type, per model, per plate |
| `config.locale.lua` | Every text shown in the game |
| `config.database.lua` | Every query of this resource |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.server.lua` | How the player is read from the framework, and notifications |
| `functions/config.framework.client.lua` | The key binding |
| `functions/config.inventory.client.lua` | The inventory screen a trunk opens in |
| `functions/config.functions.client.lua` | Hooks: messages, can a trunk open, opened, closed, before a move |
| `functions/config.functions.server.lua` | Hooks: who owns a plate, is a vehicle the real one, last check before opening, opened, closed, linked trunk rule, before and after every move. With raven_billing the default keeps cash that open bills need out of the trunks |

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

## Your own notifications

Every message goes through `Config.Hooks.Notify` in `config/functions/config.functions.client.lua`. Put your own script there, nothing else has to change:

```lua
Config.Hooks.Notify = function(text, kind, code)
    exports.my_notify:Show(text, kind)
end
```

`code` is the key of the text in `config.locale.lua`. `Config.Notify` sets how long a message shows, or hides one. The server sends only the number of a text, the client reads it from its own `config.locale.lua`.

## Another framework or inventory

The resource's own code calls no framework and no inventory: those calls are in `functions/config.framework.*`, `config.inventory.client.lua` and the default hooks in `functions/config.functions.server.lua` (who owns a plate, rented and expired vehicles, the item a linked trunk asks for). Out of the box they use raven_core and raven_inventory, and `fxmanifest.lua` lists them under `dependencies`. The storage itself and its database queries come from raven_lib, whose [adapters](../../[core]/raven_lib/README.md#adapters) are the place to change them.

## Exports

Server:

| Export | Use |
| --- | --- |
| `openRemote(playerId, plate, { model, type, coords, radius, takeOnly })` | Open a trunk without standing at the vehicle. The player must stay within `radius` of `coords`. `takeOnly` lets them take but not put |
| `takeAll(plate)` | Empty a trunk and return what was in it (closes it for anyone looking) |
| `isEmpty(plate)` | True when the trunk holds nothing |
| `close(playerId)` | Close it |
| `getTrunk(plate)` | Copy of `{ items, accounts, weapons }` |
| `addItem(plate, kind, name, amount, extra)` | Add to a trunk. kind is `items`, `accounts` or `weapon` |
| `removeItem(plate, kind, name, amount)` | Remove from a trunk. Returns false when there is not enough |
| `purge(kind, name, dry)` | Take one item (`items`) or weapon (`weapon`) out of every trunk. Returns `{ stores, total }`; with `dry` it only counts |
| `wipe(plate)` | Empty a trunk and close anyone who has it open |
| `movePlate(oldPlate, newPlate)` | Move a trunk after a plate change |
| `forgetOwner(plate)` | Drop the cached owner after a sale or transfer |
| `link(playerId, plate, model, type)` | Link a player to a vehicle's trunk |
| `unlink(playerId)`, `getLink(playerId)` | Remove or read the link |
| `store(playerId, name, count)` | Put items into the linked trunk. What does not fit goes to the player, the rest fires `raven_trunk:overflow`. Returns `toTrunk, given` |
| `usage({ { plate, model, type }, ... })` | Used space and capacity for many plates in one query: `{ [plate] = { used, capacity, mode, slotsUsed, slots } }`. `slots` is nil without a limit, `unlimited` is true for a trunk without a capacity limit |
| `flush()` | Write changed trunks now |

`TrunkFlushAllNow()` is kept as another name for `flush()`.

After every move the server event `raven_trunk:moved(playerId, plate, act, kind, name, count)` fires.

### Linked trunk

A building block for job and farm scripts, nothing calls it out of the box. Link a player to a vehicle, then send items to it:

```lua
exports.raven_trunk:link(source, plate, model, vehicleType)
local toTrunk, given = exports.raven_trunk:store(source, "wood", 20)
```

raven_garage calls `link` for you when a vehicle is stored at a store point with `link = true`.

Who may use it is decided by `Config.Hooks.CanStore(xPlayer, plate, name, count)` in `functions/config.functions.server.lua`. By default it only asks for `Config.Link.item` when one is set; write your own rule there (a VIP item, a job, a gang). Items also have to pass the trunk rules. A link ends when the character logs out or no longer owns the vehicle.

## Security

- The server checks the vehicle entity, the distance, the routing bucket, that the player is on foot, the capacity and the access rules before opening
- Distance and access are checked again on every move and every second; losing the job or admin closes the trunk
- Moves are validated by the raven_lib storage library
- A job or unlocked trunk of an owned plate opens only through the vehicle raven_garage spawned (`Config.Hooks.IsReal`), so a client-made copy with a forged plate cannot reach someone else's trunk
- `Config.Hooks.CanOpen(playerId, plate, owner, via)` runs on open and again every second while the trunk is open. By default rented vehicles stay closed and an expired shell can only be emptied from the garage menu. For a vehicle of a gang `owner` is who took it out last, or the gang itself
- When a vehicle changes hands, is rented out or expires, raven_garage calls `forgetOwner(plate)`, which closes every open session and link on that plate except admin ones
- Actions are rate limited and logged to the core's Discord log as `Trunk`

## Credits

See [CREDITS.md](CREDITS.md).

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
