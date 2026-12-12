# raven_garage

Garages, an impound lot and police impound for this es_extended core, on the standard `owned_vehicles` table. The UI is Svelte, built with Vite.

## Features

- Any number of garages, pounds and store points, one file per area under `config/garages`, `config/pounds` and `config/stores`
- The original raven_garage look, four cards per row. Each card shows the picture, plate, model, name, garage, fuel, engine, body, every tyre (OK, leaking with its health, flat or destroyed) and trunk space used and left. Vehicles that cannot be used at this point are shown in red
- Star a vehicle to keep it at the top and see it under the favorites tab. Favorites are saved on the player's own game client
- Right-click a card for its menu, double-click to run the first choice. A progress ring runs before the action (`Config.ActionDelay`), ESC cancels it
- Per garage options, each free, priced or hidden: spawn, refuel, repair, open the trunk, rename, spawn a vehicle parked in another garage
- Store points: press the key in the zone or store as soon as the driver enters it. Fuel, health, dirt, broken doors and windows and the state of each tyre are kept and put back on spawn
- Impound lot with three choices: pound only, pound with repair, or send the vehicle to an allowed garage. A cheaper collect price for players holding an item, and free reasons (event vehicles by default)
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
- [raven_trunk](../raven_trunk/README.md) 1.1.0 or newer is optional. Without it the trunk button is hidden and cards show no trunk space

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
| `pounds/*.lua` | `AddPound({...})`: collect price, repair price, garages it can send to, discount item, points, spawn spots |
| `stores/*.lua` | `AddStore({...})`: garage, type, zone, auto store, unowned vehicles, trunk link, exit spot |
| `config.locale.lua` | Every text shown in the game and in the UI |
| `functions/config.functions.client.lua` | Hooks: can a menu open, read fuel, set fuel after spawning, your own text UI |
| `functions/config.functions.server.lua` | Hooks: can a player use a point, prices, spawned, stored |

Garage options:

```lua
options = { spawn = true, repair = 500, refuel = 200, trunk = true, rename = true, transfer = 1000 }
-- true = free, a number = price, false or nil = hidden
```

Pound options:

```lua
price = 3000,                                   -- POUND: collect and spawn here
repair = 1000,                                  -- POUND + REPAIR: price + 1000, nil hides it
send = { price = 1500, garages = { "main" } },  -- SEND TO MAIN: price + 1500, parked in that garage (job garages only for that job)
discount = { item = "card_vip", price = 2000 }, -- lowers the collect price only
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
| `register(entity, plate)` | Tell the garage that your script spawned the real vehicle for this plate (a vehicle shop, a mechanic job that replaces the car). Without it the garage refuses to store a vehicle it spawned before but did not spawn this time |
| `isIssued(entity, plate)` | True when this entity is the vehicle the garage (or `register`) spawned for the plate |

Old export names still work: `AddVehicle(owner, plate, type, garage, model)`, `getOwner(identifier, plate)` and `GarageFlushAllNow()`. The old trunk exports `getVip` and `action` are gone; use raven_trunk's `link` and `store`.

The event `raven_garage:changed` is sent to an owner's client when their vehicles change.

## Security

- Prices come from the config on the server. The client only sends which vehicle and which button
- Every action checks the point distance, the job, ownership and the vehicle type again
- Money is checked before anything happens and refunded if the vehicle cannot spawn
- Vehicles spawn on the server. A vehicle is never in the world twice: every copy of the plate is removed before a spawn, a pound send, `setGarage` and `impound`, and a vehicle someone is driving cannot be taken from the pound
- The server keeps its own list of the vehicles it spawned. State bags are not trusted
- Storing checks that the player drives the vehicle, owns it and that the model matches the saved one. It refuses impounded vehicles, vehicles already parked, a second copy of a plate, and a copy of a vehicle the garage spawned before that was lost (wrecked, removed or gone after a restart): that one has to be collected at the pound. A vehicle that was never taken out of a garage, such as a new car from a shop, can be stored the first time. Every other copy of the plate is removed after storing. Health and dirt are read on the server
- If a player leaves while the vehicle is spawning and the spawn fails, the fee goes back to their saved account
- Renaming counts characters, so Thai names are never cut in the middle of a letter
- For the strongest protection against client-spawned copies, turn on `sv_entityLockdown` (see `server.cfg.example`) once your other scripts spawn vehicles on the server
- Actions are rate limited and logged to the core's Discord log as `Garage`

## Building the UI

Only needed when you change files in `web/`.

```
cd web
npm install
npm run build
```

`npm run build` writes to `html/`. `npm run dev` opens the UI in a browser with sample vehicles; add `?pound` to the address to see the impound lot and `?fast` to skip the progress ring.

## Credits

See [CREDITS.md](CREDITS.md).

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
