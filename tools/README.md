<p align="center"><a href="../README.md"><img src="../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Tools</h1>
<p align="center"><a href="../README.md">All resources</a> | <a href="../CONTRIBUTING.md">Contributing</a> | <a href="../SECURITY.md">Security</a> | <a href="../docs/tests.md">Test results</a> | <a href="../ui/README.md">UI tokens</a></p>

Nothing in here is loaded by FXServer.

| Tool | What it does |
| --- | --- |
| `unit/run.js [file ...]` | Runs the Lua tests of all resources, or only these files |
| `loadtest/compile_check.js` | Loads every Lua file once |
| `arch/check.js` | Rules of the code: where the framework, the database and exports may be called |
| `arch/notes.js [resource]` | Every function in `config/functions` says what it gets and what it gives back |
| `arch/docs.js [--all]` | Links that lead nowhere, and settings, files and exports a document names that do not exist. With `--all` also exports no document names |
| `arch/self_test.js` | Puts mistakes in front of these checks and looks whether they find them |
| `release/tests.js [file] [processes]` | Runs every test and check side by side and writes [docs/tests.md](../docs/tests.md) |
| `release/versions.js [file]` | The list of versions a server compares with at its start. It is attached to every release as `versions.json` |

The rest of this page is about the measurements behind [benchmarks.md](../%5Bcore%5D/raven_core/docs/benchmarks.md).

Both tools create, fill and drop databases. Point them only at a throwaway MariaDB instance, never at the server's real database. The default target is `127.0.0.1:3399`, user `root`, no password.

## Throwaway database

```sh
mariadb-install-db --datadir=/path/to/scratch/data
mariadbd --datadir=/path/to/scratch/data --port=3399 --bind-address=127.0.0.1 --innodb-flush-log-at-trx-commit=1
```

Override the target with `DB_HOST`, `DB_PORT` and `DB_USER`.

## sqlbench

Plain SQL benchmarks of the queries the core runs, with realistic rows.

```sh
cd sqlbench
npm install
node seed.js bench_base 150000 "../../[core]/raven_core/es_extended.sql"             # 150,000 users
node seed_vehicles.js bench_base 150000                                                # 1.5 vehicles per user
node run.js bench_base baseline                                                       # writes result_baseline.json
node migrate.js t_legacy create schema_legacy.sql "../../[core]/raven_core/migrations"
```

`run.js <database> <label> [filter]` runs every scenario (logins at once and spread out, save-all, forced save, skin saves, job lookups, vehicle lookups, logins during a save) or only those whose name contains `filter`. Set `REPEAT` to repeat each scenario.

`migrate.js <database> create <schema> <migrations...>` builds a database from an old schema and applies the migrations, to check that upgrades from ESX Legacy (`schema_legacy.sql`) and upstream (`schema_upstream.sql`) apply cleanly.

## bench

`bench/payload.lua` measures the bytes of the login inventory, the item catalog, the job state bag and vault opens and moves, and the Lua time of a vault move, with no database. It loads the repository files, so running it on two checkouts gives a before and after.

```sh
cd loadtest && npm install
node ../unit/run.js ../bench/payload.lua
```

`bench/item_uses.lua` measures what items with a number of uses add to the item list: the rules that go over the network against every name, and the time and memory of the client.

```sh
cd loadtest
node ../unit/run.js ../bench/item_uses.lua
```

`bench/inventory_sync.lua` loads the real `server/modules/guard.lua` with stubbed `TriggerClientEvent`, `SetTimeout` (a manual clock in 16 ms ticks), `GetGameTimer` and `ESX.Players`, and runs four cases: 2,000 players getting one item, 2,000 players getting 20 items in one tick, 2,000 players getting one item per tick for 20 ticks, and one player getting 500 items in a loop. It prints Lua CPU for queueing and sending (average of 20 rounds, the stub's own cost included), the worst single tick, packets, packets sent at once, the most packets one flush tick sent, bytes as JSON and when the last packet left.

```sh
cd loadtest
node ../unit/run.js ../bench/inventory_sync.lua
```

`bench/secure_event.lua` loads the real `server/modules/guard.lua` and `server/modules/secure.lua` with stubbed natives and 2,000 loaded players, and times a plain `RegisterNetEvent` handler against secured events with the default options, table arguments, a job requirement, a distance to a point, both, and calls refused by the rate limit. It prints ns per call (best of 5 rounds of 400,000 calls) and how many calls reached the handler.

```sh
cd loadtest
node ../unit/run.js ../bench/secure_event.lua
```

`bench/player_reads.lua` builds 2,000 players with the real `CreateExtendedPlayer` and reads them from a second resource five ways: `ESX.GetPlayerFromId`, the same with a field filter, `ESX.Player(src)` methods, the core's read exports and `@raven_core/lib/player.lua`. The resource boundary is modelled by a msgpack codec written in Lua that turns functions into function references, so it prints Lua time per read (copies' garbage collection included), crossings, bytes and function references per read. It also prints the lib's first read and memory per player, what each write adds to the core, and what a change costs a resource that loads the lib: handling the event and the next read of the changed value. The codec runs as Lua under wasm, so the times compare the ways of reading with each other and are not server timings; crossings and bytes carry over.

