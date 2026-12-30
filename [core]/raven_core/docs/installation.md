<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Installation</h1>
<p align="center"><b>Installation</b> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

## Requirements

These are the requirements for raven_core.

- FXServer artifact 10188 or newer. The core refuses connections on older artifacts.
- OneSync Infinity. Players are refused when OneSync is `off` or `legacy`.
- [oxmysql](https://github.com/overextended/oxmysql), started before `raven_core`.
- MariaDB 10.6 or newer is recommended. MySQL 8 works, the migration runner removes the MariaDB only `IF NOT EXISTS` from `ALTER TABLE` statements automatically.

## Fresh install

1. Copy the `[core]/raven_core` and `[compat]/es_extended` folders of this repository into your resources folder (`[core]` and `[compat]` category folders are fine). The core folder name must stay `raven_core`, other resources call `exports.raven_core`. raven_core answers `exports.es_extended:getSharedObject()` itself. Older scripts that load `@es_extended/` files or declare `dependency 'es_extended'`, including the ESX Legacy menus and notify resources, need the small `[compat]/es_extended` resource, so keep that folder name as `es_extended`.
2. Create an empty database, for example `es_extended`, with the `utf8mb4` character set. The database name does not have to match the resource name.
3. Copy [`server.cfg.example`](../../../server.cfg.example) from the root of this repository to `server.cfg` and fill in every value marked `CHANGE`. It covers network, keys, 2,048 slots with OneSync, client protection, network abuse convars, oxmysql, the core's webhooks, permissions and the resource start order, with a comment on every line. The minimum is:

   ```cfg
   set steam_webApiKey "..."
   set mysql_connection_string "mysql://user:password@localhost/es_extended?charset=utf8mb4"

   add_ace resource.raven_core command.add_ace allow
   add_ace resource.raven_core command.add_principal allow
   add_ace resource.raven_core command.remove_principal allow

   ensure oxmysql
   ensure raven_core
   ensure es_extended
   ensure esx_notify      # or raven_lib and raven_notify from this repository
   ensure esx_context
   ```

   Keep this order: `ensure raven_core`, then `ensure es_extended`, then every other script. The core runs `add_ace` and `add_principal` itself, so the grants must name `resource.raven_core` or group commands fail.

   `steam_webApiKey` is needed while `Config.Identifier = 'steam'`. Do not start `esx_skin`, `skinchanger`, `esx_status`, `esx_basicneeds` or `esx_multicharacter`: the core has them built in.

4. Start the server once. The console prints one line per applied migration:

   ```
   05:39:40 START database   update 001 base applied in 36 ms
   ```

   A few seconds later a table shows what every raven resource loaded, see [Console output](console.md).

5. Add your items to the `items` table and your jobs to `jobs` and `job_grades`, or let your job resources create them. To look around first, take the [example items and jobs](#example-items-and-jobs).

## Example items and jobs

A new database has no items and one job, `unemployed`. The shops, boxes, crafting tables and robberies that come with the raven scripts name items such as `food_bread` and `tool_lockpick`, so they stay closed, and the console lists what is missing. [`examples.sql`](../examples.sql) adds these items and the jobs `police`, `ambulance`, `council` and `mechanic` with their grades.

1. Start the server once, so the tables are there, and stop it.
2. Import the file into the database of the server, with HeidiSQL or on the command line:

   ```sh
   mysql --default-character-set=utf8mb4 -u user -p es_extended < examples.sql
   ```

3. Start the server again.

Nothing runs the file by itself. An item or a job you have already keeps its label and its weight, a job with grades keeps exactly those, and importing the file twice changes nothing. Every item weighs 0 or 1, change that to what fits your server.

The first word of a name says what the thing is, and the example configs keep to it:

| Word | What it is | For example |
| --- | --- | --- |
| `food_` | Eat and drink | `food_bread` |
| `med_` | Treatment | `med_bandage`, `med_kit` |
| `tool_` | Things to work with | `tool_phone`, `tool_fixkit` |
| `gear_`, `wear_`, `ammo_` | Equipment, props to wear, rounds | `gear_armor`, `wear_backpack`, `ammo_shotgun` |
| `mat_` | Material | `mat_iron`, `mat_wood` |
| `farm_`, `sea_`, `drug_` | What the jobs give | `farm_rice`, `sea_crab`, `drug_coca` |
| `card_` | For whoever has it, or used once | `card_vip` |
| `box_` | Opens, with how long it lasts at the end | `box_starter`, `box_vip_7d` |
| `coin_`, `key_`, `ticket_` | Small things | `coin_exp`, `key_gate`, `ticket_scratch` |

raven_inventory sorts the bag by this word, see `Config.PrefixCategory` in its `config/config.items.lua`. Your own names work as well, write them into the configs instead. A server that started with 1.0.0 finds its names in [Item names](item-names.md).

The file only makes the items known. Which of them do something when a player uses them is decided by the scripts: `food_bread` and `food_water` work through `config/status.lua`, and `med_bandage` has a line there that only has to be switched on. `tool_phone` opens raven_phone, `tool_fixkit` repairs a vehicle, `tool_lockpick` is for the vending machines of raven_stealjobs, and `med_kit` and `med_saline` are for the medics of raven_ambulance.

These do nothing yet when they are used, until a script or a line in raven_useitems does: `med_pain`, `med_aed`, `gear_armor` and `tool_radio` (raven_radiolist asks for a radio when `Config.Item` is set). `card_premium`, `card_premium2`, `card_booster` and `card_unlock` are given and run out, and `coin_exp` comes from the jobs, but what they are good for is up to your own scripts. These need a resource that is not part of this repository, connected in `raven_useitems/config/functions/config.functions.client.lua`: `card_unjail_*`, `wear_costume`, `gear_dive` and `med_bodybag`. The jail cards and the body bag are used up without it, so take them out of the config when you have none.

Weapons are not in the database. A few examples name some that [`config/weapons.lua`](../config/weapons.lua) does not list. A set of raven_gameshop with one of them stays closed, a shop or a crafting table leaves out that one thing, until you add them to `Config.Weapons`:

```lua
{ name = "WEAPON_KNIFE", label = "Knife", components = {} },
{ name = "WEAPON_NIGHTSTICK", label = "Nightstick", components = {} },
{ name = "WEAPON_FLASHLIGHT", label = "Flashlight", components = {} },
{ name = "WEAPON_STUNGUN", label = "Taser", components = {} },
{ name = "WEAPON_PISTOL", label = "Pistol", components = {}, ammo = { label = "Rounds", hash = `AMMO_PISTOL` } },
{ name = "WEAPON_COMBATPISTOL", label = "Combat pistol", components = {}, ammo = { label = "Rounds", hash = `AMMO_PISTOL` } },
```

`ammo_shotgun` and `ammo_revolver` fill `WEAPON_PUMPSHOTGUN` and `WEAPON_REVOLVER_RT`, which are not in that list either.

## Upgrading from ESX Legacy

The migrations are written to run on an existing ESX Legacy database without losing data. Columns and indexes that already exist are skipped.

1. Back up the database first:

   ```sh
   mysqldump --single-transaction --routines es_extended > backup.sql
   ```

2. Stop the server and delete the old `es_extended` folder. Then copy `[core]/raven_core` and `[compat]/es_extended` from this repository. Do not leave the old folder next to the compat one. Two resources named `es_extended` clash.
3. In `server.cfg`, change the three `add_ace resource.es_extended` lines to `resource.raven_core` and replace `ensure es_extended` with `ensure raven_core` followed by `ensure es_extended`. The database keeps its name.
4. Remove `esx_skin`, `skinchanger`, `esx_status` and `esx_basicneeds` from `server.cfg` if you use the built-in skin and status systems (both are on by default). Leaving them running next to the core makes two systems fight over the same data.
5. Start the server and watch the console for migration lines and warnings. Three warnings need action:
   - `table owned_vehicles has no index that starts with owner`: garage lookups read the whole table. Migration 004 adds the index on tables it creates. For an older table add it yourself: `ALTER TABLE owned_vehicles ADD INDEX idx_owned_vehicles_owner (owner);`
   - `table users has no index that starts with firstname`: searches for a name read the whole table. Migration 007 adds the index. It is left out when you already have a migration of your own with the number 7, or when the table still has the row format `COMPACT`. Then run `ALTER TABLE users ROW_FORMAT=DYNAMIC, ADD INDEX idx_users_name (firstname, lastname);` yourself.
   - `column users.ssn is NOT NULL without a default`: some identity resources create this column. New players cannot be created until it allows NULL: `ALTER TABLE users MODIFY ssn VARCHAR(20) NULL;`
6. Check `config/weapons.lua`. Saved weapons that are not listed there stay in the database but are not given to players, and the console prints one warning per missing weapon name.

## Migrations

Files live in `migrations/` and are named `NNN_name.sql`. On every start, `Core.RunMigrations()` runs before anything else touches the database:

1. Creates `esx_migrations` if needed.
2. Runs every file whose number is not recorded yet, in number order.
3. Records the number once the file succeeds. A failed file is logged and tried again on the next start.

| File | Change |
| --- | --- |
| `001_base.sql` | `items`, `jobs`, `job_grades`, `users`, `user_characters` |
| `002_identity_and_skin.sql` | identity columns, `skin`, `items.limit`, job grade skins |
| `003_user_lookups.sql` | `users(job, job_grade)` index, `created_at`, `last_seen` |
| `004_owned_vehicles.sql` | `owned_vehicles` with an `owner` index |
| `005_job_grade_unique.sql` | unique `(job_name, grade)` on `job_grades` |
| `006_name_length.sql` | `users.firstname` and `users.lastname` hold long names on older databases |
| `007_name_search.sql` | `users(firstname, lastname)` index for searches by name |

To add your own change, start at 1001, for example `1001_my_table.sql`. The numbers below belong to updates of this core, and a number that is recorded already never runs again. Write each statement on its own lines ending with `;`. Lines starting with `--` are ignored.

To run migrations by hand instead, set `Config.Database.AutoMigrate = false` in `config/server/database.lua` and run the files in order with any MariaDB client.

## Convars

Discord webhooks are never stored in files. Set them in `server.cfg`:

```cfg
set esx_webhook_default "https://discord.com/api/webhooks/..."
set esx_webhook_anticheat "https://discord.com/api/webhooks/..."
set esx_webhook_paycheck "https://discord.com/api/webhooks/..."
set esx_webhook_admin "https://discord.com/api/webhooks/..."
```

Use `set`, not `setr`. A replicated convar is sent to every client.

## Recommended database settings

See [Saving and data safety](saving-and-data-safety.md#database-durability). In short, keep `innodb_flush_log_at_trx_commit = 1` and `innodb_doublewrite = ON`, both are the MariaDB defaults.

## Checking the install

- `/saveall` (admin) saves every player right away.
- `/players` (admin) lists online players.
- The line of raven_core in the start table, with its items and jobs, confirms the database connection.
