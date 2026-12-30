<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_voice</h1>
<p align="center">Voices near by, on the radio and in calls, for scripts that know pma-voice.</p>
<p align="center"><a href="#install">Install</a> | <a href="#coming-from-pma-voice">Coming from pma-voice</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/voice.webp" width="560" alt="The plate with the range, the radio and a call"></p>
<p align="center"><sub>The plate in the corner: talking on the radio during a call, and with the own microphone off.</sub></p>

The voice resource of the suite. It answers to every export, event and state of pma-voice, so scripts written for that one go on working without a change. Contains MIT licensed code, see [LICENSE](LICENSE).

## Install

It needs OneSync, `raven_core` and `raven_lib`. Start it before the scripts that use it, and take out any other voice resource.

```
setr voice_useNativeAudio true
ensure raven_core
ensure raven_lib
ensure raven_voice
ensure raven_radiolist
```

The game reads the sound of the voices from `server.cfg` before any resource starts, so the first line belongs there. Without it raven_voice sets the convar itself when it starts.

## Coming from pma-voice

1. Take the folder `pma-voice` off the server, or at least out of `server.cfg`. Two voice resources fight over the same microphones, and the console says so when both run.
2. Put `ensure raven_voice` where `ensure pma-voice` was.
3. Leave the `setr voice_...` lines as they are. They are still read and win over the config files.

Scripts that depend on `pma-voice` in their manifest still start, the name is provided. What is different:

- The key for the range is `Z`, because `F11` opens the names of raven_playersname. A player who changed the key before has to do it once more, `setr voice_defaultCycle "F11"` brings the old one back.
- The plate looks different, and `voice_uiRefreshRate` does nothing.
- `pma-voice:addPlayerToRadio` carries the name of the player only with `Config.Features.names`, or `setr voice_syncPlayerNames 1`.
- Putting a player on the channel they are on already asks its check again and sends nothing to them.
- `mumble-voip`, `tokovoip` and `toko-voip` are not provided. A script that calls one of them needs the name in `Config.OldNames` and as a `provide` line in `fxmanifest.lua`.
- A script that writes the state `assignedChannel` or `radioChannel` of a player changes nothing, the server keeps its own list.

## Keys

| Key | Command | What it does |
| --- | --- | --- |
| `Z` | `cycleproximity` | Whisper, normal, shout |
| `;` | `raven_voice_mute` | The own microphone off and on |
| Left `Alt` | `+radiotalk` | Hold to talk on the radio |
| D-pad up | `+secondary_ptt` | A second push to talk, for a controller |
| | `/vol 40` | How loud radio and calls are. `/vol radio 40`, `/vol call 40`, `/vol clicks 10` for one of them |
| | `/setvoiceintent music` | Turns the noise filter of the game off for the own microphone, `speech` turns it on |
| | `/muteply 12 600` | Staff: nobody hears player 12 for ten minutes. Again to let them talk. Needs the ace `command.muteply` |

Players change the keys in the settings of the game, and what they set with `/vol` stays on their computer.

raven_police takes a call from its card with left `Alt` as well. Both work: an officer who holds it while a card is on the screen takes the call and also talks on the radio, if they are on a channel. Players who do not want that give one of the two another key.

## Config

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | Sound, ranges, keys, volumes, how often things are looked at, who decides about channels, limits, another voice server |
| `config/config.features.lua` | A switch for every part. `false` takes it out: no key, no loop, and the server refuses it |
| `config/config.radio.lua` | The movement, the sound of voices on the radio and in calls, the clicks |
| `config/config.look.lua` | Where the plate hangs and what is on it. Colors are in `html/custom.css` |
| `config/config.locale.lua` | Everything a player reads |
| `config/config.events.lua` | The event for messages, and what raven_voice tells other scripts |

A value that makes no sense is told in the console when the resource starts, and the usual one takes its place.

### Who decides about channels

```lua
Config.ServerDecides = {
    radio = true,
    calls = true,
}
```

With `true` a game can only leave a channel, coming to one is up to the scripts of the server with `setPlayerRadio` and `setPlayerCall`. raven_radiolist and raven_phone already work that way. A script that calls `setRadioChannel` or `setCallChannel` on the client does not, so both start with `false`.

### The plate

While raven_hud runs it shows the range, and the plate stays away. Only the part that says the own microphone is off still comes up, above the HUD. Another HUD that shows the range goes into `Config.Plate.hud`. To have no plate at all, set `Config.Features.plate = false`.

### Convars

These win over the config files when they are set.

| Convar | Instead of |
| --- | --- |
| `voice_useNativeAudio`, `voice_use3dAudio`, `voice_use2dAudio` | `Config.Audio` |
| `voice_enableRadios`, `voice_enableCalls`, `voice_enableProximityCycle`, `voice_enableUi`, `voice_enableSubmix`, `voice_enableRadioAnim`, `voice_allowSetIntent`, `voice_syncPlayerNames` | `Config.Features` |
| `voice_defaultCycle`, `voice_defaultRadio`, `voice_defaultSecondary` | `Config.Keys` |
| `voice_defaultRadioVolume`, `voice_defaultCallVolume`, `voice_onClickVolume`, `voice_offClickVolume` | `Config.Volume` |
| `voice_defaultVoiceMode`, `voice_refreshRate` | `Config.StartRange`, `Config.Refresh` |
| `voice_disableVehicleRadioAnim`, `voice_disableRadioWhenShooting` | `Config.Animation.inVehicles`, `Config.StopWhenShooting` |
| `voice_disableAutomaticListenerOnCamera` | Listening through a camera. Watching a player stays on |
| `voice_externalAddress`, `voice_externalPort`, `voice_externalDisallowJoin` | `Config.External` |
| `voice_debugMode` | 1 and 4 print what the voices do |

