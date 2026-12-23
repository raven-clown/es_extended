# raven_phone

A phone players hold in their hand. It has the apps a phone starts with, takes pictures from outside the game, and other resources put their own apps into its app store.

```lua
exports.raven_phone:notify(playerId, { app = "contacts", title = "Garage", text = "Your car is ready" })
```

## Features

- Lock screen, home screen with pages and a dock, control centre, notifications, search, passcode, dark and light, four colours of the body, six wallpapers
- Two clocks on every screen: the time where the player lives and the time in the city
- Pictures by link, with Ctrl and V, or from a file. The server loads a link once, checks it and keeps its own copy
- The picture and the name of a profile are what everybody sees who has the number
- Alarms in real time or in the time of the city, timers and a stopwatch. They ring while the phone is put away, and the top of the phone looks out at the edge of the screen
- Apps of other resources: installed and removed by the player, limited to jobs, made of rows or with a web page of their own
- The data belongs to the character. A new phone has the old number and everything on it
- Everything is in `config`: items, numbers, limits, sites, sounds, texts
- Nothing runs on the server while nobody uses a phone, and nothing is drawn while it is put away

Messages, calls, the camera, the world feed and the bank are not part of this version.

## The apps

| App | What it does |
| --- | --- |
| Contacts | Names, numbers, notes, pictures and favourites, and the own profile. Shows the name and picture the other person chose |
| Photos | The pictures of the player. Add one, look at it, use it as wallpaper or profile picture |
| Clock | Alarms, timers and a stopwatch with laps |
| Weather | The sky over the city, how warm the day gets, and whether the power is out |
| Notes | Saved while typing, can be pinned |
| Calculator | Knows multiplication before addition, percent, and what was calculated before. Works with the keyboard |
| App store | Apps of other resources and the ones that were removed |
| Settings | Profile, look, wallpaper, time, sound, notifications of each app, do not disturb, passcode, size and side of the screen, erasing |

## Requirements

- raven_core 3.8.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.10.0 or newer
- oxmysql

[raven_weather](../raven_weather/README.md) and [raven_logs](../raven_logs/README.md) are used when they run.

## Install

1. Put the item into the database, it is at the end of `sql/raven_phone.sql`. The tables are made when the resource starts
2. Start it:

```
ensure raven_lib
ensure raven_phone
```

`F1` takes the phone out, or using the item. Players change the key in the key bindings of FiveM. `Config.NeedItem = false` gives everybody a phone without the item.

## Pictures from outside

| Step | What happens |
| --- | --- |
| Link | Has to be `https` and one of the sites in `config.pictures.lua`. The server loads it, does not follow it anywhere else, and looks at the first bytes to see that it is a picture |
| Copy | The game turns it into WebP: 2048 pixels on the longest side, quality 92, at most 2 MB, and a small one for lists. The quality only goes down when a file would be larger than that |
| Name | From then on the picture is a name of twelve letters and digits, like `k3f0x9a2m7qd`. That is all that is saved and sent, however long the link was |

- A link that runs out later changes nothing, the copy is on the server
- The site a picture came from never sees who looks at it
- Where a photo was taken is not kept
- A player has 60 pictures and adds 20 an hour. Both are in the config, and so are the sizes
- `phonepicture remove <name>` takes a picture away from everybody who uses it

The files are in the folder `pictures` of this resource. Keep that folder when you update. To keep them on another machine change the three functions in `config/functions/config.storage.server.lua` and set `public` in `config.pictures.lua`.

Players reach the files through the port of the server. Behind a proxy set `url` in `config.pictures.lua`.

## Add an app

An app of rows needs no web page. The phone asks for a page, your script answers, the phone draws it:

```lua
exports.raven_phone:addApp({
    id = "taxi",
    label = "Taxi",
    about = "A ride to where you are.",
    category = "city",
    color = { "#ffc93c", "#c77d00" },
    page = function(playerId, name, data)
        return { title = "Taxi", rows = {
            { title = "Airport", text = "4.1 km", value = "$420", action = "ride", data = 3, confirm = "A ride to the airport?" },
            { title = "Your rides", page = "past" },
        } }
    end,
    action = function(playerId, name, data, input)
        return { say = "A driver is on the way" }
    end,
})
```

With `ui = "html/phone.html"` instead of `page` the app is a web page of your resource. Two lines in its head give it the look of the phone and `Phone`, see the top of `html/addon.js`:

