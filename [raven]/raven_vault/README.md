<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_vault</h1>
<p align="center">Personal, family, job and gang vaults with rights, upgrades and history.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/inventory-vaults.webp" width="860" alt="Two vaults next to the bag"></p>
<p align="center"><sub>Two vaults next to the bag. The names and numbers are samples.</sub></p>

Personal, family, gang and job vaults for raven_core. They open inside [raven_inventory](../raven_inventory/README.md), next to the player's own items.

## Features

- Personal vaults (one per player) and shared vaults (one per job or group), any number of each
- Vaults players create themselves for a price, one, several or as many as they like
- Family vaults: the owner picks who gets in and what each may do: only put in, only take out, only use it at crafting tables, or any mix
- Gang vaults, one or several for each gang of [raven_gangsystem](../raven_gangsystem/README.md) or of your own script
- Upgrades with more room, names, and a history of who took what and when
- Places that open one kind of vault or several, two vaults next to each other
- Every one of these is a setting per vault. Leave them out and a vault is the plain one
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
- [raven_lib](../../[core]/raven_lib/README.md) 1.10.0 or newer (the storage and points libraries)
- [raven_inventory](../raven_inventory/README.md) 1.15.0 or newer
- oxmysql

## Install

1. Copy `raven_vault` into your resources.
2. Add it to `server.cfg` after raven_lib and raven_inventory:

   ```
   ensure raven_lib
   ensure raven_inventory
   ensure raven_vault
   ```

The tables are created on start. `sql/raven_vault.sql` has the same statements if you prefer to run them yourself. `raven_vault` holds what is in the vaults, `raven_vault_owned` their owners, names and levels, `raven_vault_members` who was let in, `raven_vault_history` who moved what.

### Updating from 2.10

Your vaults, their ids and what is in them stay as they are, and a config you changed keeps working. To get the new options, copy these files or the new parts of them:

| File | Without the new one |
| --- | --- |
| `config.database.lua` | No created vaults, members, names, levels and history. The console says so |
| `functions/config.inventory.client.lua` | One vault at a time, no list, and `Config.Points` stays empty |
| `functions/config.framework.server.lua` | Vaults with a price cannot be paid. The console says so |
| `config.locale.lua` | The old two messages for a full vault and a full bag, and the new texts in English |

### Moving from the old raven_vault

