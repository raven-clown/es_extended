<p align="center"><img src="docs/media/raven.webp" width="100%" alt="A raven flies in at night and turns into the words raven core"></p>

<p align="center">
  <a href="https://github.com/raven-clown/es_extended/releases/latest"><img src="https://img.shields.io/github/v/release/raven-clown/es_extended?label=release&color=0aaffb&labelColor=12161f" alt="Latest release"></a>
  <a href="https://github.com/raven-clown/es_extended/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/raven-clown/es_extended/ci.yml?branch=main&label=tests&labelColor=12161f" alt="Tests"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-0aaffb?labelColor=12161f" alt="License GPL-3.0"></a>
  <img src="https://img.shields.io/badge/OneSync-Infinity-0aaffb?labelColor=12161f" alt="OneSync Infinity">
</p>

<p align="center">
  <b>A free roleplay framework for FiveM, made for servers with 2,000 and more players.</b><br>
  It keeps the ESX API, so your ESX scripts go on working, and it brings a whole city in one look.
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> |
  <a href="#a-look-around">Pictures</a> |
  <a href="#everything-in-it">Everything in it</a> |
  <a href="#numbers">Numbers</a> |
  <a href="#manuals">Manuals</a> |
  <a href="#contributing">Contributing</a>
</p>

<p align="center"><img src="docs/media/ui/phone.webp" width="900" alt="The phone: home screen, messages, bank and music"></p>

## Why this one

- Money, items and weapons reach the database within about 5 seconds, so a crash or a power cut costs only seconds.
- Range, rights, state and rate of every action are checked on the server, and the anti-cheat is part of the core.
- You take the resources you want. When an optional one is missing, its part is hidden and the rest goes on.
- Every feature has a switch, every option in the configs is explained, and the functions you may rewrite say what they get and what they have to give back.
- All windows share their colours, fonts and motion.

## Quick start

