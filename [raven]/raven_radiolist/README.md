<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_radiolist</h1>
<p align="center">The radio: rooms with a frequency of their own, channels, who is on them and who talks.</p>
<p align="center"><a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/radiolist-rooms.webp" width="860" alt="The rooms, a new room, and the own picture"></p>
<p align="center">
  <img src="../../docs/media/ui/radiolist.webp" width="700" alt="The plain radio and the list of a channel">
</p>
<p align="center"><sub>The rooms, a new room, and the own picture, the plain radio and the list of a channel. The names and numbers are samples.</sub></p>

The radio of a player. They make rooms with a frequency of their own, join the ones of others, and see who is in them, who talks and who is muted. The channels of the config with their rules are there as well. It works on top of [raven_voice](../raven_voice/README.md) or [pma-voice](https://github.com/AvarianKnight/pma-voice).

## Install

It needs `raven_core`, `raven_lib` and one of the two voice resources. `raven_playersname` is optional, a name a script gave a player there shows in the list too. Take out any other radio script, and leave the radio of the voice resource on (`setr voice_enableRadios 1`).

```
ensure raven_core
ensure raven_lib
ensure raven_voice
ensure raven_radiolist
```

## Use

| Key | Command | What it does |
| --- | --- | --- |
| `F3` | `/radio` | Opens the window of the radio |
| | `/radio 5`, `/radio 0` | Goes to channel 5, leaves the channel |
| | `/radio 67.67 1234` | Goes to the room 67.67 with its password |
| `-` | `/radiolist` | The list: everyone, only who talks, hidden |

The key to talk is the one of the voice resource. Players change all of them in the settings of the game. The radio works on foot and in vehicles.

With `Config.Features.window = false` the radio is the plain one: a field for the channel, where the arrow keys, the wheel and the two buttons go up and down by one, with Shift by ten. It closes by itself once the player is on the channel.

## Rooms

- A room has a frequency from 1 to 999.99. For the voice resource it is a channel far above those of the config, so a room never meets a channel with rules or the channel of another script. A room can not take the number of a fixed channel either
- It is open to everyone, has a password, or is locked to the job of whoever made it. Such a room carries the name of the job, and who loses the job is out
- The owner changes the frequency, the password and the kind, and everybody in the room goes along. When the owner leaves, the room goes to whoever is in it the longest. `Config.Rooms.owner` can also delete it then, or keep it
- A room nobody is in goes away after a minute
- A password never leaves the server, not even to the owner. After three wrong ones a player waits, longer each time
- Who is in a room can be seen by those who could walk in without a password, see `Config.Rooms.inside`
- Muted means that nobody on the radio hears the player, deafened that they hear nobody. Voices near by are not touched. With pma-voice itself, somebody who talks on the radio is not heard near by either while deafened
- Rooms and the people in them are still there after a restart of raven_radiolist. A restart of the server ends them. A script makes its own rooms again, and whoever knew the password does not type it twice. Between the stop and the start the server keeps the rooms with their passwords in a convar that is not sent to players

The picture next to a name is one of twelve given ones, or one from a link. The server loads the link, only over https and only from the sites in `Config.Pictures.hosts`, and keeps a small copy in `pictures`. No player's computer ever asks that site. The page of the player makes the small copy, so the server knows its size and type but not that it shows the same thing. `Config.Pictures.url` is for servers behind a proxy, `config.storage.server.lua` for another place to keep the files. When a phone answers `getPicture`, its profile picture is a third choice.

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

The server checks the rules, also when a client asks the voice resource for the channel past the radio. A player who loses the job is taken off. A script that puts players on a restricted channel uses `setChannel`, the voice resource refuses them otherwise.

## Config

`config/config.features.lua` has a switch for each part: the window, making rooms, passwords, rooms for a job, their settings, the search, who is in a room, who talks, the fixed channels in the window, both mute buttons and the three kinds of pictures. `config/config.rooms.lua` has the range of the frequencies, how many rooms there can be on the server and for one player, when an empty one goes and how long wrong passwords wait. `config/config.pictures.lua` has the sites, sizes and limits for links.

`config/config.general.lua`

| Field | What it does |
| --- | --- |
| `Config.Keys` | The two commands and their keys. `false` leaves one out |
| `Config.Item` | The item a player needs. Using it opens the radio, who loses it is off the channel. Add the item to `Config.CloseOnUse` of raven_inventory, so the inventory makes room for the radio |
| `Config.CloseOnJoin` | The plain radio closes once the player is on the channel. The window has `Config.Rooms.closeOnJoin` |
| `Config.ListAtStart` | `"all"`, `"talking"` or `"hidden"` for who never chose |
| `Config.RememberChoice` | Keeps the list and the last channel of a player |
| `Config.Name` | `"character"` for the name in the game, `"account"` for the name on Steam |
| `Config.NameSeconds` | How often names are read again, in seconds |
| `Config.ShowSelf`, `Config.HideInPause` | The own name in the list, no list over the pause menu |
| `Config.Tags`, `Config.TagsOnDuty` | A short text and a color in front of the name, by job |
| `Config.Hidden`, `Config.NoList` | Players who are in nobody's list, and players who get no list. `true`, `false` or a rule with `jobs` and `groups` |
| `Config.Update` | How often the server sends changes, in ms |
| `Config.Notify` | How the messages look, each on its own if you like |
| `Config.LogCategory`, `Config.Logs` | Logs for who joins and leaves a channel, makes, changes and deletes a room, and for wrong passwords |

`config/config.look.lua` has the places on the screen, size, width, rows, columns, colors, corners and how solid the list is. With `opacity = 0.0` only the text stays, with an outline. Who does not fit in the rows is counted under the list, but someone who talks gets a place before those who are quiet.

## Load

- Names go out once, when somebody joins or their name or job changes. Players who join together are one message
- Who talks in the list comes from the voice resource on the client, the server sends nothing for it
- The channel in the state of a player is checked against the voice resource, a client can not get the list of a channel it is not on
- Only open windows are told about rooms, and only what changed since the last round. People and who talks go to those who folded that room open, as one message for all of them
- With 2,000 simulated players in 200 rooms and 500 open windows, a player who joins takes about 0.04 ms and a look at who talks in 50 rooms about 1 ms, twice a second. `tests/load_test.lua` measures it

## Exports

| Export | Side | What it does |
| --- | --- | --- |
| `setChannel(playerId, channel)` | server | Puts a player on a channel whatever its rules say and lets them stay until they leave it, 0 takes them off. `false` when it did not work |
| `allowChannel(playerId, channel, value)` | server | Lets a player use a restricted channel, `false` takes it back. It ends when the resource that gave it stops, and when the player leaves the server or goes back to the character selection |
| `getChannel(playerId)` | server | The channel of a player, 0 for none |
| `getMembers(channel)` | server | Player ids |
| `refresh(playerId)` | server | Asks the name, the rules and the hooks again |
| `createRoom(options)` | server | `{ frequency, password, job, label, owner }`. Gives the channel, or `nil` and the key of the reason. The room stays until the script deletes it or stops. Without `owner` nobody can change it in the window |
| `changeRoom(room, changes)`, `deleteRoom(room)` | server | `room` is its channel, or its frequency as text. `password` and `job` can be `false` to take them away |
| `getRoom(room)`, `getRooms()` | server | `{ channel, frequency, password, job, label, owner, script, members }`. `password` is only whether there is one |
| `channelOf(frequency)` | server | `"67.67"` to the channel of the voice resource |
| `frequencyOf(channel)` | both | The other way, `"5"` for channel 5 |
| `setPicture(playerId, value)`, `getPicture(playerId)` | server | 0 for none, 1 to 12, or `"phone"`. One from a link reads as the name of its file |
| `open()`, `close()`, `isOpen()` | client | The radio |
| `getChannel()` | client | The channel, 0 for none |
| `getMembers()` | client | `{ { id, name, talking } }` |
| `hide(value)` | client | `true` keeps the list off the screen until the same resource calls it with `false` or stops |
| `isShown()` | client | Whether the list is on the screen |
| `setMuted(value)`, `setDeaf(value)`, `isMuted()`, `isDeaf()` | client | The two buttons of the window |

```lua
exports.raven_radiolist:allowChannel(playerId, 901)
exports.raven_radiolist:setChannel(playerId, 901)
```

After a restart of raven_radiolist scripts have three seconds to let their players in again, `onServerResourceStart` tells them. After that the rules count for everyone.

## Hooks

In `config/functions/config.functions.server.lua`: `Name`, `Hidden`, `CanJoin` (asked for every channel and room a player chooses) and `OnChannel`, for the rooms `WillCreateRoom`, `RoomCreated`, `WillChangeRoom`, `RoomChanged`, `WillDeleteRoom` and `RoomDeleted`, and for pictures `WillSetPicture` and `PictureSet`. In `config.functions.client.lua`: `CanOpen`, `Covered`, `ShowName` and `Notify`. For another voice resource change `config.voice.server.lua`, `config.voice.client.lua` and `Config.VoiceRoute`, for another framework the `config.framework` files and `config.events.lua`.

## Building the page

The page is in `web`. `npm ci` and `npm run build` write it to `html`, `npm run dev` opens it in a browser with made up names, the window with `?rooms=8&open`.
