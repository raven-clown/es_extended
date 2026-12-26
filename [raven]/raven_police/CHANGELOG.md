# Changelog

All notable changes to raven_police. Versions follow [semantic versioning](https://semver.org).

## [1.1.0] - 2026-12-26

### Added
- Charging up to five people at once with the charges of `config/config.charges.lua`: a fine, or a fine and jail. Grades with the right `change` can set other numbers within limits
- The fine is one bill of raven_billing, whoever pays it. Without raven_billing it is taken in cash
- Jail in the prison or in the cells of the station. The server counts the time, it waits while somebody is away, and it is still there after a restart
- Prison clothes over the own ones, getting up in jail after dying there, and a card with the time that is left
- A list of the prisoners. A higher grade lets somebody out or takes minutes off, with a reason
- Records of everybody: charges, bills, times in jail. Warrants and watches with a reason, a name and an end
- A warrant shows on the identity card, with the owner of a vehicle and in the window
- The window has pages: cases, charge, prisoners and records. Everybody sees the ones their grade may use
- Exports `jail`, `release`, `isJailed`, `getJailTime`, `isWanted` and `getRecord`, events and hooks for all of it
- `getWork` also has the fines that were paid
- During a match of raven_battleworld nobody in it is handcuffed, walked along, seated, searched or charged, and does it to nobody. Handcuffs rest until it is over. `Config.Features.match` turns it off, and the export `forbidPolice` does the same for other scripts

### Changed
- `Config.Jobs` knows the rights `charge`, `change`, `records`, `wanted` and `release`. Add them to your own table, nobody has them by themselves
- F5 also opens the window for a grade without the cases when it may use one of the other pages

## [1.0.0] - 2026-12-26

### Added
- A menu on F6 with everything a job may do, and the rights of every job by grade in `config/config.jobs.lua`
- Handcuffs on J. They need hands up, somebody on the ground or a hit with a stun gun, and stay on after leaving the game and after a restart
- An identity card with name, job, gang or family and its logo
- Walking somebody in handcuffs along, with raven_hold 1.1.0
- Putting somebody into a vehicle and taking them out
- Searching somebody, whose vehicle it is, and sending it to the pound
- A board of cases on F5 with a map, several officers for a case, a result and a history
- Small cards for new cases. ALT and the number takes one, and every player can turn off kinds
- Calls to 191, robberies and thefts become cases by themselves
- Exports, events, hooks and logs, and `getWork` for the pay of raven_agency