```html
<link rel="stylesheet" href="https://cfx-nui-raven_phone/html/addon.css" />
<script src="https://cfx-nui-raven_phone/html/addon.js"></script>
```

`example/raven_phone_example` has one of each. Copy the folder next to raven_phone to try it.

| Field | Meaning |
| --- | --- |
| `id` | 1 to 32 of `a-z`, `0-9`, `_`, `-` |
| `label`, `about`, `by` | Name, description and maker in the store |
| `category` | A shelf of `Config.Categories` |
| `icon` | One SVG path in a 24 by 24 box, drawn as a line |
| `picture` | `nui://` address of a picture instead of the icon |
| `color` | One colour or two, from top to bottom |
| `jobs` | `{ police = 0 }`: only these jobs from that grade up |
| `preinstalled` | `true` puts it on every phone, the player can remove it |
| `ui` | An html file of your resource. List it under `files` in your fxmanifest |
| `page`, `action` | Functions of an app of rows |

A row: `title`, `text`, `value`, `tone` (`good`, `bad`, `warn`, `quiet`), `picture`, `head = true` for a heading, `page` to open a page, `action` to run something, `data` that comes back with it, `ask = { label, number, most }` to ask for a text or number first, `confirm` for a question first.

An answer of `action`: `say` for a short message, `tone`, `back = true` to go back a page, or a whole page with `rows`.

The phone checks the job before it calls `page` or `action`. `data` and `input` come from the player, check them like any other event. Add the app again in `onResourceStart` when raven_phone restarts, the sample does.

From a client script `addApp` is the same without `playerId` in the functions.

## Exports

### Server

| Export | What it does |
| --- | --- |
| `notify(target, notice)` | `target` is a player id, a list, a phone number as text or `-1`. `notice` has `app`, `title`, `text`, `sound = false`, `page` and `data` for what opens on a click |
| `setBadge(playerId, app, count)` | The number on an icon, 0 takes it away |
| `getNumber(target)` | The number of a player id or an identifier |
| `getPlayer(number)` | Player id and identifier behind a number. The id is `false` when they are not in the game, `nil` alone when nobody has the number |
| `setNumber(target, number)` | Gives a number. `false, "taken"` when somebody has it |
| `formatNumber(number)` | The number as it is shown |
| `hasPhone(playerId)`, `isOpen(playerId)`, `close(playerId)` | |
| `addApp(app)`, `removeApp(id)` | |
| `refreshApp(playerId, id, page)` | Loads a page again when the player looks at it |
| `removePicture(name, by)` | Takes a picture away from everybody |

### Client

| Export | What it does |
| --- | --- |
| `open()`, `close()`, `isOpen()` | |
| `openApp(id, page, data)` | Takes the phone out and opens the app |
| `notify(notice)`, `setBadge(id, count)` | |
| `sendApp(id, data)` | To `Phone.on("data")` of the web page of an app |
| `block(on)` | Keeps the phone away, for a cutscene. Every resource lifts only its own |
| `addApp(app)`, `removeApp(id)` | |

## Commands

| Command | Who |
| --- | --- |
| `phonepicture remove <name>` | Console and `command.phonepicture` |
| `phonenumber <player id> <number>` | Console and `command.phonenumber` |

## Config

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | Key, when it can be used, number, defaults of a new phone, limits, passcode, notifications, logs |
| `config/config.models.lua` | Items, props, colours, animations, light |
| `config/config.apps.lua` | Apps, dock, shelves, limits of the store |
| `config/config.pictures.lua` | Ways to add a picture, sites, sizes, limits |
| `config/config.sounds.lua` | Ring tones and notification sounds, written as notes |
| `config/config.weather.lua` | What each weather looks like and how warm it is |
| `config/config.locale.lua` | All texts |
| `config/config.database.lua` | Tables and queries |
| `config/functions` | Framework, hooks and where pictures are stored |

The style of the page can be changed in `html/custom.css`, without building.

## Build the page

`html/` is ready to use. To change the page:

```
cd web
npm ci
npm run dev
npm run build
```

`npm run dev` is a phone in the browser with made up data. `?theme=light`, `?weather=RAIN`, `?minute=720`, `?finish=steel`, `?addons`, `?code=1234` and `?empty` change what it shows.

## Tests

```
node tools/unit/run.js "[raven]/raven_phone/tests/domain_test.lua" "[raven]/raven_phone/tests/server_test.lua"
node --test "[[]raven]/raven_phone/web/tests/*.test.mjs"
```
