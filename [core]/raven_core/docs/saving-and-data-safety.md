<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Saving and data safety</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <b>Saving</b> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

This page explains when player data reaches the database, what a crash or power loss can still lose, and what to set on the database and the machine.

## Save paths

| Path | When | What |
| --- | --- | --- |
| QuickSave | about 5 seconds after money, items, weapons, job or group change | the full player row |
| Periodic save | every `Config.SaveInterval` minutes (10) | every online player, 25 per 50 ms |
| Logout | when a player leaves, retried up to 5 times | that player |
| Scheduled restart | 10 seconds before a txAdmin restart | every online player |
| Shutdown | txAdmin shutdown event and `onResourceStop` | every online player |
| Manual | `/saveall`, `exports.raven_core:SavePlayer(id)` | as asked |

Every path writes the same row with one prepared `UPDATE` and skips the write when nothing changed since the last save.

## QuickSave

The player functions that change money, items, weapons, job or group mark the player as changed. A worker drains that queue every 250 ms:

- A player is written once `Delay` seconds have passed since their first unsaved change. Further changes inside that window ride along in the same write, so a player using 8 items a second during a fight still costs one write per window, not eight per second.
- At most `MaxPerSecond` players are written per second. The rest wait in order, so a burst never fills the oxmysql pool and logins keep their database slots.
- A failed write puts the player back in the queue.
- Two players who gave each other something are written at the same time, whoever of them is saved first, and up to 16 when they passed things on. All of them count for `MaxPerSecond`. These are separate writes: when one fails, that player is back in the queue. Scripts that move things between players themselves call `exports.raven_core:SaveTogether(playerId, otherId)` afterwards.
- The periodic save still runs for position, health, statuses and playtime.

```lua
-- config/server/database.lua
QuickSave = {
    Enabled = true,
    Delay = 5,
    MaxPerSecond = 400,
},
```

Lower `Delay` means less to lose and more writes. Under the fight-heavy load test below, the defaults used 208 writes per second for 2,048 players, while those players used about 6,000 items per second.

For monitoring: `Core.GetPendingSaves()` returns how many players wait in the queue, `Core.GetUnsavedSince(playerId)` returns the game timer of a player's oldest unsaved change.

## Power loss test

The load test ran 2,048 players for 6 minutes with the real 10 minute save interval: half of them in fights using 3 to 4 items every half second and handing items to each other, the rest farming, driving, banking, shopping, storing items, changing clothes, dying and respawning, and relogging. At 360 seconds the "power" was cut: every query after that moment was dropped, with no shutdown save, then the database was compared with what the server held in memory.

| At the cut | QuickSave off | QuickSave on |
| --- | --- | --- |
| Oldest unsaved change, p50 | 313 s | 3.0 s |
| Oldest unsaved change, p95 | 352 s | 5.1 s |
| Oldest unsaved change, max | 359 s | 5.2 s |
| Players with any unsaved change | 1,977 of 2,048 (96.5%) | 1,199 of 2,048 (58.5%) |
| Item stacks different from memory | 10,013 | 3,416 |
| Money lost (earned but not saved) | 2,341,046 | 37,492 |
| Money gained back (spent but not saved) | 8,095,756 | 88,631 |

The share of players with a difference stays high with QuickSave on because half of them were in fights changing items every half second: at any moment most fighters have a change from the last few seconds. What matters is how much each one loses, and that dropped from up to 6 minutes of play (up to 10 minutes on a real server) to at most about 5 seconds.

Cost of QuickSave in the same run:

| | QuickSave off | QuickSave on |
| --- | --- | --- |
| Player saves | 0.8 per second | 208 per second |
| Save query mean / p95 | 3.8 / 15.8 ms | 14.3 / 43.4 ms |
| Login query p95 | 2.3 ms | 4.8 ms |
| `save.lua` CPU | under 1 s | 8.8 s over 6 minutes (2.4% of one core) |
| Server tick p99 | 9.7 ms | 11.9 ms |
| Lua errors, false anti-cheat flags | 0, 0 | 0, 0 |

"Gained" money is money the database still shows but the player had already spent or lost. After a crash that comes back to them, which is how rollbacks turn into duplication.

## What can still be lost

- **The last few seconds.** Changes newer than `Delay` (plus queue wait under heavy load) at the moment of the crash.
- **Trades between two players.** Each side is saved on its own schedule. A crash between the two writes can leave one side saved and the other not. For high value trades, write both sides in one transaction with `ESX.Transaction` and update the in-memory players only after it succeeds.
- **Position, health, statuses and playtime** since the last periodic save. These are not worth a write per change.
- **Data other resources keep in their own tables.** Their own save logic applies.

## Database durability

QuickSave only helps if a committed write survives the crash. These are MariaDB defaults. Check that nobody changed them for speed:

| Setting | Value | Why |
| --- | --- | --- |
| `innodb_flush_log_at_trx_commit` | `1` | Flush the redo log on every commit. `2` or `0` can lose about a second of commits on power loss |
| `innodb_doublewrite` | `ON` | Protects pages from torn writes on power loss |
| `sync_binlog` | `1` | Only if binary logging or replication is on |
| `innodb_flush_method` | `O_DIRECT` on Linux | Avoids double caching. Leave the default on Windows |

Check them with:

```sql
SHOW VARIABLES WHERE Variable_name IN ('innodb_flush_log_at_trx_commit', 'innodb_doublewrite', 'sync_binlog');
```

Use a drive with power loss protection (most data center NVMe drives) or a controller with a battery backed cache. Consumer drives may report a write as done while it still sits in a volatile cache.

## The machine

- **UPS.** Even a small one gives the few minutes needed for txAdmin to stop the server cleanly, which runs the shutdown save. Configure the UPS software to shut the machine down when the battery runs low.
- **Scheduled restarts through txAdmin** save everyone 10 seconds before the restart.
- **Backups.** Durability protects against crashes, not against bad data. Run `mysqldump --single-transaction` or `mariadb-backup` on a schedule and keep copies on another machine.

## Message queues and caches

Kafka, RabbitMQ or Redis do not make saving safer here. The data at risk is in the FXServer process. Sending it to a queue or cache is a write over the network just like writing to MariaDB, with one more system that can fail. Redis keeps data in memory by default and loses up to a second even with `appendfsync everysec`. A committed InnoDB write with the settings above already survives power loss. These tools are useful when several game servers must share state, or for streaming logs to other systems, not for crash safety of a single server.