`sql/migrate_from_raven_vaults.sql` copies `raven_vaults_owner` and `raven_vaults_inventory` into the new table. Personal vaults become `player:<identifier>`. The old shared ids `raven`, `nox`, `moor` and `admin` become `society:police`, `society:council`, `society:ambulance` and `society:admin`. Edit the mapping at the top of the file if yours differ. The old tables are not changed.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Key, capacity mode, what vaults can do at all (`Features`), two vaults at once (`Two`), moving everything (`MoveAll`), names, invitations (`Invite`), the most shared vaults in one list (`SharedListed`), distance for letting someone in, history, save interval, admin command and group, messages (`Notify`), logs (`LogName`, `Logs`) |
| `config.vaults.lua` | Every vault: who can open it, cost, opening time, rules, capacity, slots, creating, sharing, upgrades, locations, marker, title, blip, prop, ped. `Config.Points`: places that open several kinds |
| `config.locale.lua` | Every text shown in the game |
| `config.database.lua` | Every query of this resource |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.server.lua` | How the player is read from the framework, notifications and the admin command |
| `functions/config.framework.client.lua` | The character's job, loaded state and notifications |
| `functions/config.inventory.client.lua` | The inventory screen a vault opens in |
| `functions/config.functions.client.lua` | Hooks: messages, text UI, progress bar, stepping into and out of a point, can a vault open, opened, closed, before a move |
| `functions/config.functions.server.lua` | Hooks: last check before opening, opened, closed, before and after every move. With raven_billing the default keeps cash that open bills need out of the vaults |
| `functions/config.groups.server.lua` | Who the groups are that have a vault of their own, for `group = true` |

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

`capacity` and `slots` are limits of their own: use one, both or none. `nil` or `0` is no limit.

### Vaults players create

```lua
family = {
    label = "Family vault",
    automatic = false,              -- nobody has one until they create it
    capacity = 1000,
    slots = 40,
    create = {
        most = 1,                   -- per player. nil for as many as they like, up to 100
        price = { { account = "money", count = 250000 }, { item = "deed", count = 1, keep = true } },
        require = { groups = { vip = true } },
    },
    share = {
        most = 15,
        rights = { "put", "take", "craft", "history", "manage" },
        default = { "put", "take", "history" },
    },
    levels = {
        { capacity = 2000, slots = 60, price = { { account = "money", count = 200000 } } },
        { capacity = 8000, slots = 0, price = { { account = "money", count = 1200000 } } },
    },
},
```

| Option | What it does |
| --- | --- |
| `automatic` | `true` (the default): every player, or the job, has one. `false`: only created ones exist |
| `create` | More of them, with `most`, `price` and `require`. For a `shared` vault the people in `manage` create them for the job |
| `share` | The owner lets others in who stand within `Config.ShareDistance`. `rights` are the ones the owner can hand out, `default` the ones a new member has |
| `perPlayer` | How many vaults of this kind one player can have, created and joined together. See [Limits](#limits) |
| `users` | How many can use one vault at the same time. See [Limits](#limits) |
| `levels` | Upgrades in order, each with its own `capacity`, `slots`, `price` and `require`. Left out or `false`: no upgrades |
| `manage` | Shared vaults: job and lowest grade that can name, upgrade, create and delete |
| `craft` | `false`: nothing in it can be used at a crafting table. Shared vaults: job and lowest grade that can. Left out it follows `take` |
| `history` | `false` keeps none. Shared vaults: job and lowest grade that can read it |
| `rename` | `false`: no names. `true`: also a vault without `create` can get one |
| `delete` | `false`: a created vault cannot be deleted by its owner |
| `group` | `true`: one for each group such as a gang. See [Vaults of a group](#vaults-of-a-group) |

`Config.Features` in `config.general.lua` turns creating, sharing, levels, names, crafting, deleting and the `users` limit off for all vaults at once. What is off has no page, button or text on the screen. Nothing is deleted: created vaults, members and names are there again when it is turned on, and players keep opening the vaults they created meanwhile.

When levels are turned off later, vaults go back to the size they start with. Nothing in them is lost: what is over the limit can be taken out, and new things go in once there is room. Upgrades players have are remembered and count again when levels are back.

A price is a list of `{ item, count }`, `{ account, count }` and `{ weapon }`. `keep = true` only has to be carried. The whole price is checked first and given back when any part of it cannot be taken.

The owner switches each right on and off per person, on the people page of the vault:

| Right | What the member can do |
| --- | --- |
| `put` | Put things in |
| `take` | Take things out |
| `craft` | Use what is in it at the tables of [raven_crafting](../raven_crafting/README.md). It works without `take`: they craft with it but cannot carry it away |
| `history` | Read who moved what |
| `manage` | Name it, upgrade it and let others in |

A new member has no `craft` until the owner turns it on, or you add it to `default`. Only the owner hands out `manage`, and nobody else gives a right they do not have. Changes are logged as `Vault share`. Items the core keeps for personal storage cannot go into a vault with `share`, so take them out before you add `share` to a vault people already use. Whoever is taken out has the vault closed at once.

An owner can delete a vault they created once it is empty. The price does not come back.

Whoever is let in is asked first and accepts with the key or command of `Config.Invite`. `share = { ask = false }` adds them at once. `Config.Hooks.Invited` shows the question, put a window of your own there if you have one.

### Vaults of a group

```lua
gang = {
    label = "Gang vault",
    group = true,
    capacity = 1000,
    slots = 40,
    levels = { { capacity = 2000, slots = 60 }, { capacity = 3000, slots = 80 } },
    rules = { items = { type = "blacklist", list = {} } },
},
```

Every group has one vault of each such kind, and several kinds are several vaults for each group. Out of the box a group is a gang of raven_gangsystem 1.5.0 or newer, where you set which gangs have which vault, who may open it, put in, take out and craft, which entry of `levels` a tier has, and how much a member may take out in a day. Without it nobody has a vault of this kind.

Everything is asked from the group again for each move and once a second while the vault is open, so somebody who leaves loses the window at once. `create`, `share`, `manage`, `rename` and a price on a level do nothing here. `users`, `craft = false`, `history = false`, `item`, `jobs`, `cost`, `bucket` and `rules` work as for any vault.

For another gang script change the five functions in `config/functions/config.groups.server.lua`:

| Hook | What it answers |
| --- | --- |
| `GroupsOf(identifier)` | The groups of a character: `{ { id = "gang:12", name, vaults = { "gang" } } }` |
| `GroupRights(group, identifier, vaultName)` | What they may do: a list of `put`, `take`, `craft` and `history`, `nil` when they may not open it |
| `GroupLevel(group, vaultName)` | Which entry of `levels` it has, `0` is the size it starts with |
| `LeftInGroup(group, identifier, vaultName, kind, name)` | How much they may still take out by hand, `false` for no limit |
| `TookFromGroup(group, identifier, vaultName, kind, name, amount)` | Runs after they took something out by hand |

### Limits

Each of these is optional. Left out or `0` means no limit.

| Option | What it limits |
| --- | --- |
| `create.most` | Vaults of this kind one player, or the job, can create |
| `share.most` | People in one vault besides the owner |
| `share.joins` | Vaults of this kind of others one player can be in |
| `perPlayer` | Vaults of this kind one player can have in all. With `1`, someone who joined the family vault of another player can neither create one nor join a third |
| `users` | Players who use one vault at the same time |

`perPlayer` and `share.joins` do nothing for shared vaults, there the jobs say who gets in. Someone who is over a limit you lowered keeps their vaults and gets no more. The exports `createVault` and `addMember` do not ask for the limits.

`users` works for every kind of vault, also for one of a job:

```lua
users = 1,
-- or
users = {
    most = 2,           -- players at once
    crafting = true,    -- a craft that takes from the vault counts, from its start to its end
    idle = 120,         -- closes the vault for a player who did nothing with it for so many seconds
},
```

A vault without a free place says "In use" in the list and does not open, and a craft with it does not start. Someone who crafts with a vault and has it open counts once. Staff who open a vault with the admin command do not count.

### Places

A location of a vault opens that vault, and with `vaults = { "family" }` those kinds as well. `Config.Points` is for places of their own:

```lua
Config.Points = {
    { label = "Family vaults", vaults = { "family" }, coords = vector3(-1080.0, -250.0, 37.76), radius = 1.5 },
    { label = "Storage", vaults = { "personal", "family", "police" }, coords = vector3(0.0, 0.0, 70.0), radius = 1.5, two = true },
}
```

A player who can open exactly one vault there gets it at once. Otherwise a list shows their vaults, the ones shared with them, and what they can create. `two` says whether a second vault can stand next to the first, `nil` follows `Config.Two`.

### History

Every vault keeps who put in or took what and when, and shows it to the people who may read it, by person and by kind. What somebody used at a crafting table, and what came back from a craft that failed to start, is marked as that. Lines of a deleted vault go with it. `Config.History` sets for how many days (`0` keeps everything), how many lines load at a time, and whether staff show up in it. Lines older than that are deleted while the server runs.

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
| `openVault(playerId, vaultName, id)` | Open a vault for a player without standing at a location (job and item checks still apply). `id` is one they created or are a member of, `nil` the one they have without creating it |
| `closeVault(playerId)` | Close it |
| `getStorageId(playerId, vaultName)` | Storage id of that player's vault |
| `usableVaults(playerId, vaultName)` | `{ { id, label }, ... }`: every vault of that name a script may use for the player right now, created and shared ones included. Job, grade, item, the `craft` right, bucket and `CanOpen` count, the distance does not. Empty for a vault with a `cost`. `label` is `nil` for the one they have without creating it |
| `canTake(playerId, vaultName)` | The same for the one vault they have without creating it: its storage id, or `nil` |
| `takeFor(playerId, vaultName, id, kind, name, amount, logged)` | Takes `items` or `accounts` for a player who does not have the vault open. `id` is what `usableVaults` or `canTake` returned. The rules, `WillMove`, `OnMove` count like by hand. The log is `Vault script take`. `logged = true` leaves it out, for a script that writes a log of its own. `true` when all of it is out |
| `holdVault(playerId, vaultName, id)` | The player uses this vault from now on, for the `users` limit. `false` when there is no free place or they may not use it. Ends with `releaseVault`, when the player leaves or when your script stops |
| `releaseVault(playerId, id)` | The end of `holdVault` |
| `returnFor(playerId, vaultName, id, kind, name, amount, logged)` | Puts back what `takeFor` took, also into a full vault and for a player who left. `false` when the vault was deleted meanwhile |
| `personalId(identifier, vaultName)` | Storage id of a personal vault from an identifier. `nil` for a kind nobody has without creating it |
| `personalIds(identifier)` | Storage ids of every vault that belongs to a player, created ones included. `nil` when it could not be read |
| `createVault(vaultName, identifier, name)` | A new vault, free and without conditions. Returns its storage id |
| `vaultInfo(storageId)` | `{ id, vault, owner, name, level, created, capacity, slots, members }`, `nil` for a vault without any of it |
| `vaultsOf(identifier, vaultName)` | The same for every vault a player owns or is a member of, of one kind or of all |
| `setLevel(storageId, level)` | Sets the upgrade, `0` is the start |
| `addMember(storageId, identifier, name, rights)` | Lets someone in. `rights` is a sum of 1 put, 2 take, 4 history, 8 manage and 16 craft |
| `removeMember(storageId, identifier)` | Takes them out and closes it for them |
| `getHistory(storageId, before, identifier)` | The newest lines first, one page, and as a second value how many lines a full page has. `before` is the `n` of the last line you have. `act` of a line is 1 put, 2 take, 3 used by a script, 4 given back by one |
| `fits(storageId, kind, name, amount, vaultName)` | True when the vault would take it (rules, slots, capacity) |
| `getVault(storageId)` | Copy of `{ items, accounts, weapons }` |
| `addItem(storageId, kind, name, amount, extra)` | Add to a vault. kind is `items`, `accounts` or `weapon` (`extra` = `{ ammo, tint, components }`) |
| `removeItem(storageId, kind, name, amount)` | Remove from a vault. Returns false when there is not enough |
| `purge(kind, name, dry)` | Take one item (`items`) or weapon (`weapon`) out of every vault. Returns `{ stores, total }`; with `dry` it only counts |
| `wipeVault(storageId)` | Empty a vault |
| `moveVault(oldId, newId)` | Give a vault a new id, for example after an identifier change |
| `moveOwner(oldIdentifier, newIdentifier)` | After an identifier change: the vaults a player created and the ones they are a member of go to the new identifier. Returns how many, `false` when it could not be done. Move the vault they have without creating it with `moveVault` |
| `groupKinds()` | `{ [name] = { label, icon, levels } }` of every vault with `group = true` |
| `groupVaults(group)` | `{ { key, id, empty, used, capacity, slotsUsed, slots }, ... }` of one group. `nil` when it could not be read |
| `dropGroup(group)` | For a group that is gone for good: deletes its vaults, everything in them and their history. `false` when it could not be read, then nothing is deleted |
| `flush()` | Write changed vaults now |

The server event `raven_vault:group` (group, vault name) runs when a player or a script like raven_crafting moved something in the vault of a group.

Old export names: `addInventoryFormSerial(serial, name, amount, kind)` is now `addItem(storageId, kind, name, amount)`, `GetVault` is `getVault`, `changeVault` is `moveVault`, `RemoveVaultData` is `wipeVault`. The client `actionItems` and `closevault` exports are gone: raven_inventory sends moves itself.

## Security

- The server checks the location distance, routing bucket, job, grade, item and the `CanOpen` hook before opening, and checks them again on every move and every second
- Moves are validated by the raven_lib storage library: whole amounts only, the vault's rules, capacity, slots and what the player really has
- Taking out needs the `take` grade on shared vaults and the `take` right on vaults of others, using things at a crafting table the `craft` right
- The vault of a group opens only when the script behind it answers, and without an answer about the limit nothing goes out
- Rights are read again on every move, also after a hook that waited
- Without a database answer nothing opens, nothing is paid and nobody is let in
- Actions are rate limited and logged to the core's Discord log as `Vault`

## Credits

See [CREDITS.md](CREDITS.md).

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
