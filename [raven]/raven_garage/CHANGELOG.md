# Changelog

All notable changes to raven_garage. Versions follow [semantic versioning](https://semver.org).

## [3.6.1] - 2026-12-30

### Fixed
- Leaving the character closes the garage, the impound lot and an offer to rent, and takes the places on the map away. They stayed on the screen of the next character
- A garage that was still being read does not open any more once the player left the character
- An offer to rent is over when one of the two leaves the character. It kept the vehicle and the player waiting until its time was over

`playerLogout` in `config.events.lua` is the event of the framework for it. A file without it uses the one of raven_core.

## [3.6.0] - 2026-12-29

Works with the config, the pictures and the colors you have. Copy `second`, `search`, `no_match` and `time_left` from `config.locale.lua` when you want to change them. An older file keeps the English words.

### Added
- `UI.second` in `config.locale.lua`: a second name next to the title of the garage and of the impound lot, for a server with two languages. Empty by default
- `success` and `warning` of `Config.Look.colors` reach the glow and the tint of everything in these colors as well
- `UI.search`, `UI.no_match` and `UI.time_left` in `config.locale.lua`: three texts that were always English

### Changed
- New look: the window has two edges and light from its corners, the name of a vehicle hangs from the top of its card, the vehicle stands on a lit floor, and the menu, the rental window and the rental offer follow. Everything the page could do is still there
- A strip for a rental, a gang or an end date no longer covers the vehicle
- With a large `Config.Look.scale` the window stays inside the screen and its list scrolls
- With many gangs the row of tabs scrolls, fades out where more follow, and brings the chosen tab into sight

## [3.5.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [3.5.0] - 2026-12-26

In a config you already changed impounding works as before. To have it only on duty, copy `duty` of `Config.Impound` from `config.general.lua`, the text `off_duty` from `config.locale.lua` and the new `config.framework.server.lua`.

### Added
- `Config.Impound.duty`: only somebody on duty impounds a vehicle. A job without duty in the core always is

## [3.4.0] - 2026-12-24

A config folder from before works as it is, without vehicles of gangs. To have them, copy `config/functions/config.groups.server.lua`, `Config.Groups` from `config.general.lua`, the new texts of `config.locale.lua` and the new `config.database.lua`. Only the first one is not enough: vehicles of gangs stay off then and the console says so. Six columns are added to `owned_vehicles`, nothing in it changes.

### Added
- Vehicles a gang uses together, with raven_gangsystem 1.2.0: lent by a member or given to the gang. They have a tab in the garage window, are taken out and stored like any other, and only the person who took one out last locks it and opens its trunk (raven_keys 1.7.0 and raven_trunk 1.13.0)
- `Config.Groups`: turn it off, whether a trunk has to be empty, whether a vehicle somebody has right now can be collected at the pound, and models that can not go in
- `config/functions/config.groups.server.lua`: where the gangs come from, for another gang script
- `groups` in a garage, pound or store point: only these gangs use it
- Exports `groupPut`, `groupBack`, `groupVehicles`, `groupCount`, `groupChoices`, `groupsReady`, `groupOf` and `keyHolder`, and the server event `raven_garage:group`

### Changed
- `changeOwner` and `changePlate` refuse a vehicle that is with a gang

## [3.3.0] - 2026-12-23

### Added
- Logs say who did it, to whom and with which car, so raven_logs 1.9.0 shows them in the history of both players and on the page of the plate. In a config you already changed, copy `Config.FrameworkLog` from the new `config.framework.server.lua`

### Fixed
- A rented car that changes its owner while the renter is online belongs to the new owner at once
- The drive check looks at a car again when its plate changes

## [3.2.2] - 2026-12-23

### Changed
- A vehicle whose trunk has no limit in raven_trunk 1.11.0 shows no number for it

## [3.2.1] - 2026-12-23

### Changed
- The text of a point tells raven_notify where the point is, so it can float over it: `Config.Prompt.place = "world"` in raven_notify 1.2.0

## [3.2.0] - 2026-12-23

### Changed
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md). The start table shows the number of garages, pounds and vehicles with a time
- Errors name the plate, the player and what was being done
- Needs raven_core 3.7.0

## [3.1.0] - 2026-12-22

### Changed
- `ShowText` and `HideText` use `raven_notify` while it runs, before `esx_textui`. To get this in a config you already changed, copy the two hooks from the new `config.functions.client.lua`

### Fixed
- Plates and vehicle names have a maximum length before they are cleaned

## [3.0.0] - 2026-12-22

