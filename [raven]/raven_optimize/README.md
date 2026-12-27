<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_optimize</h1>
<p align="center">Old rows out of the database, props on players without network objects.</p>
<p align="center"><a href="#install">Install</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Two things that keep a big server light:

- **Old rows** are deleted from the database on a schedule, a few at a time
- **Props on players** (a phone in the hand, a bag on the back) are shown by every client for itself, so the server has no object to sync

It has no window. Blocking objects that clients create is part of `raven_core`: `Entities` in `config/server/anticheat.lua`.

## Install

It needs `raven_core`, `raven_lib` and `oxmysql`.

```
ensure oxmysql
ensure raven_core
ensure raven_lib
ensure raven_optimize
```

## Old rows

The tables are in `config/config.clean.lua`:

```lua
Config.Clean = {
    phone_messages = {
        table = "phone_messages",
        column = "time",
        days = 7,
        try = true,
    },
}
```

| Field | What it does |
| --- | --- |
| `table` | The name of the table |
| `column` | The column that says when a row was made: a date, or seconds or milliseconds since 1970 |
| `days`, `hours` | How old a row has to be, together at least one hour |
| `where` | Another condition in SQL, for example ``"`paid` = 1"`` |
| `unit` | `"ms"` when the column is a number of milliseconds. A number is in seconds without it |
| `try` | `false` deletes. Everything else only counts |
| `enabled` | `false` leaves the entry out |
| `batch`, `pause`, `most` | Differ from `Config.CleanBatch`, `CleanPause` and `CleanMost` for this table |

Start with `try = true`, type `optimize try` in the server console and look at the number. Then set `try = false`. What is deleted is gone, so have a backup.

| Command | What it does |
| --- | --- |
| `optimize` | The tables and what the last run did |
| `optimize try [name]` | Counts, never deletes |
| `optimize run [name]` | Runs now. An entry with `try = true` still only counts |

Good to know:

- It runs at the times in `Config.CleanAt` and `Config.CleanAfterStart` minutes after the start.
- It reads the keys of some old rows, deletes these and rests. Only the rows that go are locked, players can use the table meanwhile. After a slow step it rests as long as the step took.
- A row with an empty, zero or impossible time stays: a number has to be at least the year 2001 in its unit. So does a row that was renewed while the run went on.
- An entry is refused when its table is in `Config.CleanNever`, has no primary key of one column, or when the newest number in the column does not fit the unit.
- A `DATETIME` is compared with the clock of the database. If a script writes another time zone into it, a short age in `hours` is wrong by that much, so give it a day more.
- Rows of other tables that point to a deleted row go with it if the database is set up that way (`ON DELETE CASCADE`).

## Props on players

```lua
--@ client: on the player of this client
exports.raven_optimize:attach("hand", "phone")
exports.raven_optimize:attach("hand", {
    model = "prop_tool_hammer", bone = 57005,
    pos = vector3(0.1, 0.05, 0.0), rot = vector3(80.0, 180.0, 180.0),
})
exports.raven_optimize:detach("hand")

--@ server: on any player
exports.raven_optimize:attach(playerId, "back", "backpack")
exports.raven_optimize:detach(playerId, "back")
```

The first text is a slot. The same slot again changes what is in it. Slots belong to the script that uses them, so two scripts cannot take off each other's props, and all of them go when the script stops.

`attach` returns `true`, or `false` and the reason:

| Reason | What it means |
| --- | --- |
| `off` | `Config.ShareProps` is `false` |
| `unknown` | There is no prop with this name in `Config.Props` |
| `wrong` | The model, bone, position or rotation cannot be read |
| `model` | The model is not in `Config.Models` |
| `offset` | Further from the bone than `Config.MostOffset` |
| `full` | More than `Config.MostProps` at once |
| `offline` | Only on the server: there is no such player |

Good to know:

- A prop with a name travels as one number. One without a name takes eight.
- It is sent only to players who are around the one who wears it, and shown within `Config.Distance`.
- Players see their own props at once, without waiting for the server.
- What a client asks for is checked by the server and again by every client that shows it.
- All props are gone after a restart of `raven_optimize`. A script that keeps one on for long puts it on again in `onClientResourceStart` on the client or `onServerResourceStart` on the server when the name is `raven_optimize`. `onResourceStart` comes too early for that.
- Set `sv_stateBagStrictMode true` in the `server.cfg`, as for `raven_core`. Without it a player can write their own state: only allowed props show, and the server puts it right after a second.
- The props of actions in `raven_lib` (crafting, robbing, games and bars) go through here by themselves when their model is in `Config.Models`. The others are created over the network as before.

A script that creates its own object with `CreateObject` and attaches it is not changed by this. It has to call `attach` instead.

## Your own rules

`config/functions/config.framework.server.lua` tells the anti-cheat of raven_core about props that are not allowed, as `optimize`. It is a log until `Actions` there say otherwise.

`config/functions/config.functions.server.lua`:

| Function | When it runs |
| --- | --- |
| `WillClean(name)` | Before a planned run cleans a table. `false` skips it this time |
| `OnCleaned(name, rows, ms)` | After rows were deleted |

Every query is in `config/config.database.lua`.
