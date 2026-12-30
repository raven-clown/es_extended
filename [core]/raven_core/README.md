<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_core</h1>
<p align="center">The core of the suite. Your ESX scripts keep working, and 2,000 players fit on one server.</p>
<p align="center"><a href="#highlights">Highlights</a> | <a href="#quick-start">Quick start</a> | <a href="#documentation">Documentation</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/console.webp" width="860" alt="What raven_core prints when the server starts"></p>
<p align="center"><sub>What raven_core prints when the server starts. The names and numbers are samples.</sub></p>

raven_core is a FiveM roleplay framework core based on [ESX Legacy](https://github.com/esx-framework/esx_core), tuned for servers with 2,000 or more players on OneSync Infinity.

It stays compatible with the ESX API (`ESX.GetPlayerFromId`, `xPlayer.addInventoryItem`, `esx:playerLoaded` and the rest), so existing ESX resources keep working. On top of that it adds the systems a large server would otherwise run as separate resources, and every hot path has been measured under simulated load.

## Highlights

- **Crash-safe saving.** Money, items, weapons, job and group changes reach the database within about 5 seconds (QuickSave), not only at the periodic save. A full server crash or power loss loses seconds, not minutes. See [Saving and data safety](docs/saving-and-data-safety.md).
- **Built for player count.** One query per login, batched saves, spatial grid crowd checks, sliced anti-cheat scans, batched inventory packets and latent events for large payloads. Measured at 2,048 and 10,000 simulated players. See [Benchmarks](docs/benchmarks.md).
- **Database migrations.** The schema updates itself at start from numbered `.sql` files, tracked in `esx_migrations`. See [Installation](docs/installation.md).
- **Server-side anti-cheat.** Teleport, speed, fly, god mode, spawned weapons, explosions, particles, fires, entity spam, forged state bags, money dupes, fast melee, melee reach, task clears on other players and honeypot events, all checked on the server. A farm timing API keeps the clock for farming jobs, so fast farm cheats get nothing. Other resources secure their own net events with rate, payload, distance and job checks through `secureEvent`, and a detection can ban through raven_admin. See [Anti-cheat](docs/anticheat.md).
- **Modified game files.** Run `sv_pureLevel 1` (or `2`) with `sv_enforceGameBuild`, as in [`server.cfg.example`](../../server.cfg.example). Clients with edited hitboxes, animations or weapon meta cannot join.
- **Built-in systems.** Character skin and outfits (replaces esx_skin and skinchanger), statuses (replaces esx_status and esx_basicneeds), playtime and last login, paychecks, duty, special ranks, dimensions with portals and spawn overflow, component weapon skins, Discord logs.
- **Negative balances.** Accounts can go below zero for fines and debt, per account.

## Requirements

| Requirement | Version |
| --- | --- |
| FXServer artifact | 10188 or newer |
| OneSync | Infinity (on by default in current builds, otherwise `+set onesync on` on the command line) |
| [oxmysql](https://github.com/overextended/oxmysql) | current release |
| Database | MariaDB 10.6+ (recommended) or MySQL 8 |

## Quick start

1. Copy `[core]/raven_core` and `[compat]/es_extended` into your server's resources (keeping them inside `[core]` and `[compat]` category folders works the same) and make sure `oxmysql` starts first.
2. Start from [`server.cfg.example`](../../server.cfg.example), or add at least this to your `server.cfg`:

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

   The core resource is `raven_core`. raven_core answers `exports.es_extended:getSharedObject()` itself. Older scripts that load `@es_extended/` files or declare `dependency 'es_extended'`, including the ESX Legacy menus and notify resources, need the small `[compat]/es_extended` resource. Start it right after `raven_core` and before every other script. The database can keep its `es_extended` name.

3. Start the server. With `Config.Database.AutoMigrate = true` the tables are created on first start.
4. No items and jobs of your own yet? Import [`examples.sql`](docs/installation.md#example-items-and-jobs), or the example shops and boxes stay closed.

Full steps, upgrading from ESX Legacy and Discord webhook setup are in [Installation](docs/installation.md).

## Documentation

| Manual | Covers |
| --- | --- |
| [Installation](docs/installation.md) | Install, upgrade from ESX Legacy, migrations, convars |
| [Configuration](docs/configuration.md) | Every config file and the settings that matter most |
| [Saving and data safety](docs/saving-and-data-safety.md) | Save paths, QuickSave, crash and power loss, database durability |
| [Server API](docs/api.md) | Exports, new xPlayer functions, events |
| [Anti-cheat](docs/anticheat.md) | Checks, actions, exemptions for your own scripts |
| [Console output](docs/console.md) | What is printed in the server console, categories, switches, the start table |
| [Dimensions and spawn](docs/dimensions-and-spawn.md) | Routing buckets, portals, crowd spreading |
| [Skin and outfits](docs/skin-and-outfits.md) | Skin ownership, edit sessions, outfits, disguise checks |
| [Status, paycheck, duty and ranks](docs/status-paycheck-duty-ranks.md) | Needs, playtime, salaries, duty, VIP style ranks |
| [Items with a number of uses](docs/item-uses.md) | A bar for what is left, refill, repair, upgrades, how many one person may have |
| [Weapon skins](docs/weapon-skins.md) | Component skins, levels, variants, upgrades, gacha pools |
| [Benchmarks](docs/benchmarks.md) | SQL and load test results, how to rerun them |
| [Network and desync](docs/network-and-desync.md) | Payload sizes, item catalog cache, recommended network settings, desync |
| [Changelog](CHANGELOG.md) | Release history |
| [Credits](CREDITS.md) | Where every part came from |
| [Security](../../SECURITY.md) | Reporting a vulnerability |

## Credits and references

This project is a derivative of [ESX Legacy](https://github.com/esx-framework/esx_core) by the ESX Framework team and keeps its license. It also folds in esx_skin, skinchanger, esx_status and esx_basicneeds.

[CREDITS.md](CREDITS.md) lists what came from where, the authors and the license.

## License

GPL-3.0, inherited from ESX Legacy. See [LICENSE](LICENSE). If you distribute a modified version you must publish its source under the same license.
