<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_garage</h1>
<p align="center">Garages, an impound lot and the police impound, with the state of every vehicle on its card.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/garage.webp" width="860" alt="A garage"></p>
<p align="center"><sub>A garage. The names and numbers are samples.</sub></p>

Garages, an impound lot and police impound for raven_core, on the standard `owned_vehicles` table. The UI is Svelte, built with Vite.

## Features

- Any number of garages, pounds and store points, one file per area under `config/garages`, `config/pounds` and `config/stores`
- Four cards in a row. Each card shows the picture, plate, model, name, garage, fuel, engine, body, every tyre (OK, leaking with its health, flat or destroyed) and trunk space used and left. Vehicles that cannot be used at this point are shown in red
- Star a vehicle to keep it at the top and see it under the favorites tab. Favorites are saved on the player's own game client
- Right-click a card for its menu, double-click to run the first choice. A progress ring runs before the action (`Config.ActionDelay`), ESC cancels it
- Per garage options, each free, priced or hidden: spawn, refuel, repair, open the trunk, rename, spawn a vehicle parked in another garage
- Store points: press the key in the zone or store as soon as the driver enters it. Fuel, health, dirt, broken doors and windows and the state of each tyre are kept and put back on spawn
- Impound lot with three choices: pound only, pound with repair, or send the vehicle to an allowed garage. A cheaper collect price for players holding an item, and free reasons (event vehicles by default)
- Police `/impound` for the vehicle in front of the officer, on duty only (`Config.Impound.duty`). raven_police has it in its menu
- Garages limited to jobs and grades, per vehicle type (car, boat, aircraft, heli)
- Vehicles spawn on the server through OneSync, with the first free spot and a few seconds of ghost mode
- Owners are kept in memory while they are online, so opening a garage does not query the database
- Players can name their vehicles
- Timed vehicles: the card shows the end date and time left, red near the end. When the time runs out the vehicle stays where it was parked as a shell that cannot be taken out; its trunk can still be emptied and the vehicle is removed when it is empty (`Config.ExpiredTrunk`)
- Player rentals: an owner rents a parked vehicle to a nearby player for a number of hours and a price. The renter can use it like their own, the owner cannot touch it until it comes back, and it returns to its garage when the time is up. The renter can hand the rest of the time to someone else (`Config.Transfer.passRental`)
- Rental history per vehicle: who rented it, for how long, at what price and how it ended. The owner sees every rental, a renter sees their own and the owner's name
- Car keys in the raven_inventory KEYS tab: give a vehicle away, rent it out and see its details without going to a garage
- Vehicles a gang uses together, with [raven_gangsystem](../raven_gangsystem/README.md) or a gang script of your own: lent by a member or given to the gang, on a tab of their own in the same window. Who took one out last is the only one who locks it and opens its trunk
- Garages, pounds and store points for some gangs only
- Block renting or giving by model (`Config.Rent.blacklist`, `Config.Transfer.blacklist`) or for one vehicle (`setLocks`)
- Vehicle history: every car gets a lasting id (`vid`) and each change is handed to raven_logs: created (with the shop or gacha that made it and the price), given, rented (hours, end time, owner fee, return garage), rental ended or passed on, plate, model and name changes, impounded, released, sent from the pound, taken out and stored (garage, fuel, engine, body, position), a store refused for a different model or a copy, a spawn that came out as a different model, expiry changed, expired (with the trunk moved to the vault or lost), failed the drive check, and removed. A car that existed before the history began is recorded as found the first time it changes

## Requirements

- raven_core 3.7.0 or newer, on OneSync
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer (the shared points library)
- [raven_inventory](../raven_inventory/README.md) 1.11.0 or newer (the KEYS tab and the open inventory check)
- oxmysql
- [raven_notify](../raven_notify/README.md) or esx_textui for the prompts, or your own text UI in the client hooks
- [raven_trunk](../raven_trunk/README.md) 1.1.0 or newer is optional. Without it the trunk button is hidden and cards show no trunk space
- Vehicles of a gang are optional: they need raven_gangsystem 1.2.0, raven_trunk 1.13.0 and raven_keys 1.7.0

## Install