### Changed
- The `Config.Hooks.Price` hook gets the player table of `config.framework.server.lua` instead of xPlayer. If you changed that hook: `xPlayer.getInventoryItem("card").count` is now `player.count("card")`
- Every framework call moved into `config/functions/config.framework.*.lua`, every event name into `config.events.lua` and every query into `config.database.lua`. The table `owned_vehicles` is created when it is missing, and `Config.VehicleTable` can name another one (raven_core and raven_admin read `owned_vehicles` in their own queries, change those too)
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0
- Copy the new config files together with the code: `config.database.lua`, `config.events.lua`, `functions/config.framework.client.lua` and `functions/config.framework.server.lua`, and take the new `functions/config.functions.*.lua` too, `ShowText`, `HideText` and `Notify` are written out in it now
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are. Garage labels and the rent terms are no longer sent either, the prices still are because a hook can change them for each player

### Added
- Hooks on both sides before and after everything a garage does: spawn, store, send, repair, refuel, rename, trunk and impound. A `Will` hook returns `false` and a reason to stop it
- `EnteredPoint` and `ExitedPoint` run when a player steps into or out of a point
- Garages, pounds and store points take their own `account`, `title` (text over the point), `ped` with an animation, and pounds a `condition` a vehicle leaves in at least. Store points can cost money (`price`)
- `Config.ActionDelay` can be set per action, `Config.WarningLevel`, `Config.SpawnSafeRadius`, `Config.NoTransferFrom`, `Config.UseWhileDead` and `Config.AdminGroup`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it
- `Config.Look`: size and colours of the window
- `Config.Logs`: turn one kind of log off, or give it a colour

### Fixed
- A `Price` hook that waits no longer lets a second action start on the same vehicle meanwhile
- `newPlate` also skips a plate that is only in the vehicle table

## [2.10.0] - 2026-12-20

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.0.0. The points library for garages, pounds and store points now loads from `@raven_lib/` instead of `@raven_inventory/lib/points.lua`, and the manifest depends on raven_lib. Start raven_lib before raven_garage

## [2.9.1] - 2026-12-18

### Changed
- Credits and notes no longer name outside projects

## [2.9.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. It calls `exports.raven_core` for the shared object, plates and item guards, and depends on raven_core

## [2.8.1] - 2026-12-16

### Fixed
- Boats, jet skis, submarines, helicopters and planes no longer show a tyre box. They have no tyres, but the card listed four that were always OK because the server fills in four when a vehicle has no saved tyre data. A car with no tyre data at all also hides the box instead of showing an empty one

## [2.8.0] - 2026-12-16

### Added
- A vehicle with no picture shows a drawing of its kind instead of one small car icon: compact, sedan, SUV, coupe, muscle, classic, sports, super, motorcycle, off-road, industrial, utility, van, bicycle, boat, jet ski, submarine, helicopter, plane, bus, emergency, military, truck, train and open wheel. The client sends each vehicle's GTA class with the list; jet skis and submarines are told apart from other boats by model. When the client does not have the model, the drawing follows the vehicle's garage type (boat, plane, helicopter), so the server now sends that type with each vehicle and rental offer. The rental offer uses the same drawings

### Changed
- `html/img/vehicle.svg` is gone. Nothing loaded it any more, and the README no longer points to it

### Fixed
- Switching from All to Ready or Favorites piled the cards that were leaving onto the first slot while they faded out, so the first card flickered under them. Leaving cards now fade where they stand
- Cards could end at different heights, for example a bicycle next to a car, because two-wheelers had one row of tyres, and a row holding a six-wheel truck was taller than the rest. Every card now has the height of the tallest one, the bottom line sits at the same height, and front and rear tyres of a two-wheeler stack like the rows of a car

## [2.7.0] - 2026-12-16

### Changed
- The `newPlate(letters)` export asks es_extended's `generatePlate`, so every script on the server draws from one generator and plates look like `ABC 123`, `ABC 1234` or `ABCD 123`. It also skips plates on vehicles in the world and plates any other script was handed. `letters` takes 3 or 4 of A-Z; the old prefix with digits is no longer used. Needs es_extended 2.10.0, and returns nil with an older core

## [2.6.1] - 2026-12-16

### Fixed
- A vehicle picture whose list of paths changed never reported back as done, and a card with no path at all never did either, so the list waited for its 900 ms fallback before showing. Each card now reports once per picture list, a card with no path reports at once, and the list counts cards by plate so one card cannot count twice
- With the Ready or Favorites tab or a search active, the first open counted cards that were not shown and always waited for the fallback. It now counts the cards on screen. Reopening the same garage keeps its pictures

