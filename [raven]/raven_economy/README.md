<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_economy</h1>
<p align="center">Shops, sell points, exchanges and daily missions, all from one kind of offer.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#server-exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/economy.webp" width="860" alt="A buyer of seafood"></p>
<p align="center"><sub>A buyer of seafood. The names and numbers are samples.</sub></p>

Shops, sell points, item exchanges and daily missions for raven_core, all from one resource and configured per shop point.

## Features

- One shape for every kind of point: a shop is a list of offers, and an offer turns what the player gives into what the player gets. Each side is any mix of items and accounts
  - a normal shop: buy and sell items for money
  - an exchange: "3 stone and 2 scrap steel and 150 cash give 1 steel part"
  - a daily mission, once per player per day, or a handful of missions that take turns each day
  - each player their own limit, a shared stock for the whole server, or both
  - any account per shop or per offer: `black_money` pays dirty money
- Tickets for the gang of the player as the reward of an exchange, next to items and accounts, with [raven_gangsystem](../raven_gangsystem/README.md) (optional)
- Limits per player and shared stock reset daily, weekly or never, at a time you choose (per offer if needed). Usage is stored in SQL (`raven_economy_usage`, created on start), so a restart does not reset anything
- Who may open a shop or use an offer uses the core requirement format: jobs and grades, duty, groups, ranks (VIP), items (a VIP card), plus `level` through a hook
- The server decides everything: the offer, the amount (whole numbers up to `max`), the distance to the shop point, the requirement, the limit and stock, and that the player has every input and can carry every output. The client only sends the shop, the point, the offer and the amount
- A trade is one unit. Inputs are taken, outputs are given, and every step is checked by reading the count or balance before and after it, not by trusting return values. When a step fails, everything already moved goes back. A refund that cannot complete is printed and logged
- No trades while raven_inventory holds the player (hands up, being searched or robbed). Checked on the server through `exports.raven_inventory:isLocked`, skipped when raven_inventory is not running
- Rate limit per player, one trade at a time per player, and the in-memory counters for limits and stock are checked and updated without any wait in between, so a burst of requests (from one player or many) cannot go past a limit or the stock
- Item history: trades carry `economy:<shop>` as the place in the core ledger, so raven_logs can trace items through a shop
- Logs every trade to raven_logs (`economy` category) or to `ESX.DiscordLog` when raven_logs is not running
- Price guide (`/economy`, `=` by default): every shop that is not hidden with its sell and buy prices, a waypoint to each shop and a Find button for where an item is gathered
- Peds, props, markers and blips per shop point, drawn only near the player
- Items with a [number of uses](../../[core]/raven_core/docs/item-uses.md) show a bar with what is left. Needs raven_core 3.22.0 or newer, everything else runs with an older one

## UI

Svelte 5 in `web/`, built into `html/`. It uses the same glass look and tokens as raven_inventory and raven_garage (`web/src/styles/raven.css` and `motion.css` are copies of the inventory files; `recipes.css` adds the text swap, accordion and shimmer recipes from transitions.dev that the inventory does not use yet): a see-through frame, panels at about 72%, lightly tinted cards, solid controls.

- Tabs for All, Sell, Buy, Exchange and Missions, shown only when the shop has them, with a sliding pill
- Search; the grid reorders smoothly when it filters
- Offer cards laid out like inventory items: status chip, item picture in a fixed square, name, what you hold, and the price. Exchanges show their inputs as small pictures and the reward
- A detail pane: what you give (with what you have), what you get, limits and the reset countdown, an amount stepper with Max, and the confirm button that shows progress and then Done
- Balances next to the shop name change with a short number animation after a trade. Money of a million or more is shortened ($1.25M) with the full amount in the tooltip
- Skeleton cards while the server answers, then a cross-fade into the content
- Item pictures from the replicated convar `raven_item_images` (default `nui://raven_inventory/html/img/items`), with initials when a picture is missing
- Accent blue only for the selected card and the confirm button; amber for limits and dirty money, green for cash, red for sold out and missing inputs
- Local fonts only, no network requests, `prefers-reduced-motion` turns motion off

Build it after changing anything in `web/`:

```sh
cd web
npm install
npm run build     # writes ../html
npm run dev       # browser preview with mock shops (buttons at the top left)
```

In the browser preview `?shop=corner` (or `harbor`, `fence`, `yard`, `guide`) opens that mock first. `yard` has offers with gang tickets, and `&gang=member`, `&gang=none` or `&gang=long` shows it without the right, without a gang and with a long name. `&more` adds offers until the row scrolls and the search is there.

The rules of the page have tests: `node --test tests/*.test.mjs` in `web/`.

