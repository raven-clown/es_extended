# Changelog

All notable changes to raven_gangsystem. Versions follow [semantic versioning](https://semver.org).

## [1.12.0] - 2026-12-30

### Added
- Items with a number of uses show the bar with what is left and the picture of the piece. Needs raven_core 3.22.0 or newer, with an older one and for every other item nothing changes

## [1.11.1] - 2026-12-30

### Fixed
- Leaving the character closes the window and forgets its gangs and an open invitation. The game never told the resource, so they stayed until the next character was there
- `raven_gangsystem:gang` comes with `nil` then, so the places of the old gang leave the map

## [1.11.0] - 2026-12-29

### Changed
- A deeper look for the window of a gang, the ranking, the stories, the shop, the welfare and the council pages: two edges and light from the corners, round buttons and tabs, lit cards, bars in one plain color with round ends
- The banner of a running story and the invitation let the game show through
- Nothing changes in the config, the exports or the messages to the page

## [1.10.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `med_bandage` for `bandage`. Keep your own config when your server has the old names, or rename the items yourself

## [1.10.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.10.0] - 2026-12-27

### Added
- Export `getPast` with the gangs somebody is in and those they were in before, for the player page of raven_logs 1.22.0. In a `config/config.database.lua` you already changed take the new `Config.DatabasePast`, without it an old gang has no link to its logs

## [1.9.2] - 2026-12-26

### Fixed
- Invitations that were turned down stayed in memory until the restart. Those that no longer count are cleared with the next one

## [1.9.1] - 2026-12-26

### Added
- The logs name the player who joined, left, got another rank or became the leader, so raven_logs shows them on the page of that player

## [1.9.0] - 2026-12-25

**This changes who may rename a gang.** Until now a member with the right `edit` changed the name, the tag, the colour and the badge. From here on the name, the tag and the colour belong to the council, and members change the badge and the logo. For the way it was before write `name = "gang"`, `tag = "gang"` and `color = "gang"` into `config/config.fields.lua`.

### Added
- `config/config.fields.lua` says for the name, the tag, the colour, the badge and the logo who changes it: only the council, the gang as well, or nobody. For members each of them can have a price, days between two changes and a yes of the council, as only logos had it before. A type and a tier can say something else
- Several fields with a price in one save are one payment
- The form shows only what somebody may change. Price, days and what waits for the council stand at the field they belong to, and the button has the whole price. Without a field the button that opens the form is gone
- The council sees everything a gang asks for with what it is now and what it would be, and says yes or no to each
- A grade of the council can have single fields: `edit_name`, `edit_tag`, `edit_color`, `edit_shape` and `edit_logo`. `edit` is everything in the form as before
- Any colour for a gang: from a picker, as red, green and blue, or as a code such as `#3f78c8`. The colours of `Config.Colors` are there as before, and the switch `colorOwn` leaves only them. Bright badges have dark letters
- The right `ask` of the council, a yes or no to every field. `logo` stays the one for logos alone

### Changed
- The server refuses a save as a whole when one field in it is not allowed. Before it left out what belongs to the council
- Whoever founds a gang chooses its name and tag. The rest can be chosen where members may change it for free and at once, otherwise the gang gets the first colour and badge of the config
- A payment from the account of a gang is written down with the change. When the server stops in between it is taken after the next start, once
- What waits for the council costs with the yes what it cost when it was asked for
- `hourly` in `config/config.logo.lua` also counts what somebody sends to the council
- `Config.LogoBy`, `logoFee`, `logoWait`, `logoAsk` and `price`, `from` and `days` in `config/config.logo.lua` are gone from the config. They still count in a config that has them, until the logo has a line in `config/config.fields.lua`

It makes two new tables when it starts and moves what was in `raven_gangsystem_logos` into one of them. The old table stays empty and can be deleted. With a config of an older version copy `config.fields.lua`, `config.database.lua` and `config/functions/config.bank.server.lua`, then the rights in `config.council.lua` and the texts. `Config.BankTake` of your own can answer `true, "later"` when the bank did not say whether it took the money, it is called again then.

## [1.8.0] - 2026-12-25

### Added
- A gang uploads its own logo in the form for name and badge: a PNG with a transparent background, square, 512 x 512 and 512 KB at most. The numbers are in `config/config.logo.lua`. The form says what is needed and shows the logo in the sizes it has in the game before it is saved. A picture that is not square gets a transparent edge, one that is too small is refused
- A fee for a new logo, from the account of the gang or from the member who changes it, days between two new logos, and a yes of the council. A logo that is not saved costs nothing
- The files are in a folder of the resource or in a store that speaks the S3 protocol, `config/functions/config.logos.server.lua` can be your own
- The right `logo` of the council
- The switches `logoUpload`, `logoFee`, `logoWait` and `logoAsk`, all off at the start
- The client export `hideBanner`, for a resource that keeps the bar on top of the screen off for a while

### Changed
- A logo stands alone, without a badge around it
- `logo` in `getGang`, `getInfo` and the events is an address an `<img>` can use as it is, and `nil` for a gang without a logo. Before it was the name of a file or a link

It makes two new tables when it starts. With a config of an older version copy `config.logo.lua`, `config.database.lua` and `config/functions`, then the switches, the right `logo` in `config.council.lua` and the texts. Keep the folder `uploads` when you update from here on.

## [1.7.0] - 2026-12-25

### Added
- A ranking with a board for each type of gang and one for citizens in no gang, on the new page Ranking. Points have kinds of your own, such as zones, stories and events, and the board shows each of them or all together
- The board starts again every month or counts on, `reset` in `config/config.ranking.lua` says which. The points of every month and all of them together are kept either way, and older months can be looked at
- A log everybody can read: who got or lost how many points, what for, why and when
- Points from other scripts with `addPoints`, `removePoints`, `addCitizenPoints` and `removeCitizenPoints`, with a number of your own that counts only once
- The page Ranking of the council, to give and take points and to reset a board, a kind of points or one gang. New rights of the council: `points`, `reset` and `prize`
- Prizes for the places of a month, for each type and for the citizens: items, money, weapons and vehicles. They are set in the config, or in the game by picking them by picture and name. Everybody sees them beforehand, and they are fixed when the month is over. Rewards apart from the places are possible, and everybody reads who won and took what
- The right `reward_take` for the ranks
- The switches `ranking`, `rankLog`, `rankPeople` and `prizes`. `prizes` is off at the start, because it hands out things
- Exports for a resource that shows the shop, the items for tickets, the welfare or the rewards itself, such as raven_market and raven_economy. The window leaves out what they show, as long as they run
- Exports `getPoints`, `getCitizenPoints` and `getRanking`, `getGangs` on the client, events `raven_gangsystem:points`, `citizenPoints`, `pointsReset`, `month`, `reward` and `market`

It makes seven new tables when it starts. With a config of an older version copy `config.ranking.lua`, `config.database.lua` and `config/functions`, then the switches, `points` and `prizes` of `Config.Logs`, `prizes` of `Config.Tell` in `config.members.lua`, the rights of the council in `config.council.lua`, the right `reward_take` in `config.types.lua`, the ranks in `Config.Defaults` and `config/types` and the texts. Ranks a leader changed in the game have the new right off.

## [1.6.0] - 2026-12-25

### Added
- Tickets of the gang. Members hand in items for them, other scripts give and take them with `addTickets` and `removeTickets`, and a gang can start with some
- A shop that takes tickets for items, money, weapons and vehicles. A tier decides what its gangs can buy, a type can sell things of its own. A vehicle needs raven_garage and goes to the gang, to the buyer or where the buyer wants it
- Welfare: each member signs once in a round, a week, a month or a single time. Every level with enough signatures goes into a store of the gang, and members with the right hand it out from there
- The tabs Shop and Welfare, with what is left in the store, who signed and who took what. The history has a filter for both
- The rights `ticket_trade`, `shop_buy` and `welfare_take`
- The switches `tickets`, `shop` and `welfare`, for everybody, a type or a tier. All three are off at the start, because they hand out things
- Exports `getTickets`, `addTickets` and `removeTickets`, events `raven_gangsystem:tickets`, `bought` and `welfare`, and the hooks `WillBuy`, `Bought` and `WillSign`

### Changed
- The leader can not disband while something is in the welfare store of the gang
- Requests to the council from somebody who is not in it go to the anti-cheat of raven_core 3.11.0 as `gangsystem`, only as a log. The console has the line with an older core

It makes two new tables when it starts. With a config of an older version copy `config.shop.lua`, `config.welfare.lua`, `config.database.lua`, `config.events.lua` and the new functions in `config/functions`, then the switches, the rights, `welfare` of `Config.Tell` in `config.members.lua`, `shop` and `welfare` of the tiers, the ranks in `Config.Defaults` and `config/types` and the texts. Ranks a leader changed in the game have the new rights off.

## [1.5.0] - 2026-12-25

### Added
- Vaults of the gang with raven_vault 2.13.0: several for each gang, with the rights `vault_open`, `vault_put`, `vault_take` and `vault_craft`, a size by tier and a rank it takes to open one
- The tab Vaults: how full they are, and who put in or took out what. The council sees it too
- A limit for what a member takes out in a day, by rank. Off at the start
- A button that opens a vault from the window, with places where it does not. Off at the start
- Members see each other on the map with raven_squad 1.1.0
- A radio channel for every gang with raven_radiolist 1.1.0, on the page of the gang
- The tag of the gang above the head with raven_playersname. Off at the start
- The switches `vault`, `vaultHistory`, `vaultLimit`, `vaultAnywhere`, `map`, `radio` and `names`, for everybody, a type or a tier
- Exports `getRadio`, `getVaultGangs`, `vaultRights`, `vaultLevel`, `vaultLeft` and `tookFromVault`

### Changed
- The leader can not disband while something is in a vault of the gang

It makes one new table when it starts. With a config of an older version copy `config.vault.lua`, `config.together.lua`, the two files for them in `config/functions` and the new `config.framework.client.lua` and `config.database.lua`, then the switches, the rights, `vault` of the tiers, `vaults`, the ranks in `Config.Defaults` and `config/types` and the texts. Ranks a leader changed in the game have the new rights off.

## [1.4.0] - 2026-12-24

### Added
- The right `bank_bill` to pay bills from the account of a gang, apart from taking money out. The leader and the rank below have it. It is there while raven_banking and raven_billing both run
- The switch `bankBills`, for everybody, a type or a tier
- `resource` of an entry in `Config.Rights` can be a list, then all of them have to run

### Fixed
- With `cars` off for a type or a tier the rights `car_rules` and `car_lock` are off there too

raven_banking and raven_billing do not pay bills for gangs yet. Until versions that do are there the right can be set and does nothing. With a config of an older version copy the switch, the right, the ranks in `Config.Defaults` and `config/types` and the text over. Ranks a leader changed in the game have the new right off.

## [1.3.0] - 2026-12-24

### Added
- The rights `bank_see`, `bank_in`, `bank_out` and `bank_manage` for the account of a gang, on the page with the ranks while raven_banking runs. The leader has all four, the rank below sees, puts in and takes out, members see and put in. Reserves and prospects have none
- The switch `bank`, for everybody, a type or a tier

### Changed
- The names of the ranks stay on top while the rights below them scroll

### Fixed
- With the switch `ranks` off, names and rights a leader set before do not count any more, only the config does. They are kept for when it is on again
- An open window follows when a resource with rights starts or stops
- A right that is in `Config.Rights` twice is named in the console

raven_banking 1.3.0 has no accounts for gangs yet. Until a version that has them is there the rights can be set and do nothing. With a config of an older version copy the switch, the rights, the ranks in `Config.Defaults` and `config/types` and the texts over. If you had turned on the example `bank_see` in `Config.Rights`, take that line out. Ranks a leader changed in the game keep their rights, the new ones are off there until somebody turns them on.

## [1.2.1] - 2026-12-24

### Changed
- The win rate is smaller. On the board it is beside the number of members and says what it is. With a config of 1.2.0 copy the text `rate_card`, without it the card has only the number

## [1.2.0] - 2026-12-24

### Added
- Vehicles a gang uses together, with raven_garage 3.4.0. Members lend a vehicle or give it to the gang, and the others take it out at the garages. Only the person who took it out last locks it and opens its trunk
- A tab Vehicles on the page of the gang and for the council: where each one is, who has it since when, who had it before, its condition and its history
- The rights `car_take`, `car_put`, `car_remove`, `car_rules` and `car_lock`. A vehicle can be for a rank and those above it, or for single members
- Vehicles locked to the gang, which only an admin unlocks
- `cars` in a tier for how many vehicles fit, `config/config.garage.lua` and the switches `cars`, `carLend`, `carGive`, `carRules`, `carLock` and `carHistory`
- The exports `getCars` and `lockCar`, and the hook `WillPutCar`

### Changed
- A leader can not disband while a vehicle of the gang is outside
- Pages and tabs of the window stay when another one opens, with their scroll position and what was typed, and glide over each other
- Rights that belong to another resource appear and go in an open window when that resource starts or stops

Two new tables are made when the resource starts. With a config of an older version copy `config/config.garage.lua`, `config/functions/config.garage.server.lua`, the new queries in `config/config.database.lua`, the switches, rights, `cars` of the tiers and texts over. Ranks a leader changed in the game keep their rights, the new ones are off there until somebody turns them on.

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
