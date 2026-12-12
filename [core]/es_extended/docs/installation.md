# Installation

## Requirements

- FXServer artifact 10188 or newer. The core refuses connections on older artifacts.
- OneSync Infinity. Players are refused when OneSync is `off` or `legacy`.
- [oxmysql](https://github.com/overextended/oxmysql), started before `es_extended`.
- MariaDB 10.6 or newer is recommended. MySQL 8 works, the migration runner removes the MariaDB only `IF NOT EXISTS` from `ALTER TABLE` statements automatically.

## Fresh install

1. Copy the `[core]/es_extended` folder of this repository into your resources folder (a `[core]` category folder is fine). The folder name must stay `es_extended`, other resources call `exports.es_extended`.
2. Create an empty database, for example `es_extended`, with the `utf8mb4` character set.
3. Copy [`server.cfg.example`](../../../server.cfg.example) from the root of this repository to `server.cfg` and fill in every value marked `CHANGE`. It covers network, keys, 2,048 slots with OneSync, client protection, network abuse convars, oxmysql, the core's webhooks, permissions and the resource start order, with a comment on every line. The minimum is:

   ```cfg
   set onesync on
   set steam_webApiKey "..."
   set mysql_connection_string "mysql://user:password@localhost/es_extended?charset=utf8mb4"

   add_ace resource.es_extended command.add_ace allow
   add_ace resource.es_extended command.add_principal allow
   add_ace resource.es_extended command.remove_principal allow

   ensure oxmysql
   ensure es_extended
   ensure esx_notify
   ensure esx_context
   ```

   `steam_webApiKey` is needed while `Config.Identifier = 'steam'`. Do not start `esx_skin`, `skinchanger`, `esx_status`, `esx_basicneeds` or `esx_multicharacter`: the core has them built in.

4. Start the server once. The console prints one line per applied migration:

   ```
   [es_extended] database migration 001_base applied
   ```

5. Add your items to the `items` table and your jobs to `jobs` and `job_grades`, or let your job resources create them.

## Upgrading from ESX Legacy

The migrations are written to run on an existing ESX Legacy database without losing data. Columns and indexes that already exist are skipped.

1. Back up the database first:

   ```sh
   mysqldump --single-transaction --routines es_extended > backup.sql
   ```

2. Stop the server, replace the old `es_extended` folder with this one.
3. Remove `esx_skin`, `skinchanger`, `esx_status` and `esx_basicneeds` from `server.cfg` if you use the built-in skin and status systems (both are on by default). Leaving them running next to the core makes two systems fight over the same data.
4. Start the server and watch the console for migration lines and warnings. Two warnings need action:
   - `owned_vehicles has no index that starts with owner`: garage lookups read the whole table. Migration 004 adds the index on tables it creates. For an older table add it yourself: `ALTER TABLE owned_vehicles ADD INDEX idx_owned_vehicles_owner (owner);`
   - `users.ssn is NOT NULL without a default`: some identity resources create this column. New players cannot be created until it allows NULL: `ALTER TABLE users MODIFY ssn VARCHAR(20) NULL;`
5. Check `config/weapons.lua`. Saved weapons that are not listed there stay in the database but are not given to players, and the console prints one warning per missing weapon name.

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

To add your own change, create the next number, for example `006_my_table.sql`. Write each statement on its own lines ending with `;`. Lines starting with `--` are ignored.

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
- The console line `es_extended <version> initialized!` confirms the database connection.
