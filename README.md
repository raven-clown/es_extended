# raven_core

A FiveM roleplay framework core based on [ESX Legacy](https://github.com/esx-framework/esx_core), tuned for servers with 2,000 or more players on OneSync Infinity. It keeps the ESX API, so existing ESX resources keep working.

The core lives in [`[core]/raven_core`](%5Bcore%5D/raven_core), the same layout as ESX Legacy, next to [`[core]/raven_lib`](%5Bcore%5D/raven_lib), the libraries the raven resources share. Copy the `[core]` folder into your server's resources. raven_core also answers `exports.es_extended:getSharedObject()`. Old scripts that load files from `@es_extended/` need the small [`[compat]/es_extended`](%5Bcompat%5D/es_extended) resource as well, started right after the core. The same folder holds [`nc_discordlogs`](%5Bcompat%5D/nc_discordlogs/README.md) and [`azael_dc-serverlogs`](%5Bcompat%5D/azael_dc-serverlogs/README.md), which send logs from older scripts to raven_logs.

The optional raven resources live in [`[raven]`](%5Braven%5D). Put that folder next to `[core]` in your server's resources. [`[raven]/raven_inventory`](%5Braven%5D/raven_inventory) is an inventory UI with a hotbar and player search, built on the core's own give, drop and use events. [`raven_vault`](%5Braven%5D/raven_vault), [`raven_trunk`](%5Braven%5D/raven_trunk) and [`raven_garage`](%5Braven%5D/raven_garage) build on it. They load their shared libraries from `raven_lib`, which starts before all of them.

| | |
| --- | --- |
| [Readme and quick start](%5Bcore%5D/raven_core/README.md) | Features, requirements, quick start |
| [Installation](%5Bcore%5D/raven_core/docs/installation.md) | Install, upgrade from ESX Legacy, migrations, convars |
| [server.cfg.example](server.cfg.example) | Full server.cfg with every setting explained |
| [Manuals](%5Bcore%5D/raven_core/docs) | Configuration, saving, API, anti-cheat, console output, skins, status, weapon skins |
| [Benchmarks](%5Bcore%5D/raven_core/docs/benchmarks.md) | SQL and load test results at 2,048 and 10,000 simulated players |
| [Changelog](%5Bcore%5D/raven_core/CHANGELOG.md) | Release history |
| [Credits](%5Bcore%5D/raven_core/CREDITS.md) | Where every part came from, authors and licenses |
| [raven_lib](%5Bcore%5D/raven_lib/README.md) | Shared libraries: storage, points, short messages, hooks, store view and rob rules, with swappable database and ledger adapters |
| [raven_notify](%5Braven%5D/raven_notify/README.md) | Messages, items in and out, announcements, countdowns, key prompts, progress bars and sounds in six designs, all through exports on the client and the server |
| [raven_menu](%5Braven%5D/raven_menu/README.md) | The menus scripts open with `ESX.UI.Menu.Open`: rows, a field to type in and a table with buttons, in place of esx_menu_default, esx_menu_dialog and esx_menu_list |
| [raven_playersname](%5Braven%5D/raven_playersname/README.md) | Names over heads with id, job, ping, health and armor, with rules by group and job for who sees which part of whom |
| [raven_crafting](%5Braven%5D/raven_crafting/README.md) | Crafting tables with several ways to make a thing, chances, boosters, protection, guarantees and ingredients from vaults |
| [raven_stealjobs](%5Braven%5D/raven_stealjobs/README.md) | Stealing from props of the map, points and placed props, with cooldowns for the server, a place or a player, keys to hold and police |
| [raven_gameshop](%5Braven%5D/raven_gameshop/README.md) | The shop of a server: a store front with packages, promotions and a top up, and boxes, draws and prize machines in sixteen looks, some of them in 3D |
| [raven_hold](%5Braven%5D/raven_hold/README.md) | Carrying other players: bodies, and living people who said yes, in four poses and more through the config, with the server alone knowing who carries whom |
| [raven_squad](%5Braven%5D/raven_squad/README.md) | Members of a job or a team on the map for each other, with vehicle, heading and who is down, read by the server |
| [raven_radiolist](%5Braven%5D/raven_radiolist/README.md) | The radio for pma-voice: type a channel to join it, channels for jobs, and a list of who is on it and who talks |
| [raven_minigames](%5Braven%5D/raven_minigames/README.md) | Twenty four short games a script starts and waits for, from the client or the server: locks, safes, hacking, wires, welding and more |
| [raven_phone](%5Braven%5D/raven_phone/README.md) | A phone with messages, calls, a calendar, contacts, a camera, photos with albums and editing, clock, weather, notes, a world chat, a bank app, bills, shops players set up themselves and an app store other resources add their apps to |
| [raven_gangsystem](%5Braven%5D/raven_gangsystem/README.md) | Gangs, families and clubs next to the job, with tiers, ranks and rights, invitations, logos of their own, a board, stories between two gangs with a win rate, a monthly ranking with prizes for gangs and citizens, vehicles and vaults they use together, a shop for tickets, welfare members sign for, members on the map, a radio channel, a council that looks after them and a history |
| [raven_inventory](%5Braven%5D/raven_inventory/README.md) | Inventory UI, hotbar and player search: install, config, exports |
| [raven_vault](%5Braven%5D/raven_vault/README.md) | Personal, family, job and gang vaults with upgrades, sharing and history, shown in the inventory |
| [raven_trunk](%5Braven%5D/raven_trunk/README.md) | Vehicle trunks shown in the inventory, linked trunks for job scripts |
| [raven_garage](%5Braven%5D/raven_garage/README.md) | Garages, impound lot and police impound on `owned_vehicles` |
| [raven_logs](%5Braven%5D/raven_logs/README.md) | Central logs: SQL first, Discord copy, screenshots, search page, and a page for every player with gang, job, phone, police, money and vehicles, by the role of each staff member |
| [raven_admin](%5Braven%5D/raven_admin/README.md) | Staff panel: roles by rank, bans with hardware IDs, player search and profiles |
| [raven_weather](%5Braven%5D/raven_weather/README.md) | Weather, blackout and a day and night clock in GlobalState, automatic weather cycle |
| [raven_keys](%5Braven%5D/raven_keys/README.md) | Vehicle locks on U for owners, renters and given keys, locked by the server |
| [raven_useitems](%5Braven%5D/raven_useitems/README.md) | Usable items: instant animation, the server checks and applies the effect when the time is up |
| [raven_fashions](%5Braven%5D/raven_fashions/README.md) | Props worn through items, with job, grade, slot and cap checks on the server |
| [raven_alljob](%5Braven%5D/raven_alljob/README.md) | Gathering jobs by hand with levels, perks, VIP and level gates and trunk delivery |
| [raven_economy](%5Braven%5D/raven_economy/README.md) | Shops, sell points, item exchanges and daily missions per shop point, with limits and shared stock. An exchange can give tickets to a gang |
| [raven_market](%5Braven%5D/raven_market/README.md) | Shops that sell to players: a general shop with a cart for cash or bank, a gang shop for tickets, the welfare of a gang and its rewards, each in a popup of its own |
| [raven_banking](%5Braven%5D/raven_banking/README.md) | The bank: accounts with numbers, also shared ones, for jobs and for gangs, ATMs and branches, transfers also to players who are away, signs to pay at, envelopes, ATMs you place in the game, a window for staff, salaries from the account of a job, savings goals, pinned people, and a history of all of it |
| [raven_billing](%5Braven%5D/raven_billing/README.md) | Bills for every agency: fines, invoices to accept, bills of staff and of other scripts, paid in a window or taken by itself without the last money of a player, with refunds, disputes, instalments and windows for the leaders of an agency and for staff |
| [raven_ambulance](%5Braven%5D/raven_ambulance/README.md) | Being down and getting up again: a death the server confirms, a screen with real choices, buttons and places of event scripts, medics who treat for a bill, a dispatch with a map and a queue, and every case written down |
| [raven_police](%5Braven%5D/raven_police/README.md) | What officers do on the street: handcuffs, identity cards, walking somebody along, vehicles and searching, with the rights of every job by grade, a board of cases with a map, cards for new ones and a history, charges with fines and jail, records and warrants, and curfews |
| [raven_battleworld](%5Braven%5D/raven_battleworld/README.md) | Fights between two sides that run by themselves, 1 to 30 people each: rooms, arenas, a limit for each weapon, breaks for buffs, a score bar and a table in two looks, a winner in 3D, a council that watches unseen, takes reports and puts matches right, the best moment played again, kits, a schedule, watching a match from outside, prizes, challenges between gangs, and every match and kill written down for the history, the rankings and a page for each player |
| [raven_agency](%5Braven%5D/raven_agency/README.md) | The jobs people work for together: duty with hours the server counts, invitations, ranks and members in one window, also for members who are away, pay out of the account of the agency, and a history of all of it |
| [raven_council](%5Braven%5D/raven_council/README.md) | The menu of the city council, and community service on a beach that goes on after leaving the game and after a restart, with a history of who ordered it |
| [raven_skin](%5Braven%5D/raven_skin/README.md) | Everything a character wears: a creator for new ones, shops for clothes, hair, masks and faces, a wardrobe with outfits to send, pieces only for a job, a gang, a rank or an item, and a staff menu that locks a piece while you look at it |
| [raven_optimize](%5Braven%5D/raven_optimize/README.md) | Old rows deleted from the database bit by bit, and props on players without objects of the network |
| [Security](SECURITY.md) | Reporting a vulnerability |
| [tools](tools) | The load test and SQL benchmark used for the numbers, not part of the resource |

## Contributing

Found a bug? [Open an issue](https://github.com/raven-clown/es_extended/issues/new/choose) or send a pull request. [CONTRIBUTING.md](CONTRIBUTING.md) has the checks a change has to pass.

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
