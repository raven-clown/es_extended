<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_radiolist</h1>
<p align="center">Join a channel, see who is on it and who talks.</p>
<p align="center"><a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/radiolist.webp" width="700" alt="The radio and the list of a channel"></p>
<p align="center"><sub>The radio and the list of a channel. The names and numbers are samples.</sub></p>

The radio of a player: join a channel, see who is on it and who talks. One resource for both, on top of [pma-voice](https://github.com/AvarianKnight/pma-voice).

## Install

It needs `raven_core`, `raven_lib` and pma-voice. `raven_playersname` is optional, a name a script gave a player there shows in the list too. Take out any other radio script, and leave the radio of pma-voice on (`setr voice_enableRadios 1`).

```
ensure pma-voice
ensure raven_core
ensure raven_lib
ensure raven_radiolist
```

## Use

| Key | Command | What it does |
| --- | --- | --- |
| `F3` | `/radio` | Opens the radio. Type the channel and press Enter |
| | `/radio 5`, `/radio 0` | Goes to channel 5, leaves the channel |
| `-` | `/radiolist` | The list: everyone, only who talks, hidden |

The key to talk is the one of pma-voice. Players change all of them in the settings of the game. The radio works on foot and in vehicles and closes by itself once the player is on the channel.

In the radio the arrow keys, the wheel and the two buttons go up and down by one, with Shift by ten.

## Channels

`config/config.channels.lua`

```lua
Config.Channels = {
    min = 1,
    max = 999,
    list = {
        { 1, label = "Police", jobs = { "police" } },
        { 900, to = 949, private = true },
    },
}
```

| Field | What it does |
| --- | --- |
| `min`, `max` | The channels a player can type. A channel in `list` may stand outside of them |
| `{ 1 }`, `{ 10, to = 19 }` | One channel, or all between two |
| `label` | The name of the channel. A single channel with a name is a button in the radio of everyone who may use it |
| `jobs`, `groups` | Who may use it: `{ "mechanic", police = 2 }` with police from grade 2 up, `{ "admin" }`. One of them is enough. Without both it is open to everyone |
| `duty` | `true` lets the jobs in only on duty |
| `private` | `true` lets in only players a script let in with `allowChannel` |
| `names` | `false` shows nobody the list of this channel |

The server checks the rules, also when a client asks pma-voice for the channel past the radio. A player who loses the job is taken off. A script that puts players on a restricted channel uses `setChannel`, pma-voice refuses them otherwise.

## Config

`config/config.general.lua`

| Field | What it does |
| --- | --- |
| `Config.Keys` | The two commands and their keys. `false` leaves one out |
| `Config.Item` | The item a player needs. Using it opens the radio, who loses it is off the channel. Add the item to `Config.CloseOnUse` of raven_inventory, so the inventory makes room for the radio |
| `Config.CloseOnJoin` | The radio closes once the player is on the channel |
| `Config.ListAtStart` | `"all"`, `"talking"` or `"hidden"` for who never chose |
| `Config.RememberChoice` | Keeps the list and the last channel of a player |
| `Config.Name` | `"character"` for the name in the game, `"account"` for the name on Steam |
| `Config.NameSeconds` | How often names are read again, in seconds |
| `Config.ShowSelf`, `Config.HideInPause` | The own name in the list, no list over the pause menu |
| `Config.Tags`, `Config.TagsOnDuty` | A short text and a color in front of the name, by job |
| `Config.Hidden`, `Config.NoList` | Players who are in nobody's list, and players who get no list. `true`, `false` or a rule with `jobs` and `groups` |
| `Config.Update` | How often the server sends changes, in ms |
| `Config.Notify` | How the messages look, each on its own if you like |
| `Config.LogCategory`, `Config.Logs` | Logs for who joins and leaves a channel |

`config/config.look.lua` has the places on the screen, size, width, rows, columns, colors, corners and how solid the list is. With `opacity = 0.0` only the text stays, with an outline. Who does not fit in the rows is counted under the list, but someone who talks gets a place before those who are quiet.

## Load

- Names go out once, when somebody joins or their name or job changes. Players who join together are one message
- Who talks comes from pma-voice on the client, the server sends nothing for it
- The channel in the state of a player is checked against pma-voice, a client can not get the list of a channel it is not on

## Exports

| Export | Side | What it does |
| --- | --- | --- |
| `setChannel(playerId, channel)` | server | Puts a player on a channel whatever its rules say and lets them stay until they leave it, 0 takes them off. `false` when it did not work |
| `allowChannel(playerId, channel, value)` | server | Lets a player use a restricted channel, `false` takes it back. It ends when the resource that gave it stops, and when the player leaves the server or goes back to the character selection |
| `getChannel(playerId)` | server | The channel of a player, 0 for none |
| `getMembers(channel)` | server | Player ids |
| `refresh(playerId)` | server | Asks the name, the rules and the hooks again |
| `open()`, `close()`, `isOpen()` | client | The radio |
| `getChannel()` | client | The channel, 0 for none |
| `getMembers()` | client | `{ { id, name, talking } }` |
| `hide(value)` | client | `true` keeps the list off the screen until the same resource calls it with `false` or stops |
| `isShown()` | client | Whether the list is on the screen |

```lua
exports.raven_radiolist:allowChannel(playerId, 901)
exports.raven_radiolist:setChannel(playerId, 901)
```

After a restart of raven_radiolist scripts have three seconds to let their players in again, `onServerResourceStart` tells them. After that the rules count for everyone.

## Hooks

In `config/functions/config.functions.server.lua`: `Name`, `Hidden`, `CanJoin` (asked for every channel a player chooses) and `OnChannel`. In `config.functions.client.lua`: `CanOpen`, `Covered`, `ShowName` and `Notify`. For another voice resource change `config.voice.server.lua`, `config.voice.client.lua` and `Config.VoiceRoute`, for another framework the `config.framework` files and `config.events.lua`.

## Building the page

The page is in `web`. `npm ci` and `npm run build` write it to `html`, `npm run dev` opens it in a browser with made up names.
