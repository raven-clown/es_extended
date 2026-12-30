<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Benchmarks</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <b>Benchmarks</b></p>

All numbers come from the tools in the repository's `tools/` folder, run on one desktop machine (Windows 11, MariaDB 12.1 with `innodb_flush_log_at_trx_commit = 1`, oxmysql-like pool of 10 connections). They are meant for comparing code paths before and after a change. A real server adds game sync, client scripts and network latency on top.

## SQL

Database seeded with 150,000 users and 225,000 owned vehicles. "Before" is the original ESX Legacy queries and schema, "after" is this core with migrations 001 to 005.

| Scenario | Before | After |
| --- | --- | --- |
| 2,000 logins at once, mean | 153.5 ms (2 queries) | 66.8 ms (1 query) |
| 2,000 logins at once, p95 | 196.8 ms | 105.6 ms |
| Logins spread over 60 s, mean | 2.03 ms | 1.25 ms |
| `WHERE job = ?` | 65.7 ms | 5.6 ms |
| `COUNT(*) WHERE job = ?` | 48.8 ms | 0.54 ms |
| Garage list per owner (225,000 vehicles) | 100.2 ms | 0.23 ms |
| Save-all of 2,000 players, per save | 2.32 ms | 2.20 ms |
| Logins during a save-all | 2.08 ms | 1.87 ms |

The new indexes add no measurable cost to saves. Saving only changed columns and wrapping each batch in a transaction were also tried and gave no gain, so they were not adopted.

Migrations: fresh, ESX Legacy and upstream schemas all migrate cleanly. A second run changes nothing. 150,000 rows migrate in about 0.3 s.

## Load test, 10,000 players

10,000 virtual players over 6.5 minutes, relogging constantly (16,902 logins, 7,282 logouts), farming, driving, shopping, banking, changing skins and outfits, dueling with deaths and respawns, and 1% cheaters across 18 cheat kinds. Save interval shortened to 2 minutes to stress saving.

| Metric | Result |
| --- | --- |
| Server tick p50 / p95 / p99 | 3.3 / 6.4 / 9.4 ms |
| Login handling p50 / p95 / p99 | 31 / 32 / 88 ms |
| Lua errors | 0 |
| Network out per player | 22 bytes/s, 10.3 messages/min |
| Periodic save of about 9,700 players | about 21 s, spread in batches |
| Forced save of 9,620 players | 3.9 s |
| Relog consistency checks | 6,902, 0 mismatches |
| Database rows compared after the run | 600, 0 different |
| Legit players flagged by anti-cheat | 0 |
| Cheaters detected | 5 of 5 for each of 18 kinds |
| Money duplication attempts | 665, all refused |

Fixes this test found, compared with the first run on the same load: login p95 2,832 ms to 32 ms, tick p99 26.9 ms to 9.4 ms, network per player 60 to 22 bytes/s, legitimate teleport flags 23 to 0.

## Load test, 2,048 players, fight-heavy, power loss

