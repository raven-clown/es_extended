# Changelog

All notable changes to raven_gangsystem. Versions follow [semantic versioning](https://semver.org).

## [1.1.0] - 2026-12-24

### Added
- Stories, fights between two gangs over some days. The council draws up a contract with a name, fights, how points count, points to win, a place, start, end and stake. A story starts and ends by itself, can be paused, ended early or cancelled, and its points can be corrected later
- A page for stories that everybody can look at, with the contract and who set which points
- A win rate with the last results on the page of the gang, the board and the page of the council. The board can be sorted by it, and a press shows each result
- A bar on top of the screen for a start, new points and an end, for the two gangs or everybody
- The rights `story` and `score` for the grades of the council
- The switches `story`, `winrate`, `banner` and `stake`, and `config/config.story.lua`
- The exports `getStory`, `getStories`, `getRecord`, `addScore` and `setScores`, and the events `storyStarted`, `scoreChanged` and `storyEnded`

### Changed
- A leader can not disband a gang with an open story. When the council disbands it, the story is cancelled

Two new tables are made when the resource starts. With a config of an older version copy `config/config.story.lua`, the new switches, council rights and texts over.

## [1.0.0] - 2026-12-24

### Added
- Types of gangs, one file each, with their own tiers, ranks, room for members and conditions. Gang, family, MC and women come with it
- Ranks with rights the leader changes in the game, reserves with a limit of their own, giving the lead away
- Invitations with a yes or no on the screen, leaving, taking out with a reason, days to wait before joining again
- A filter for members who were away for long
- A board with all gangs by type and tier
- A council with gangs, waits, its members and a log. Each grade of a job has its own rights
- A history for each gang and the earlier gangs of a player
- Disbanding, and bringing a gang back with its members for some days
- Protection until a date, marks, badges made of tag, shape and colour, and logos
- Items and a job for members
- One switch for each feature. What is off is not in the window and the server refuses it. A type or a tier can turn off more
- Exports, events and hooks for other resources
