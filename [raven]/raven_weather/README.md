<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_weather</h1>
<p align="center">Weather, blackout and the clock in one value, also the real weather of a real place.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

Weather, blackout and the game clock for every player, kept in one `GlobalState` value. It runs on its own, with any framework or none, and replaces `raven_syns`.

## Features

- One `GlobalState.raven_weather` value holds the weather, blackout, the clock's starting point and the day and night speeds. It changes only when something really changes, so there is no broadcast every 10 seconds and no `vSync:requestSync` event anyone can fire
- Each client works out the time itself from that starting point. Day and night run at their own speed (`Config.Clock`), and the game's own clock ticks between checks, so time moves smoothly instead of jumping each sync
- A client asks the server for its time once when it starts, then measures with its own timer, so a wrong clock on the player's PC does not move the sky
- A weather change blends in over `Config.Blend` seconds, only when the weather really changes. Joining players get the current weather at once
- The weather of a real place (`Config.Real`), Los Angeles as it comes. When it rains or snows there, it does in the game, and the forecast of the next seven days goes with it. The clock of the game stays as it is
- When the weather service is away, the hours of the last forecast go on. A weather set by staff or a script stays for `Config.Real.Hold` minutes
- Automatic weather cycle on the server (`Config.Cycle`), for servers without the real weather. Each weather stays for a random time in its range, then the next one is drawn from its weights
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

3. Give staff the ACE for the commands:

   ```
   add_ace group.admin raven_weather.admin allow
   ```

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Weather types, blend time, clock start and speeds, blackout, cycle, the real place, fixed time areas, personal weather, commands, ACE, log category, how the start of a server without raven_core looks in the console (`StartReport`) |
| `config.locale.lua` | Messages |
| `functions/config.functions.client.lua` | `Config.Notify(text, kind, code)`, how a player sees a message. Put another notification script here |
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
| `getForecast()` | `{ at, now = { weather, degrees, feels, humidity, wind }, first, names, sky, degrees, rain }`, or nil without the real weather. `sky`, `degrees` and `rain` have one entry for every hour from `first` (Unix time), `sky` is a place in `names` |
| `weatherUpdate(name)` | Old name for `setWeather` |

Client:

| Export | Use |
| --- | --- |
| `pause(on)` | Stop applying weather and time, for cutscenes or interiors that set their own. Resumes with the current values |
| `getWeather()` | The server weather |

`GlobalState.raven_degrees` is how warm it is now, while the real weather is on.

## Real weather

The server asks [Open-Meteo.com](https://open-meteo.com) every ten minutes, players ask nothing. Its data is free without a key for servers that do not earn money ([terms](https://open-meteo.com/en/terms)) and licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), so say where it is from when you show it. Only the coordinates in `Config.Real` are sent. It is your choice: with `Enabled = false` the server asks nothing, the cycle or a fixed weather goes on as before and `getForecast()` is nil.

## raven_admin

When raven_weather is started, raven_admin's World tab, `setWeather`, `setTime` and `getWorld` call these exports, raven_admin stops writing `GlobalState.raven_world`, and its client stops applying weather and time. If raven_weather stops, raven_admin takes over again with its own saved values.
