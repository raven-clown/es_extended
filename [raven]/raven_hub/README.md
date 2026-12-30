<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_hub</h1>
<p align="center">The front page of the city, and the way to everything else.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/hub.webp" width="700" alt="The front page"></p>
<p align="center"><sub>The front page. The names and numbers are samples.</sub></p>

One window that shows players what is going on and opens the other scripts for them. It opens with `I`.

## Features

- Who the player is: picture, name, job, phone number and id
- Players online, and how many are on duty in up to four services
- The time online today with its rewards, from raven_rewards
- Large banners that change by themselves and lead somewhere
- Events with the time of each round. The next one is lit, and the button to join opens shortly before it
- Matches planned in raven_battleworld, without setting anything
- Pages with buttons for other scripts, from the config or added by the scripts themselves
- Announcements, a message to the staff, travelling, and settings
- What belongs to a script that is not running is not shown
- Every part can be turned off, and the window gets smaller without events

The hub decides nothing. A button opens another script, and that script checks what the player may do.

## Requirements

- raven_core 3.8.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_rewards](../raven_rewards/README.md) | The time online today and its rewards |
| [raven_battleworld](../raven_battleworld/README.md) | Planned matches |
| [raven_admin](../raven_admin/README.md) | Messages to the staff |
| [raven_travel](../raven_travel/README.md) | The button to travel, while `Config.Features.anywhere` is on there |
| [raven_police](../raven_police/README.md), [raven_ambulance](../raven_ambulance/README.md) | Who is on duty. Without them everybody on duty in the job counts |
| [raven_hud](../raven_hud/README.md) | Police and medics hidden there are hidden here |
| [raven_phone](../raven_phone/README.md) | The phone number |

Other scripts can take their place in `config/functions/config.services.server.lua` and `config.services.client.lua`.

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_hub
```

Write your own banners, events and announcements. The ones that come with it are examples.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Key, name of the city, side and size, services, pictures, messages to the staff, how often numbers are asked for |
| `config.features.lua` | What is on and what is off |
| `config.buttons.lua` | The pages with buttons, the round buttons beside the window, the page with settings |
| `config.banners.lua` | The banners |
| `config.schedule.lua` | Events and their times, and how planned matches are shown |
| `config.news.lua` | Announcements |
| `config.locale.lua` | Every text |
| `config.events.lua` | Event names of your framework |
| `functions/` | Hooks, notifications, what other scripts are asked, and how the framework is asked |

What is wrong in the config is left out and named in the console at the start. `html/custom.css` is loaded last, for your own colors and sizes.

### A button

```lua
{ name = "shop", label = "Shop", text = "Food and tools", icon = "cart", resource = "my_shop", export = "open", args = { "main" }, jobs = { police = 0 } }
```

Instead of an export it can be an `event`, a `command`, a `waypoint` or a `page` of the hub. Banners, events and announcements take the same, `jobs` included. A button to a page the player does not have is not shown.

### An event

```lua
{ label = "Night market", text = "Traders come to the old harbour", icon = "cart", times = { "19:30" }, days = { "fri", "sat" }, lasts = 90, waypoint = vector3(1207.0, -3113.0, 5.5) }
```

The hub shows the times, it does not start the event. Times are the clock of the server.

### Pictures

`image = "summer"` is `images/summer.webp` in this resource. About 1200 x 610 fits a banner. Restart the resource after you added one, the game only serves files it knew at the start. Until a picture is there, or when it does not load, a scene is drawn: `city`, `battle` or `gifts`.

### Messages to the staff

They go through the command `/report` of raven_admin, with its limits. When you change them there, change `Config.Report` as well.

## Exports

On the client:

| Export | |
| --- | --- |
| `open(page)`, `close()`, `isOpen()` | `page` is `home`, `news`, `report`, `settings` or the name of one of your pages |
| `addButton(page, button)` | Adds a button, written as in `config.buttons.lua`. Answers `true`, or `false` and why |
| `removeButton(name)` | Takes back a button of your script |
| `block(true)` | Keeps the window closed for your script until `block(false)`, or until your script stops |

A button is gone when your script stops. Add it when your script starts and when the hub starts:

```lua
local function add()
    if GetResourceState("raven_hub") == "started" then
        exports.raven_hub:addButton("shops", { name = "bakery", label = "Bakery", icon = "bag", export = "openBakery" })
    end
end

AddEventHandler("onClientResourceStart", function(name)
    if name == "raven_hub" or name == GetCurrentResourceName() then
        add()
    end
end)
```

On the server:

| Export | |
| --- | --- |
| `open(playerId, page)`, `close(playerId)` | `false` for somebody without a character |

## Hooks

`Notify`, `CanOpen`, `Picture`, `CanSee`, `WillUse`, `Opened` and `Closed` in `config.functions.client.lua`. `CanOpen` and `WillUse` can refuse and say why.

## For many players

Nothing is sent to anybody who has the window closed, and there is no loop on the server. An open window asks for new numbers every 30 seconds. What is the same for everybody is kept for five seconds, so other scripts are asked once and not for every player. Texts and pictures are on the client.

2,000 simulated players who open it in the same moment: 30 to 70 ms in all.

## Tests

```
node tools/unit/run.js "[raven]/raven_hub/tests/desk_test.lua"
node --test '[[]raven]/raven_hub/web/tests/*.test.mjs'
```

The page: `npm ci` and `npm run dev` in `web/`, it shows sample data in a normal browser. `npx vite build` writes `html/`.