1. Copy `raven_garage` into your resources.
2. Add it to `server.cfg` after raven_lib, raven_inventory and raven_trunk:

   ```
   ensure raven_lib
   ensure raven_inventory
   ensure raven_trunk
   ensure raven_garage
   ```

3. Put vehicle pictures in `html/img/vehicles/<display name>.png`, or point `Config.Images.path` (or the replicated convar `raven_vehicle_images`) at a folder in another resource. Pictures are not included. A vehicle with no picture shows a drawing of its kind (car classes, motorcycle, bicycle, boat, jet ski, submarine, helicopter, plane, bus, truck, train and more), picked from its GTA class.

On start the table `owned_vehicles` (`Config.VehicleTable`) is created if it is missing. The columns `name`, `expires_at`, `renter`, `rent_until`, `rent_garage`, `locks`, `vid` (with a unique index), and for the vehicles of a gang `group_id`, `group_by`, `holder`, `holder_name`, `holder_at` and `holder_last` are added if they are missing, and the `raven_garage_rentals` history table is created. Nothing else in the table changes.

### Moving from the old raven_garage

The old version kept vehicles in its own `raven_vehicles` table. `sql/migrate_from_raven_vehicles.sql` copies them into `owned_vehicles`: parked vehicles keep their garage, vehicles that were out go to the impound lot and event vehicles can be collected for free. Plates already in `owned_vehicles` are skipped and the old table is not changed.

Trunks moved to [raven_trunk](../raven_trunk/README.md). Capacity per model now uses spawn names instead of display names.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Key, pictures, payment account, ghost time, free pound reasons, police impound, expiry (`ExpirySweep`, `Warn`, `ExpiredTrunk`, `DefaultGarage`), rentals (`Rent`, with `historyDays` to prune old history), giving (`Transfer`, with a per-vehicle `cooldown`), vehicle history (`History`), drive check (`Watch`), vehicles of a gang (`Groups`), messages (`Notify`), size and colours (`Look`), logs (`LogName`, `Logs`) |
| `garages/*.lua` | `AddGarage({...})`: name, type, jobs, gangs, options and prices, points, spawn spots, marker, blip |
| `pounds/*.lua` | `AddPound({...})`: collect price, repair price, garages it can send to, discount item, points, spawn spots |
| `stores/*.lua` | `AddStore({...})`: garage, type, zone, auto store, unowned vehicles, trunk link, exit spot |
| `config.locale.lua` | Every text shown in the game and in the UI |
| `config.database.lua` | Every query of this resource |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.*.lua` | How the player, items, money, messages and logs are reached in the framework |
| `functions/config.functions.client.lua` | Hooks: messages, text UI, stepping into and out of a point, can a menu open, before and after every action, read and set fuel |
| `functions/config.functions.server.lua` | Hooks: can a player use a point, prices, plates, before and after spawn, store, send, service, trunk and impound, item guard |
| `functions/config.groups.server.lua` | Which script the gangs come from: who is in which gang, and who may take a vehicle out |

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

## Vehicles of a gang

A vehicle is put into a gang by the gang script, with the exports below. raven_garage shows it, hands it out and remembers who has it.

- A lent vehicle still belongs to the player who put it in. They get it back wherever it is, and at once when they leave the gang. A given one belongs to the gang (`owner` is `gang:12`)
- Members see the vehicles on a tab with the tag of the gang, take them out and store them at the same points as their own, and pay the same prices. A member without the right sees why there is no button. Who lent a vehicle can always take it out
- Who took a vehicle out last holds it. Only they lock it and open its trunk, not the leader and not the owner who lent it. Somebody else takes it out: the right moves and an open trunk closes. It ends when the vehicle is stored or goes to the pound, and when they leave the gang. It is saved, so it is still there after a restart
- A member collects a vehicle that was lost or impounded at the pound and pays for it. While the one who has it is on the server and the vehicle stands somewhere, nobody takes it from them (`Config.Groups.fetchHeld`)
- While a vehicle is with a gang it is not given away, rented out or sold, and gets no new plate. A rented vehicle can not be put in, one with an end date can only be lent
- `Config.Groups.enabled = false` turns all of it off. Lent vehicles are back with their owners then, given ones wait until it is on again. A lent one that was given away or rented out in the meantime is not in the gang any more

`groups = { "HWK", "mc" }` in a garage, pound or store point opens it for the gangs with that tag, type or id only.

With another gang script, change the four functions in `functions/config.groups.server.lua`.

## Your own notifications and text UI

Every message goes through `Config.Hooks.Notify`, and the text at a point through `ShowText` and `HideText`, in `config/functions/config.functions.client.lua`. Put your own script there, nothing else has to change:

```lua
Config.Hooks.Notify = function(text, kind, code)
    exports.my_notify:Show(text, kind)