## [2.6.0] - 2026-12-16

### Added
- The replicated convar `raven_vehicle_images` overrides `Config.Images.path`, for example `setr raven_vehicle_images "nui://my_vehicle_images/html/"`

### Changed
- The UI moved to the dark glass look of raven_inventory and raven_admin, with tabs, steppers and dialogs on the shared motion curve
- Fonts ship inside the resource and icons are drawn locally, so the UI loads nothing from the internet. `iconify-icon` is no longer a dependency

## [2.5.1] - 2026-12-15

### Fixed
- A player es_extended's item guards block (hands up, being searched or robbed) can no longer move cash or items through the garage: giving or passing a key, any paid garage or pound action (spawn, repair, refuel, rename, retrieve, send), opening a trunk from the garage, and accepting a rental (the owner is checked too when a fee is due). Free actions still work. Refusals use the new `guarded` locale key. The check is the new `Config.Hooks.ItemGuarded` and a stopped core or an error never blocks

## [2.5.0] - 2026-12-13

### Changed
- The garage page keeps the cards of cars that did not change when an update arrives, so only changed cards render again
- Motion uses the shared tokens (`--ease: cubic-bezier(0.22, 1, 0.36, 1)`, 150, 180, 250 and 400 ms). Condition and trunk bars animate `transform` instead of `width`, and `prefers-reduced-motion` turns motion off

## [2.4.0] - 2026-12-13

### Added
- `keyOf(identifier, plate)` export: the role (owner or renter) and rental times of a vehicle an online player holds, read from memory. raven_keys uses it to decide who may lock a car

## [2.3.0] - 2026-12-13

### Added
- Vehicle history for raven_logs. Each car gets a lasting `vid` column in `owned_vehicles`, and every creation, change of owner, rental (with its terms), plate, model or name change, impound, release, pound send, take-out, store, refused store, expiry change, expiry and removal is handed to raven_logs once a second. Records wait in memory while raven_logs is not running (`Config.History`)
- Garage, rental and key logs name the player who did it, so the Logs view links them to that player. Rental offers that were sent, declined or not answered are logged too
- `vehicleContext` export so shops and gacha boxes can say where a new car came from and what it cost. `addVehicle` also takes `opts.reason`, `opts.price` and `opts.modelName`
- Drive check (`Config.Watch`). Every 10 seconds the server looks at each driver, and a car with an owned plate that the garage did not spawn is written to the car's history and the Garage log: a copy, a different model, or a car that is parked, in the pound or expired. Nobody is kicked; the server event `raven_garage:suspect` lets other resources decide. Cars on the road when the resource starts are skipped
- `changePlate(oldPlate, newPlate)` export. It moves the trunk with raven_trunk and keeps the car's history

### Changed
- Corners in the UI are a little less round

## [2.2.2] - 2026-12-13

### Changed
- Finding a free spawn spot reads every vehicle's position once, instead of once per blocked spot. A pound collect no longer runs the search twice. With 5,000 vehicles and 3 blocked spots that is 5,000 position reads instead of 20,000.
- Plate matching trims plates inside raven_garage instead of calling into es_extended for every vehicle in the world, and skips vehicles whose plate cannot match before trimming. A world scan of 5,000 vehicles went from 2.9 ms to 0.8 ms of Lua time in the bench, before counting the calls it no longer makes.
- Despawning a plate scans the world once instead of once per copy found.
- A vehicle being removed from the world is looked up directly instead of searched for in every spawned garage vehicle.
- Indexes on `owned_vehicles.expires_at`, `owned_vehicles.rent_until` and `raven_garage_rentals.ended_at`, so loading timers at start and clearing old rental history do not scan the whole table.
- Loading players on a restart and unloading them on drop only fetch the identifier from es_extended.

## [2.2.1] - 2026-12-13

### Fixed

- Giving, renting out or expiring a vehicle now closes every trunk the old holder still had open, so they can no longer take from or lock the new owner's trunk
- An expired shell's trunk can only be emptied from the garage menu; a forged copy of the plate can no longer open it to put items in
- Police impounding a forged copy of a parked or expired vehicle no longer moves the real one to the pound
- A renter whose time ran out can no longer store or take out the car before the sweep returns it; rows loaded at login are tracked again
- Shells are rescanned every 30 minutes instead of 10, and no longer scan every vehicle in the world each time
- Garage refunds to a player who is online now go to their account in memory, not through the database (the next save used to overwrite them); a player who is leaving gets it after their last save

### Added

