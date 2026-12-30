<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_gameshop</h1>
<p align="center">The shop of the server: packages, top up, and boxes and prize machines in sixteen looks.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/gameshop.webp" width="860" alt="The store front"></p>
<p align="center">
  <img src="../../docs/media/ui/gameshop-capsule.webp" width="426" alt="A capsule machine in 3D">
  <img src="../../docs/media/ui/gameshop-wheel.webp" width="426" alt="A wheel">
  <img src="../../docs/media/ui/gameshop-cards.webp" width="426" alt="Cards">
  <img src="../../docs/media/ui/gameshop-reel.webp" width="426" alt="A reel">
</p>
<p align="center"><sub>The store front, a capsule machine in 3D, a wheel, cards, a reel. The names and numbers are samples.</sub></p>

The shop of a server on raven_core: a store front with boxes, packages, promotions and a top up, and boxes and prize machines in the world. A box gives everything in it, one of your choice, or a draw by weight. Sixteen looks, guarantees, shops with changing offers, a fixed number of tickets for the whole server, and prizes there is only one of.

## Features

- A store front with a page for every kind of box, banners with a countdown, packages, and what a player bought and opened before
- Boxes that are no item: bought in the shop, given by a package or won, and kept there until the player opens them
- A top up with packages, bonuses for the first time and for an event, discounts, limits and an amount of their own
- PromptPay QR codes with the amount in them, bank accounts, TrueMoney Wallet and gift links, and a link to a web shop
- Slips checked by EasySlip, SlipOK, a service of your own or the staff, from a picture, a paste or a link
- Three kinds of sets: all of it, a choice, or a draw
- Sixteen looks for them, every one a screen of its own in the same colours as the bag. Four are in 3D: a loot box, a gate, a coin toss and a capsule machine
- Paid with an item, money, donate points or points, and with several ways the player chooses one in the window
- Prizes a player gets one time only. When one comes again it turns into points for the exchange
- Shops with offers of the week, things that are always there, things for an event, and a market with six cards and a discount for every player
- Prizes are items, weapons, money, vehicles, points of other scripts, a draw out of another list, or nothing
- Opened with an item, at a machine in the world, or by another script
- A guarantee after a number of tries. It starts over when luck was faster, or counts on. The chance can grow on the way there, the player can lock the prize they want, and several sets can share the count
- Prizes the server only has some of, down to a single one, and pools where every ticket is there once
- Limits for each set or single prize, by player, job or the whole server: for some hours, every day, week or month, or once ever. All of it survives a restart
- Several at once, with every chance shown to the player, or hidden
- A prize that is too heavy goes past the weight, waits for the player, or stops them before they pay. You choose, for each set and machine
- Machines only a few people can use at once, with a line for the others, and a window that closes when nobody touches it or when the time is up
- Opening hours, dates, jobs, grades and groups
- Animation, props, light, particles and sounds for every machine, and players close by see it
- Items with a [number of uses](../../[core]/raven_core/docs/item-uses.md) show a bar with what is left. Needs raven_core 3.22.0 or newer, everything else runs with an older one

Plain items like food stay in [raven_useitems](../raven_useitems/README.md). This one is for what has prizes in it.

## Safe with many players

- The server draws. A player sends which set they look at and how many, nothing else, and the page only plays what was drawn already
- Paying and drawing is one step. When something can not be taken, everything goes back
- Who closes the game while the picture runs gets the prize anyway, or finds it waiting
- What the server has only a few of is written to the database at once, counted openings together every 15 seconds
- Results travel as numbers, the texts and prizes stay on the client

## Requirements

- raven_core 3.7.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.9.0 or newer
- oxmysql
- Optional: [raven_garage](../raven_garage/README.md) 3.2.0 or newer for vehicles, [raven_notify](../raven_notify/README.md) for prompts and sounds, [raven_logs](../raven_logs/README.md) 1.7.2 or newer

## Install

```
ensure raven_lib
ensure raven_core
ensure raven_garage
ensure raven_gameshop
```

The tables are made on the first start, or run `sql/raven_gameshop.sql` yourself.

The sets in `config/sets` and the machines in `config/config.machines.lua` are examples. A set with an item your server does not have is turned off, and the console names the item at the start. An item that opens a set has to be in your items as well, `box_street` for example.

## The shop

