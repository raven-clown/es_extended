<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_notify</h1>
<p align="center">Messages, items, countdowns, prompts, progress bars and sounds in six designs.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/notify.webp" width="860" alt="The design medal"></p>
<p align="center">
  <img src="../../docs/media/ui/notify-rail.webp" width="860" alt="The design rail">
</p>
<p align="center"><sub>The design <code>medal</code>, the design <code>rail</code>. The names and numbers are samples.</sub></p>

Everything a script wants to tell a player, in one place: messages, items, announcements, countdowns, key prompts, progress bars and sounds. Every one of them can be used from the client and from the server.

While it runs, raven_core sends its notifications, prompts and bars here: `ESX.ShowNotification`, `xPlayer.showNotification`, `ESX.TextUI`, `ESX.Progressbar`, scripts that call `exports.esx_notify:Notify`, and the items a player gets and loses. No other script needs a change.

## Features

- Messages with a kind, title, text, icon, picture and time, in eight positions with their own margins, and other margins while driving
- Change or remove a message later by its id, or let it stay until you remove it. What a resource left on screen closes when that resource stops
- Items in and out with picture, name and amount. The same item again adds to the amount, getting and losing stay apart
- The same message again adds to a counter and starts its time over
- Messages over the limit wait for room (`"wait"`) or push out the oldest (`"replace"`). Positions do not take room from each other, and messages that stay have a limit of their own
- Announcements as a card or on one line, with a form for staff, senders with their own rights, repeats, and a list the server sends by the clock
- Countdowns as a bar or a ring. Players who join later see the time that is left
- Key prompts (`[E] Open`), on the screen or floating over a place in the world, with keys that have to be held, and progress bars or rings with animation, prop, blocked controls and a cancel key
- Sounds by name: game sounds or your own files, also looped or at a place in the world
- Six designs, five of them without any panel, for everything or for each part on its own
- Send to one player, a list, everyone, a job, or everyone around a place
- Texts the server sends often travel as one number (`config.templates.lua`), other messages from the server without their field names
- Game colour codes (`~r~`, `~g~`, `~n~`), `<br>` and `<b>` from older scripts work. Texts are never put on the page as HTML
- Hidden while the pause menu is open or your script asks for it. The time of messages stands still meanwhile
- No thread runs while nothing is showing

## Requirements

- [raven_lib](../../[core]/raven_lib/README.md) 1.13.0 or newer
- raven_core is optional. 3.7.0 or newer sends its notifications, prompts, bars and items here by itself

## Install

1. Stop `esx_notify`, `esx_textui` and `esx_progressbar` if nothing else calls their exports directly. While both run the core uses raven_notify.
2. Start it after raven_lib, and give your staff the right to announce:

   ```
   add_ace group.admin raven_notify.announce allow
   ensure raven_lib
   ensure raven_notify
   ```

To look at your colours, set `Config.TestCommand = "notifytest"` and use `/notifytest`.

## Exports

Every export has the same name on both sides. **On the server the target comes first**, the rest is the same:

```lua
exports.raven_notify:push("Saved")                 --@ client
exports.raven_notify:push(playerId, "Saved")       --@ server
```

| Target on the server | Who gets it |
| --- | --- |
| `5` | One player |
| `{ 5, 8, 12 }` | Every target in the list |
| `-1` | Everyone |
| `{ job = "police", grade = 2 }` | Everyone in the job, `grade` is the lowest one and can be left out |
| `{ near = coords, distance = 30 }` | Everyone around a place or a player id, 20 metres without `distance` |

