# Changelog

All notable changes to raven_economy. Versions follow [semantic versioning](https://semver.org).

## [1.9.1] - 2026-12-30

### Fixed
- Leaving the character closes the shop and the price guide and takes the places on the map away. They stayed on the screen over the selection of the characters, and the next one could not always open a shop at once

`playerLogout` in `config.events.lua` is the event of the framework for it. A file without it uses the one of raven_core.

## [1.9.0] - 2026-12-30

### Added
- Items with a number of uses show the bar with what is left and the picture of the piece. Needs raven_core 3.22.0 or newer, with an older one and for every other item nothing changes

## [1.8.0] - 2026-12-29

### Changed
- A deeper look for the shops, the price guide and the gang tickets: a window with two edges and light from its corners, round buttons, lit offers, bars in one plain color with round ends
- Success and warning colors of `Config.Look` also reach the light behind the badges and the button
- Nothing changes in the config, the exports or the messages to the page.

## [1.7.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `sea_mackerel` for `work_fish_1` and `mat_scrap` for both kinds of scrap steel. Keep your own config when your server has the old names, or rename the items yourself
- The shops are called Seafood buyer and Fish buyer, with the ids `buyer_seafood` and `buyer_fish`. The other examples have ids of the same kind, like `shop_corner` and `buyer_fence`
- Limits, stock and tickets are kept under the id of a shop and an offer, so a server that is running keeps its ids

### Fixed
- The premium contract asks for `card_vip`, the name every other script uses
- The seafood order fits into a bag of 30

## [1.7.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.7.0] - 2026-12-25

### Added
- An exchange can give tickets to the gang of the player: `get = { { tickets = 3 } }`, alone or next to items and accounts. It needs raven_gangsystem 1.6.0 with tickets on there, and the player needs the right `ticket_trade`. Without the gang system these offers are hidden and refused
- A shop with such an offer opens as one large ticket: on the left what is handed in, on the right what the gang gets and how many tickets it has, below it a row of small tickets to pick an offer. Somebody who cannot earn tickets sees why. Shops without such an offer look as before
- `Config.GangTickets` turns these offers on or off, and `config/functions/config.gangs.server.lua` is the place for another gang script
- While a shop has such an offer, raven_gangsystem 1.7.0 or newer hides its own page for handing in things
- A commented example in `config/shops/examples.lua`

To use it with a config you already changed, copy `Config.GangTickets`, the new file `config/functions/config.gangs.server.lua` and the new texts in `config.locale.lua` (`no_gang`, `gang_right`, `tickets_full`, `ui.tickets`, `ui.time_d`, `ui.time_h`, `ui.time_m`, `ui.time_s`). Without `Config.GangTickets` offers with tickets stay off.

### Fixed
- The units of a countdown come from `config.locale.lua`, and an item without a picture shows the first consonant of a Thai name
- A long name in an offer no longer pushes the detail pane past its edge
- Closing the window, changing the offer and changing texts move at their set speed in the game, before they were almost instant
- The answer of a trade that arrives while another shop is open no longer changes that shop on the page
- "Done" on the button stays its full time after two trades in a row

## [1.6.2] - 2026-12-23

### Changed
- Trades are in the history of the player in raven_logs 1.9.0. In a config you already changed, copy `Config.FrameworkLog` from the new `config.framework.server.lua`

## [1.6.1] - 2026-12-23

### Changed
- The text of a point tells raven_notify where the point is, so it can float over it: `Config.Prompt.place = "world"` in raven_notify 1.2.0

## [1.6.0] - 2026-12-23

### Changed
- Offers with items that do not exist are told in one line for each shop, and again only when the missing items change
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md). The start table shows the number of shops and offers
- Needs raven_core 3.7.0

## [1.5.0] - 2026-12-22

### Changed
- `ShowText` and `HideText` use `raven_notify` while it runs, before `esx_textui`. To get this in a config you already changed, copy the two hooks from the new `config.functions.client.lua`

## [1.4.0] - 2026-12-22