end

Config.Hooks.ShowText = function(text, point)
    exports.my_textui:Show(text)
end

Config.Hooks.HideText = function(point)
    exports.my_textui:Hide()
end

-- runs after the text at the point is hidden
Config.Hooks.ExitedPoint = function(point)
    exports.my_textui:Show("See you again")
end
```

`code` is the key of the text in `config.locale.lua`. `Config.Notify` sets how long a message shows, or hides one. The server sends only the number of a text, the client reads it from its own `config.locale.lua`.

## Exports

Server:

| Export | Use |
| --- | --- |
| `addVehicle(owner, plate, props, type, garage, opts)` | Give a vehicle to a player. `props` can be a full property table or just a model. Without a garage the vehicle starts in the pound. `opts.expires` (unix time) makes it a timed vehicle, `opts.locks = { give = true, rent = true }` blocks giving or renting. `opts.reason`, `opts.price` and `opts.modelName` go into the vehicle history |
| `vehicleContext({ reason, price, by, event, modelName })` | Tag the next vehicle your resource creates in the same tick, so its history says where it came from. Call it right before `addVehicle`, for example `{ reason = "gacha: gold box", price = 0, by = source }` |
| `changePlate(oldPlate, newPlate)` | Change a plate. Moves the trunk with raven_trunk and keeps the history. Refused while rented out or when the new plate is taken |
| `removeVehicle(plate)` | Delete a vehicle |
| `changeOwner(plate, newOwner, expectedOwner?)` | Give a vehicle to someone else. Refused for timed and rented vehicles, while the car is busy, or when `expectedOwner` is given and no longer owns it |
| `setLocks(plate, { give, rent })`, `getLocks(plate)` | Block giving or renting one vehicle |
| `expiryOf(plate)`, `setExpiry(plate, unix)` | Read or change a vehicle's end time (nil to make it permanent) |
| `isLocked(plate)` | True while the vehicle is rented out |
| `isShell(plate)` | True while the vehicle is an expired shell waiting for its trunk to be emptied |
| `endRental(plate)` | End a rental now and send the vehicle back |
| `newPlate(letters)` | A free plate from raven_core's `generatePlate`, like `ABC 123`, `ABC 1234` or `ABCD 123`, that the garage cache does not hold either. `letters` (3 or 4 of A-Z) fixes the start. nil when none was found |
| `changeVehicleAll(oldOwner, newOwner)` | Move every vehicle from one identifier to another |
| `setProps(plate, props)` | Save new vehicle properties (after a tuning shop) |
| `setGarage(plate, garage)` | Park a vehicle in a garage |
| `impound(plate, reason)` | Send a vehicle to the pound |
| `ownerOf(plate)` | Owner identifier or nil |
| `keyOf(identifier, plate)` | `{ role, owner, renter, rentUntil, expires }` when this online player owns or rents the vehicle, or took a vehicle of their gang out last (`role` is `holder`), otherwise nil. Read from memory, no database query. raven_keys uses it |
| `getVehicle(plate)`, `getVehicles(identifier)` | Read vehicles |
| `reload(identifier)` | Reload a player's vehicles from the database |
| `register(entity, plate)` | Tell the garage that your script spawned the real vehicle for this plate (a vehicle shop, a mechanic job that replaces the car). Without it the garage refuses to store a vehicle it spawned before but did not spawn this time |
| `isIssued(entity, plate)` | True when this entity is the vehicle the garage (or `register`) spawned for the plate |

For a gang script. `group` is the id its `GroupsOf` hook gives, a refusal is `false` and a text that says why:

| Export | Use |
| --- | --- |
| `groupPut(plate, group, identifier, { give, name })` | Put a vehicle of this owner into a group. `give = true` makes it belong to the group, `name` is who did it |
| `groupBack(plate, group, to, { name, reason, patient, force })` | Take it out. A lent one goes to its owner, a given one to the identifier in `to`. `patient` waits a moment while somebody is at it, `force` also takes a given one out that is outside or in the pound |
| `groupsReady()` | True once every vehicle of a group is known. False while `Config.Groups` is off |
| `groupVehicles(group)`, `groupCount(group)` | Every vehicle with its state, garage, condition, owner and holder, or only how many |
| `groupChoices(identifier)` | The vehicles a player who is here could put in: `lend` and `give` are true or a text that says why not |
| `groupOf(plate)` | The group a vehicle is with, or nil |
| `keyHolder(plate)` | Who may lock it and open its trunk. The group itself while nobody holds it, nil for a vehicle without a group |

Old export names still work: `AddVehicle(owner, plate, type, garage, model)`, `getOwner(identifier, plate)` and `GarageFlushAllNow()`. The old trunk exports `getVip` and `action` are gone; use raven_trunk's `link` and `store`.

The event `raven_garage:changed` is sent to an owner's client when their vehicles change.

`raven_garage:group(what, info)` runs on the server for every vehicle of a gang: `what` is `put`, `back`, `out`, `in`, `pound`, `drop` (nobody holds it any more) or `gone`, `info` has `plate`, `group`, `model`, `name`, `garage`, `fuel`, `engine`, `body`, and `identifier` and `by` of who did it.

Server events for other resources: `raven_garage:rentStarted(plate, owner, renter, untilUnix)`, `raven_garage:rentEnded(plate, owner, renter)`, `raven_garage:rentPassed(plate, owner, from, to)`, `raven_garage:given(plate, from, to)`, `raven_garage:expired(plate, owner)` and `raven_garage:suspect(playerId, plate, reason, entity)`, fired by the drive check with `reason` one of `copy`, `model`, `parked`, `pound` or `shell`. Listen with `AddEventHandler`; clients cannot trigger these.

Admin command `/rentend <id>` ends every rental the player holds as a renter (`Config.Rent.endCommand`).

## Security

- Prices come from the config on the server. The client only sends which vehicle and which button
- Every action checks the point distance, the job, ownership and the vehicle type again
- Money is checked before anything happens and refunded if the vehicle cannot spawn
- Vehicles spawn on the server. A vehicle is never in the world twice: every copy of the plate is removed before a spawn, a pound send, `setGarage` and `impound`, and a vehicle someone is driving cannot be taken from the pound
- The server keeps its own list of the vehicles it spawned. State bags are not trusted
- Storing checks that the player drives the vehicle, owns it and that the model matches the saved one. It refuses impounded vehicles, vehicles already parked, a second copy of a plate, and a copy of a vehicle the garage spawned before that was lost (wrecked, removed or gone after a restart): that one has to be collected at the pound. A vehicle that was never taken out of a garage, such as a new car from a shop, can be stored the first time. Every other copy of the plate is removed after storing. Health and dirt are read on the server
- If a player leaves while the vehicle is spawning and the spawn fails, the fee goes back to their saved account
- Renaming counts characters, so Thai names are never cut in the middle of a letter
- The drive check (`Config.Watch`) looks at every driver from the server every 10 seconds with server natives, so a client cannot fake it. A car with an owned plate that the garage did not spawn is written to the car's history and the log: a copy, a different model, or a car that is parked, in the pound or expired. Nobody is kicked; other resources can act on `raven_garage:suspect`. Cars already in the world when raven_garage starts are skipped, so a restart of the resource does not flag every car on the road, and a refused store of such a car is not written to its history. The same driver, plate and reason is written once per `Cooldown`; a second driver of the same plate is always written. Scripts that spawn owned cars themselves should call `register(entity, plate)`, or their cars are reported as copies. With 2,000 players it costs about two native calls per player per sweep and at most 20 database reads per sweep for owners who are offline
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
