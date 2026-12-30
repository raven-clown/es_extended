# Changelog

All notable changes to raven_ambulance. Versions follow [semantic versioning](https://semver.org).

## [1.4.1] - 2026-12-30

### Changed
- An item with a number of uses is counted with all its pieces. Needs raven_core 3.22.0 or newer. In a config you already changed, copy the counting function from the new `config.framework.client.lua`

## [1.4.0] - 2026-12-30

In a config you already changed:
- Copy `Config.Phone.work` and `Config.Phone.watch` into your `config/functions/config.others.server.lua`. `config/functions/config.phone.client.lua` is new
- Add `phone` to `Config.Calls` in `config/config.calls.lua` and `serviceCalled` to `config/config.events.lua`, and copy `note_called`, `no_name`, `call_back`, `end_helped` and `end_nobody` of `config/config.locale.lua`

### Added
- Who calls or writes to 1669 on raven_phone is a case of the dispatch, also when they are not down. Somebody who is down and called a medic already keeps the one case they have. `service = false` at `dispatch` in `config/config.features.lua` turns it off. The dispatch itself stays off until you turn it on
- With raven_phone 1.11.0 taking such a case, giving it back and finishing it on the phone or here is the same thing
- The medic on such a case calls back whoever asked for help, from the case. They see that the medics call, and a hidden number stays hidden. Without such a phone the button is not there
- Medics turn off the calls of people who are down and the question of the queue on the page for work notifications of the phone. Who turned the question off is skipped and the next one is asked at once
- Exports `openService` and `leaveCase` on the server, and `getNotices` on the client. Old cases can have ended with `helped` or `nobody`

## [1.3.0] - 2026-12-29

### Changed
- A deeper look for the dispatch, the fees, the blacklist and the panels of a player who is down: two edges and light from the corners, round buttons, lit cards, bars in one plain color with round ends
- What stands on the screen while you play lets the game show through
- Nothing changes in the config, the exports or the messages to the page. Colors in `custom.css` keep working

## [1.2.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `med_kit` for `i_medkit` and `med_saline` for `i_saline`. Keep your own config when your server has the old names, or rename the items yourself. `sql/items.sql` adds the new ones

## [1.2.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.2.0] - 2026-12-26

### Added
- `getWork`, an export with every case, who worked on it and what was paid for it so far, for scripts that pay wages. A case comes again when its payment changes
- `Config.Bills.of` and `Config.Bills.sums` in `config/functions/config.others.server.lua`, which ask for one bill and read it

### Fixed
- What was paid of a bill stayed wrong in the case when the database was away for longer than about 20 seconds. It is now tried until it works, also after a restart
- A bill that was paid, changed or cancelled while raven_ambulance was not running, or paid before the case knew its number, is caught up
- A dispute that made a bill cheaper did not change the case
- A payment that raven_billing told after the bill was cancelled put the old sum back into the case

### Changed
- The table of the cases has the new column `changed`. It is added on the first start
- `config/config.database.lua` and `config/functions/config.others.server.lua` have to be replaced too, see README

## [1.1.0] - 2026-12-25

Everything new is off until it is turned on in `config/config.features.lua`.

### Added
- `dispatch`: a window for medics with every call and every colleague on a map, and a queue that asks one medic after the other. Whoever is free the longest is asked, the nearest, whoever looks after the zone, or nobody
- Cards on the screen of a medic: a case to take or to pass on, the way to it, and the own place in the queue
- Whoever called sees their place in the line, which medic is coming and how far they still are
- A case that asks for one more medic, people who are down next to each other as one case, and leaders who send a medic
- A medic who does not move, goes down or leaves loses the case to the next one
- `zones`: a price for each part of the map. A price with `always = true` can still be chosen instead
- `history`, `stats` and `blacklist`: pages with old cases, what each medic did in a day, a week, a month or altogether, and patients to be careful with
- `calm`: somebody who gives up again and again while a medic is on the way can not call for a while
- `countCases`, an export with the cases that count for each medic between two moments, for scripts that pay a bonus or a wage
- Exports `getCases`, `acceptCase`, `addCase`, `closeCase`, `getHistory` and `getMedicStats`, `openDispatch` on the client, the events `taken`, `arrived`, `released` and `closed`, and the hooks `WillTake`, `Taken`, `CaseClosed` and `OnAsked`

### Changed
- A case has the times a medic took it and arrived, its zone, and everybody who helped. The tables of 1.0.0 are brought up to date on the first start
- Health and a saline drip for the same patient within `Config.Cases.again` minutes are written down, but not counted for the medic again
- `config/config.database.lua`, `config/config.locale.lua` and `config/functions/` have to be replaced too, see README

## [1.0.0] - 2026-12-25

### Added
- Being down is decided by the server from the health it reads itself. It sets `isDead` of the player and keeps the time, also over leaving, joining again and a restart
- A small panel at the bottom of the screen with a heartbeat line, the time until getting up, how many medics are on duty, how far the next one is, and buttons for calling a medic, calling the own gang, moving a stuck body and giving up
- Two more panels for events, a ring and one for team fights. Another script brings its own buttons, places, lives and waiting times with `setMode`
- The time depends on how many medics are on duty, and gets shorter when they go off duty
- A menu for medics: identity card, bringing back one or everybody around, health, a saline drip, writing a bill, carrying, and laying bodies down in front
- Fees go out as bills of raven_billing for the account of the ambulance, or are taken in cash without it. A fee is written down first and never charged twice
- Every case is written down: who, where, how long, who helped, and what became of the fee
- Places where players treat themself while no medic is there, off at first
- Exports, events and hooks on both sides, and logs in the category `ambulance`
