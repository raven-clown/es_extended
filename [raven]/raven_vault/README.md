# raven_vault

Personal and shared vaults for raven_core. The vault opens inside [raven_inventory](../raven_inventory/README.md), next to the player's own items.

## Features

- Personal vaults (one per player) and shared vaults (one per job or group), any number of each
- Who can open, from which grade, and from which grade they can take things out
- Optional item needed to open, and optional routing bucket
- Whitelist or blacklist of items, weapons and accounts per vault
- Capacity by item count or by item weight, and an optional slot limit
- Weapons keep their ammo, tint and components. Several copies of one weapon can be stored
- Everyone looking at the same vault sees changes at once
- Admin command to open any player's personal vault: admins can take anything out, and can only put in what that vault's item, weapon and account lists allow
- Markers drawn only when close, props streamed by distance, one key binding players can change

## Requirements

- This core (`raven_core` 3.7.0 or newer)
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer (the storage and points libraries)
- [raven_inventory](../raven_inventory/README.md) 1.11.0 or newer
- oxmysql

## Install

1. Copy `raven_vault` into your resources.
2. Add it to `server.cfg` after raven_lib and raven_inventory:

   ```
   ensure raven_lib
   ensure raven_inventory
   ensure raven_vault
   ```

The `raven_vault` table is created on start. `sql/raven_vault.sql` has the same statement if you prefer to run it yourself.

### Moving from the old raven_vault

`sql/migrate_from_raven_vaults.sql` copies `raven_vaults_owner` and `raven_vaults_inventory` into the new table. Personal vaults become `player:<identifier>`. The old shared ids `raven`, `nox`, `moor` and `admin` become `society:police`, `society:council`, `society:ambulance` and `society:admin`. Edit the mapping at the top of the file if yours differ. The old tables are not changed.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Key, capacity mode, save interval, admin command and group, messages (`Notify`), logs (`LogName`, `Logs`) |
| `config.vaults.lua` | Every vault: who can open it, cost, opening time, rules, capacity, locations, marker, title, blip, prop, ped |
| `config.locale.lua` | Every text shown in the game |
| `config.database.lua` | Every query of this resource |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.server.lua` | How the player is read from the framework, notifications and the admin command |
| `functions/config.framework.client.lua` | The character's job, loaded state and notifications |
| `functions/config.inventory.client.lua` | The inventory screen a vault opens in |
| `functions/config.functions.client.lua` | Hooks: messages, text UI, progress bar, stepping into and out of a point, can a vault open, opened, closed, before a move |
| `functions/config.functions.server.lua` | Hooks: last check before opening, opened, closed, before and after every move |

A vault entry:

```lua
police = {
    label = "Police armory",
    shared = true,
    id = "society:police",
    jobs = { police = 0 },          -- job -> lowest grade that can open it
    take = { police = 2 },          -- lowest grade that can take things out
    item = "vault_police",          -- or a list, any one of them works
    capacity = 500,
    mode = "count",                 -- or "weight"
    rules = {
        items = { type = "blacklist", list = {} },
        weapons = { type = "whitelist", list = { "WEAPON_STUNGUN" } },
        accounts = { type = "whitelist", list = { "black_money" } },
    },
    locations = { { coords = vector3(451.83, -973.23, 30.69), radius = 1.5, heading = 160.0 } },
    marker = { sprite = 27, size = 1.2, distance = 12.0 },
    blip = { enable = true, name = "Armory", sprite = 587, color = 3 },
    object = { model = `prop_ld_int_safe_01`, ground = true },
}
```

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

## Another framework or inventory

The resource's own code calls no framework and no inventory: those calls are in the `functions/config.framework.*` and `config.inventory.client.lua` files. Out of the box they use raven_core and raven_inventory. The storage, the key binding and the text on screen come from raven_lib, whose [adapters](../../[core]/raven_lib/README.md#adapters) are the place to change them. `fxmanifest.lua` lists what must be running under `dependencies`.

## Exports

Server:

| Export | Use |
| --- | --- |
| `openVault(playerId, vaultName)` | Open a vault for a player without standing at a location (job and item checks still apply) |
| `closeVault(playerId)` | Close it |
| `getStorageId(playerId, vaultName)` | Storage id of that player's vault |
| `canTake(playerId, vaultName)` | Storage id when the player may take from the vault right now, `nil` otherwise. Job, grade, item, `take`, bucket and `CanOpen` count, the distance does not. `nil` for a vault with a `cost` |
| `takeFor(playerId, vaultName, id, kind, name, amount, logged)` | Takes `items` or `accounts` for a player who does not have the vault open. `id` is what `canTake` returned. The rules, `WillMove`, `OnMove` count like by hand. The log is `Vault script take`. `logged = true` leaves it out, for a script that writes a log of its own. `true` when all of it is out |
| `returnFor(playerId, vaultName, id, kind, name, amount, logged)` | Puts back what `takeFor` took, also into a full vault and for a player who left |
| `personalId(identifier, vaultName)` | Storage id of a personal vault from an identifier |
| `personalIds(identifier)` | Storage ids of every personal vault a player has |
| `fits(storageId, kind, name, amount, vaultName)` | True when the vault would take it (rules, slots, capacity) |
| `getVault(storageId)` | Copy of `{ items, accounts, weapons }` |
| `addItem(storageId, kind, name, amount, extra)` | Add to a vault. kind is `items`, `accounts` or `weapon` (`extra` = `{ ammo, tint, components }`) |
| `removeItem(storageId, kind, name, amount)` | Remove from a vault. Returns false when there is not enough |
| `purge(kind, name, dry)` | Take one item (`items`) or weapon (`weapon`) out of every vault. Returns `{ stores, total }`; with `dry` it only counts |
| `wipeVault(storageId)` | Empty a vault |
| `moveVault(oldId, newId)` | Give a vault a new id, for example after an identifier change |
| `flush()` | Write changed vaults now |

Old export names: `addInventoryFormSerial(serial, name, amount, kind)` is now `addItem(storageId, kind, name, amount)`, `GetVault` is `getVault`, `changeVault` is `moveVault`, `RemoveVaultData` is `wipeVault`. The client `actionItems` and `closevault` exports are gone: raven_inventory sends moves itself.

## Security

- The server checks the location distance, routing bucket, job, grade, item and the `CanOpen` hook before opening, and checks them again on every move and every second
- Moves are validated by the raven_lib storage library: whole amounts only, the vault's rules, capacity, slots and what the player really has
- Taking out needs the `take` grade on shared vaults
- Actions are rate limited and logged to the core's Discord log as `Vault`

## Credits

See [CREDITS.md](CREDITS.md).

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
