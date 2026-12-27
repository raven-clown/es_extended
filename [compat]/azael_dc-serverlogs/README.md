<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">azael_dc-serverlogs</h1>
<p align="center">Sends the logs of older scripts to raven_logs.</p>
<p align="center"><a href="#move-over">Move over</a> | <a href="../../README.md">All resources</a></p>

Scripts written for azael_dc-serverlogs keep working, and their logs go to [raven_logs](../../%5Braven%5D/raven_logs/README.md) 1.5.0 or newer. That means they are stored in SQL first and are not lost when Discord is slow or down.

`exports['azael_dc-serverlogs']:insertData` and the server events `azael_discordlogs:sendToDiscord`, `azael_dc-serverlogs:sendToDiscord` and `azael_dc-serverlogs:insertData` work as before.

## Move over

1. Remove the old `azael_dc-serverlogs` and put this folder in your resources
2. Copy `shared.config.lua` and `server.config.lua` of the old one over this `config` folder
3. Start it after raven_logs:

   ```
   ensure raven_logs
   ensure azael_dc-serverlogs
   ```

The webhook links are only read on the server. They now sit in files, so do not publish your filled in config folder.

## What carries over

| Old setting | What happens |
| --- | --- |
| `Discord.Webhooks` | Each event gets the category `az_<event>` with that webhook. A short code is added when a name cannot be written as one, or two names would share it |
| `Login`, `Logout`, `Chat`, `Dead` | Used for the raven_logs join, leave, chat and death logs |
| `Discord.Avatar.URL` | Avatar of the messages |
| `General.Color` | The color numbers your scripts send, also as chat codes such as `^2` |
| `General.Screenshot` | Which events take a picture. Pictures are taken and kept by raven_logs, the old upload links are not used |
| `General.EventHandler` | The server event names listed there, and whether they are on |

Not carried over: the custom API mode (`Type = 'CUSTOM'`), the chat word filter, role mentions and `CONFIG.Bridge`. For scripts that call nc_discordlogs through the bridge, use [`[compat]/nc_discordlogs`](../nc_discordlogs/README.md).

## Logs from a player's game

`exports['azael_dc-serverlogs']:insertData` also works in client scripts, but a player's game cannot be trusted. Only events you list in [`compat.lua`](compat.lua) are taken, the log is always about the player who sent it, and it says so:

```lua
ClientLogs = { ["Fishing"] = true },
```

An event that is not listed is printed once in the server console, so you can add it. The old server event names are not accepted from a player's game.

While raven_logs is not running, up to `Hold` logs wait in memory.