- `Config.Transfer.cooldown` (60 s): a vehicle cannot be given or passed on again right away
- `Config.Rent.historyDays` (90): old finished rentals are removed from the history
- Export `isShell(plate)`

## [2.2.0] - 2026-12-13

### Added

- Timed vehicles (`expires_at`): end date and time left on the card, red near the end. An expired vehicle becomes a shell in its last garage whose trunk can only be emptied, and it is removed once empty. `Config.ExpiredTrunk` can move the trunk to the personal vault or delete at once instead
- Player rentals: offer a parked vehicle to a nearby player for hours and a price, the renter accepts in a popup, money and fee are taken on accept, and the vehicle comes back to its garage at the end. Owners cannot use a rented vehicle, renters get spawn, repair, refuel, pound and send
- Rental history in `raven_garage_rentals`, shown to the owner (every rental) and the renter (their own)
- Rented cards say who the vehicle is rented to or from
- Car keys in the raven_inventory KEYS tab: give, rent out and details
- Giving a vehicle (`Config.Transfer`) with a fee, a model blacklist, and a renter handing the rest of a rental to someone else
- Per vehicle locks for giving and renting (`locks` column, `setLocks` and `getLocks` exports)
- Exports `expiryOf`, `setExpiry`, `isLocked`, `endRental`, `newPlate`, and `opts` on `addVehicle`
- Admin command `/rentend`
- Server events `rentStarted`, `rentEnded`, `rentPassed`, `given`, `expired`

### Changed

- `changeOwner` refuses timed and rented vehicles
- `removeVehicle` also clears rentals and timers and tells both players

### Fixed

- Saving a field as empty writes NULL instead of skipping it

## [2.1.0] - 2026-12-13

### Added

- Pound with repair: collect and repair in one step for the pound's `repair` price on top
- Send to garage: pay to have an impounded vehicle parked in one of the pound's `send.garages`
- `Config.ActionDelay` progress ring before an action, ESC cancels it
- Each tyre is saved as OK, leaking (with its health), flat or destroyed, shown per wheel and put back on spawn
- Trunk space used and left on every card, read in one query for the whole list (`raven_trunk` 1.1.0 `usage` export)
- Favorites with a star, a favorites tab and a header with vehicle and ready counts
- `register` and `isIssued` exports

### Changed

- The UI is back to the original raven_garage look, four cards per row with every detail: card grid, PLATE / MODEL / NAME / GARAGE rows, red cards for vehicles that cannot be used, right-click menu, double-click for the first choice
- Pound collect no longer repairs for free; that is now the "pound + repair" choice
- The pound discount item lowers only the collect price and never raises it
- The pound only sends to garages the player's job may use
- Cards show the short garage name, as before
- Spawning another vehicle no longer drops the trunk link of a parked one

### Fixed

- A priced trunk option was never charged
- Renaming refunds when the save fails and never cuts a Thai name in the middle of a letter
- Double-clicking inside the rename box no longer spawns the vehicle
- The `impound` export works when police impound is turned off

### Security

- The server keeps its own list of the vehicles it spawned instead of trusting state bags
- Storing refuses impounded vehicles, vehicles already parked, a second copy of a plate, and a copy of a lost vehicle that has to go through the pound
- Every copy of a plate is removed before a spawn, a send, `setGarage` and `impound`, and after storing
- `setGarage` and `impound` wait for an action on the same plate to finish
- A fee is refunded to the saved account when the player left before the spawn failed

## [2.0.0] - 2026-12-13

Rewritten for this core.

### Added

- Svelte UI with search, vehicle states and per garage buttons
- Per garage options with prices: repair, refuel, trunk, rename, transfer between garages
- Store points with auto store, unowned vehicle removal, trunk link and an exit spot
- Free pound reasons and police `/impound`
- Garages for boats, aircraft and helicopters through the vehicle type
- Vehicle names
- Hooks in `config/functions/` and one config file per area
- Migration script from `raven_vehicles`

### Changed

- Vehicles live in the standard `owned_vehicles` table
- Vehicles spawn on the server through the core's OneSync helper
- Trunks moved to raven_trunk
- Markers are drawn only near a point, the client no longer runs a loop per garage

### Removed

- The `raven_vehicles` table, jQuery and the old UI
- Server-specific code: phone calls, old notification calls, the old Discord log calls, ban calls

### Security

- Prices and the VIP discount are decided on the server
- The client can no longer spawn a vehicle or choose where it goes
- Storing checks the driver, the owner and the model
- Pound retrieval checks money and a free spot before removing the old vehicle, so it cannot be duplicated
