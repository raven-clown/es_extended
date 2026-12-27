<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_keys</h1>
<p align="center">Vehicle locks for owners, renters and everyone who got a key.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Vehicle locks. Press U near your vehicle to lock or unlock it.

## Features

- U (players can rebind it in the FiveM key bindings) locks or unlocks the nearest vehicle you hold a key for, within `Config.Distance` (8 m). The client sends the few vehicles closest to you and the server takes the first one you may use, so a crowded car park still finds your car
- Inside a vehicle the key works on that vehicle first
- Who holds a key:
  - the owner, unless the vehicle is rented out right now or with a gang
  - for a vehicle of a gang (raven_garage 3.4.0) only the person who took it out last
  - the renter, until the rental ends
  - anyone given a key with the `giveKey` export, for example a job or a rental shop
  - anyone `Config.Hooks.CanUse` allows, for example police on police cars
  - nobody, once a timed vehicle has expired
- Owners and renters come from raven_garage, read from memory, so a press costs no database query. Another garage script can be used instead, see [Other garage scripts](#other-garage-scripts)
- An owner or renter key only fits the vehicle raven_garage spawned for that plate (or one a script passed to raven_garage's `register`). A copy with the same plate, or a car whose plate text was changed on a client, does not open. Keys from `giveKey` go by plate, so give them for plates your script controls
- The server locks the vehicle. It writes the `raven_lock` state bag on the vehicle and sets the door lock itself. Clients only send a request
- Every player near the car hears the remote and sees the lights flash. The player who pressed plays the key fob animation
- One press per `Config.Cooldown` ms, checked on both sides

## Requirements

- OneSync, this core (`raven_core` 3.7.0 or newer)
- [raven_garage](../raven_garage/README.md) 2.4.0 for owner and renter keys, or any garage that fills the `owned_vehicles` table
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer

## Install

1. Stop any other script that locks vehicles.
2. Add it to `server.cfg` after raven_garage:

   ```
   ensure raven_lib
   ensure raven_garage
   ensure raven_keys
   ```

## Configuration

| File | What it sets |
| --- | --- |
| `config/config.general.lua` | Framework, key, distance, candidates per press, cooldown, range, sounds, horn, lights and animation, keeping people inside (`KeepInside`), messages (`Notify`) |
| `config/config.locale.lua` | Messages |
| `config/config.events.lua` | Framework event names |
| `config/config.extensions.lua` | Which garage owns the vehicles |
| `config/config.database.lua` | The query used with `owned_vehicles` |
| `config/functions/config.framework.server.lua` | How the player and notifications are read from the framework |
| `config/functions/config.functions.client.lua` | Hooks: messages, before and after a vehicle locks or unlocks, your own animation |
| `config/functions/config.functions.server.lua` | Hooks: `CanUse` for extra keys, `WillToggle` before and `OnToggled` after a vehicle locks or unlocks |

## Your own notifications

Every message goes through `Config.Hooks.Notify` in `config/functions/config.functions.client.lua`. Put your own script there, nothing else has to change:

```lua
Config.Hooks.Notify = function(text, kind, code)
    exports.my_notify:Show(text, kind)
end
```

`code` is the key of the text in `config.locale.lua`. `Config.Notify` sets how long a message shows, or hides one. The server sends only the number of a text, the client reads it from its own `config.locale.lua`.

## Other garage scripts

Set `Config.Extensions.garage = "owned_vehicles"` to take owners from the `owned_vehicles` table, for example with nc_garage. There are no renter keys in this mode. The row is read again before a key is given, so a sold vehicle stops opening for the old owner at once. A new owner may wait up to `Config.Extensions.garageCache` seconds. `hasKey` can query the database in this mode, so call it from a thread or an event handler.

The server cannot see which vehicle the other garage spawned. It opens a vehicle only when the model matches the saved one and the vehicle was spawned by the owner's own game or by the server, and it keeps to one vehicle per plate. If the owner reconnects, or gets a vehicle that is already out, before the key was ever used on it, it has to go back into the garage once. Spawn with `CreateVehicleServerSetter` or on the owner's client: a server side `CreateVehicle` runs on a nearby player's game and that player counts as the spawner. A copy that the server spawned with the same model and plate is only refused while the first vehicle it saw for that plate still exists. Restarting raven_keys forgets who spawned the vehicles already out, so one whose spawner has left is then treated as server spawned.

## ESX Legacy

1. Set `Config.Framework = "esx"`.
2. Set `Config.Extensions.garage = "owned_vehicles"`. raven_garage needs raven_core.
3. Change `raven_core` under `dependencies` in `fxmanifest.lua` to `es_extended`.

## Exports

Server:

| Export | Use |
| --- | --- |
| `giveKey(playerOrIdentifier, plate, seconds?)` | Give a key. Without seconds it lasts until removed or the server restarts |
| `removeKey(playerOrIdentifier, plate?)` | Take one key back, or every given key without a plate |
| `hasKey(playerOrIdentifier, plate)` | True for a given key, an owner, a renter or who took a vehicle of a gang out last |
| `setLocked(entity, locked)` | Lock or unlock a vehicle from a script, with sound and flash |
| `isLocked(entity)` | Lock state |

Client:

| Export | Use |
| --- | --- |
| `block(on)` | Turn the key off, for example while handcuffed |
| `toggle()` | Same as pressing the key |
| `togglePlate(plate)` | Lock or unlock one vehicle by plate if it is close enough. raven_inventory calls it when a key sits on a hotbar slot |

The state bag `raven_lock` on a vehicle is `{ l = locked, s = sequence }`. Other resources may read it; only the server writes it.
