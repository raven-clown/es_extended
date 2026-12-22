# Console output

What raven_core and the raven resources print in the server console. One file sets it for all of them: `config/console.lua` of raven_core.

A line has a clock, a category, the part of the resource it is about, and the text. The server puts the resource in front of it:

```
[   script:raven_core] 05:40:53 START summary    18 raven resources of 34 started ones, ready after 1,088 ms
[   script:raven_core] 05:40:53 START            raven_core           3.7.0        564 ms  20 items, 5 jobs, 4 weapons
[   script:raven_core] 05:40:53 START            raven_garage         3.2.0        342 ms  2 garages, 1 pounds, 0 vehicles with a time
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
| `Start` | How long the start table waits for the last resource |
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