### A voice server on another machine

Set `Config.External.address` and `port` on the game server. On the other machine run a server with nothing but raven_core, raven_lib and raven_voice, and set `Config.External.refuseJoins = true` there.

`/muteply` can not reach that server. The game of the muted player stops sending and the games of the others turn the voice off, which holds for everybody who plays with an unchanged game. The voice server of this server refuses the voice itself.

## Load

- A channel sends its list to a player once. After that only who came and who left goes out, and everybody who moves within 50 ms is one message. 2,000 players who take 100 channels at once are 2,000 messages, one for each
- Every player has their own voice channel, however many there are. It is given back when they leave
- The game tells the voice server who is near only when that changes
- The plate hears of a change only, and nothing runs for a part that is off

## Exports

Every export answers under `raven_voice` and `pma-voice`, those of `Config.OldNames` under each name in it.

| Export | Side | What it does |
| --- | --- | --- |
| `setPlayerRadio(playerId, channel)`, `setPlayerCall(playerId, channel)` | server | Puts a player on a channel or in a call, 0 takes them out |
| `getPlayersInRadioChannel(channel)` | server | `{ [playerId] = talking }` |
| `addChannelCheck(channel, ask)`, `removeChannelCheck(channel)` | server | `ask(playerId)` before anybody comes to the channel, `false` keeps them out |
| `overrideRadioNameGetter(channel, getter)` | server | The names that go along with `Config.Features.names` |
| `isValidPlayer(playerId)` | server | Whether the player has a voice channel |
| `getRadioChannel(playerId)`, `getCallChannel(playerId)` | server | 0 for none. Only under `raven_voice` |
| `getPlayersInCall(channel)` | server | `{ [playerId] = true }`. Only under `raven_voice` |
| `getVoiceChannel(playerId)` | server | The number of their voice channel. Only under `raven_voice` |
| `mutePlayer(playerId, muted, seconds)`, `isPlayerMutedByStaff(playerId)` | server | What `/muteply` does. Only under `raven_voice` |
| `setRadioChannel(channel)`, `addPlayerToRadio(channel)`, `removePlayerFromRadio()` | client | Asks the server for a channel |
| `setCallChannel(channel)`, `addPlayerToCall(channel)`, `removePlayerFromCall()` | client | The same for a call |
| `getRadioChannel()`, `getRadioMembers()`, `getCallChannel()` | client | Where the player is, and who is on the radio: `{ [playerId] = talking }`. Only under `raven_voice` |
| `setMuted(muted, quiet)`, `isMuted()` | client | The own microphone, `quiet` leaves the message out. Only under `raven_voice` |
| `getRange()`, `setRange(index)` | client | `{ index, distance, mode }`, and the number of a range in `Config.Ranges`. Only under `raven_voice` |
| `setRadioVolume(volume)`, `getRadioVolume()`, the same with `CallVolume`, `MicClickOnVolume` and `MicClickOffVolume` | client | 0 to 100, for now |
| `keepVolume(name, volume)` | client | Like `/vol`, it stays on the computer. `radio`, `call`, `clickOn`, `clickOff`, or `clicks` for both. Only under `raven_voice` |
| `toggleMutePlayer(playerId)`, `isPlayerMuted(playerId)`, `getMutedPlayers()` | client | Players this one does not want to hear |
| `setVoiceProperty(name, value)` | client | `radioEnabled` and `micClicks` |
| `addRadioDisableBit(bit)`, `removeRadioDisableBit(bit)` | client | No talking on the radio while any bit is set |
| `addVoiceMode(distance, name)`, `removeVoiceMode(name)`, `overrideProximityRange(distance, lock)`, `clearProximityOverride()`, `setAllowProximityCycleState(stop)` | client | The range |
| `overrideProximityCheck(hears)`, `resetProximityCheck()` | client | A function that says who is near enough. Given back when its script stops |
| `setListenerOverride(on)`, `setVoiceState(state, channel)` | client | Listening from afar, and a voice channel of a script |
| `registerCustomSubmix(make)`, `setEffectSubmix(name, id)` | client | Sounds for the state `submix` of a player, the radio and calls |
| `toggleRadioAnim()`, `setDisableRadioAnim(disabled)`, `getRadioAnimState()`, `setRadioTalkAnim(dict, name)` | client | The movement on the radio |

Events and states of pma-voice are the same as before: `pma-voice:radioActive`, `pma-voice:setTalkingMode`, `pma-voice:setTalkingOnRadio`, `pma-voice:syncRadioData`, `pma-voice:addPlayerToRadio`, `pma-voice:removePlayerFromRadio`, `pma-voice:radioChangeRejected`, those for calls, and the states `proximity`, `radioChannel`, `callChannel`, `radioActive`, `voiceIntent`, `submix`, `disableRadio`, `disableProximity` and `assignedChannel`. The new ones stand in `config/config.events.lua`.

A restart of raven_voice leaves everybody on their channel. Who is muted by the staff stays so over a restart, and also when they leave and come back before the time is over.

## Hooks

In `config/functions/config.functions.server.lua`: `WillJoinRadio`, `JoinedRadio`, `WillJoinCall`, `JoinedCall`, `WillMutePlayer`, `MutedPlayer` and `RadioName`. In `config.functions.client.lua`: `CanTalk`, `WillMute`, `Muted`, `RangeChanged`, `Covered`, `ChannelText` (how a channel is written on the plate) and `Notify`. Those that begin with `Will` or `Can` refuse with `false`.

## Building the page

The page is in `web`. `npm ci` and `npm run build` write it to `html`, `npm run dev` opens it in a browser. `?now={"radio":5}` at the end of the address shows a state.
