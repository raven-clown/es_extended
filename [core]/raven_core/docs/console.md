<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Console output</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <b>Console</b> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

What raven_core and the raven resources print in the server console. One file sets it for all of them: `config/console.lua` of raven_core.

<p align="center"><img src="../../../docs/media/ui/console.webp" width="860" alt="The start of a server in the console"></p>

A line has a clock, a category, the part of the resource it is about, and the text. The server puts the resource in front of it:

```
[   script:raven_core] 05:41:18 JOIN  load       Somchai (id 41) is in, ready in 6 ms, 5 ms of it the database, 34 online
[   script:raven_core] 05:41:25 CHEAT guard      Player10 (id 10) was caught, health: 600
[   script:raven_core] 05:41:49 SAVE  saveall    40 players saved in 84 ms
```

## Categories

Most important first. All but `info` are on.

| Category | What it is |
| --- | --- |
| `cheat` | A player was caught by the protection, and what was done |
| `error` | Something failed: what, for whom and why |
| `warning` | Something is not right but it goes on: a wrong setting, a slow database, a retry |
| `start` | What each resource loaded when the server started, how much and how long it took |
| `join` | Players who came in or left, with the time their character took to load or save |
| `save` | Players saved together, with the time it took |
| `staff` | What staff did with a command or the admin panel |
| `info` | Small things that are only useful while you look for a problem |

## The start of the server

When the last resource is ready, a small mark shows the release of the suite, how many resources came up and in what time, and whether something has an update. A table with one line for each script follows: its version, how that compares with the newest one, how long it took, what it loaded, and its warnings and errors.

| Beside the version | |
| --- | --- |
| `latest` | This is the newest one |
| `1.8.0 is out` | There is a newer one, at the address above the table |
| `newer` | Yours is ahead of the last release, for example a copy of the repository |
| nothing | Not known. The answer did not come, or the script does not belong to the suite |

raven_core asks one time for a list of version numbers, for all scripts together. It sends nothing about your server, and it downloads and changes nothing. Without an answer the table comes all the same, `Wait` seconds later at most.

Five resources also run without raven_core: raven_logs, raven_weather, raven_notify, raven_playersname and raven_minigames. There each of them prints the mark and its own line, and one of them asks for the versions of all. `Config.StartReport` in their config turns the mark or the question off.

## Switches

`Show` takes a category, a resource, one part of a resource, or one category of a resource. The more exact line wins:

```lua
Show = {
    save = false,                       -- no save lines
    ["raven_logs"] = false,             -- nothing of raven_logs
    ["raven_logs:sql"] = true,          -- but its database part
    ["raven_garage:info"] = true,       -- the small things, only of raven_garage
},
```

`Only = { "raven_garage", "raven_logs:discord" }` prints only these, and cheats.

Cheats are never hidden by switching off a resource or a part. Only `cheat = false` or `["raven_core:cheat"] = false` does that.

The part of a line is the word after the category, so what to switch off can be read from the console itself.

## While the server runs

The command `console` works in the server console only and lasts until the next restart:

| Command | |
| --- | --- |
| `console` | What is on and off |
| `console versions` | Every script with its version, and asks again for the newest ones |
| `console save off` | Switch a name off, `on` to bring it back. The same names as in `Show` |
| `console only raven_garage save` | Print only these |
| `console reset` | Back to the config file |

## The rest of the config

| Setting | |
| --- | --- |
| `Clock` | Format of the clock, `false` for none |
| `Look` | The word and the color of each category |
| `Accent` | The color of names and numbers inside a line |
| `Slow` | From how many ms a time turns yellow and red. One player whose save takes longer than the second number of `save` also gives a warning |
| `Repeat` | The same kind of line is printed `Lines` times in `Seconds`, the rest is counted and told in one line. Only in the categories of `Categories`. Players whose save was lost and wrong settings always have a line each |
| `Secret` | Staff commands whose line shows only the name and not what was typed after it |
| `Start` | How long the start table waits for the last resource. `Mark = false` prints one line in place of the mark, `Name` is the name beside it, for example the one of your server |
| `Updates` | `Check = false` asks for no versions. `Url` is where the list is, `Wait` how many seconds the table waits for it at most, `Page` the address that is shown when there is an update |
| `Command` | The name of the command, `false` for none |

A setting of the wrong kind is named in one line at start and its default is used.

## In your own resource

Load the file first in `server_scripts`:

```lua
server_scripts {
    "@raven_core/console.lua",
    "server/main.lua",
}
```

```lua
Console.error("bank", "could not pay %s (id %d): %s", name, id, reason)
Console.warning("config", "the shop %s has no items", shop)
Console.loaded(#shops, "shops")
```

There is one function for each category. The first value is the part, the second a text for `string.format`. Names and numbers get the accent color, and color codes and line breaks in them are taken out. `Console.loaded(count, what)` puts the resource into the start table. `Console.each("error", part, text, ...)` prints a line that is never counted as repeated.

Do not give a part the name of a category: `["my_shop:save"]` always means the save category of my_shop.
