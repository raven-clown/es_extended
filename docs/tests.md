# Test results

Release 1.0.0. **6,302 tests passed, 0 failed**, in 400 files. The page is written by `node tools/release/tests.js`, the same tests run for every pull request.

## Checks of the whole repo

| Check | What it looks at | Result |
|---|---|---|
| Compile | Every Lua file loads | 1647 files compiled, 0 failed |
| Architecture | Rules without natives, one place for the framework and the database, no calls around it | 38 resources checked, 0 allowlisted files, 0 problems |
| Notes for owners | Every function in `config/functions` says what it gets and gives back | 1513 functions checked, 0 with something missing |
| Documents | No dead link, and no setting, file or export that does not exist | 104 documents checked, 0 problems |
| The checks themselves | Each check finds a mistake that was put in on purpose | 18 passed, 0 failed |

## Tests of each resource

Rules and server code run in a real Lua 5.4 with the natives of the game replaced by small stand-ins. Page tests are the rules of a window, run in Node.

| Resource | Version | Lua | Page | Failed |
|---|---|---:|---:|---:|
| azael_dc-serverlogs | 1.1.0 | 12 |  | 0 |
| es_extended | 3.2.0 | 3 |  | 0 |
| nc_discordlogs | 1.1.0 | 27 |  | 0 |
| raven_admin | 1.13.1 | 180 |  | 0 |
| raven_agency | 1.1.1 | 172 | 21 | 0 |
| raven_alljob | 2.1.4 | 103 | 1 | 0 |
| raven_ambulance | 1.2.1 | 225 | 32 | 0 |
| raven_banking | 1.7.3 | 451 | 42 | 0 |
| raven_battleworld | 1.3.1 | 329 | 52 | 0 |
| raven_billing | 1.2.4 | 324 | 26 | 0 |
| raven_core | 3.21.0 | 662 |  | 0 |
| raven_council | 1.0.1 | 102 |  | 0 |
| raven_crafting | 1.5.1 | 166 | 22 | 0 |
| raven_economy | 1.7.1 | 112 | 10 | 0 |
| raven_expire | 2.2.1 | 21 |  | 0 |
| raven_fashions | 2.2.1 | 56 |  | 0 |
| raven_gameshop | 1.1.2 | 171 | 22 | 0 |
| raven_gangsystem | 1.10.1 | 346 | 94 | 0 |
| raven_garage | 3.5.1 | 125 | 5 | 0 |
| raven_hold | 1.1.1 | 140 |  | 0 |
| raven_inventory | 1.18.2 | 24 | 18 | 0 |
| raven_keys | 1.7.1 | 40 |  | 0 |
| raven_lib | 1.13.0 | 176 |  | 0 |
| raven_logs | 1.23.0 | 264 |  | 0 |
| raven_market | 1.0.1 | 103 | 16 | 0 |
| raven_menu | 1.0.2 | 45 | 31 | 0 |
| raven_minigames | 1.5.0 | 45 | 41 | 0 |
| raven_notify | 1.5.0 | 90 | 44 | 0 |
| raven_optimize | 1.1.1 | 30 |  | 0 |
| raven_phone | 1.9.1 | 274 | 75 | 0 |
| raven_playersname | 1.3.0 | 51 |  | 0 |
| raven_police | 1.3.1 | 242 | 22 | 0 |
| raven_radiolist | 1.1.2 | 72 | 8 | 0 |
| raven_skin | 1.1.1 | 96 | 16 | 0 |
| raven_squad | 1.1.1 | 43 |  | 0 |
| raven_stealjobs | 1.3.1 | 92 |  | 0 |
| raven_trunk | 1.14.1 | 39 |  | 0 |
| raven_useitems | 2.6.1 | 44 |  | 0 |
| raven_vault | 2.14.1 | 160 |  | 0 |
| raven_weather | 1.7.0 | 47 |  | 0 |
| **All** | | **5,704** | **598** | **0** |

## What these tests do not cover

Nothing here starts the game. Animations, props, sounds and how a window feels are checked by hand. Numbers measured with many players are in [benchmarks](../%5Bcore%5D/raven_core/docs/benchmarks.md).
