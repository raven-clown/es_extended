# Changelog

All notable changes to raven_battleworld. Versions follow [semantic versioning](https://semver.org).

## [1.5.0] - 2026-12-29

### Added
- The hook `Spectating` on the client, told when the player begins to watch a match from outside and when they are back

### Changed
- The big screens and watching a match take [raven_hud](../raven_hud/README.md) off the screen while it runs. In a config you already changed, copy `Config.Hooks.BigScreen` and `Config.Hooks.Spectating` from the new `config.functions.client.lua`

## [1.4.0] - 2026-12-29

### Changed
- A deeper look for the rooms, the schedule, the rankings, the history and the dialogs: a window with two edges and light from its corners, round buttons and tabs, lit cards
- The score, the kill feed, the table, the chat and the council panels let the game show through
- Every bar is one plain color with round ends
- Nothing changes in the config, the exports or the messages to the page. Colors in `custom.css` keep working

## [1.3.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `food_bread` for `bread`. Keep your own config when your server has the old names, or rename the items yourself

## [1.3.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.3.0] - 2026-12-26

### Added
- Kits: a room can hand the same weapons, ammunition and armour out to everybody. The own weapons of the same kind come back when somebody leaves the match, also after a crash
- A schedule: the council plans matches for later, and matches of the config open by themselves on their days. Both sides are asked before it starts
- Watching a match from outside: whoever watches stays where they are and sees the match built again on their own screen, 30 seconds later than it happens. Members of both gangs can not
- Prizes for the winners and the best player, money or items. They are written down with the result and given once, also after a crash. Off until `prizes` is turned on
- Leaders of a gang challenge another gang, a leader over there accepts, and the room opens without the council. Off until `challenge` is turned on
- Whoever is in handcuffs or in jail of raven_police stays out of a match, also when they were caught while the room waited. The switch is `custody`
- The exports `addSchedule`, `removeSchedule`, `getSchedule`, `spectate`, `stopSpectating`, `getSpectated`, `getSpectators`, `sendChallenge`, `acceptChallenge`, `declineChallenge`, `withdrawChallenge`, `getChallenges` and `getPrizes`, the events `spectator` and `prized`, and nine hooks
- `config.kits.lua`, `config.schedule.lua`, `config.spectate.lua`, `config.prizes.lua` and `config.challenge.lua`

### Changed
- Two new tables, one for the schedule and one for prizes. Both are made at the start
- A room that is gone from the list fades out
- The big word on the screen with the best players stands above their heads
- Results of matches that end in the same moment are written one after the other

### Fixed
- Whoever joins is checked once more after the hook `CanJoin`, so nothing that changed meanwhile is missed

## [1.2.0] - 2026-12-26

### Added
- The history of every match: all of them, those of the own gang or the own ones, with a search for a code or a gang. One match shows its rounds, everybody with their weapons, and what was put right
- Rankings of gangs, players and weapons for a day, a month, a season or for ever, for each kind of match and each arena, and who kills most with one weapon
- A page for each player with averages next to those of everybody, the last matches as a line, each weapon, and whom they meet most
- The council puts the result of a match right that is over, with a reason. Points, the story and all sums move by the difference
- The best moment of a match, played again before the summary
- One line about the result for both gangs or for everybody
- The exports `getStats`, `getAverages`, `getWeapon`, `getWeaponRanking`, `getRanking`, `getMatch`, `getMatches`, `amendMatch`, `addPoints`, `removePoints`, `addGangPoints`, `registerStat` and `addStat`, the event `amended` and two hooks
- `config/config.history.lua`, and seven features: `play`, `announce`, `history`, `results`, `ranking`, `stats` and `extra`

### Changed
- `exports.raven_battleworld:open` takes the page it starts with
- What players did is also kept as a sum for the month and for ever. The first start makes these sums out of the days that are there, with four new tables and one new column

## [1.1.0] - 2026-12-26

### Added
- Council mode: the council flies through a match, nobody sees or hits them, with names, health, armour and buffs over everybody and both sides in a list. A click follows somebody
- Putting a running match right from there: health and getting up, the base, lost weapons, a substitute, a pause, time, score, the round again, weapon limits from the next round on, and cancelling. Score, a round again, a substitute, taking somebody out and cancelling need a reason. Everything is written down with the name of who did it
- A chat for the own side, and one that goes to the council. The first one of the council who takes a report has it, answers in the same place and can go there at once. Reports nobody takes are shown again
- Help without the council: once in a match whoever is stuck goes back to the base, and the heads of both sides can agree on a pause or on playing a round again
- The exports `enterCouncil`, `leaveCouncil`, `getCouncil`, `correct` and `getReports`, the events `council`, `reported`, `corrected` and `replay`, and three hooks
- `Config.Watch`, `Config.Correct` and `Config.Reports`, and the key `U` for the chat

### Changed
- Cancelling a match that runs asks for a reason, as long as the feature `correct` is on
- The table `raven_battleworld_log` has a column more, and there is a new table for reports. Both are made at the start

## [1.0.0] - 2026-12-26

### Added
- Rooms for a gang against a gang, a gang against people without one, and open rooms with a password, 1 to 30 people on each side. Members of both sides join with one key
- Matches that run by themselves: a break in the base with a locker, a countdown, a round, a break on the field for buffs, and everybody back where they were at the end
- A limit for each weapon and side, with a list of who had too many, and sets of limits that can be saved
- A ring around the arena, getting members of the own side up, giving a round up, coming back after a lost connection and filling free places in a break
- A score bar, a table, a list of kills and the buffs of the own side in two looks
- Screens for the start and the end of a round, a winner in 3D, the best players in a line and a summary, each one can be left out
- The best player of a match, awards, rank points and points of a story in raven_gangsystem
- Pausing and cancelling a match for the council
- Every match, every kill and what each player did with each weapon in the database
- Exports, events and hooks for other scripts, and logs
