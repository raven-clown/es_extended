<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">nc_discordlogs</h1>
<p align="center">Sends the logs of older scripts to raven_logs.</p>
<p align="center"><a href="#move-over">Move over</a> | <a href="../../README.md">All resources</a></p>

Scripts written for nc_discordlogs keep working, and their logs go to [raven_logs](../../%5Braven%5D/raven_logs/README.md) 1.5.0 or newer. That means they are stored in SQL first and are not lost when Discord is slow or down.

## Move over

1. Remove the old `nc_discordlogs` and put this folder in your resources
2. Copy the `config` folder of the old one over this `config` folder
3. Start it after raven_logs:

   ```
   ensure raven_logs
   ensure nc_discordlogs
   ```

The webhook links are only read on the server. They now sit in files, so do not publish your filled in config folder.

## What carries over

| Old setting | What happens |
| --- | --- |
| `Config.Webhooks` | Each name gets the category `nc_<name>` with that webhook. A short code is added when a name cannot be written as one, or two names would share it |
| `Config.GeneralWebhooks` | Join, leave, death and chat use their webhook, title, text, color, screenshot and blocked zones |
| `Config.DefaultMessageData` | Name, avatar and color of the messages |
| `Config.ServerWillSendToDiscord` | Still asked. Returning false keeps the log off Discord, it is still stored |

`ShowPlayerId`, `UseQueue`, `ImageCaches`, `EventRoute` and `UseCustomDeathEvent` are not needed: raven_logs does this work itself. Set framework events in raven_logs.

## Logs from a player's game

`exports.nc_discordlogs:Discord` also works in client scripts, but a player's game cannot be trusted. Only names you list in [`compat.lua`](compat.lua) are taken, the log is always about the player who sent it, and it says so:

```lua
ClientLogs = { ["garageSpawn"] = true },
```

A name that is not listed is printed once in the server console, so you can add it.

While raven_logs is not running, up to `Hold` logs wait in memory.
