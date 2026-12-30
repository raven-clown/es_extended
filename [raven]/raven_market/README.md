<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_market</h1>
<p align="center">Shops with a cart, the shop of a gang for tickets, its welfare and its rewards.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/market.webp" width="860" alt="A general store with a cart"></p>
<p align="center">
  <img src="../../docs/media/ui/market-rewards.webp" width="560" alt="The rewards of a gang">
</p>
<p align="center"><sub>A general store with a cart, the rewards of a gang. The names and numbers are samples.</sub></p>

Shops that sell to players on raven_core: a general shop for cash or bank, a gang shop for tickets, the welfare of a gang and its rewards. Each has a popup of its own at places on the map.

Players selling things and exchanging them stays in [raven_economy](../raven_economy/README.md).

## Features

- A general shop with categories, a search, and a cart: several different things are paid at once, all of them or nothing
- The amount is changed on the card and in the cart, by clicking, holding, typing or with Max. What still fits into the bag, what the player can pay and how much of a thing is sold at once is visible before paying
- Cash or bank, with a tax in percent on what comes from the bank
- Shops, places and single goods only for some jobs and grades, also only on duty
- A purchase that is refused says why: how much money is missing, that the bag is full, that the job is the wrong one
- A gang shop that takes the tickets of a gang for items, money, weapons and vehicles. A vehicle goes to the gang, to the buyer, or they choose. A thing can need a higher tier
- The welfare of a gang: the levels with what is in them, who signed, signing, and taking things out of the store
- Rewards a gang has won, with the board, the place and the month they are for. What does not fit waits. Players who won something without a gang find it here as well
- Whoever is in two gangs changes between them in the popup
- Any number of shops and places, with ped, prop, marker, blip and key
- Every part can be turned off
- Exports, events and hooks for other scripts, and logs
- Items with a [number of uses](../../[core]/raven_core/docs/item-uses.md) show a bar with what is left. Needs raven_core 3.22.0 or newer, everything else runs with an older one

## Nothing is only half done

- In a shop for money the goods and the money are in the same row of the player. They change together and are saved together, for the whole cart
- A purchase with tickets is written down before a ticket is taken, and every step has a number. After a crash or when the player leaves in the middle it is finished or the gang gets its tickets back, once
- What can not be finished at once is looked at again by itself, also after a restart. A gang system or a garage that stops in the middle of a purchase holds nobody up
- The server checks the distance, the job, the gang, the right, the price and the room with every click. The popup only sends which things and how many

## Requirements

- raven_core 3.8.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.12.0 or newer
- oxmysql

These are used when they run:

