# Credits

This core stands on other people's work. This page lists where each part came from, what was taken and under which license. If something of yours is used here and is missing or wrong, open an issue and it will be fixed.

## Base framework

| Project | Authors | License | What this core uses |
| --- | --- | --- | --- |
| [ESX Legacy](https://github.com/esx-framework/esx_core), `[core]/es_extended` 1.16.4 | Jérémie N'gadi (original es_extended, 2015-2024), the ESX Framework team (2022-2026) and contributors | GPL-3.0 | The whole starting point: xPlayer and its functions, `ESX.*` server and client API, callbacks, commands, points, menus, locales, `es_extended.sql` and the event names. This core keeps that API compatible and is distributed under the same license. |

## ESX resources folded into the core

These resources are no longer needed as separate resources. Their events, callbacks and exports keep working so scripts written for them still run.

| Project | Authors | License | Where it lives now |
| --- | --- | --- | --- |
| [esx_skin](https://github.com/esx-framework/esx_core/tree/main/%5Bcore%5D/esx_skin) | ESX Framework | GPL-3.0 | `server/modules/skin.lua`, `client/modules/skin.lua`: `esx_skin:*` events and callbacks, menu flow and job outfits |
| [skinchanger](https://github.com/esx-framework/esx_core/tree/main/%5Bcore%5D/skinchanger) | ESX Framework | GPL-3.0 | `shared/modules/skin.lua`, `client/modules/skin.lua`: component and prop list, `skinchanger:*` events |
| esx_status | ESX community | GPL-3.0 | `server/modules/status.lua`, `client/modules/status.lua`: status registration, tick model, `esx_status:*` events |
| esx_basicneeds | ESX community | GPL-3.0 | `config/status.lua`: hunger and thirst defaults, food and drink items (`Items`) |
| [esx_identity](https://github.com/esx-framework/esx_core/tree/main/%5Bcore%5D/esx_identity) | ESX Framework | GPL-3.0 | `migrations/002_identity_and_skin.sql`: identity columns on `users` |
| [esx_multicharacter](https://github.com/thelindat/esx_multicharacter) | Linden (thelindat) and ESX Framework | GPL-3.0 | `Config.Multicharacter` and the `charN:` identifier format |

## Projects used as references

Studied for ideas and layout. Their design shaped parts of this core.

| Project | Authors | What it shaped |
| --- | --- | --- |
| NCCore, an es_extended based core | NC | Config split into a `config/` folder with one file per system, per-function on and off switches (`Config.Functions.Server`), weapon skins listed inside each weapon's components |
| msc.change-weapons | FiveM Matrix Solutions Core | Weapon skin feature set: owned skins per weapon and the active skin. This core swaps weapon components instead of spawning objects in the hand |
| Seven Weapons | Seven Weapons authors | Add-on weapon components used by the commented examples in `config/weaponskins.lua` (upgrade tracks and a skin with variants, need the pack streamed) |
| [Cfx.re documentation](https://docs.fivem.net) | Cfx.re | OneSync, routing buckets, state bags, entity and network events, natives |
| [ESX documentation](https://docs.esx-framework.org) | ESX Framework | The public API this core keeps compatible |
| [txAdmin](https://github.com/citizenfx/txAdmin) | Tabarra and Cfx.re | `txAdmin:events:scheduledRestart` and `txAdmin:events:serverShuttingDown`, used to save before restarts and shutdowns |
| [MariaDB Knowledge Base](https://mariadb.com/kb/en/innodb-system-variables/) | MariaDB Foundation | InnoDB durability settings in [Saving and data safety](docs/saving-and-data-safety.md) |

## Code with its own credit

Small pieces kept with a credit comment next to them in the source.

| Code | Source | License | File |
| --- | --- | --- | --- |
| Module `require` | [ox_lib](https://github.com/overextended/ox_lib) by Overextended | LGPL-3.0 | `core.lua` |
| Vehicle type mismatch list | [txAdmin](https://github.com/citizenfx/txAdmin) | MIT | `client/functions.lua` |
| `ESX.Table.TableContains` | [qb-garages](https://github.com/JonasDev17/qb-garages) by JonasDev17 | GPL-3.0 | `shared/modules/table.lua` |
| Sorted `pairs` | [Stack Overflow answer 15706820](https://stackoverflow.com/a/15706820) | CC BY-SA | `shared/modules/table.lua` |
| Digit grouping | Richard Warburton (richard.warburton.it) | as published | `shared/modules/math.lua` |
| `String.prototype.format` | [Stack Overflow answer 35359503](https://stackoverflow.com/a/35359503) | CC BY-SA | `locale.js` |

## Runtime dependencies

| Project | Authors | License | Use |
| --- | --- | --- | --- |
| [FXServer](https://github.com/citizenfx/fivem) | Cfx.re | see project | Server runtime |
| [oxmysql](https://github.com/overextended/oxmysql) | Overextended | LGPL-3.0 | Database layer |

## Tools in `tools/`

| Project | Authors | License | Use |
| --- | --- | --- | --- |
| [wasmoon](https://github.com/ceifa/wasmoon) | ceifa | MIT | Lua 5.4 VM that runs the core in the load test |
| [node-mysql2](https://github.com/sidorares/node-mysql2) | sidorares | MIT | Database driver for the load test and SQL benchmark |
| [lua-language-server](https://github.com/LuaLS/lua-language-server) | LuaLS | MIT | Static checks |
| [cfxlua-vscode](https://github.com/overextended/cfxlua-vscode) | Overextended | MIT | CfxLua syntax plugin for the static checks |
| [MariaDB Server](https://mariadb.org) | MariaDB Foundation | GPL-2.0 | Throwaway database for measurements |