The scenario for the [power loss test](saving-and-data-safety.md#power-loss-test): 2,048 players (the FXServer slot limit), half of them fighting with 3 to 4 item uses every half second, the real 10 minute save interval, and the machine "losing power" at 360 s.

Per run: about 2.14 million item uses (about 5,900 per second), 557,000 hits, 860 deaths, 29,700 items handed between players, 2,300 logins.

| Metric | QuickSave off | QuickSave on |
| --- | --- | --- |
| Server tick p50 / p95 / p99 | 0.56 / 5.6 / 9.7 ms | 0.65 / 6.3 / 11.9 ms |
| Login handling p50 / p95 / p99 | 31 / 32 / 33 ms | 31 / 32 / 48 ms |
| Player saves per second | 0.8 | 208 |
| Save query mean / p95 | 3.8 / 15.8 ms | 14.3 / 43.4 ms |
| Network out per player | 52 bytes/s | 52 bytes/s |
| Oldest unsaved change at the cut, max | 359 s | 5.2 s |
| Money gained back after the cut | 8,095,756 | 88,631 |
| Lua errors, false anti-cheat flags | 0, 0 | 0, 0 |

Full table and explanation in [Saving and data safety](saving-and-data-safety.md#power-loss-test).

## Payload sizes

From `tools/bench/payload.lua`, msgpack bytes as FXServer sends them, 600 item catalog with Thai and English labels.

| Payload | Before | After |
| --- | --- | --- |
| Login inventory, 50 items | 3.50 KB | 0.81 KB |
| Login inventory, 100 items | 7.06 KB | 1.67 KB |
| Login inventory, 200 items | 14.33 KB | 3.46 KB |
| Item catalog per joining player | 47.29 KB (`GlobalState.Items`) | 9 bytes cached, 24.25 KB latent on a miss |
| Job state bag per set | 148 bytes | 31 bytes |
| Vault open, 200 item kinds | 11.23 KB | 3.52 KB |
| Vault move, 200 item kinds | 11.25 KB | 0.04 KB |
| Server Lua per vault move and broadcast | 833 us | 29 us |

A 300 player load test (60 s, 10% fighters) showed no change in tick times and no relog mismatches; state bag traffic went from 168 KB to 99 KB.

## Secured net events

From `tools/bench/secure_event.lua`: the real `guard.lua` and `secure.lua` with stubbed natives, 2,000 players taking turns, 400,000 calls per case, best of 5 rounds. The handler only counts. wasmoon runs Lua compiled to WebAssembly, slower than the server's own Lua, so read the cases against each other.

| Case | ns per call | Over a plain `RegisterNetEvent` |
| --- | --- | --- |
| Plain `RegisterNetEvent`, 3 small arguments | 90 | |
| Secured, default options, 3 small arguments | 792 | 702 |
| Secured, default options, 2 tables of 3 fields and a string | 1755 | 1665 |
| Secured, job requirement | 1067 | 977 |
| Secured, distance to a point | 1042 | 952 |
| Secured, requirement and distance | 1398 | 1308 |
| Refused by the rate limit (one player spamming) | 582 | 492 |

The default options make 3 native calls per call (`GetGameTimer`, `GetPlayerPed`, `GetEntityHealth`), a distance to a point one more. At 10 secured calls per second from each of 2,000 players (20,000 calls), the slowest case with small arguments comes to about 28 ms of Lua per second in wasmoon, under 3% of one core. A handler that lives in another resource is called across resources like an export, which this bench does not include. The requirement case got cheaper for every caller of `meetsRequirement`: parts of a `require` table that are left out no longer build an empty table per call.

## Player reads

From `tools/bench/player_reads.lua`: 2,000 players built with the real `CreateExtendedPlayer` (3 accounts, 25 items, 3 weapons), read from another resource. The boundary between resources is modelled by a msgpack codec written in Lua that turns functions into function references, like FXServer does. Crossings and bytes carry over to a real server. The times do not: the codec runs as Lua under wasm, which weighs serialization heavier against a table lookup than FXServer's native msgpack and leaves out the fixed cost of a real export call, so read them as a comparison between the columns only. Time per read, with crossings of the resource boundary, bytes sent both ways and function references created:

| Read | `ESX.GetPlayerFromId` | Same, with a field filter | `ESX.Player(src)` | Exports | `lib/player.lua`, filled |
| --- | --- | --- | --- | --- | --- |
| identifier | 420 us, 1 x, 4438 B, 63 fn | 6.0 us, 1 x, 78 B | 8.8 us, 2 x, 76 B | 3.8 us, 1 x, 55 B | 0.14 us |
| job name | 432 us, 1 x, 4474 B, 63 fn | 14.8 us, 1 x, 122 B | 16.8 us, 2 x, 128 B | 12.6 us, 1 x, 113 B | 0.18 us |
| cash | 451 us, 2 x, 4530 B, 63 fn | 24.1 us, 1 x, 179 B | 8.7 us, 2 x, 28 B | 3.8 us, 1 x, 12 B | 0.19 us |
| one item count | 427 us, 2 x, 4532 B, 63 fn | 157 us, 1 x, 1482 B | 16.0 us, 2 x, 87 B | 4.3 us, 1 x, 14 B | 0.22 us |
| job grade and one item count | 436 us, 2 x, 4532 B, 63 fn | 29.4 us, 2 x, 236 B, 1 fn | 28.4 us, 3 x, 208 B | 17.5 us, 2 x, 127 B | 0.41 us |

The lib column is a copy that is already filled. Its first read of a player is one `getFields` call (44 us, 489 B), 88 ms for all 2,000 players, and the copy takes about 1.4 KB per player in each resource that loads it.

Keeping it current. Right after a money, item, job or group write the core fires `esx:playerDataChanged`, which only the lib listens to; resources without the lib do not receive it:

| Change | Core: packing the event | Handling it in a resource with the lib | Next read of the changed value |
| --- | --- | --- | --- |
| money | 1.5 us, 16 B | 1.0 us | 8.7 us, 42 B |
| item | 1.7 us, 18 B | 1.3 us | 5.0 us, 14 B |
| job | 1.5 us, 11 B | 1.0 us | 12.3 us, 113 B |

The first column is what each write adds to the core whether or not anything listens. The other two are paid by each resource that loads the lib.

## Rerunning

See [tools/README.md](../../../tools/README.md). Example, from `tools/loadtest`:

```sh
node sim.js --db bench_base --players 2048 --fighters 50 --duration 360 --crash 360 --save 10 --quick 1 --label quick_on
node sim.js --db bench_base --players 2048 --fighters 50 --duration 360 --crash 360 --save 10 --quick 0 --label quick_off
```
