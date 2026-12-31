# Test results

Release 1.1.1. **7,712 tests passed, 0 failed**, in 527 files. The page is written by `node tools/release/tests.js`, the same tests run for every pull request.

## Checks of the whole repo

| Check | What it looks at | Result |
|---|---|---|
| Compile | Every Lua file loads | 2006 files compiled, 0 failed |
| Architecture | Rules without natives, one place for the framework and the database, no calls around it | 46 resources checked, 0 allowlisted files, 0 problems |
| Notes for owners | Every function in `config/functions` says what it gets and gives back | 1819 functions checked, 0 with something missing |
| Documents | No dead link, and no setting, file or export that does not exist | 122 documents checked, 0 problems |
| The checks themselves | Each check finds a mistake that was put in on purpose | 18 passed, 0 failed |

## Tests of each resource

Rules and server code run in a real Lua 5.4 with the natives of the game replaced by small stand-ins. Page tests are the rules of a window, run in Node.

| Resource | Version | Lua | Page | Failed |
|---|---|---:|---:|---:|
| azael_dc-serverlogs | 1.1.0 | 12 |  | 0 |
| es_extended | 3.2.0 | 3 |  | 0 |
| nc_discordlogs | 1.1.0 | 27 |  | 0 |
| raven_admin | 1.15.4 | 219 | 6 | 0 |
| raven_agency | 1.2.0 | 173 | 22 | 0 |
| raven_alljob | 2.2.0 | 104 | 4 | 0 |
| raven_ambulance | 1.4.1 | 239 | 34 | 0 |
| raven_banking | 1.8.0 | 452 | 43 | 0 |
| raven_battleworld | 1.5.0 | 331 | 55 | 0 |
| raven_billing | 1.3.0 | 325 | 27 | 0 |
| raven_breakdown | 1.0.0 | 102 |  | 0 |
| raven_core | 3.24.0 | 752 |  | 0 |
| raven_council | 1.0.1 | 102 |  | 0 |
| raven_crafting | 1.7.1 | 173 | 25 | 0 |
| raven_economy | 1.9.1 | 117 | 17 | 0 |
| raven_expire | 2.2.3 | 22 |  | 0 |
| raven_fashions | 2.2.2 | 56 |  | 0 |
| raven_gameshop | 1.3.1 | 174 | 28 | 0 |
| raven_gangsystem | 1.12.0 | 348 | 96 | 0 |
| raven_garage | 3.6.1 | 134 | 10 | 0 |
| raven_garden | 1.1.0 | 91 | 7 | 0 |
| raven_hold | 1.1.1 | 140 |  | 0 |
| raven_hub | 1.0.0 | 55 | 19 | 0 |
| raven_hud | 1.0.0 | 109 | 27 | 0 |
| raven_inventory | 1.21.1 | 49 | 37 | 0 |
| raven_keys | 1.7.1 | 40 |  | 0 |
| raven_lib | 1.14.0 | 182 |  | 0 |
| raven_logs | 1.29.0 | 273 |  | 0 |
| raven_market | 1.2.0 | 105 | 19 | 0 |
| raven_menu | 1.1.2 | 47 | 35 | 0 |
| raven_minigames | 1.6.1 | 47 | 45 | 0 |
| raven_notify | 1.6.1 | 93 | 47 | 0 |
| raven_optimize | 1.1.1 | 30 |  | 0 |
| raven_phone | 1.11.1 | 343 | 86 | 0 |
| raven_playersname | 1.4.0 | 51 | 1 | 0 |
| raven_police | 1.5.1 | 255 | 24 | 0 |
| raven_process | 1.0.1 | 161 | 16 | 0 |
| raven_radiolist | 1.3.1 | 157 | 22 | 0 |
| raven_rewards | 1.0.1 | 86 | 10 | 0 |
| raven_skin | 1.2.2 | 98 | 17 | 0 |
| raven_squad | 1.1.1 | 43 |  | 0 |
| raven_stealjobs | 1.3.2 | 92 |  | 0 |
| raven_travel | 1.0.0 | 81 | 7 | 0 |
| raven_trunk | 1.14.1 | 39 |  | 0 |
| raven_useitems | 2.6.2 | 44 |  | 0 |
| raven_vault | 2.14.1 | 160 |  | 0 |
| raven_voice | 1.1.0 | 134 | 9 | 0 |
| raven_weather | 1.7.0 | 47 |  | 0 |
| **All** | | **6,917** | **795** | **0** |

## What these tests do not cover

Nothing here starts the game. Animations, props, sounds and how a window feels are checked by hand. Numbers measured with many players are in [benchmarks](../%5Bcore%5D/raven_core/docs/benchmarks.md).