| Resource | For what |
| --- | --- |
| [raven_gangsystem](../raven_gangsystem/README.md) 1.7.0 | The gang shop, the welfare and the rewards. Without it their places are not on the map |
| [raven_garage](../raven_garage/README.md) 3.4.0 | Vehicles in the gang shop. Without it they can not be bought |
| [raven_notify](../raven_notify/README.md) | Messages and the text at a place |
| [raven_logs](../raven_logs/README.md) 1.14.0 | Logs. Without it they go to the Discord logs of the core |

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_garage
ensure raven_gangsystem
ensure raven_market
```

The table is made on the first start, or run `sql/raven_market.sql` yourself. Set your places in `config/config.places.lua` and what they sell in `config/goods/`.

The order does not matter for raven_gangsystem. When it starts later the places of the gangs show up then.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Accounts, tax, currency, garage, pictures, where each popup is, rate limit, logs |
| `config.features.lua` | What is on and what is off |
| `config.places.lua` | Places on the map, what they open and who may use them |
| `goods/shops.lua` | Shops for money |
| `goods/gangs.lua` | Shops for tickets |
| `config.locale.lua` | Every text |
| `config.database.lua` | Every query |
| `config.events.lua` | Event names of your framework, and the events for other scripts |
| `functions/` | Hooks, notifications, and how the framework, the gangs and the garage are asked |

What is wrong in the config is left out and named in the console at the start. `html/custom.css` is loaded last, for your own colors and sizes.

### A shop of your own

What it sells, in any file in `config/goods/`:

```lua
AddShop("mechanic", {
    label = "Parts",
    categories = {
        { name = "tools", label = "Tools", icon = "tools" },
        { name = "parts", label = "Parts", icon = "car" },
    },
    goods = {
        { item = "tool_fixkit", price = 800, category = "tools", max = 10 },
        { item = "tyre", count = 4, price = 1200, category = "parts" },
        { weapon = "WEAPON_WRENCH", price = 300, category = "tools", jobs = { mechanic = 2 } },
    },
})
```

And where, in `config.places.lua`:

```lua
{
    name = "mechanic",
    popup = "shop",
    goods = "mechanic",
    points = { vector3(-347.0, -133.0, 39.0), vector3(1174.0, 2640.0, 37.7) },
    jobs = { mechanic = 0 },
    duty = true,
    pay = { "cash", "bank" },
    tax = 2,
    ped = { model = "s_m_m_autoshop_01", offset = -1.0 },
    blip = { sprite = 446, color = 5, scale = 0.7, name = "Parts" },
},
```

A price with `count` is for all of them together. The tax is rounded up to whole money and counted once on the whole cart. An item the server does not have is left out, and the console says so.

### The popups of the gangs

`popup = "gangshop"`, `"welfare"` or `"rewards"`. `gangs` and `types` say which gangs may use a place, without them every gang may. Who may spend tickets, take things out of the store or take a reward is a right of a rank in raven_gangsystem.

What a popup shows also has to be on there, in `Config.Features` of raven_gangsystem: `tickets` and `shop` for the gang shop, `welfare` for the welfare, `prizes` for the rewards. All four are off at first. A popup of something that is off says so and does not open.

What has a place here is left out of the window of raven_gangsystem, so nobody finds it twice. It comes back by itself when raven_market stops. This counts for every type of gang, so give each type that uses tickets or welfare a place. To keep the pages in both, empty `Config.GangTakeOver` in `config/functions/config.gangs.server.lua`.

Rewards are only left out there when somebody without a gang gets to a place for them, one without `gangs`, `types`, `jobs` and `duty`. Players win things without a gang too.

`level` of a thing in `goods/gangs.lua` is the `shop` the tier of the gang needs in raven_gangsystem.

## Exports

On the server. A player is a player id, a place its name in `config.places.lua`. What changes something answers `true`, or `false` and a key of `config.locale.lua`.

| Export | |
| --- | --- |
| `open(player, place)` | Opens a popup from anywhere. Job, duty and gang still count |
| `close(player)` | |
| `isOpen(player)` | The name of the place, or `false` |
| `mayUse(player, place)` | Whether they could use it now, without the distance |
| `getPlaces()` | `{ { name, popup, goods, label, points }, ... }` |
| `getGoods(place)` | `{ { n, kind, name, label, count, price, max, category, level, to }, ... }`, nil when it sells nothing |
| `buy(player, place, n, times, options)` | Buys something of `getGoods` for the player. `options` is `{ pay = "cash" or "bank" }`, in a gang shop `{ gang = id, to = "gang" or "buyer" }` |
| `buyCart(player, place, goods, pay)` | Several things of a shop for money at once: `{ { n = 1, times = 2 }, { n = 5 } }`, all of them or nothing |

```lua
local bought, why = exports.raven_market:buyCart(source, "general", { { n = 1, times = 5 }, { n = 2, times = 5 } }, "bank")
```

On the client: `open(place)` for a place the player stands at, `close()`, `isOpen()`, `getPlaces()` with the ones this player can see, and `block(true)` to keep the popups closed, for example while somebody is handcuffed.

### Events

On the server.

| Event | |
| --- | --- |
| `raven_market:bought` | `playerId, what` |
| `raven_market:returned` | `gangId, what`. A purchase could not be finished and the gang has its tickets back |
| `raven_market:signed` | `playerId, gangId` |
| `raven_market:taken` | `playerId, gangId, thing`. Out of the welfare store |
| `raven_market:rewarded` | `playerId, gangId, id`. `gangId` is `false` for what they won without a gang |

`what` is `{ popup, place, shop, price, goods }`, with `tax` and `account` in a shop for money, and `gang` and `to` in one for tickets. `goods` is a list of `{ kind, name, count, price }`.

### Hooks

In `config/functions/`. On the server `WillOpen`, `WillBuy`, `WillSign`, `WillTake` and `WillReward` can refuse and say why, `Bought`, `Returned`, `Signed`, `Taken` and `Rewarded` tell what happened. On the client `CanOpen` can refuse, `Opened`, `Closed` and `Bought` tell what happened, and `Notify`, `ShowText` and `HideText` show messages and texts.

## Tests

```sh
cd ../../tools/loadtest && npm install
node ../unit/run.js "[raven]/raven_market/tests/orders_test.lua"
cd "../../[raven]/raven_market/web" && npm install && node --test
```

`orders_test.lua` stops the server at every step of a purchase with tickets, `desk_test.lua` does the same with the cart. `npm run dev` in `web/` shows the popups in a browser with made up data, `npm run build` writes `html/`.
