# raven_garage

Garages, an impound lot and police impound for this es_extended core, on the standard `owned_vehicles` table. The UI is Svelte, built with Vite.

## Features

- Any number of garages, pounds and store points, one file per area under `config/garages`, `config/pounds` and `config/stores`
- Garage menu with vehicle pictures, plate, state, fuel, engine and body, and a search box
- Per garage options, each free, priced or hidden: take out, repair, refuel, open the trunk, rename, take out a vehicle parked in another garage
- Store points: press the key in the zone or store as soon as the driver enters it. Fuel, health, dirt and broken doors, windows and tyres are kept
- Impound lot with a price, a cheaper price for players holding an item, and free reasons (event vehicles by default)
- Police `/impound` for the vehicle in front of the officer
- Garages limited to jobs and grades, per vehicle type (car, boat, aircraft, heli)
- Vehicles spawn on the server through OneSync, with the first free spot and a few seconds of ghost mode
- Owners are kept in memory while they are online, so opening a garage does not query the database
- Players can name their vehicles

## Requirements

- This core (`es_extended`) on OneSync
- [raven_inventory](../raven_inventory/README.md) 1.1.0 or newer (for the shared points library)
- oxmysql
- esx_textui for the prompts, or your own text UI through the client hooks
- [raven_trunk](../raven_trunk/README.md) is optional. Without it the trunk button is hidden

## Install

1. Copy `raven_garage` into your resources.
2. Add it to `server.cfg` after raven_inventory and raven_trunk:

   ```
   ensure raven_inventory
   ensure raven_trunk
   ensure raven_garage
   ```

3. Put vehicle pictures in `html/img/vehicles/<display name>.png`, or point `Config.Images.path` at a folder in another resource. Pictures are not included. Missing pictures show `html/img/vehicle.svg`.

On start a `name` column is added to `owned_vehicles` if it is missing. Nothing else in the table changes.

### Moving from the old raven_garage

The old version kept vehicles in its own `raven_vehicles` table. `sql/migrate_from_raven_vehicles.sql` copies them into `owned_vehicles`: parked vehicles keep their garage, vehicles that were out go to the impound lot and event vehicles can be collected for free. Plates already in `owned_vehicles` are skipped and the old table is not changed.

Trunks moved to [raven_trunk](../raven_trunk/README.md). Capacity per model now uses spawn names instead of display names.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Key, pictures, payment account, ghost time, free pound reasons, police impound, log name |
| `garages/*.lua` | `AddGarage({...})`: name, type, jobs, options and prices, points, spawn spots, marker, blip |
| `pounds/*.lua` | `AddPound({...})`: price, discount item, points, spawn spots |
| `stores/*.lua` | `AddStore({...})`: garage, type, zone, auto store, unowned vehicles, trunk link, exit spot |
| `config.locale.lua` | Every text shown in the game and in the UI |
| `functions/config.functions.client.lua` | Hooks: can a menu open, read fuel, set fuel after spawning, your own text UI |
| `functions/config.functions.server.lua` | Hooks: can a player use a point, prices, spawned, stored |

Garage options:

```lua
options = { spawn = true, repair = 500, refuel = 200, trunk = true, rename = true, transfer = 1000 }
-- true = free, a number = price, false or nil = hidden
```

The default fuel hooks use the game's own fuel level. If you run a fuel script, change `GetFuel` and `OnSpawned` in `functions/config.functions.client.lua`.

## Exports

Server:

| Export | Use |
| --- | --- |
| `addVehicle(owner, plate, props, type, garage)` | Give a vehicle to a player. `props` can be a full property table or just a model. Without a garage the vehicle starts in the pound |
| `removeVehicle(plate)` | Delete a vehicle |
| `changeOwner(plate, newOwner)` | Give a vehicle to someone else |
| `changeVehicleAll(oldOwner, newOwner)` | Move every vehicle from one identifier to another |
| `setProps(plate, props)` | Save new vehicle properties (after a tuning shop) |
| `setGarage(plate, garage)` | Park a vehicle in a garage |
| `impound(plate, reason)` | Send a vehicle to the pound |
| `ownerOf(plate)` | Owner identifier or nil |
| `getVehicle(plate)`, `getVehicles(identifier)` | Read vehicles |
| `reload(identifier)` | Reload a player's vehicles from the database |

Old export names still work: `AddVehicle(owner, plate, type, garage, model)`, `getOwner(identifier, plate)` and `GarageFlushAllNow()`. `getVip` and `action` moved to raven_trunk.

The event `raven_garage:changed` is sent to an owner's client when their vehicles change.

## Security

- Prices come from the config on the server. The client only sends which vehicle and which button
- Every action checks the point distance, the job, ownership and the vehicle type again
- Money is checked before anything happens and refunded if the vehicle cannot spawn
- Vehicles spawn on the server. A vehicle is never in the world twice: pound retrieval removes the old entity, and a vehicle someone is driving cannot be taken from the pound
- Storing checks that the player drives the vehicle, owns it and that the model matches the saved one, then reads health and dirt on the server
- Actions are rate limited and logged to the core's Discord log as `Garage`

## Building the UI

Only needed when you change files in `web/`.

```
cd web
npm install
npm run build
```

`npm run build` writes to `html/`. `npm run dev` opens the UI in a browser with sample vehicles; add `?pound` to the address to see the impound lot.

## Credits

See [CREDITS.md](CREDITS.md).

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
