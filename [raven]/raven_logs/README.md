<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_logs</h1>
<p align="center">Every log in SQL first, a copy for Discord, and a page for every player.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/logs.webp" width="860" alt="The page of a player"></p>
<p align="center"><sub>The page of a player. The names and numbers are samples.</sub></p>

One place for every log on the server. Logs are written to SQL first, so none are lost when Discord is slow or down. Discord gets a rate limited copy, screenshots and video clips are attached where they help, and a search page is served by the resource itself.

## Features

- SQL is the record. Logs are buffered and written in batches of up to 250 rows every `Config.FlushInterval` ms. If the database is down they wait in memory, then on disk
- Crash safe. Every log is appended to `journal/` the moment it is written. After a crash, a power cut or a hard stop, the next start writes whatever SQL did not get. Discord delivery marks are journaled too, so a restart does not post a log twice
- Every log has a time sortable id, shown in the Discord footer and on the page, so a Discord message can always be found in SQL
- Discord delivery you can check:
  - Only logs that are already in SQL go to Discord
  - Each log row has a `sent` status: 0 waiting, 1 sent, 2 SQL only (no webhook), 3 refused by Discord, 4 folded into a repeat count
  - One request at a time per webhook, up to 10 embeds and 6000 characters per message, paced by Discord's rate limit headers (or `MinInterval`)
  - 429 waits for `retry_after`, 5xx and timeouts back off up to 60 s, and the same batch is sent again
  - A deleted or wrong webhook (401, 403, 404) is paused for `DeadRetry` and tried again, its logs wait in SQL
  - A message Discord refuses (400) is split until only the bad log is left, which is marked 3 and the rest go through. When the refusal is about the webhook itself (username, avatar, channel type), or gives no reason several times in a row, the webhook is paused and nothing more is marked
  - Delivery is at least once: if Discord takes a message and the reply is lost, the same log can be posted again
  - Past `MaxQueue` logs per webhook, the rest stay in SQL and are read back when the queue drains
  - On start, every log still marked 0 is sent again, oldest first (`ResendHours`)
