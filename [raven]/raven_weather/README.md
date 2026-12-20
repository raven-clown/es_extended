# raven_weather

Weather, blackout and the game clock for every player, kept in one `GlobalState` value. It runs on its own, with any framework or none, and replaces `raven_syns`.

## Features

- One `GlobalState.raven_weather` value holds the weather, blackout, the clock's starting point and the day and night speeds. It changes only when something really changes, so there is no broadcast every 10 seconds and no `vSync:requestSync` event anyone can fire
- Each client works out the time itself from that starting point. Day and night run at their own speed (`Config.Clock`), and the game's own clock ticks between checks, so time moves smoothly instead of jumping each sync
- A client asks the server for its time once when it starts, then measures with its own timer, so a wrong clock on the player's PC does not move the sky
- A weather change blends in over `Config.Blend` seconds, only when the weather really changes. Joining players get the current weather at once
- Automatic weather cycle on the server (`Config.Cycle`). Each weather stays for a random time in its range, then the next one is drawn from its weights
- Weather, blackout, frozen time, cycle on or off and the running time are saved and survive a restart
- Areas that always show one time (`Config.FixedTime`), as in raven_syns
- `/myweather` lets a player pick a weather for their own screen from a short list, as in raven_syns
- Admin commands through ACE
- raven_admin's World tab drives this resource when it runs, so there is only one owner of weather and time

## Requirements

- OneSync
- [raven_logs](../raven_logs/README.md) is optional, admin commands are logged to it when it runs
- `raven_core` and `es_extended` are optional, messages show as their notifications when one of them runs

## Install

1. Stop `raven_syns`.
2. Add it to `server.cfg` before raven_admin:

   ```
   ensure raven_weather
   ensure raven_admin
   ```

3. If a script calls `exports.raven_syns:weatherUpdate` or lists `raven_syns` under `dependencies`, also put [`[compat]/raven_syns`](../../[compat]/raven_syns/README.md) in place of the old resource and `ensure raven_syns` after raven_weather.

4. Give staff the ACE for the commands:

   ```
   add_ace group.admin raven_weather.admin allow
   ```

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Weather types, blend time, clock start and speeds, blackout, cycle, fixed time areas, personal weather, commands, ACE, log category |
| `config.locale.lua` | Messages |
| `functions/config.functions.client.lua` | `Config.Notify`, how a player sees a message |
| `functions/config.functions.server.lua` | `Config.Log`, where admin changes are recorded |

`Config.Clock.DayMs` and `NightMs` are real milliseconds per game minute. The defaults (5000 by day from 06:00, 1000 by night from 18:00) match raven_syns: a day lasts 60 real minutes, a night 12.

## Commands

| Command | Use |
| --- | --- |
| `weather <type>` | Set the weather |
| `time <hour> [minute]` | Set the time |
| `freezetime [on\|off]` | Stop or run the clock, no argument toggles |
| `blackout [on\|off]` | City lights off or on |
| `weathercycle [on\|off]` | Automatic weather cycle |
| `myweather <type\|off>` | Players: a weather for your own screen |

Names are set in `Config.Commands`; an empty name turns a command off. The server console may always use them.

## Exports

Server:

| Export | Use |
| --- | --- |
| `getState()` | `{ weather, hour, minute, freeze, blackout, cycle, types }` |
| `setWeather(name)` | Set the weather, blends in on every client |
| `setTime(hour, minute)` | Set the time |
| `setFreeze(on)` | Stop or run the clock |
| `setBlackout(on)` | City lights off or on |
| `setCycle(on)` | Automatic weather cycle |
| `weatherUpdate(name)` | Old name for `setWeather`, also answered as raven_syns by the shim |

Client:

| Export | Use |
| --- | --- |
| `pause(on)` | Stop applying weather and time, for cutscenes or interiors that set their own. Resumes with the current values |
| `getWeather()` | The server weather |

## raven_admin

When raven_weather is started, raven_admin's World tab, `setWeather`, `setTime` and `getWorld` call these exports, raven_admin stops writing `GlobalState.raven_world`, and its client stops applying weather and time. If raven_weather stops, raven_admin takes over again with its own saved values.