`/gameshop` opens it, or a machine with `store = true`. It has no key at first: set `key`, or players choose one in the game settings. `anywhere = false` in `config/config.store.lua` leaves only the machines. The same file has the sections, what is big on the first page and which points stand on the left. A set of another script joins with `store = "boxes"`.

A set with `token = true` needs no item. What a player has of it is kept like points, and `{ box = "lucky", count = 3 }` gives some of them in a prize, a price or a package. For a script it is the name `box_lucky` in `addPoints`.

## Top up

Read this before you turn it on:

- The [rules of the platform](https://fivem.net/terms) do not allow selling in-game currency for real money, nor boxes with a random prize that are paid with real money or with bought currency, and Tebex is the only payment provider they allow. A server that breaks them can lose its key. This is why `Config.Topup.enable` is `false`
- Everything else in the shop works without it
- Whether you may take money this way where you live, and what tax it costs, is up to you as well

Packages, promotions and the ways to pay are in `config/config.topup.lua`, with every field explained there. Players can read that file, so no key belongs into it.

| `kind` | What the player does | Who checks it |
| --- | --- | --- |
| `promptpay` | Scans a QR code that has the amount in it, and hands in the slip | Slip service or staff |
| `bank` | Sends it to an account, or scans a picture of yours, and hands in the slip | Slip service or staff |
| `wallet` | Sends it to a TrueMoney number and hands in the slip | Slip service or staff |
| `voucher` | Hands in a TrueMoney gift link | TrueMoney, by an interface without documentation that can change any day |
| `link` | Opens your web shop outside of the game | Your web shop, see below |

A slip is handed in as a picture from the computer, by pasting it, by dropping it into the window, or as a link. The window reads the QR code in the picture and sends only its text, the picture never leaves the computer.

An order is good for `minutes`. A slip has to be from that time, for the right account and the right name, and its number counts once for the whole server. When you or a script accept an order, give the number of the transfer as well, and that slip is refused. Any other slip over the same money from that time goes to the staff instead of counting by itself. Another amount than the order brings points for what was really sent, or goes to the staff with `mismatch = "review"`.

### Slip services

Write this into a file only you can read, and `exec` it in the server.cfg. Always `set`, players can read `setr` and `sets`:

```
set raven_shop_slip "easyslip"
set raven_shop_slip_key "your key"
```

| `raven_shop_slip` | What it needs |
| --- | --- |
| `manual` | Nothing. Every slip waits for the staff, who look at the account and use `/shoporders` |
| `easyslip` | `raven_shop_slip_key` |
| `slipok` | `raven_shop_slip_key` and `raven_shop_slip_branch` |

Another service is one function in `config/functions/config.payment.server.lua`, with an example. Gift links need `set raven_shop_voucher_phone "08..."`, the number the money goes to. `Config.RedeemVoucher` in the same file is the request for them, so you can change it when it stops working.

Try every way with a small amount of your own before players see it.

### Tebex and other web shops

Give a package the command for the console of your server:

```
shoppackage {id} pack_starter {transaction}
```

`{id}` is a player id or an identifier, also for somebody who is not here. `{transaction}` is the number of the payment in the web shop, the same one never counts twice. `exports.raven_gameshop:grantPackage` does the same from a script.

## A set

Every `.lua` file in `config/sets` is loaded. This is a whole one:

```lua
AddSet({
    name = "summer_case",
    label = "Summer case",
    kind = "random",
    style = "reel",
    prizes = {
        { item = "food_bread", count = 3, weight = 60 },
        { account = "money", count = { 1000, 5000 }, weight = 35, rarity = "rare" },
        { vehicle = "sultan", weight = 5, rarity = "legendary", announce = true },
    },
})
```

The player opens it with the item `summer_case`. `item = "other"` takes another one, `cost = 500` another price, and `item = false` none at all, for a machine. Every field is explained at the top of `config/sets/boxes.lua`.

### Kinds and looks

| `kind` | What the player gets | `style` |
| --- | --- | --- |
| `all` | Everything in it, or what its `chance` lets through | `panel`, `box`, `lootbox`, `gate`, `cards` |
| `pick` | What they choose, `pick = 2` of them | `panel`, `choose`, `shop`, `market` |
| `random` | A draw by `weight`, `rolls = 3` out of one | `panel`, `box`, `lootbox`, `gate`, `cards` |
| `random` | One thing, always. `count = { 1, 3 }` is how many of it | `reel`, `slot`, `capsule`, `wheel`, `scratch`, `sticks`, `board`, `coin` |

Without a `style` it is `panel`, see `Config.Styles`.

| `style` | What it is |
| --- | --- |
| `panel` | A small window for all three kinds. A light runs over the things in a draw and stops at one |
| `box` | A gift box in the middle of the screen, the things inside circle around it. No window at all |
| `lootbox` | 3D: a crate shakes, the lid flies off and the prizes shoot into the sky. The crate is gone and they land on four stands |
| `gate` | 3D: a seal turns, a double door opens and the prizes come out of the light |
| `coin` | 3D: the player calls heads or tails, then the coin is tossed |
| `reel` | A band from edge to edge, the prizes roll by and stop at one |
| `slot` | A slot machine with 3 to 5 reels and 1 or 3 rows, `slot = { reels = 5, rows = 3 }` |
| `capsule` | 3D: a machine to turn, a ball comes out, rolls over the floor and opens |
| `wheel` | A wheel as wide as the screen |
| `cards` | A fan of cards, dealt for the player to turn over |
| `scratch` | A ticket the player scratches |
| `sticks` | A cup of sticks, one jumps out and a slip with the fortune unrolls |
| `board` | A wall of numbered tickets for the whole server. Needs `pool` |
| `choose` | The things side by side over the whole screen, the chosen one grows |
| `shop` | Shelves with prices, one for each part: what changes, what is there for some time, what is always there |
| `market` | A row of tall cards face down, the player turns them over. Needs `rotate` |

In `coin` the side a player calls changes nothing about the chances, the server draws by `weight` like everywhere else. A prize lands on the called side and a `nothing` on the other one, so give the set a blank.

Where the game can not draw 3D, those four show the small window instead. The 3D is only drawn while the window is open.

### Ways to pay

`cost` is one price. `ways` is a list of them, and the player chooses in the window. The first one they can pay is chosen at the start:

```lua
cost = 1000,
cost = { { item = "case_key" }, { donate = 5 } },          -- both together
ways = { 1000, { donate = 25 }, { points = 60 } },         -- one of the three
```

It works in a set, in a machine, where it takes the place of what the set says, and in a single prize of a `pick` set, which is a shop then. `donate = 25` is short for `{ custom = "donate", count = 25 }`, and the same goes for every name in `Config.Customs`. A window without a page, and `instant`, take the first way.

### Points and donate points

Both are kept by this resource, and they have nothing to do with each other:

- `points` come from what a player had already. Give a prize `once = true` and they win it one time only, and not when they carry one already. When it comes again they get the points in `Config.Duplicates` for its rarity. `once = 80` is a number of its own, `once = 0` takes it out of the draw instead, and `held = true` only looks at what the player carries right now. It counts for the prize in every set, so `/shopreset` leaves it alone unless you write `once` at the end
- `donate` is what you give for a donation. The market takes it, and any set you want

```lua
exports.raven_gameshop:addPoints(playerId, 500, "donate")
exports.raven_gameshop:takePoints(playerId, 50, "donate") -- false when they have too few
exports.raven_gameshop:getPoints(playerId, "donate")
```

An identifier works in place of the player id for somebody who is offline, as long as there is such a player, so a web shop can run `shoppoints <identifier> donate 500` in the console. If another script counts your donations, take `saved` away in `Config.Customs` and write three lines in `config.custom.server.lua`. More currencies are more entries with `saved = true`.

### A shop

A `pick` set where every prize has a price. Each prize says how long it is there:

```lua
AddSet({
    name = "shop_points",
    label = "Point exchange",
    kind = "pick",
    style = "shop",
    item = false,
    rotate = { show = 3, every = "week", on = "mon", at = "06:00" },
    prizes = {
        { item = "med_bandage", cost = { points = 20 }, fixed = true },
        { item = "med_kit", cost = { points = 60 }, limit = { count = 3, every = "week" } },
        { item = "trophy", cost = { points = 500 }, open = { after = "2026-12-24", before = "2027-01-03" } },
        { vehicle = "sultan", cost = { points = 2500 }, once = 0 },
        -- more than rotate shows
    },
})
```

| Field | What it does |
| --- | --- |
| `rotate` | Shows some of the prizes and changes them every `"hour"`, `"day"`, `"week"` or `"month"`, or after `days = 3` or `hours = 12`. `weight` says how often a prize is one of them |
| `fixed = true` | Always there |
| `open` | Only there for an event, with the time that is left |
| `limit` | How often it is sold, for a player or with `per = "server"` for all of them |

`rotate = { show = 6, every = "week", personal = true, off = { 10, 60 }, buy = 1 }` is a market: six offers of its own for every player, 10 to 60 percent off, each sold once. The offers come from the date and the player, so a restart does not change them, and nobody gets new ones by coming back. `rotate` works in a draw as well.

### Only at an event

`atMachine = true` in a set with an item: using the item tells the player where to go, and it only opens at a machine that has the set. With `open` in the machine it is an event, and `ped` or `object` is what stands there. `box_holiday` with its key and `stand_holiday` are an example. The items `box_holiday` and `key_holiday` have to be on your server.

### Guarantee

`guarantee = { after = 50, rarity = "legendary" }` gives a legendary prize with the 50th at the latest.

| Field | What it does |
| --- | --- |
| `prizes = { "adder" }` | Names the prizes instead of a rarity |
| `reset = true` | When left out: it starts over when one comes by luck |
| `reset = false` | It counts on, so it comes every 50th for sure, however lucky the player was in between |
| `choose = true` | The player locks the one they want |
| `soft = { from = 40, add = 5 }` | 5 percent more with every try from the 40th on |
| `name = "banner"` | Shares the count with other sets of the same name |
| `hide = true` | Counts, but does not tell the player |

### Only some for the whole server

`stock = 1` in a prize makes it the only one there is. When it is won it is out of the draw for everybody and the window says so. `/shopreset crown all` puts it back.

`pool = true` makes a set of a fixed number of tickets out of the `stock` of every prize. Each one can only be drawn once, so the chances change with every ticket. `pool = { refill = true, last = { item = "trophy" } }` fills it up again and gives something extra for the last one.

### When it does not fit

`Config.WhenFull` is for all of them, `full = "wait"` for a set or a machine:

| | |
| --- | --- |
| `"over"` | The player gets it anyway, past the weight and the limit of the item |
| `"wait"` | What fits goes into the bag, the rest waits in the database until there is room. The player takes it from the window of any set |
| `"check"` | It only opens when the most that could come out would fit. With several prizes at once this is close, not exact. What does not fit after all waits like with `"wait"` |

A vehicle the garage refuses and a weapon the player has already always wait. `instead` in a weapon gives something else to who has it.

### How often and when

```lua
limit = { count = 3, every = "day", at = "06:00" },
open = { from = "20:00", to = "23:00", days = { "fri", "sat" } },
jobs = { police = 2 },
require = { groups = { vip = true } },
```

`limit` counts for the player, `per = "job"` or `per = "server"` for all of them. `{ count = 5, hours = 24 }` starts over 24 hours after the first one, `{ count = 1, ever = true }` never. A list has several.

## A machine

Machines are in `config/config.machines.lua`, with one set or several as tabs:

```lua
AddMachine({
    name = "stand_gacha",
    label = "Gachapon",
    sets = { "gacha_street", "gacha_crown" },
    points = { { coords = vector3(-1206.35, -1561.62, 4.61), radius = 1.5, heading = 35.0 } },
    people = 1,
    idle = 45,
    object = { model = "prop_gumball_01", ground = true },
    act = "turn",
    effects = { start = "coin", work = "rattle", won = "shine", rare = { "shine", "sparks" } },
})
```

### Turns and time

All of it is off until you write it down.

| Field | What it does |
| --- | --- |
| `people = 1` | How many can use one point at once. The others wait in line by pressing the key and hear their number |
| `queue = { turn = 30, open = true }` | Seconds a free place is kept for the next one, and whether the window opens for them. `queue = false` has no line |
| `idle = 45` | Closes the window after 45 seconds without a click, a key or a move of the mouse. A machine with `people` uses 60 when it says nothing, `false` never closes it |
| `time = 120` | Closes it after two minutes even when the player is busy. `{ seconds = 120, waiting = true }` only counts while somebody waits |

What was paid for is always shown and given first. `Config.Queue` and `Config.Window` are for all machines.

### Pictures in the world

`object`, `ped`, `marker`, `blip` and `title` are what stands there. `act` is what the player does, `effects` what everybody sees and hears at `start`, `work`, `won` and `rare`. The names are in `config.effects.lua`. `roam = { show = 1, minutes = 30 }` moves the machine between its points.

## Config

| File | What is in it |
| --- | --- |
| `config.general.lua` | Rarities, window, line, colours, sounds, pictures, vehicles, announcements, limits of requests, saving, logs, messages |
| `config.store.lua` | The store front, its sections, and the history |
| `config.topup.lua` | Ways to pay, packages and promotions |
| `config.machines.lua` | Machines in the world |
| `sets/*.lua` | The sets |
| `config.lists.lua` | Prizes several sets share, `list = "tools"` |
| `config.effects.lua` | Animations, lights, particles and sounds by name |
| `config.locale.lua` | Every text |
| `config.events.lua` | Names of the framework events |
| `config.database.lua` | Every query |
| `functions/config.framework.*.lua` | Every call to the framework |
| `functions/config.functions.*.lua` | Hooks: before and after an opening, dead or handcuffed, text, notification, sound |
| `functions/config.vehicles.server.lua` | How a vehicle gets into a garage |
| `functions/config.payment.server.lua` | Slip services and gift links |
| `functions/config.custom.server.lua` | Points of other scripts |

```lua
Config.Hooks.WillOpen = function(playerId, opening)
    return exports.my_skills:level(playerId) >= 5, "You need level 5 for this"
end

Config.Hooks.Opened = function(playerId, opening, prizes, paid)
    exports.my_quests:progress(playerId, "open_box", opening.count)
end
```

## Window

A set and a machine can have every option of `Config.Window` for themselves, `window = { speed = 2.0, each = true }`. `enable = false` gives the prizes at once and shows them as messages. `instant = true` starts at once when a player uses an item, without showing what is inside first.

`color = "#ffb340"` changes the accent of a set, `look = { scale = 1.1, colors = { ... } }` all of it. `theme = "crown"` puts the class `theme-crown` on the window for your CSS in `html/custom.css`.

Icons for `icon` and `Config.Customs`: `gift`, `coin`, `ticket`, `wheel`, `cards`, `question`, `star`, `heart`, `gem`, `game`, `box`, `bag`, `stack`, `car`, `key`, `pistol`, `shield`, `cash`, `bank`, `dirty`, `food`, `flask`, `medical`, `shirt`, `wrench`, `hammer`, `home`, `users`, `vault`, `lock`, `clock`, `grid`, `repeat`, `info`, `alert`, `dice`, `tag`, `qr`, `wallet`, `globe`. The address of a picture works too.

Pictures of items come from `raven_inventory`, those of vehicles from `raven_garage`. Other folders are two lines in the server.cfg:

```
setr raven_item_images "nui://my_inventory/html/images"
setr raven_vehicle_images "nui://my_garage/html/images"
```

The page is built from `web` with three (MIT), qrcode-generator (MIT) and jsQR (Apache-2.0), by `npm install` and `npm run build`. You only need that when you change it.

## Commands

| Command | What it does |
| --- | --- |
| `/shoppoints 12 donate` | Shows the donate points of a player |
| `/shoppoints 12 donate 500` | Gives them 500, `-500` takes them. An identifier works as well |
| `/gameshop` | Opens the shop |
| `/shoporders` | The top ups that wait for the staff |
| `/shoporders 12 ok` | The money of order 12 is there. `ok 50` when it was 50, `ok 50 015123456789ABC` with the number of the transfer |
| `/shoporders 12 no` | Refuses it |
| `/shoppackage 12 pack_starter 8841` | Gives a package that was paid somewhere else, 8841 is the number of the payment |
| `/shopreset crown` | Shows what the server still has of the set |
| `/shopreset crown all` | Starts its stock, guarantee and limits over for everybody |
| `/shopreset crown 12` | Starts the guarantee and limits of one player over. An identifier works for a player who is offline |
| `/shopreset crown 12 once` | The same, and what they can only win once |

Give the right to them with `add_ace group.admin command.shopreset allow` and the same for `command.shoppoints`, `command.shoporders` and `command.shoppackage`. `Config.ResetCommand`, `Config.PointsCommand`, `Config.OrdersCommand` and `Config.PackageCommand` rename them, `false` turns them off.

## Exports

### Server

| Export | What it does |
| --- | --- |
| `open(playerId, set, options)` | Opens the window for a player. `{ free = 3 }` lets them open three without paying and without limits |
| `give(playerId, set, count, options)` | Draws and gives it without a price and without the window. `{ show = true }` plays it for them. Returns `{ { kind, name, count }, ... }`, or `nil` when it did not work |
| `addSet(def)` | Adds a set, the same table as in `config/sets`. It goes away when your script stops |
| `removeSet(set)` | Takes such a set away again |
| `setEnabled(set, on)` | Turns a set off and on until the next restart |
| `getSets()` | `{ { name, label, kind, style, enabled }, ... }` |
| `getStock(set)` | What the server still has: `{ { name, key, stock, left }, ... }` |
| `getChances(playerId, set)` | The chances of a player right now: `{ { name, kind, percent }, ... }` |
| `getWaiting(playerId)` | What waits for a player: `{ { kind, name, count }, ... }` |
| `getQueue(machine, point)` | `{ users = { ... }, line = { ... } }` with the player ids at a machine with `people` |
| `getPoints(who, name)` | How many points a player has. `who` is a player id or an identifier, `name` is `"points"` when left out |
| `addPoints(who, count, name)` | Gives some, `true` when it worked |
| `takePoints(who, count, name)` | Takes some, `false` and nothing taken when there are too few |
| `openStore(playerId)` | Opens the shop for a player |
| `grantPackage(who, package, ref)` | Gives a package that was paid somewhere else. `ref` is the number of the payment, the same one counts once. Returns the number of the order, or `false` and why |
| `completeOrder(id, amount, ref)` | The money of an order arrived, for a program of yours that hears from your bank. `ref` is the number of the transfer as a slip shows it. Returns `true`, or `false` and why |
| `getOrders(who, rows)` | The top ups of a player: `{ { id, package, channel, amount, points, status, created }, ... }` |
| `reset(set, who, once)` | Like the command. `who` is a player id, an identifier, or `nil` for everybody. Returns how many counters |

Exports that read counters wait for the database the first time, call them in a thread or an event.

### Client

| Export | What it does |
| --- | --- |
| `open()` | Uses the machine the player stands at. `true` when the request was sent |
| `openStore()` | Opens the shop, `true` when the request was sent |
| `close()` | Closes the window, and the shop. What was paid for is given anyway |
| `getOpen()` | Name of the set in the window, `nil` otherwise |
| `block(state)` | `true` takes machines and boxes away, for example in handcuffs. They come back when every script that took them gave them back or stopped |

## Logs

Sent to [raven_logs](../raven_logs/README.md) in the category `gameshop`, or to `Config.DiscordLogs` of the core without it.

| Title | When |
| --- | --- |
| `Opened` | A player opened something |
| `Big prize` | The same with a prize from `Config.BigFrom` on |
| `Bought` | Something from a shop or the market |
| `Waiting` | Prizes that did not fit, and wait |
| `Taken` | A player took what waited, and what still waits |
| `Points` | A script or the command gave or took points: who did it, how many there were and how many there are |
| `Order`, `Order cancelled` | A top up was started, or given up |
| `Top up` | Money arrived: the amount, who sent it and from which bank, the number of the transfer, the service that checked it, the promotions and what it brought |
| `Gift link` | A gift link was used up, with its amount |
| `Slip refused` | What was on it, and why it does not count |
| `Review`, `Order refused` | An order for the staff, and one they said no to |
| `Reset` | Stock, guarantee or limits were started over |

The first three say the set with its kind and look, the machine and point or the script that gave it, what was paid and how much of it is left, every prize with its amount and rarity, whether it was guaranteed, points in place of what the player had, how many the server still has, what was off the price, and how far the guarantee is. The same is in the data of the log, to search in it. `Config.Logs` turns a title off.

The console shows mistakes in the config, prizes that could not be given, and openings from far away from a machine when nobody else was told. Those openings, and slips that belong to another player, go to the [anti-cheat of the core](../../[core]/raven_core/docs/anticheat.md) as `gameshop`: a log until its `Actions` say otherwise. Switch the lines in the [console settings of the core](../../[core]/raven_core/docs/console.md).