## Requirements

- raven_core 3.7.0 or newer
- oxmysql
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer (shop points)
- raven_inventory (item pictures and the hands up and search lock)
- raven_logs (optional) for trade logs
- raven_gangsystem 1.6.0 or newer (optional) for offers that give gang tickets

## Install

1. Stop any other script that buys at the same places.
2. Add to `server.cfg` after oxmysql, raven_lib and raven_inventory:

   ```
   ensure raven_economy
   ```

3. Optional: `set raven_logs_economy "<webhook>"` for a Discord copy of trades.

The two old resources are already set up in `config/shops/economy.lua` and `config/shops/fish.lua` with the same places, props and prices. `config/shops/examples.lua` has one shop of each other kind, disabled; change the items and places and set `enabled = true`.

## Configuration

| File | What it sets |
| --- | --- |
| `config/config.general.lua` | Key, price guide and gathering spots, default max per trade, gang tickets on or off (`Config.GangTickets`), reset time and time zone, distance slack, rate limit, item picture path, account labels, messages (`Notify`), size and colours (`Look`), logs |
| `config/shops/*.lua` | Shops, one `AddShop({...})` each. Every field is listed at the top of `economy.lua` |
| `config/config.locale.lua` | Messages and UI text |
| `config/config.database.lua` | Every query of this resource |
| `config/config.events.lua` | Event names of the framework |
| `config/functions/config.framework.*.lua` | How the player, items, money, messages and logs are reached in the framework |
| `config/functions/config.gangs.server.lua` | Which gang gets tickets, who may earn them, and how they are added and taken back: `TicketGang`, `GiveTickets`, `TakeTickets`. `TicketTrade` hides the page of the gang window that does the same |
| `config/functions/config.functions.server.lua` | Hooks: `CanUse`, `CanTrade`, `OnTrade`, `GetLevel` |
| `config/functions/config.functions.client.lua` | Hooks: messages, text UI, stepping into and out of a point, can a shop open, opened, closed, before and after a trade |

### Offers

```lua
offers = {
    -- sell one item for 25 in the shop account
    { sell = "sea_shellfish", price = 25 },

    -- buy a pack of 5
    { buy = "food_water", price = 45, count = 5, id = "pack_water", label = "Water x5" },

    -- exchange, 10 per player per day and 300 for the whole server, resetting at 06:00
    {
        id = "make_parts",
        give = { { item = "mat_stone", count = 3 }, { item = "mat_scrap", count = 2 }, { account = "money", count = 150 } },
        get = { { item = "mat_parts", count = 1 } },
        limit = 10,
        stock = 300,
        resetAt = "06:00",
    },

    -- a daily mission for VIP rank holders or anyone carrying a card_vip
    {
        id = "deliver_vip",
        mission = true,
        require = { any = { { ranks = { vip = 1 } }, { items = { card_vip = 1 } } } },
        give = { { item = "sea_salmon", count = 10 } },
        get = { { account = "money", count = 12000 } },
    },
}
```

Give every offer that has `limit` or `stock` an `id`. Without one the id is built from the offer's items, so changing the items starts its count again.

Daily missions that change every day: give the shop `rotation = { pick = 2, resetAt = "06:00" }` and the missions `rotate = true`. The same two are picked for everyone in a day, and the pick is worked out from the date, so nothing is stored for it.

The `require` of a shop hides the shop's blip from players whose job does not match, and refuses to open it on the server. The `require` of an offer shows the offer locked with the reason, or hides it with `hideLocked = true`.

### Tickets for the gang

An exchange can give tickets to the gang of the player. `{ tickets = 3 }` goes into `get`, alone or next to items and accounts:

```lua
{
    id = "gang_scrap",
    label = "Scrap for the gang",
    give = { { item = "mat_scrap", count = 50 } },
    get = { { tickets = 3 } },
    limit = 20,
},
```

- Only a member with the right `ticket_trade` in raven_gangsystem can use it. The server checks that when the trade happens. Everybody else sees the offer locked with the reason, or not at all with `hideLocked = true`
- A shop with such an offer opens as one large ticket. The left side has what the player hands in, the right side what the gang gets and how many tickets it has, and the small tickets below pick the offer, those with gang tickets first. Other offers of the shop are in the same row. After a trade the right side tears off. While none of these offers can be seen, because of a rotation, `hideLocked` or a missing gang system, the shop opens with the usual page
- The trade is still one unit. When the gang cannot take every ticket, because tickets were turned off, the gang is gone or it would have more than the most it can have, the player gets everything back
- With raven_gangsystem 1.7.0 or newer the page for handing in things in the gang window is hidden while a shop has such an offer, so players have one place for it. It is there again when this resource stops
- Without raven_gangsystem, or with tickets off there, these offers are hidden and refused, and the rest of the shop works as before. `Config.GangTickets.enabled = false` leaves them out of every shop
- In a shop with a `rotation` an offer with tickets and `rotate = true` takes its turn also while it is hidden. Without a gang system set `Config.GangTickets.enabled = false`, then the others take all turns
- The price guide lists prices in money, so it leaves these offers out
- A player who is in more than one gang earns for the first one where they have the right

