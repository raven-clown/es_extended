# Changelog

All notable changes to raven_logs. Versions follow [semantic versioning](https://semver.org).

## [1.29.0] - 2026-12-30

### Added
- Staff who turn the voice of a player off or on are written down with who, whom and for how long, from raven_voice and pma-voice. From the console or a script the log says so, it has no name then. `Config.Record.Mutes = false` turns it off
- Calls for the police, the medics or another service on raven_phone 1.11.0 or newer: who called, who took it, when it waits again and when it was closed, with who closed it on the phone or who was there. Callers who hide their number are named too, the log says it was hidden. The logs of one request are one click away. `Config.Record.Requests = false` turns it off
- `Config.About` knows raven_process (place and recipe), raven_garden (plant) and raven_travel (where to), so everything around one of them opens from the logs that name it
- The page names the new links and gives the new categories a colour

### Fixed
- Long event names on the page were cut off in the middle of a letter. The column is wider and what does not fit ends with dots

To get the new logs in a config you already changed, copy the new lines of `Config.About`, `Config.Record` and `Config.Labels` from `config/config.general.lua` and the new events from `config/config.events.lua`. Without the texts nothing new is written and everything else goes on as before

## [1.28.0] - 2026-12-30

### Added
- A category `travel` for raven_travel, kept 30 days in SQL. `discord = true` also sends it to `raven_logs_travel`. To get it in a config you already changed, copy the line into `Config.Categories`

## [1.27.0] - 2026-12-30

### Added
- A category `process` for raven_process, kept 60 days in SQL. `discord = true` also sends it to `raven_logs_process`. To get it in a config you already changed, copy the line into `Config.Categories`. Without it these logs use the `default` category
- `Config.History.Watch.Events` marks players with `process:suspicious` or `process:high_output`

## [1.26.0] - 2026-12-30

In a config you already changed:
- Copy the line `garden` of `Config.Categories` from `config/config.general.lua` when you use raven_garden

### Added
- Category `garden` for raven_garden

## [1.25.0] - 2026-12-29

### Added
- A category `rewards` for raven_rewards, kept 90 days in SQL. `discord = true` also sends it to `raven_logs_rewards`. To get it in a config you already changed, copy the line into `Config.Categories`

## [1.24.0] - 2026-12-29

### Changed
- A deeper look for the log page, dark and light: light from two corners, cards and sunken panels, round buttons, tabs and fields. The bars of the charts are plain with round ends
- The chips of an item record have room to be read
- Nothing changes in the config, the exports, the keys or the address of the page

### Fixed
- The calendar button in the fields for a time could not be seen in the dark look

## [1.23.0] - 2026-12-27

### Added

- On a server without raven_core the console says at the start which version runs, what was loaded and whether a newer version is out, next to a small raven. Several scripts share one report. `Config.StartReport` in `config/config.general.lua` turns the raven or the question for updates off, or leaves the script out of the report

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back

## [1.22.0] - 2026-12-27

In a config you already changed:
- `Config.About.police` in `config/config.general.lua` has the new link `plate`. Without it a vehicle an officer put somebody into is not linked
- Three config files are new: `config/config.city.lua`, `config/config.database.city.lua` and `config/functions/config.city.server.lua`

### Added
- The page of a player shows who they are in the city: gang now and before with when, why and by whom, job now and every change with who gave it and hours on duty, phone numbers and who they talk to most, police records and whether they are wanted, bank accounts and open bills, and their vehicles. A click opens the logs of that gang, job, account, bill or vehicle
- Calls and chats of a player, read from raven_phone 1.9.0, with pictures, places and messages that were taken back
- A key of their own for each staff member (`Config.Staff`, `raven_logs_key_<name>`) with a role that says what they see (`Config.Roles`). Chats can only be read with such a key, and each reading is written to the log with the name
- Every part has its own switch in `Config.City.Parts`, and a part whose script does not run is not on the page

## [1.21.0] - 2026-12-27

In a config you already changed:
- Copy the line `clothes` of `Config.Categories` and of `Config.About` from `config/config.general.lua` when you use raven_skin. Without it the logs stay under `default`

### Added
- Category `clothes` for raven_skin, kept for 90 days and not sent to Discord. An outfit that was sent, given or copied shows up on the page of the player it was about too, and a locked piece has a page with who locked and unlocked it

## [1.20.1] - 2026-12-26

### Fixed
- The hourly count of all money and items stops for a moment after every 50 rows, before it did a page of 200 in one go

## [1.20.0] - 2026-12-26

In a config you already changed:
- The logs of raven_gangsystem and raven_phone now have a category of their own. They are kept for 180 and 60 days and not sent to Discord, before they followed `default`
- Copy the lines `gang` and `phone` of `Config.Categories` and the new `Config.About` from `config/config.general.lua`
- Copy the line `accounts` of `Config.EconomyPlaces` and the new `Config.DatabaseEconomyHeld` from `config/config.database.lua` when you use raven_banking

### Added
- Logs of the bank, bills, police, council, agencies, medics, gangs and item sets show up on the page of the player they happened to, not only of who did it. For transfers and changes of members that needs raven_banking 1.7.2, for gangs raven_gangsystem 1.9.1
- Bank accounts, bills, cases, charges, matches, gangs and orders have a page of their own with everything around them, when the resource sends their number with its log. Paid bills need raven_billing 1.2.3. `Config.About` says what is linked and can be changed for each category
- Categories `gang` and `phone`. Their logs went to `default` before
- Economy: money in shared, savings, job and gang accounts of raven_banking counts as money in the city. With raven_banking 1.7.2 money that goes into an account is put away and not used up, and fees of the bank count as gone
- A balance that does not add up in raven_banking is a hint on the page of the player

### Changed
- The list of players opens faster with many players, with an index that is added at the start

### Fixed
- The search button no longer hangs over the edge of the filters when the date fields are wide
- Addresses that tried a wrong key are forgotten once their time is over
- A vault with much money in it is no longer a hint that the money came from one other player, and it opens its own page

## [1.19.0] - 2026-12-26

In a config you already changed:
- Copy the line `police` of `Config.Categories` from `config/config.general.lua` when you use raven_police

### Added
- Category `police` for raven_police

## [1.18.0] - 2026-12-26

In a config you already changed:
- Copy the line `battleworld` of `Config.Categories` from `config/config.general.lua` when you use raven_battleworld

### Added
- Category `battleworld` for raven_battleworld

## [1.17.0] - 2026-12-26

In a config you already changed:
- Copy the line `council` of `Config.Categories` from `config/config.general.lua` when you use raven_council

### Added
- Category `council` for raven_council

## [1.16.0] - 2026-12-26

In a config you already changed:
- Copy the line `agency` of `Config.Categories` from `config/config.general.lua` when you use raven_agency

### Added
- Category `agency` for raven_agency

## [1.15.0] - 2026-12-25

In a config you already changed:
- Copy the lines `ambulance` and `hold` of `Config.Categories` from `config/config.general.lua` when you use raven_ambulance or raven_hold

### Added
- Categories `ambulance` for raven_ambulance and `hold` for raven_hold

## [1.14.0] - 2026-12-25

In a config you already changed:
- Copy the line `market` of `Config.Categories` from `config/config.general.lua` when you use raven_market

### Added
- Category `market` for raven_market

## [1.13.0] - 2026-12-24

In a config you already changed:
- Copy the line `billing` of `Config.Categories` from `config/config.general.lua` when you use raven_billing

### Added
- Category `billing` for raven_billing

## [1.12.0] - 2026-12-24

In a config you already changed:
- Copy the line `banking` of `Config.Categories` from `config/config.general.lua` when you use raven_banking

### Added
- Category `banking` for raven_banking

## [1.11.0] - 2026-12-24

In a config you already changed:
- Copy the line `radio` of `Config.Categories` from `config/config.general.lua` when you use raven_radiolist

### Added
- Category `radio` for raven_radiolist

## [1.10.0] - 2026-12-23

In a config you already changed:
- Take the new `config/config.database.lua`, it creates the tables of the Economy view. Without it the view stays off and the console says so
- Copy `Config.Economy` from `config/config.general.lua` to change its settings, without it the defaults are used

The records you already have are added up in the background after the first start. The view says how far it is

### Added
- Economy view: charts of the money, items and weapons that came in and went out, for the whole city or one player, by script, item, account and time
- What the city has now, who has the most, and how that changes over time
- Charts of the money of a player on their page
- Export `economy`

### Changed
- The Back button of the browser works between the views opened from a chart

### Fixed
- When the database did not answer while old journal files were written back at the start, they waited for the next start. They are tried again every minute

## [1.9.0] - 2026-12-23

In a config you already changed:
- Take the new `config/config.database.lua`, it creates the table and the indexes the player history needs
- Copy the new categories, `Config.Record`, `Config.History` and the new `Config.Labels` from `config/config.general.lua`. A log of a category that is missing goes to `default` and to its Discord channel. Without `keys` and `fashions` that is every use of a key of someone else's car and every change of clothes
- Copy the new events from `config/config.events.lua` and `Config.FrameworkHoldings` from `config/functions/config.framework.server.lua`. Without them and `Config.Record` nothing is written down by raven_logs itself

The first start adds three indexes. With millions of item records that can take a few minutes, logs are kept meanwhile

### Added
- Players view: search a player and see everything they did in one list, with their accounts, money per script, items, trading partners and busiest hours
- A page for each vault, trunk, plate, job, group, rank and command with everything that names it
- Hints on the page of a player for a closer look, set in `Config.History.Watch`
- `Config.Record`: characters coming in and leaving with what they hold, jobs, duty, groups, ranks, staff commands and weapon skins are written down. Looks and dimensions can be turned on
- `refs` in `log` links a log to what it is about, kept in the new table `raven_logs_links`
- Exports `history` and `around`
- Categories `character`, `job`, `vault`, `trunk`, `inventory`, `keys`, `fashions`, `alljob` and `announce`
- `Config.Http.LockSeconds` and `Config.Http.Proxies`, `Config.Capture.MaxImageMb` and `MaxVideoMb`

### Changed
- `actor` and `target` can be somebody who is away, by license or identifier
- The time a player was last seen is when they left

### Fixed
- One death is written down once, however often the game reports it

## [1.7.2] - 2026-12-23

### Added
- `gameshop` category for raven_gameshop, kept 60 days in SQL. `discord = true` also sends it to `raven_logs_gameshop`. To get it in a config you already changed, copy the line from the new `config/config.general.lua`

## [1.7.1] - 2026-12-23

### Added
- `stealjobs` category for raven_stealjobs, kept 60 days in SQL. `discord = true` also sends it to `raven_logs_stealjobs`. To get it in a config you already changed, copy the line from the new `config/config.general.lua`

## [1.7.0] - 2026-12-23

### Added
- `crafting` category for raven_crafting, kept 60 days in SQL. `discord = true` also sends it to `raven_logs_crafting`. To get it in a config you already changed, copy the line from the new `config.general.lua`

## [1.6.0] - 2026-12-23

### Changed
- With raven_core 3.7.0 or newer, lines in the server console have a category and a part (`sql`, `discord`, `page`, `journal`, `pictures`) and are switched in [its `config/console.lua`](../../[core]/raven_core/docs/console.md). Without the core, errors and warnings are printed as plain lines

## [1.5.0] - 2026-12-20

### Added
- `route` export: give a category its own webhook from another resource, when its convar is not set. After a restart those logs wait for the webhook instead of going to the default channel
- `builtin` export: change the channel, title, color, picture and quiet zones of join, leave, death and chat logs, or keep one off Discord
- `log` takes a six digit hex color, `public` (the Discord message names no player), `image` (an https picture) and `discord = false`
- Chat logs with `Config.Chat`, off by default, and a `chat` category
- [`[compat]/nc_discordlogs`](../../%5Bcompat%5D/nc_discordlogs/README.md) and [`[compat]/azael_dc-serverlogs`](../../%5Bcompat%5D/azael_dc-serverlogs/README.md) keep older scripts logging here with their old config

### Changed
- Player and target sit side by side in Discord, under shorter headings
- With many webhooks, at most 10 messages are started and 4 backlogs are read at a time

## [1.4.0] - 2026-12-20

### Added
- `Config.Framework`: run with raven_core or ESX Legacy, or with neither
- `config/config.events.lua`, `config/config.database.lua` and `config/functions/config.framework.server.lua`, so framework events, queries and framework calls can be changed without touching the resource

### Fixed
- Character names are read from the new core after raven_core restarts

## [1.3.0] - 2026-12-20

### Added
- `config/config.capture.lua`: choose screencapture, screenshot-basic or your own function for pictures and clips. A link from your function is downloaded from the hosts you list and kept like any other file
- A log that should have had a picture and has none says why in its data, and the console warns once every ten minutes per reason
- In `auto`, screenshot-basic is tried when screencapture answers with no picture or its export fails

### Fixed
- Large pictures no longer run out of time while they are being saved
- The guard flags a client that does not answer capture tests only when another player's capture came through in the same minutes, and not right after the capture resource restarts
- A custom `ClientResource` that the server is not running is not asked for on players' games
- A player who leaves ends a screenshot still waiting on their game at once. A picture that already reached the server is still saved
- Only real picture and clip files are kept, and a half written file is removed

## [1.2.0] - 2026-12-20

### Fixed
- The flood limit is counted per player and category, so a burst in one category no longer folds anti-cheat, death or admin logs. Those categories are now set to `flood = false`
- A row the database refuses no longer holds back everything behind it. It is written to `deadletter.jsonl` with the reason
- A commit whose reply is lost is recognised on the retry instead of being stored a second time, for logs and item records
- Thai and other non-Latin titles keep their own event names, and long text is cut between characters
- The summary of a flood is capped, with the ten most frequent events
- Logs written back from disk after a database outage are sent to Discord without waiting for a restart. `fallback.jsonl` is read back even with the journal off
- A webhook that refuses its own settings (username, avatar, channel type) pauses with its logs kept, instead of marking every log refused. A request that gets no reply is given up after a minute
- A player who has just left is still identified on a log, with where they left, and a death right before a disconnect is logged
- With the journal off, item and vehicle records still in memory are sent when the resource stops
- A webhook pasted with quotes or spaces works. One that is not an https link keeps its logs waiting and says so on start

### Added
- A recorded clip is linked from the log's own Discord message too when that message has not gone out yet, or is sent again from SQL
- Warnings when the database, the disk or the queue cannot keep a record, with how many

## [1.1.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name, for anti-cheat flags and player lookups. The guard and the player lookup check that `raven_core` is started and call it directly. The README shows `exports.raven_core` for `ledgerContext` and `ledgerHolder`, which the `es_extended` compat resource does not forward

## [1.0.3] - 2026-12-14

### Added
- `economy` category for raven_economy trades, kept 90 days. Its Discord copy goes to `raven_logs_economy`, or to the default webhook when that is empty

## [1.0.2] - 2026-12-13

### Added
- `useitems` category for raven_useitems. It stays in SQL for 30 days and is not sent to Discord, since item uses are frequent. Set `discord = true` and `raven_logs_useitems` to copy it

## [1.0.1] - 2026-12-13

### Added
- `shot` on a log entry attaches a screenshot that was already taken with `capture`, so a screenshot of one player can sit on a log made by another (an admin)

### Fixed
- A player's character or Steam name could put a link, formatting or fake extra lines into the player block of a Discord log. Names are now shown as plain text on one line

## [1.0.0] - 2026-12-13

### Added
- SQL first log store with batched inserts and a file fallback
- Crash journal: every log, item record and Discord delivery mark is written to disk first and replayed on the next start, so a crash or power cut loses nothing
- Discord copy per webhook with rate limit handling, delivery status per log and resend of anything not sent. Only logs already in SQL are sent
- Screenshots and video clips through screencapture or screenshot-basic
- Deaths, connections and txAdmin actions
- Tamper guard that flags clients who stop the log or capture resources
- Item history from the es_extended ledger in `raven_logs_items`, with a trace that follows an item through hand-overs, trunks and stashes
- Network view of item and money flows: stack splits, shared storage, cash, bank and black money as wallets of one person, expandable hop by hop, export `itemGraph`
- Every character a license has played is kept in `raven_logs_chars`, so old character names stay searchable
- Vehicle history in `raven_logs_vehicles`, fed by raven_garage: origin, owners, rentals with their terms, payments, plate, model and name changes, impounds, releases and pound sends, refused stores, failed drive checks, expiry changes, expiry and removal, kept per car id so a changed or reused plate does not mix two cars. Garage take-outs and stores go to `raven_logs_vehicle_moves`, kept 30 days by default, and the story page shows them with a toggle. Exports `vehicles` and `vehicleHistory`, `Config.Vehicles`
- Search page served by the resource, with a Logs view, an Items view and a Vehicles view. Flow lines in the network and timelines are dotted, with bracket marks on the selected node, and corners are square
