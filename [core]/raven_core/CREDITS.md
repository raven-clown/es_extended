# Credits

This core is built on ESX Legacy and keeps its API. This page lists what came from where and under which license. If something of yours is used here and is missing or wrong, open an issue and it will be fixed.

## Base framework

| Project | Authors | License | What this core uses |
| --- | --- | --- | --- |
| [ESX Legacy](https://github.com/esx-framework/esx_core), `[core]/es_extended` 1.16.4 | Jérémie N'gadi (original es_extended, 2015-2024), the ESX Framework team (2022-2026) and contributors | GPL-3.0 | The whole starting point: xPlayer and its functions, `ESX.*` server and client API, callbacks, commands, points, menus, locales, `es_extended.sql` and the event names. This core keeps that API compatible and is distributed under the same license. |
| [ESX documentation](https://docs.esx-framework.org) | ESX Framework | see project | The public API this core keeps compatible |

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

## Files shipped to clients

These came with the ESX Legacy UI and are served from `html/`.

| Project | Authors | License | Use |
| --- | --- | --- | --- |
| [mustache.js](https://github.com/janl/mustache.js) | mustache.js contributors | MIT | `html/js/mustache.min.js`: templates of the core UI |
| Pricedown font | Typodermic Fonts | see the font's license | `html/fonts/pdown.ttf` |
| Bank Gothic font | see the font's license | commercial, check before redistributing | `html/fonts/bankgothic.ttf` |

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