### Added
- Hooks `EnteredPoint`, `ExitedPoint`, `Opened`, `Closed`, `WillTrade`, `OnTrade`, `PropSpawned` and `PropRemoved` on the client, `CanUse` on the server
- Shops take a `ped` with an animation and a `title` over the point
- `Config.UseWhileDead`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it
- `Config.Look`: size and colours of the window

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0
- Every framework call moved into `config/functions/config.framework.*.lua`, every event name into `config.events.lua` and every query into `config.database.lua`
- Copy the new config files together with the code: `config.database.lua`, `config.events.lua`, `functions/config.framework.*.lua` and the new `functions/config.functions.*.lua`, where `ShowText`, `HideText` and `Notify` are written out now
- The client builds the shop window from its own config. The server sends only what differs per player: counts, stock and locks
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are

## [1.3.0] - 2026-12-20

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.0.0. The points library for shop points now loads from `@raven_lib/` instead of `@raven_inventory/lib/points.lua`, and the manifest depends on raven_lib. Start raven_lib before raven_economy

## [1.2.0] - 2026-12-18

### Changed
- Needs raven_core 3.1.0, which enforces item limits in `addInventoryItem`. When the core refuses a trade's item for its limit, everything already taken is put back and the player sees the "cannot carry" message instead of "did not go through"
- Items put back during a refund pass `force`, so a refund never stops at the item limit
- The item list and the offers it allows resync as soon as the core reloads items (`esx:itemsRefreshed`). The `esx:items` state bag check stays as a fallback

## [1.1.1] - 2026-12-18

### Changed
- Docs and notes no longer name outside projects

## [1.1.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. It calls `exports.raven_core` and depends on raven_core, so the ledger keeps the shop as the place of each trade

## [1.0.2] - 2026-12-15

### Fixed

- Trades are refused with `inventory_locked` and a fresh view while raven_inventory holds the player (hands up, being searched or robbed), so a robbery victim cannot sell or exchange items away mid-robbery. The check goes through `exports.raven_inventory:isLocked`, which reads only server tables, and is skipped when raven_inventory is not started

## [1.0.1] - 2026-12-14

### Fixed

- Usage writes now report failures, retry once after 3 seconds, and keep the player's cached usage until every write has finished
- Shop points without coords that have numeric x, y and z are skipped with a problem message, and a shop with no valid point left is skipped
- The UI closes at the same distance the server stops taking trades. `Config.CloseDistance` defaults to 2.0 and never goes past `Config.Slack`
- The price guide never lists missions as prices and counts every offer that is not a plain one item for money sell or buy (bundles like the seafood set, rotating offers, offers with a require, exchanges and missions) as an extra trade. Offers hidden while locked are left out
- Refused trades (unavailable, locked, limit, stock, done, sold out) send back a fresh view, and the UI asks for a new view when an offer reset or the shop rotation passes
- A trade result no longer shows on another offer picked while it was running, and the working state stays on the offer that started it
- The refresh after a reset uses its own limit of one per second instead of the trade rate limit, and retries after 2, 4 and 8 seconds when it gets no view
- Usage writes store the full count with `GREATEST` instead of adding to it, so a write that committed but reported an error is not counted twice on retry, and a late write from an older period cannot roll a row back
- Shop points accept `vector4` coords and any value with numeric x, y and z again. They are turned into `vector3`, and `w` becomes the heading when the point has none

## [1.0.0] - 2026-12-14

### Added

- Shops configured per point as lists of offers: any mix of items and accounts given for any mix of items and accounts, with `sell` and `buy` short forms
- Normal shops, exchanges, daily missions and rotating missions from one config shape, replacing the old seafood and fish shop scripts
- Per player limits and shared stock that reset daily, weekly or never at a set time, stored in SQL (`raven_economy_usage`, created on start)
- Requirements per shop and per offer in the core format (jobs, grades, duty, groups, ranks, items), plus `level` through a hook
- Server checks on every trade: offer, amount, distance, requirement, limit, stock, inputs held and room for outputs; rate limit and one trade at a time per player
- Trades move everything or nothing: each step is checked by its result and undone on failure
- Trade logs to raven_logs (`economy`) or `ESX.DiscordLog`, and the core item ledger place `economy:<shop>`
- Price guide with waypoints to shops and gathering spots
- New Svelte 5 UI in the raven glass style shared with raven_inventory and raven_garage: tabs, search, offer cards, detail pane, amount stepper, skeleton loading and browser mock data
- `getRemaining` and `resetUsage` exports, `economy_reset` command