Tickets can only be a reward. An offer with `tickets` in `give` is skipped with a warning. For another gang script change the functions in `config/functions/config.gangs.server.lua`. `GiveTickets` and `TakeTickets` answer how many tickets were moved, not how many the gang has.

## Your own notifications and text UI

Every message goes through `Config.Hooks.Notify`, and the text at a point through `ShowText` and `HideText`, in `config/functions/config.functions.client.lua`. Put your own script there, nothing else has to change:

```lua
Config.Hooks.Notify = function(text, kind, code)
    exports.my_notify:Show(text, kind)
end

Config.Hooks.ShowText = function(text, point)
    exports.my_textui:Show(text)
end

Config.Hooks.HideText = function(point)
    exports.my_textui:Hide()
end

-- runs after the text at the point is hidden
Config.Hooks.ExitedPoint = function(point)
    exports.my_textui:Show("See you again")
end
```

`code` is the key of the text in `config.locale.lua`. `Config.Notify` sets how long a message shows, or hides one. The server sends only the number of a text, the client reads it from its own `config.locale.lua`.

## Server exports

| Export | Arguments | Returns |
| --- | --- | --- |
| `getRemaining` | `playerId, shopId, offerId` | `{ left?, stock?, reset? }` for that player now |
| `resetUsage` | `shopId, offerId, identifier?` | Clears one player's count, or every count and the stock when `identifier` is nil |

`economy_reset <shop> <offer> [playerId]` does the same from the console or for admins (`command.economy_reset` ace, which `group.admin` has through `command allow` in `server.cfg.example`).

Client export `isOpen()`.

## Choices made

- **One offer model instead of separate shop, exchange and mission code.** Selling, buying, exchanging and missions are all "give these, get those", so limits, logs, checks and the UI work the same everywhere. `sell` and `buy` are short forms of it.
- **A bonus for a full set is an exchange offer.** One of each seafood is an offer of its own that pays 625 instead of 5 x 25. The server never takes a total or a bonus from the client.
- **Limits are counted in memory and written to SQL after each trade.** The count is checked and raised with no wait in between, which is what keeps concurrent trades inside the limit. Each write stores the full count from memory and keeps the higher of the stored and written count in the same period (`GREATEST(used, n)`), so a retried write never counts twice and a write that arrives late never lowers the count. Memory is the source for a player's rows because they are read once when the player first opens a shop and kept until the player leaves and every write has finished. The shared stock rows (`owner = '*'`) are read once at start, so two servers on one database do not share stock live; with `GREATEST` the stored stock is never lowered by either of them. A crash can lose at most the writes that were still in flight, and trades that were waiting for gang tickets. When this resource or raven_gangsystem is stopped during such a trade, the console and the log name it, so the staff can look whether the tickets were saved.
- **Every give and take is checked by its result.** The trade reads the count or balance before and after each step, so a script that overrides an xPlayer method and returns nothing cannot fool it.
- **Tickets are added before the other rewards.** The gang system saves them before it answers, so the trade waits there, and nobody gets anything until they are in. The limit and stock it uses are held during that time and are free again when the trade is undone. If added tickets ever cannot be taken back, what was given for them stays away too. When the player leaves during that moment the gang keeps the tickets, but other rewards of the offer cannot be handed over, and a trade that is undone cannot give anything back. The console and the log name what is missing in all these cases, for the staff.
- **Weekly resets are on Monday.** Times follow the server clock unless `Config.Reset.utcOffset` is set.
- **Example shops start disabled** so that a fresh install only opens the two buyers of seafood and fish.
- **Limits belong to the xPlayer identifier.** With `Config.Multicharacter = false` that is the license, so a player has one count. With multicharacter on, each character has its own count.
- **The item list comes from the core after it loads.** The resource waits for the core to finish reading the `items` table and reloads when the core publishes a new item list, so offers are not dropped on a cold start. Offers that name an item missing from the table are skipped with a warning.
- **Balances are compared with a small tolerance (0.005)** when a step is checked, so an account that keeps decimals does not fail a correct trade.