| Export | Use | Returns on the client |
| --- | --- | --- |
| `push(options)` | Show a message | its id, `nil` when it did not show |
| `pushMany(list)` | Several messages at once | the ids |
| `update(id, options)` | Change the fields in `options`, the others stay. Starts the time over | `false` when it is no longer showing |
| `remove(id)` | Close it | `false` when it is no longer showing |
| `template(name, ...)` | A text of `config.templates.lua` with its values | its id |
| `item(name, label, count, options)` | An item the player got, or lost with a `count` below 0. `options` can have `duration`, `position` and `sound` | its id |
| `announce(options)` | A wide message, see [Announcements](#announcements) | `true` when it shows |
| `compose(playerId, text)` | Open the announcement form for a player, `text` is what it starts with. Server only | `false` when they may not announce |
| `countdown(options)` | Time that runs out, see [Countdowns](#countdowns) | its id |
| `stopCountdown(id)` | Take it away | `false` when there is none |
| `prompt(options)` | A key prompt that stays, see [Prompts](#prompts) | `true` when it shows |
| `hold(options)` | A key prompt whose key has to be held. Waits | `true` when they held it, `false` when they did not, `nil` when it could not start |
| `cancelHold()` | End the one that waits | `false` when nobody waits |
| `holdPrompt(on, id)` | Your own key of a prompt with `hold` went down (`true`) or came up | `true` when it shows |
| `hidePrompt(id)` | Take it away. Without an id the one of your resource | `false` when there is none |
| `progress(options)` | A bar, waits until it is over, see [Progress](#progress) | `true` at the end, `false` when it was stopped, `nil` when it could not start |
| `cancelProgress()` | Stop the bar | `false` when there is none |
| `isProgressActive()` | Is a bar showing. Client only | `true` or `false` |
| `playSound(sound, options)` | Play a sound, see [Sounds](#sounds) | an id |
| `stopSound(id)` | Stop it. Without an id everything your resource plays | `false` when there is none |
| `clear(resource)` | Close every message, or only those of one resource. The game knows the resource of a message from the server only when the message stays (`duration = false`) | |
| `hide(value)` | `true` hides everything, for cutscenes and full screen menus. `false` shows it again once no other resource hides it | |
| `move(position, x, y)` | Move one position while something of yours is in its way. `x` and `y` are the room to the edge like in `Config.Margin`, without them it goes back | |

The server returns `true` when it was sent and `false` when there was nothing to send. It does not know whether a player still sees the message, so give messages you change later an `id` of your own. `countdown` and a looped `playSound` return their id, `progress` is for one player and returns the result.

Exports with the arguments of older scripts: `Notify(kind, duration, text, title, position)`, `TextUI(message, kind)`, `HideUI()`, and on the client `Progressbar(message, length, options)` and `CancelProgressbar()`.

### Messages

```lua
local id = exports.raven_notify:push({
    text = "Your vehicle ABC 123 is waiting",
    title = "Garage",
    kind = "success",
    icon = "car",
    duration = 4000,
    position = "top-right",
    sound = "success",
})

--@ stays until it is removed
exports.raven_notify:push({ id = "myjob:step", text = "Go to the first stop", duration = false })
exports.raven_notify:update("myjob:step", { text = "Go to the second stop" })
exports.raven_notify:remove("myjob:step")
```

| Field | Default | Meaning |
| --- | --- | --- |
| `text` | | The message. A message needs a text, a title, a picture or items |
| `title` | from the kind | A line above the text |
| `kind` | `"info"` | A name in `Config.Kinds`: `info`, `success`, `warning`, `error` or your own |
| `icon` | from the kind | A name from the list below, or the address of a picture |
| `image` | | The address of a wide picture (16:9) under the text |
| `duration` | 5000 | Time in ms, `false` stays until it is removed |
| `position` | `Config.Position` | `top-left`, `top-center`, `top-right`, `middle-left`, `middle-right`, `bottom-left`, `bottom-center`, `bottom-right` |
| `sound` | from the kind | A sound for this message, `false` for none. `update` is quiet unless you give it one |
| `id` | a new one | Your own name for it. The same id again replaces the message. Put the name of your resource in it |
| `items` | | Up to 10 items in one message: `{ { name = "bread", label = "Bread", count = 3 } }` |

Icons: `info`, `check`, `close`, `plus`, `minus`, `warning`, `error`, `bell`, `megaphone`, `clock`, `star`, `user`, `users`, `shield`, `lock`, `unlock`, `key`, `car`, `cash`, `bank`, `cart`, `box`, `vault`, `food`, `water`, `heart`, `phone`, `radio`, `pin`, `tool`, `fish`, `bolt`, `flag`, `gift`.

From the server, use `template` for texts you send often or to everyone. Only the number of the text and its values travel.

### Announcements

```lua
exports.raven_notify:announce(-1, { text = "The race starts at the airport", sender = "staff", seconds = 20 })
```

| Field | Default | Meaning |
| --- | --- | --- |
| `text` | | What everyone reads |
| `sender` | the first one | A name in `Config.Announce.senders`. It brings the title, kind, icon, style and sound |
| `seconds` | 10 | How long it stays, 600 at most |
| `by` | | A name next to the sender |
| `title`, `kind`, `icon`, `style`, `position`, `sound` | from the sender | Change one of them for this announcement. `style` is `"card"` or `"line"` |

`/announce` opens the form, `/announce text` sends the text at once. In the server console: `announce text`. The form shows only the senders a player may use:

| Right | Gives |
| --- | --- |
| `add_ace group.admin raven_notify.announce allow` | Every sender |
| `add_ace group.mod raven_notify.announce.staff allow` | Only the sender `staff` |
| `require = { jobs = { police = 3 }, duty = true }` in the sender | Everyone who meets it, the same table raven_core uses for `meetsRequirement` |

A sender with `to = { job = "police" }` reaches only that job. `Config.Announce.auto` sends announcements by itself, every so many minutes or at a time of the day.

### Countdowns

```lua
exports.raven_notify:countdown(-1, { id = "race", title = "Race", text = "Get to the start", seconds = 120, style = "ring" })
exports.raven_notify:stopCountdown(-1, "race")
```

| Field | Default | Meaning |
| --- | --- | --- |
| `seconds` | | The time that is left |
| `id` | a new one | Your own name for it |
| `title`, `text` | from `Config.Countdowns` | |
| `kind`, `icon`, `style`, `position`, `sound` | from the config | `style` is `"bar"` or `"ring"` |

Put a countdown you use often in `Config.Countdowns` under its id, then the server sends only the id and the seconds. `marks` in the config are moments with a sound of their own and the hook `OnCountdownMark`, `tick` is a sound for every one of the last seconds. When the time is up, the client event `raven_notify:countdownEnded` fires with the id.

### Prompts

```lua
exports.raven_notify:prompt("[E] Open the shop")
exports.raven_notify:prompt({ keys = { { key = "E", text = "Open" }, { key = "G", text = "Store" } } })
exports.raven_notify:hidePrompt()
```

A key in square brackets becomes a key cap. The table takes `text`, `keys` (up to 6), `icon`, `kind`, `position`, `sound` and `id`. Every resource has one prompt, or one for each `id`. The last one shows, and the one before comes back when it is hidden. A script may call it every frame: one that did not change is not sent again and keeps its place.

| Field | What it does |
| --- | --- |
| `coords` or `entity` | The place it belongs to, a `vector3` or an entity of the client |
| `place` | `"world"` floats over that place, `"screen"` stays at `position`. `Config.Prompt.place` when it is not given |
| `offset`, `distance` | Metres above the place, and how far away it can still be seen |
| `style` | In the design `"card"`: `"card"` with a panel, `"plain"` only the text and its key |
| `hold` | ms the key has to be held. A line runs around the key while it is down |
| `fill` | ms that run by themselves, around the key or under the text |

```lua
--@ Waits until the player held the key of Config.Prompt.holdKey for two seconds. range is how far they may walk away from coords
if exports.raven_notify:hold({ text = "[E] Search", coords = coords, place = "world", hold = 2000, range = 1.5 }) then
    search()
end

--@ With a key of your own
exports.raven_notify:prompt({ text = "[G] Cut", coords = coords, hold = 2000 })
exports.raven_notify:holdPrompt(true)
exports.raven_notify:holdPrompt(false)
```

The key of `hold` is changed by players in the game settings. The `[E]` in the text is only what you write, so write the key of the config there.

### Progress

```lua
if exports.raven_notify:progress({ label = "Repairing", duration = 8000, icon = "tool", freeze = true,
    anim = { dict = "mini@repair", clip = "fixing_a_ped" }, disable = { combat = true } }) then
    --@ it ran to the end
end
```

| Field | Default | Meaning |
| --- | --- | --- |
| `label`, `duration` | | The text, and the time in ms |
| `style` | `"bar"` | `"bar"` or `"ring"` |
| `kind`, `icon`, `position`, `sound` | from the config | |
| `cancel` | `true` | The player may stop it with the cancel key |
| `freeze` | `false` | Hold the player in place |
| `anim` | | `{ dict, clip, flag }`, or `scenario = "NAME"` |
| `prop` | | `{ model, bone, pos, rot }`, held while the bar runs |
| `disable` | | `{ move = true, car = true, combat = true, mouse = true }` |

On the server it waits for the player: `local done = exports.raven_notify:progress(playerId, { ... })`. The answer comes from the player's game, `true` is refused before the time is really over. Check everything else (distance, items) on the server yourself.

### Sounds

```lua
exports.raven_notify:playSound("success")
exports.raven_notify:playSound(playerId, "bell.ogg", { volume = 0.4 })

local id = exports.raven_notify:playSound(-1, "alarm.ogg", { loop = true, coords = vector3(24.0, -1347.0, 29.5), distance = 60 })
exports.raven_notify:stopSound(-1, id)
```

`sound` is a name of `config.sounds.lua`, a file in the folder `sounds`, the address of a file (`nui://my_sounds/bell.ogg`), a file with its settings `{ file, volume }`, or a game sound `{ name, set }`.

| Option | Default | Meaning |
| --- | --- | --- |
| `volume` | from the entry, else 0.5 | 0.0 to 1.0, only for files |
| `loop` | `false` | Goes on until `stopSound`, or until your resource stops |
| `coords`, `distance` | | A place in the world and how far it is heard, 20 metres without `distance`. A file gets louder when the player comes closer |
| `id` | a new one | Your own name for it. The same id again starts over |

Nothing makes a sound by itself. Give a kind, the items, a sender or the panels a name in the config. `Config.Sounds = false` turns everything off.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Position and margins (also while driving), times, limits, queue or replace, counters, kinds, items, sounds on or off, design, size and colours, how the start of a server without raven_core looks in the console (`StartReport`) |
| `config.panels.lua` | Announcements, senders, the automatic list, countdowns, prompts, progress bars and every text of theirs |
| `config.sounds.lua` | Sounds by name, volume and distance |
| `config.templates.lua` | Texts the server sends as a number |
| `config.events.lua` | The event of the framework when a player leaves the character. The form, the progress bar and a key that is held end then |
| `functions/config.functions.client.lua` | `WillShow`, `OnShown`, `OnRemoved`, `PlaySound`, `ItemImage`, `Hidden`, `InVehicle`, `WillShowAnnounce`, `OnCountdownMark`, `OnCountdownEnd`, `CanStartProgress`, `OnProgressEnd` |
| `functions/config.functions.server.lua` | `WillSend`, `OnSent`, `JobPlayers`, `CanAnnounce`, `WillAnnounce`, `OnAnnounced` |

### Designs

`Config.Look.design` in `config.general.lua` changes how everything looks:

| Design | Messages and items | Announcements, countdowns and progress |
| --- | --- | --- |
| `"medal"` | A round medal with the icon, the time runs around it. Items are round pictures next to each other | The medal stands in the middle, clock and percent are inside |
| `"float"` | Only the icon and the text, a thin line under them for the time | Text in the middle with a thin line |
| `"rail"` | They hang on a line at the edge of the screen, the time runs along it to the next one | A line with a stop that moves along it |
| `"type"` | Large letters without icons, the colour leaves the first word with the time | A large clock, progress fills the letters |
| `"shade"` | A soft shade comes from the edge of the screen | Progress runs along the whole edge of the screen |
| `"card"` | A panel with a clear edge | A panel with a bar or a ring |

```lua
Config.Look = {
    design = "medal",
    designs = { items = "float", progress = "shade" },   --@ these two differ from the rest
    outline = 1.0,                                       --@ the dark edge that keeps texts readable on a bright day
}
```

- The parts are `messages`, `items`, `announce`, `countdown`, `prompt` and `progress`. A name that does not exist is reported in the console and the part takes the next best
- A config without `design` keeps the panels of the versions before 1.4.0
- `style` chooses between the two shapes of a panel. In the other designs a countdown and a progress have one shape, a prompt has no panel anyway, and an announcement with `style = "line"` is a smaller one on one line
- Scripts do not need to know the design, every export stays the same

Item pictures come from the replicated convar `raven_item_images` (default `nui://raven_inventory/html/img/items`). The first letter of the name shows when a picture is missing.

`Config.Items.enable = false` gives items back to raven_core, which writes them as plain text. To show no items at all, return `false` from `WillShow` when `note.item` is set.

## UI

Svelte 5 in `web/`, built into `html/`. Build it after changing anything in `web/`:

```sh
cd web
npm install
npm run build     # writes ../html
npm run dev       # browser preview with samples
```

In the browser preview `?show=notes`, `?show=panels` and `?show=form` pick what you see, `?design=rail` the design and `?in-items=medal` that of one part, and `?position=bottom-left`, `?scale=1.2`, `?accent=%23b48cff`, `?bar=ring` and `?stay=60000` change it.

## Tests

```sh
node tools/unit/run.js
node --test "[[]raven]/raven_notify/web/tests/*.test.mjs"
```
