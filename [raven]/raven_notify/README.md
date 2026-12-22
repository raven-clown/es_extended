# raven_notify

Notifications in one place. While it runs, raven_core sends every notification here: `ESX.ShowNotification`, `xPlayer.showNotification`, scripts that call `exports.esx_notify:Notify`, and the items a player gets and loses. No other script needs a change.

## Features

- Messages with a kind, title, text, icon and time, in eight positions with their own margins
- Change or remove a message later by its id, or let it stay until you remove it. When the resource that showed a message stops, its messages close
- Items in and out with picture, name and amount. The same item again adds to the amount, getting and losing stay apart
- The same message again adds to a counter and starts its time over
- Messages over the limit wait for room (`"wait"`) or push out the oldest (`"replace"`). Positions do not take room from each other, and messages that stay have a limit of their own
- Texts the server sends often travel as one number (`config.templates.lua`), other messages from the server without their field names
- Game colour codes (`~r~`, `~g~`, `~n~`), `<br>` and `<b>` from older scripts work. Texts are never put on the page as HTML
- Hidden while the pause menu is open or your script asks for it. The time stands still meanwhile
- No thread runs while nothing is showing

## Requirements

- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer
- raven_core 3.6.0 or newer to get the notifications of the core and the items by themselves

## Install

1. Stop `esx_notify` if you use it. While both run the core uses raven_notify.
2. Start it after raven_lib:

   ```
   ensure raven_lib
   ensure raven_notify
   ```

To look at your colours, set `Config.TestCommand = "notifytest"` and use `/notifytest`.

## Client

```lua
exports.raven_notify:push("Saved")

local id = exports.raven_notify:push({
    text = "Your vehicle ABC 123 is waiting",
    title = "Garage",
    kind = "success",
    icon = "car",
    duration = 4000,
    position = "top-right",
})

--@ stays until it is removed
exports.raven_notify:push({ id = "myjob:step", text = "Go to the first stop", duration = false })
exports.raven_notify:update("myjob:step", { text = "Go to the second stop" })
exports.raven_notify:remove("myjob:step")
```

| Export | Use |
| --- | --- |
| `push(options)` | Show a message. `options` is a text or a table. Returns its id, `nil` when there was nothing to show or a hook left it out |
| `update(id, options)` | Change the fields in `options`, the others stay. Starts the time over. `false` when it is no longer showing |
| `remove(id)` | Close it. `false` when it is no longer showing |
| `item(name, label, count)` | An item the player got, or lost with a `count` below 0 |
| `template(name, ...)` | A text of `config.templates.lua` with its values |
| `clear(resource)` | Close everything, or only the messages of one resource |
| `hide(value)` | `true` hides the messages, for cutscenes and full screen menus. `false` shows them again |
| `Notify(kind, duration, text, title, position)` | The arguments raven_core and esx_notify use |

| Field | Default | Meaning |
| --- | --- | --- |
| `text` | | The message. A message needs a text, a title or items |
| `title` | from the kind | A line above the text |
| `kind` | `"info"` | A name in `Config.Kinds`: `info`, `success`, `warning`, `error` or your own |
| `icon` | from the kind | A name from the list below, or the address of a picture |
| `duration` | 5000 | Time in ms, `false` stays until it is removed |
| `position` | `Config.Position` | `top-left`, `top-center`, `top-right`, `middle-left`, `middle-right`, `bottom-left`, `bottom-center`, `bottom-right` |
| `id` | a new one | Your own name for it. The same id again replaces the message. Put the name of your resource in it |
| `items` | | Up to 10 items in one message: `{ { name = "bread", label = "Bread", count = 3 } }` |

Icons: `info`, `check`, `warning`, `error`, `bell`, `clock`, `star`, `user`, `users`, `shield`, `lock`, `unlock`, `key`, `car`, `cash`, `bank`, `cart`, `box`, `vault`, `food`, `water`, `heart`, `phone`, `radio`, `pin`, `tool`, `fish`, `bolt`, `flag`, `gift`.

## Server

The same with the player first: a player id, a list of ids, or `-1` for everyone.

```lua
exports.raven_notify:push(playerId, { text = "Paid $500", kind = "success", icon = "cash" })
exports.raven_notify:template(-1, "restart", 10)
exports.raven_notify:item(playerId, "bread", "Bread", 2)
exports.raven_notify:update(playerId, "myjob:step", { text = "Almost there" })
exports.raven_notify:remove(playerId, "myjob:step")
```

Use `template` for texts you send often or to everyone. Only the number of the text and its values travel.

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Position and margins, times, limits, queue or replace, counters, kinds, sounds, items, size and colours |
| `config.templates.lua` | Texts the server sends as a number |
| `functions/config.functions.client.lua` | `WillShow`, `OnShown`, `OnRemoved`, `PlaySound`, `ItemImage`, `Hidden` |
| `functions/config.functions.server.lua` | `WillSend`, `OnSent` |

Item pictures come from the replicated convar `raven_item_images` (default `nui://raven_inventory/html/img/items`). The first letter of the name shows when a picture is missing.

`Config.Items.enable = false` gives items back to raven_core, which writes them as plain text. To show no items at all, return `false` from `WillShow` when `note.item` is set.

## UI

Svelte 5 in `web/`, built into `html/`. Build it after changing anything in `web/`:

```sh
cd web
npm install
npm run build     # writes ../html
npm run dev       # browser preview with sample messages
```

In the browser preview `?position=bottom-left`, `?scale=1.2`, `?accent=%23b48cff` and `?stay=60000` change what you see.

## Tests

```sh
node tools/unit/run.js
node --test "[raven]/raven_notify/web/tests/stack.test.mjs" "[raven]/raven_notify/web/tests/text.test.mjs"
```
