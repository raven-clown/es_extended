<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_expire</h1>
<p align="center">Items, weapons and vehicles that run out.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Items, weapons and vehicles that expire, for raven_core. It takes the place of `raven_rented`, and scripts that call the exports of `Undg_itemexpired` keep working.

## Features

- Timed items and weapons are bound to their owner: they cannot be given, traded, dropped or put in a trunk or shared vault. A timed item with `vault = true` may sit in the owner's personal vault, where it still expires
- The inventory shows the expiry date and time left on each card, red in the last `Config.Warn` seconds
- Two item modes:
  - `pass`: at most one, usable until it expires. Giving another one adds time
  - `stack`: many copies, each use consumes one, every batch expires on its own date
- Box items give items, weapons and vehicles, timed or not, in one use
- Timed vehicles are handled by raven_garage. An expired vehicle stays in its last garage as a shell: it cannot be taken out, but its trunk can still be emptied, and it is deleted once the trunk is empty. `Config.ExpiredTrunk` in raven_garage picks another mode (`vault` moves what fits to the personal vault, `delete` removes it at once)
- Online players are checked every `Config.Sweep` ms, offline players when they join

## Requirements

- raven_core 3.7.0 or newer, for item rules, the `esx:ready` event and the item limit
- oxmysql
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer
- [raven_inventory](../raven_inventory/README.md) 1.3.0, [raven_vault](../raven_vault/README.md) 2.1.0, [raven_trunk](../raven_trunk/README.md) 1.2.0 and [raven_garage](../raven_garage/README.md) 2.2.0 for the parts that touch them

## Install

1. Stop `raven_rented` and any other script that lets items expire.
2. Run `raven_garage/sql/migrate_from_raven_vehicles.sql` if you have not already, then `sql/migrate_from_undg_and_rented.sql`. Both can run more than once.
3. Add it to `server.cfg` after the resources above:

   ```
   ensure raven_lib
   ensure raven_garage
   ensure raven_expire
   ```

The `raven_expire` table is created on start if it is missing.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Warning window, sweep interval, admin commands and group, default garage, messages (`Notify`), logs (`LogName`, `Logs`) |
| `config.items.lua` | Which items and weapons expire, their mode and vault rule |
| `config.boxes.lua` | Box items and what they give |
| `config.locale.lua` | Messages |
| `config.database.lua` | Every query of this resource |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.*.lua` | How the player, items, money, messages and logs are reached in the framework |
| `functions/config.functions.client.lua` | Hooks: messages |
| `functions/config.functions.server.lua` | Hooks: before a box opens, box opened, something expired |

A name listed in `config.items.lua` is bound everywhere, so use names that exist only for this purpose.

Admin commands:

- `expiregive <id> <item|weapon> <name> <count> <time>`, time like `30m`, `3h`, `7d`
- `expirelist <id>`

## Your own notifications

Every message goes through `Config.Hooks.Notify` in `config/functions/config.functions.client.lua`. Put your own script there, nothing else has to change:

```lua
Config.Hooks.Notify = function(text, kind, code)
    exports.my_notify:Show(text, kind)
end
```

`code` is the key of the text in `config.locale.lua`. `Config.Notify` sets how long a message shows, or hides one. The server sends only the number of a text, the client reads it from its own `config.locale.lua`.

## Exports

Server:

| Export | Use |
| --- | --- |
| `give(playerId, name, count, time, force)` | Give a timed item. `force = true` skips the carry check and the item limit, for staff tools |
| `giveWeapon(playerId, name, ammo, time)` | Give a timed weapon |
| `giveVehicle(playerId, model, type, time, garage)` | Give a timed vehicle |
| `list(identifier)` | Everything a player holds that expires |
| `remove(identifier, kind, name)` | Remove an entry |
| `sweep(playerId)` | Check a player now |

`time` is seconds or `{ "min" | "hour" | "day", n }`.

Kept for old resources: `updateCachePlayer(playerId)` and `setChangeOwnerVehicle(plate, from, to)`. The second refuses vehicles that expire or are rented out.

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