You need an FXServer with OneSync Infinity, [oxmysql](https://github.com/overextended/oxmysql) and MariaDB 10.6 or newer.

1. Download the [latest release](https://github.com/raven-clown/es_extended/releases/latest) and put the folders `[core]`, `[compat]` and `[raven]` into the resources of your server. From `[raven]` take only what you want.
2. Copy [`server.cfg.example`](server.cfg.example) and fill in the lines marked `CHANGE`. The shortest version is:

   ```cfg
   set steam_webApiKey "..."
   set mysql_connection_string "mysql://user:password@localhost/es_extended?charset=utf8mb4"

   add_ace resource.raven_core command.add_ace allow
   add_ace resource.raven_core command.add_principal allow
   add_ace resource.raven_core command.remove_principal allow

   ensure oxmysql
   ensure raven_core
   ensure es_extended
   ensure raven_lib
   ensure raven_menu
   ensure raven_notify
   ensure raven_inventory
   ```

3. Start the server. The tables are made by themselves, and the console says what came up and whether an update is out:

<p align="center"><img src="docs/media/ui/console.webp" width="860" alt="The start of the server in the console, with the version of every script"></p>

A new database has no items yet, so most example shops stay closed. [`examples.sql`](%5Bcore%5D/raven_core/docs/installation.md#example-items-and-jobs) fills in the items and jobs they need.

Coming from ESX Legacy? Your database stays. [Installation](%5Bcore%5D/raven_core/docs/installation.md#upgrading-from-esx-legacy) goes through it step by step.

## A look around

The windows are real, the names and numbers in them are samples, and the street behind them is drawn.

<table>
  <tr>
    <td width="50%"><a href="%5Braven%5D/raven_inventory/README.md"><img src="docs/media/ui/inventory-vaults.webp" alt="Bag and vaults"></a><br><sub>Bag and vaults, <code>raven_inventory</code> and <code>raven_vault</code></sub></td>
    <td width="50%"><a href="%5Braven%5D/raven_garage/README.md"><img src="docs/media/ui/garage.webp" alt="Garage"></a><br><sub>Garage, <code>raven_garage</code></sub></td>
  </tr>
  <tr>
    <td><a href="%5Braven%5D/raven_banking/README.md"><img src="docs/media/ui/banking.webp" alt="Bank"></a><br><sub>Bank, <code>raven_banking</code></sub></td>
    <td><a href="%5Braven%5D/raven_gangsystem/README.md"><img src="docs/media/ui/gangsystem-ranking.webp" alt="Ranking of the gangs"></a><br><sub>Ranking of the gangs, <code>raven_gangsystem</code></sub></td>
  </tr>
  <tr>
    <td><a href="%5Braven%5D/raven_ambulance/README.md"><img src="docs/media/ui/ambulance.webp" alt="Dispatch of the medics"></a><br><sub>Dispatch of the medics, <code>raven_ambulance</code></sub></td>
    <td><a href="%5Braven%5D/raven_police/README.md"><img src="docs/media/ui/police.webp" alt="Board of the police"></a><br><sub>Cases of the police, <code>raven_police</code></sub></td>
  </tr>
  <tr>
    <td><a href="%5Braven%5D/raven_gameshop/README.md"><img src="docs/media/ui/gameshop.webp" alt="Game shop"></a><br><sub>Shop of the server, <code>raven_gameshop</code></sub></td>
    <td><a href="%5Braven%5D/raven_gameshop/README.md"><img src="docs/media/ui/gameshop-capsule.webp" alt="Capsule machine"></a><br><sub>One of sixteen prize machines, <code>raven_gameshop</code></sub></td>
  </tr>
  <tr>
    <td><a href="%5Braven%5D/raven_battleworld/README.md"><img src="docs/media/ui/battleworld-summary.webp" alt="After a match"></a><br><sub>After a match, <code>raven_battleworld</code></sub></td>
    <td><a href="%5Braven%5D/raven_minigames/README.md"><img src="docs/media/ui/minigames.webp" alt="Six short games"></a><br><sub>Six of twenty four short games, <code>raven_minigames</code></sub></td>
  </tr>
  <tr>
    <td><a href="%5Braven%5D/raven_admin/README.md"><img src="docs/media/ui/admin.webp" alt="Staff panel"></a><br><sub>Staff panel, <code>raven_admin</code></sub></td>
    <td><a href="%5Braven%5D/raven_logs/README.md"><img src="docs/media/ui/logs.webp" alt="The page of a player"></a><br><sub>The page of a player in the browser, <code>raven_logs</code></sub></td>
  </tr>
</table>

## Everything in it

Each name leads to the page of the resource, with more pictures, its config and its exports.

### The base

<table>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/README.md">raven_core</a></td><td width="666">Players, jobs, items, saving, anti-cheat, skin, status, pay, dimensions and weapon skins</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_lib/README.md">raven_lib</a></td><td width="666">Libraries the others share. Start it before them</td></tr>
  <tr><td width="230"><a href="%5Bcompat%5D/es_extended/README.md">es_extended</a></td><td width="666">Keeps old scripts working that load files from <code>@es_extended/</code></td></tr>
  <tr><td width="230"><a href="%5Bcompat%5D/nc_discordlogs/README.md">nc_discordlogs</a>, <a href="%5Bcompat%5D/azael_dc-serverlogs/README.md">azael_dc-serverlogs</a></td><td width="666">Bring the logs of older scripts into raven_logs</td></tr>
</table>

### On the screen

<table>
  <tr><td width="230"><a href="%5Braven%5D/raven_hub/README.md">raven_hub</a></td><td width="666">The front page of the city: who is online, rewards, banners, events, announcements, and buttons that open everything else</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_hud/README.md">raven_hud</a></td><td width="666">Health, food and voice, dials for every kind of vehicle in two layouts, a car panel and seat belts</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_notify/README.md">raven_notify</a></td><td width="666">Messages, items in and out, announcements, countdowns, prompts, bars and sounds in six designs</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_menu/README.md">raven_menu</a></td><td width="666">The menus scripts open with <code>ESX.UI.Menu.Open</code></td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_playersname/README.md">raven_playersname</a></td><td width="666">Names over heads, with rules for who sees which part of whom</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_voice/README.md">raven_voice</a></td><td width="666">Voices near by, on the radio and in calls. Takes the place of pma-voice, scripts for it go on working</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_radiolist/README.md">raven_radiolist</a></td><td width="666">The radio: rooms with a frequency and a password, channels with rules, who is on them and who talks</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_squad/README.md">raven_squad</a></td><td width="666">Members of a job or a team on the map for each other</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_minigames/README.md">raven_minigames</a></td><td width="666">Twenty four short games a script starts and waits for</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_phone/README.md">raven_phone</a></td><td width="666">Messages, calls, requests to the police and other services, bank, bills, music, photos, a world chat, shops of players and an app store for your own apps</td></tr>
</table>

### Things and vehicles

<table>
  <tr><td width="230"><a href="%5Braven%5D/raven_inventory/README.md">raven_inventory</a></td><td width="666">Bag, shortcuts, items with a number of uses, and searching players</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_vault/README.md">raven_vault</a></td><td width="666">Vaults for one person, a family, a job or a gang, with rights, upgrades and history</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_trunk/README.md">raven_trunk</a></td><td width="666">Trunks that open next to the bag</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_garage/README.md">raven_garage</a></td><td width="666">Garages, impound lot and police impound</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_keys/README.md">raven_keys</a></td><td width="666">Vehicle locks for owners, renters and everyone who got a key</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_breakdown/README.md">raven_breakdown</a></td><td width="666">Cars that take a crash in the engine, lose power and break down, and a top speed for each model</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_useitems/README.md">raven_useitems</a></td><td width="666">Usable items that feel instant and are decided by the server</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_expire/README.md">raven_expire</a></td><td width="666">Items, weapons and vehicles that run out</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_skin/README.md">raven_skin</a></td><td width="666">Character creator, shops for clothes, hair and faces, a wardrobe, and pieces only for some people</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_fashions/README.md">raven_fashions</a></td><td width="666">Wings, bags and badges worn through items</td></tr>
</table>

### Money and shops

<table>
  <tr><td width="230"><a href="%5Braven%5D/raven_banking/README.md">raven_banking</a></td><td width="666">Accounts, also shared ones, ATMs and branches, transfers, salaries, savings goals and a history</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_billing/README.md">raven_billing</a></td><td width="666">Fines and invoices for every agency, with instalments, disputes and refunds</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_economy/README.md">raven_economy</a></td><td width="666">Shops, sell points, exchanges and daily missions with limits and shared stock</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_market/README.md">raven_market</a></td><td width="666">Shops with a cart, the shop of a gang for tickets, its welfare and its rewards</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_gameshop/README.md">raven_gameshop</a></td><td width="666">Store front, packages, top up, and boxes and prize machines in sixteen looks</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_rewards/README.md">raven_rewards</a></td><td width="666">Rewards for the time online today, a calendar of days and hours, and a bonus for days in a row</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_travel/README.md">raven_travel</a></td><td width="666">Pick a place from a picture and go there, with prices, opening hours, rules and a countdown</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_crafting/README.md">raven_crafting</a></td><td width="666">Crafting with several ways to make a thing, chances, boosters and guarantees</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_process/README.md">raven_process</a></td><td width="666">Raw goods into products: by hand, round after round, all at once, in furnaces and from station to station</td></tr>
</table>

### Work and city

<table>
  <tr><td width="230"><a href="%5Braven%5D/raven_agency/README.md">raven_agency</a></td><td width="666">Duty, members, ranks and pay for every job people work in together</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_police/README.md">raven_police</a></td><td width="666">Handcuffs, identity cards, cases on a map with the calls and messages to 191, charges, jail, warrants and curfews</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_ambulance/README.md">raven_ambulance</a></td><td width="666">Being down, calling, treating, and a dispatch with a map, a queue and the calls to 1669</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_council/README.md">raven_council</a></td><td width="666">The menu of the city council, and community service</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_alljob/README.md">raven_alljob</a></td><td width="666">Gathering by hand with levels, perks and delivery into the trunk</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_garden/README.md">raven_garden</a></td><td width="666">Plants of the players: seeds, water, fertiliser and harvests</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_stealjobs/README.md">raven_stealjobs</a></td><td width="666">Stealing from bins, machines and cables, with cooldowns and the police</td></tr>
</table>

### Gangs and fights

<table>
  <tr><td width="230"><a href="%5Braven%5D/raven_gangsystem/README.md">raven_gangsystem</a></td><td width="666">Gangs, families and clubs with ranks, logos, stories, a monthly ranking, vehicles, vaults and a council</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_battleworld/README.md">raven_battleworld</a></td><td width="666">Matches from one to thirty people on each side, with arenas, kits, a schedule, watching and rankings</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_hold/README.md">raven_hold</a></td><td width="666">Carrying bodies, and living people who said yes</td></tr>
</table>

### Running the server

<table>
  <tr><td width="230"><a href="%5Braven%5D/raven_admin/README.md">raven_admin</a></td><td width="666">Staff panel with roles by rank, bans that hold, giving, reports and the live anti-cheat feed</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_logs/README.md">raven_logs</a></td><td width="666">Every log in SQL first, a copy for Discord, and a page for every player</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_weather/README.md">raven_weather</a></td><td width="666">Weather, blackout and the clock, also the real weather of a real place</td></tr>
  <tr><td width="230"><a href="%5Braven%5D/raven_optimize/README.md">raven_optimize</a></td><td width="666">Old rows out of the database, props on players without network objects</td></tr>
</table>

raven_logs, raven_weather, raven_notify, raven_playersname and raven_minigames also run without raven_core.

## Numbers

Measured with simulated players on one desktop machine. A real server adds the sync of the game and the network on top. [Benchmarks](%5Bcore%5D/raven_core/docs/benchmarks.md) has the setup, the rest of the numbers and how to run it yourself.

| 10,000 simulated players | |
| --- | --- |
| Server tick, median | 3.3 ms |
| Server tick, 99 of 100 stay under | 9.4 ms |
| Login, 95 of 100 stay under | 32 ms |
| Network for each player | 22 bytes a second |
| Players compared after they joined again | 6,902, none different |
| Attempts to double money | 665, all refused |

More than 6,000 tests run for every change. [Test results](docs/tests.md) lists them for each resource, and says what they do not cover.

## Made to be changed

Everything a server may want to do its own way is a function in `config/functions`, with what it gets and what it has to answer:

```lua
--@ Last check before a vault opens, before its cost is taken
---@param playerId integer the server id of the player
---@param vaultKey string the name in Config.Vaults
---@param storageId string the id of what is stored
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(playerId, vaultKey, storageId)
    return true
end
```

Other scripts work with exports, on the client and on the server:

```lua
-- server
exports.raven_notify:push(playerId, { type = "success", title = "Garage", text = "Your car is ready" })

-- client
if exports.raven_minigames:start("lockpick") then
    print("the lock is open")
end
```

## Manuals

<table>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/docs/installation.md">Installation</a></td><td width="666">A fresh server, coming from ESX Legacy, migrations and convars</td></tr>
  <tr><td width="230"><a href="server.cfg.example">server.cfg.example</a></td><td width="666">A full server.cfg with every line explained</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/docs/configuration.md">Configuration</a></td><td width="666">Every config file of the core</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/docs/api.md">Server API</a></td><td width="666">Exports, player functions and events</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/docs/anticheat.md">Anti-cheat</a></td><td width="666">What is checked, what happens then, and how to secure your own events</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/docs/saving-and-data-safety.md">Saving and data safety</a></td><td width="666">How data is saved, and what a crash costs</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/docs/console.md">Console output</a></td><td width="666">What is printed, versions, and how to switch lines off</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/docs/skin-and-outfits.md">Skin</a>, <a href="%5Bcore%5D/raven_core/docs/status-paycheck-duty-ranks.md">status and pay</a>, <a href="%5Bcore%5D/raven_core/docs/dimensions-and-spawn.md">dimensions</a>, <a href="%5Bcore%5D/raven_core/docs/weapon-skins.md">weapon skins</a>, <a href="%5Bcore%5D/raven_core/docs/item-uses.md">items with uses</a></td><td width="666">The systems inside the core</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/docs/network-and-desync.md">Network</a></td><td width="666">Payload sizes and settings against desync</td></tr>
  <tr><td width="230"><a href="%5Bcore%5D/raven_core/CHANGELOG.md">Changelog</a></td><td width="666">What changed in the core. Every resource has its own</td></tr>
</table>

## Contributing

Found a bug? [Open an issue](https://github.com/raven-clown/es_extended/issues/new/choose) or send a pull request. [CONTRIBUTING.md](CONTRIBUTING.md) has the checks a change has to pass, [tools](tools/README.md) explains them. Security problems go through [SECURITY.md](SECURITY.md), not into an issue.

## Credits

Based on ESX Legacy by the ESX Framework team. It folds in esx_skin, skinchanger, esx_status and esx_basicneeds, and runs on oxmysql. The full list with authors and licenses is in [CREDITS.md](%5Bcore%5D/raven_core/CREDITS.md).

## License

GPL-3.0, inherited from ESX Legacy. See [LICENSE](LICENSE).

```
es_extended
Copyright (C) 2015-2024 Jérémie N'gadi
Copyright (C) 2022-2026 ESX Framework
Modifications Copyright (C) 2026 Ekdanai Kummee
```

The resource folder carries the same notice in [`[core]/raven_core/LICENSE`](%5Bcore%5D/raven_core/LICENSE).