- When SQL refuses a single row, the row is written to `deadletter.jsonl` with the reason and the rest carry on. When SQL is down nothing is set aside: logs wait in memory, then in the journal or `fallback.jsonl`, and are written back once it works
- Embeds in one layout: character, Steam, Discord mention, license, identifier, FiveM, `vector4` coordinates, dimension, cause, screenshot and a footer with server, log id, event and UTC time. Mentions never ping
- Screenshots through [screencapture](https://github.com/itschip/screencapture) (webp), screenshot-basic or [your own function](#your-own-capture-resource), asked for by the server, saved in `media/` and removed with their log. A log that should have had a picture and has none says why in its data (`noPicture`)
- Video clips through screencapture or your own function for the categories that set `video`, linked in a second Discord message
- Repeated events from one player are folded into one Discord line with a count (`coalesce`), and a flood limit per category (`FloodLimit`, off for categories with `flood = false`) protects Discord from one player. Every folded log is still stored in SQL
- Item history. raven_core records every item, money and weapon change: who, how much, what they hold after, which resource, which net event and which player sent it, the file and line inside raven_core, a reason and a place such as `trunk:ABC 123`. A give between two players is linked as one hand-over
- Item trace. Pick any change on the page and press Trace: it walks back to where the item first appeared (made by a script, bought, mined) and forward to where it went (handed over, put in a trunk and taken out by someone else, used or sold), as one chain
- Network. Press Network on a record, or on a player or place, to see every flow around it as a web: who split a stack to whom, which trunk or vault many people fed or emptied, which script made it and which took it out. Money shows cash, bank and black money as separate wallets of one person, with deposits and withdrawals between them, and a shared vault or society account as one place many players touch. Thicker lines carry more, a dot marks where Expand reaches further, and any line opens its records
- Vehicle history. raven_garage gives every car a lasting id, so its story holds even when the plate, the model or the name changes, or when a plate is used again by another car. The story shows where the car came from (a shop, a gacha box or any script that tags it), every owner and renter in order with what was paid, the rental terms (hours, end time, owner fee and the garage it returns to), plate, model and name changes, impounds, releases and pound sends, refused stores, expiry changes, the expiry itself with what happened to the trunk, and when it was removed. A model changed outside the garage, a store refused because the car was a different model or a copy, a car spawned as a different model than the saved one, and a car that failed raven_garage's drive check (a copy, a different model, or driven while parked, in the pound or expired) are flagged, and other cars that carried the same plate are listed. Garage take-outs and stores (who, which garage, fuel, engine, body and position) are kept in their own table for `Config.Vehicles.MoveKeepDays` and shown on the story with a toggle
- Player history. The Players view opens one player and shows everything they did in one list, newest first: logs, items, money, weapons and cars together, with filters for each, a search and a time range. See [Player history](#player-history)
- Who a player is in the city, on the same page: gang and job now and before, the phone with calls and chats, police, bank and bills, vehicles. Every staff member can have a key and a role of their own. See [Who a player is in the city](#who-a-player-is-in-the-city)
- Economy. Charts of the money, items and weapons of the whole city or of one player: how much came in and went out, from which script, when, and who has the most. See [Economy](#economy)
- Everything around one thing. Click a vault, trunk, plate, bank account, bill, case, match, gang, request, plant, job, group, rank or command anywhere on the page to see every log, item and car record that names it, whoever it was
- Records by itself, with raven_core: characters coming in and leaving with the money, items and weapons they hold, new jobs and grades, duty, groups, ranks, staff commands and on whom they were used, and rolled weapon skins (`Config.Record`)
- Voices turned off and on by staff, with raven_voice or pma-voice, and every call for the police, the medics or another service on raven_phone: who called, who took it and when it was closed. A call that was closed on the board of raven_police or raven_ambulance names who was there. Staff also see who called when the caller hid their number, the log says that it was hidden
- Deaths are checked on the server: killer, weapon and distance
- Joins and leaves, txAdmin warns, bans, kicks, revokes and announcements
- Chat messages when `Config.Chat` is on. Commands are left out
- Tamper guard: a client that stops raven_logs or the capture resource is flagged through the raven_core anti-cheat (`logsStopped`, `captureStopped`, `captureBlocked`)
- Search page at `http://<server>:30120/raven_logs/` behind a key: text, category, player (server id, license, Steam, Discord, character name), event, Discord status and time range, live updates, screenshots and clips inline. The Items view searches by item, player, kind, script, place and time. The Vehicles view searches by plate, owner or renter, model (name or hash), car name and time

## Requirements

- oxmysql
- raven_core 3.0.0 or newer for the anti-cheat flags, item history and core log forwarding (optional, raven_logs runs without it). 3.8.0 or newer to write down staff commands and to link vaults, trunks and cars
- Or ESX Legacy, with `Config.Framework = "esx"`
- A capture resource for pictures (optional): screencapture for webp screenshots, video and the hidden capture test, screenshot-basic for screenshots, or your own

## Install

1. Add it to `server.cfg` after oxmysql, raven_core and the capture resource:

   ```
   ensure oxmysql
   ensure raven_core
   ensure screencapture
   ensure raven_logs
   ```

2. Set the webhooks and the page key with `set` (never `setr`, which sends them to every client):

   ```
   set esx_webhook_default "..."
   set esx_webhook_anticheat "..."
   set raven_logs_death "..."
   set raven_logs_token "a long random key, 24 characters or more"
   set raven_logs_url "http://your.ip:30120/raven_logs"
   ```

The tables `raven_logs`, `raven_logs_people`, `raven_logs_chars`, `raven_logs_items`, `raven_logs_links`, `raven_logs_vehicles`, `raven_logs_vehicle_moves` and the five `raven_logs_totals` tables of the Economy view are created on start. `raven_logs_chars` keeps every character a license has played, so a search by an old character name still finds that character's history. The resource folder must be writable for `journal/` and `media/`.

## Configuration

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | Framework, categories, Discord, pictures, guard, days kept and labels, how the start of a server without raven_core looks in the console (`StartReport`) |
| `config/config.city.lua` | What the page of a player shows of gang, job, phone, police, money and vehicles, the roles and the people with a key of their own |
| `config/functions/config.city.server.lua` | Which script each of those parts is asked from. Change it for another phone, bank or garage |
| `config/config.database.city.lua` | The queries for the job of a player |
| `config/config.capture.lua` | The resource that takes pictures and clips |
| `config/config.events.lua` | Framework event names |
| `config/config.database.lua` | The tables and every query. Change this file to use other table names or another database library |
| `config/functions/config.framework.server.lua` | How the character, weapon names and anti-cheat flags are read from the framework |

With `Config.Framework = "esx"` the character name, identifier and weapon names come from es_extended, guard findings are written as `anticheat` logs, and item and money history stays empty because only raven_core reports it.

| Setting | What it sets |
| --- | --- |
| `Config.Framework` | `raven_core` (default) or `esx` |
| `Config.Categories` | Webhook convar, color, screenshot, video seconds, coalesce window and keep days per category |
| `Config.Chat` | Log chat messages |
| `Config.Discord` | Name, avatar, pacing, queue size, resend on start, paused webhook retry |
| `Config.Screenshots`, `Config.Video` | Encoding, size, cooldowns, timeouts |
| `Config.Capture` | Capture resource: `auto`, `screencapture`, `screenshot-basic` or `custom`, and the hosts a custom link may point to |
| `Config.Guard` | Check interval, deadline, misses before a flag, hidden capture test |
| `Config.KeepDays` | Days to keep logs (and their files) when the category sets no `keep` |
| `Config.Journal` | Crash journal on disk |
| `Config.Items` | Item history on or off, days kept, trace depth, memory buffer, money accounts and network limits |
| `Config.Vehicles` | Vehicle history on or off, days kept (0 keeps it forever), days take-outs and stores are kept (`MoveKeepDays`, 30) and memory buffer |
| `Config.Record` | What is written down when the framework says it happened, one switch per kind |
| `Config.History` | The Players view on or off, lines per page, days in the overview, logs that would show twice (`Covered`) and what is marked for a closer look (`Watch`) |
| `Config.City`, `Config.Roles`, `Config.Staff` | The cards on the page of a player, what each role sees of them and who has a key of their own |
| `Config.Economy` | The Economy view on or off, how often it is updated, days shown and kept, the clock of the city, scripts that only move things (`Moves`) and the count of what everybody has (`Held`) |
| `Config.Http` | Failed logins before an address is locked and for how long (`LockSeconds`), and the addresses of your own proxy (`Proxies`) |
| `Config.Labels` | Every text shown in Discord |

## Player history

Open **Players** on the page and search by character name, license, Steam, Discord, identifier or server id. The page of a player has:

- Their accounts, when they were first and last seen, and other licenses that use the same Steam, Discord or FiveM account
- What they did per category, money in and out per script, items and weapons in and out, the players they traded with and the hours with the most money, for the last `Config.History.Days` days or a range up to `MaxDays`
- Hints for a closer look: anti-cheat logs, logs that say something was not right (`Watch.Events`), much money within one hour or from one player, and shared accounts. They are hints for staff, nothing happens to the player
- One list of everything, with a search, a time range and **Save as file**

Each vault, trunk, plate, job or command in the list opens its own page with everyone who used it.

Which lines there are depends on the resources that write them. The categories `character`, `job`, `vault`, `trunk`, `inventory`, `keys`, `fashions`, `alljob` and `announce` are new in 1.9.0. In a config you already changed, copy them from the new `config/config.general.lua`, or their logs go to `default`.

A resource of your own links a log with `refs`, up to 20 names written as `kind:name`:

```lua
exports.raven_logs:log({
    category = "house",
    event = "house:bought",
    title = "House bought",
    message = "Vinewood 12 for 250000",
    actor = source,
    refs = { "house:vinewood_12" },
})
```

`Config.About` does the same for resources that already send `data` with their logs: it names what in the data is the player it happened to and what is a link. That is how a fine shows up on the page of who got it. A list in the data is a link for each entry. What a resource does not send can not be linked. Add a line for a category of your own, `false` turns one off.

`plate:ABC 123` and `raven_trunk:ABC 123` are shown together. The `place` of an item record counts as such a name too.

## Who a player is in the city

The page of a player starts with a card for each part below. With more than one character the page shows the one used last until another is chosen.

| Part | What it shows | Asked from |
| --- | --- | --- |
| `gang` | The gang now with rank and date, and every one before with when, whether they left or were kicked, by whom and why | raven_gangsystem 1.10.0 |
| `job` | The job now, every change of it with who gave or took it, and hours on duty | The framework and the logs of the job category |
| `phone` | The number now and before, and who they talk to most | raven_phone 1.9.0 |
| `calls` | Whom they called, when and for how long, also calls they took out of their list | raven_phone 1.9.0 |
| `messages` | Their chats with pictures and places, also messages that were taken back | raven_phone 1.9.0 |
| `police` | Records, fines, time in jail and whether they are wanted | raven_police |
| `money` | Bank accounts and open bills | raven_banking and raven_billing |
| `vehicles` | The vehicles in their garages, with a click to the story of each | raven_garage |

A part whose script does not run is not on the page. `Config.City.Parts` turns one off for everybody. Another phone, bank or garage is connected in `config/functions/config.city.server.lua`.

What there is depends on how long it is kept: changes of the job as long as the job category (`keep`, 365 days), chats and calls as long as raven_phone keeps them (60 and 30 days, set there). The balance of the main account is only known while the player is in the game.

### Keys and roles

`raven_logs_token` is one key for the whole team. It has the role `shared` and can not read chats, because nobody could say who read them. Give people a key of their own in `Config.Staff`, with a role from `Config.Roles`:

```lua
Config.Staff = {
    kit = "lead",
    nora = "staff",
}
```

```
set raven_logs_key_kit "a long random key, 24 characters or more"
set raven_logs_key_nora "another one"
```

Only a role with `messages = true` reads chats, `lead` in the default config. Each chat that is opened is written to the log first, with the reader, the chat and the player, and it stays closed when that line did not reach the disk or SQL. Opening the same chat again within `Config.City.ReadAgain` seconds is not written again. Take the key out of `server.cfg` and the line out of the config when somebody leaves the team.

## Economy

Open **Economy** on the page and pick money, items or weapons, a time, and if you like a player, a script or one item or account. Every chart and list follows what you picked, and a click on a bar, a script, an item or a player goes closer. The address keeps all of it, so a link opens the same view and the Back button goes one step back.

- **Came in** is what scripts gave out: pay, sales, crafting, rewards. **Went out** is what scripts took: shops, fees, items used, sold or thrown away
- **Between players** is what one player handed to another, **Into vaults** or **Put away** what was put into vaults, trunks and the bank accounts of raven_banking 1.7.2 or newer. Both stay in the city and count as neither in nor out. Money a player moves between cash and bank is left out
- Up to `HoursUpTo` days there is a bar for every hour, above it one for every day. Hours are kept for `HourDays`, older days have one bar. The numbers are compared with the same length of time before when all of it is kept
- Where it comes from and where it goes, by script, by item or account and by player, and the busiest hours of the week
- What the city has now and who has the most, counted from the saved players, vaults, trunks and the shared, savings, job and gang accounts of raven_banking. The line over time begins with the first count after the update
- One table with every number, which can be sorted and saved as a file

The page of a player under **Players** has charts of the money of that player, **More charts** opens the rest. The numbers of single players go back `PeopleDays`.

The numbers are added up from the item history in the background, so the page stays fast with millions of records. After the update the records you already have are added up too, newest changes show up within `Every` seconds. Times are those of the machine, or of `UtcOffset` when it is set.

A script that takes something and gives it back later, such as one for things on the ground, would count as out and in. Add it to `Moves`:

```lua
Moves = { "my_drops", "my_shop:refund" },
```

Storage of your own counts as a vault when its changes are written with `ledgerHolder` in the same tick as those of the player, and the holder is named `kind:id`, see [Exports](#exports). With `ledgerContext` alone it looks like the script used the item up, then use `Moves`.

If your players, vaults or trunks are saved in other tables, change `Config.EconomyPlaces` in `config/config.database.lua`.

## Your own capture resource

Set `Config.Capture.Provider = "custom"` and give it a function. It runs on the server and answers once, with a `data:` URI or with an https link on one of `ImageHosts`. A link is downloaded and kept in `media/`, redirects are not followed, and only jpg, png, webp (pictures) and webm (clips) are accepted.

```lua
Config.Capture = {
    Provider = "custom",
    ImageHosts = { "cdn.example.com" },
    Custom = {
        Resource = "my_camera",
        ClientResource = "my_camera",
        Image = function(src, options, done)
            exports.my_camera:take(src, options.width, options.height, function(link)
                done(link, "my_camera gave no picture")
            end)
        end,
    },
}
```

The answer of a picture that comes from a player's game can be forged by that player, so keep the upload on your own side and put only hosts you control in `ImageHosts`.

## Exports

```lua
local id = exports.raven_logs:log({
    category = "garage",
    event = "store",
    title = "Vehicle stored",
    message = "ABC 123 in Legion",
    actor = source,
    target = "license:...",
    fields = { { name = "Plate", value = "ABC 123", inline = true } },
    data = { plate = "ABC 123" },
    color = "green",
    screenshot = true,
    video = 10,
})

exports.raven_logs:player(source, "garage", "store", "ABC 123 in Legion", { plate = "ABC 123" })
exports.raven_logs:capture(source, "image", nil, function(name) end)
exports.raven_logs:capture(source, "video", 10, function(name) end)
local rows = exports.raven_logs:search({ player = "steam:...", category = "anticheat", limit = 50 })
local snapshot = exports.raven_logs:snapshot(source)
```

`actor` and `target` take a server id, a license, an identifier or a table. A log returns its id, or nil when it was folded.

`color` is a name from `Config.Colors` or a six digit hex value. `public = true` stores the players but leaves them out of the Discord message, `image` adds an https picture and `discord = false` keeps the log in SQL only.

Another resource can give a category its own webhook. The category's convar still wins when it is set. raven_logs remembers which categories were given one: after a restart their logs wait until `route` is called again, so call it again when raven_logs starts. A category your resource no longer sets falls back ten seconds after its first call, and an empty `url` gives it up at once. If nothing calls `route` within a minute, a category from `Config.Categories` goes back to normal and the console names any other that is still waiting.

```lua
exports.raven_logs:route("shop", { url = "https://discord.com/api/webhooks/...", color = "green", username = "Shop" })
```

The join, leave, death and chat logs raven_logs writes itself can be changed with `builtin`:

```lua
exports.raven_logs:builtin("death", {
    category = "hospital",
    title = "%s died",
    target = "Killed by %s with %s",
    noTarget = "Died of %s",
    screenshot = true,
    zones = { { coords = vector3(0.0, 0.0, 0.0), radius = 50.0 } },
    allow = function(info) return true end,
})
```

`zones` and an `allow` that returns false keep the log off Discord, it is still stored. The settings last until the resource that set them stops.

raven_core's `ESX.DiscordLog` and `ESX.DiscordLogFields` forward to raven_logs on their own, so existing callers need no change.

```lua
local rows = exports.raven_logs:searchItems({ item = "diamond", player = "license:...", limit = 50 })
local chain = exports.raven_logs:traceItem(recordId)
local web = exports.raven_logs:itemGraph({ player = "license:...", asset = "money", depth = 2, days = 7 })
```

`itemGraph` takes `id` (a record), `player` or `place` to start from, `asset` (an item name, or `money` for every account in `Config.Items.MoneyNames`), `depth`, `days` and `min`. It returns `nodes` and `edges`, each edge with its total, count and up to 25 record ids. Large webs stop at `GraphMaxNodes` and `GraphMaxRows` and say so in `truncated`.

To make items that pass through your own storage traceable, tag the change right before you make it:

```lua
exports.raven_core:ledgerContext({ place = ("stash:%s"):format(stashId), reason = "store" })
xPlayer.removeInventoryItem("diamond", 5)
```

A trace follows a hand-over by its link, a storage by its `place` (the last item of that name put in before it was taken out) and a player by their earlier gain or later loss of that item. Items that pass through storage without a `place` end the chain at that point.

Storage that is not a player can write its own rows with `ledgerHolder`, so a trunk or society account shows what it holds and which script filled it. raven_inventory does this for every trunk, vault and stash:

```lua
exports.raven_core:ledgerHolder({ holder = "society:police", kind = "account", name = "money", delta = 5000, after = 125000, reason = "fine" })
```

Vehicle history comes from raven_garage through `vehicles(rows)`. To read it:

```lua
local found = exports.raven_logs:vehicleHistory({ plate = "ABC 123" })
```

`vehicleHistory` takes `vid`, `plate`, `player`, `model` (a name, a decimal hash or `0x` hex), `name`, `from` and `to`, and returns up to 50 cars, newest first, each with its owners, plates, models, origin and flags.

The lists of the Players view are there for scripts too, both wait on the database:

```lua
local lines = exports.raven_logs:history({ player = "license:...", kind = "money" })
local around = exports.raven_logs:around("plate:ABC 123", { from = os.time() - 86400 })
```

`history` takes `player`, `kind` (`logs`, `items`, `money`, `weapons` or `cars`), `category`, `q`, `from`, `to` and `before`, `around` takes `from`, `to` and `before`. Both return `{ rows, more }`, newest first. For the next page pass the `id` of the last row as `before` while `more` is true.

The numbers of the Economy view:

```lua
local today = math.floor((os.time() + 7 * 3600) / 86400)
local week = exports.raven_logs:economy({ kind = "money", from = today - 6, to = today })
```

`economy` takes `kind` (`money`, `item` or `weapon`), `from` and `to` in days since 1970 on the clock of the city, `name`, `resource` and `player`. It returns `total`, `scripts`, `names`, `pairs` (one thing of one script) and `series`, or nil while the view is off.

## Older log scripts

Scripts written for nc_discordlogs or azael_dc-serverlogs keep working with [`[compat]/nc_discordlogs`](../../%5Bcompat%5D/nc_discordlogs/README.md) and [`[compat]/azael_dc-serverlogs`](../../%5Bcompat%5D/azael_dc-serverlogs/README.md). Copy the old `config` folder over and the webhooks carry over.

## Security

- Webhook links are read from `set` convars on the server and never reach a client
- The page is closed until `raven_logs_token` is set. Wrong keys are counted per address and blocked after `Config.Http.MaxFails`
- Every key reads the logs, items, vehicles and economy of everybody, so give one only to people who may see all of that. The role decides about the cards of a player, their calls and their chats, checked on the server for every request. Chats need a key of a person, and every reading is in the log
- The page uses only text bindings for log content and sends a strict Content Security Policy
- Screenshot and clip files have random 32 character names. Anyone with a link can open that one file, as with a Discord attachment
- The client script only answers the server's random number. It holds no webhook and cannot write logs

## License

GPL-3.0, see the repository's LICENSE. screencapture is a separate resource under its own license and is only called through its exports.