```sh
cd loadtest
node ../unit/run.js ../bench/player_reads.lua
```

## loadtest

Runs the real server Lua of the core inside a Lua 5.4 VM (wasmoon) under Node, with a host layer that provides the FXServer natives, events, timers, state bags and an oxmysql compatible bridge to the database. Virtual players connect, play and leave in a loop.

```sh
cd loadtest
npm install
node compile_check.js                       # compiles every server, shared, config and lib file of the core, and every Lua file of the other resources
node sim.js --db bench_base --players 2048 --fighters 50 --duration 360 --save 10 --label run1
```

| Option | Default | Meaning |
| --- | --- | --- |
| `--players` | 200 | Virtual players |
| `--duration` | 60 | Seconds of play |
| `--ramp` | 20 | Seconds over which players join |
| `--session` | 300 | Average seconds before a player relogs |
| `--save` | 2 | `Config.SaveInterval` override, minutes |
| `--cheaters` | 1 | Percent of players running one of 21 cheat kinds |
| `--fighters` | 0 | Percent of players in fights that use 3 to 4 items every 0.5 s |
| `--fresh` | 2 | Percent of brand new characters |
| `--quick` | config | `1` or `0` overrides `Config.Database.QuickSave.Enabled` |
| `--crash` | 0 | Seconds after which the machine "loses power": every query after that point is dropped, then memory is compared with the database |
| `--sample` | 0 | `1` turns on the Lua line sampler |
| `--label` | run | Report name, written to `report_<label>.json` |

The report holds tick timings, per-file Lua CPU, SQL timings per query shape, network bytes per event, state bag traffic, anti-cheat detections and false positives, relog consistency checks, a database comparison of saved rows, and with `--crash` the data lost at the cut.

What it does not cover: client scripts, the game's own sync, network latency, and the real oxmysql and FXServer scheduler. Results show the relative cost of core code paths, not exact production numbers.

## Finding the core

Every tool finds the core by its resource name, `raven_core` or `es_extended`, and only accepts a folder that has `core.lua`, `locale.lua` and `shared/`. A thin `es_extended` resource that only forwards to the core is skipped. `ESX_ROOT` still overrides the folder for the load test and the compile check, and with it set the compile check treats any folder with `locale.lua` and `shared/` as a core, as before. Unit tests may load core files as `es_extended/...` or `raven_core/...`; a path that exists in the forwarder itself loads the forwarder's file.

## arch

Checks that resources keep framework and database code in their config files. No database and no `npm install` needed.

```sh
node arch/check.js            # layer rules, fails on new violations and on stale allowlist entries
node arch/check.js --write    # drop allowlist entries that are clean now, never adds new ones
node arch/check.js --init     # build allowlist.json from scratch, only when the check is first added
node arch/compat.js           # how many names in compat-names.json any resource answers (--all adds documented ones)
node arch/self_test.js        # tests for the two checks
```

Rules for every resource except the core:

| Folder | May not use |
| --- | --- |
| `server/`, `client/`, `lib/` | `ESX`, `xPlayer`, `MySQL`, `exports.oxmysql`, `exports.es_extended`, `exports.raven_core`, the `esx:getSharedObject` event |
| `shared/domain/` | the above, any `exports`, `Citizen.*`, and any native (a capitalised global call that the file does not define as a function, local, global or parameter) |

`config/` (including `config/functions/`) and `bridge/` are where those calls belong. `tests`, `web` and `html` folders are not checked. Comments are skipped the way Lua reads them, and in `shared/domain/` text inside strings is skipped too.

`allowlist.json` lists the files that broke the rules when the check was added. A resource leaves the list file by file as it is converted. An entry whose file is now clean makes the check fail, and `--write` only removes entries, so the list only shrinks. The list works per file: a listed file can still gain new hits, so keep converted code out of listed files. Entries for the core or its forwarder are an error, since those are never checked.

`compat-names.json` lists export and event names that other scripts call and that raven resources are meant to answer. `use: "called"` means a script really calls it, `"documented"` means it is only documented. `compat.js --list` prints the ones nobody answers yet and `--strict` fails on them. An export counts as answered when a resource registers it with `alias("<resource>", "<export>", fn)` or an `AddEventHandler` on the `__cfx_export_<resource>_<export>` event. An event with `direction: "handle"` needs a handler function, one with `"fire"` needs a trigger. The check reads every resource together and does not look at `side`, so it says a name is answered somewhere, not on which side. `provide` in a manifest does not answer exports.
