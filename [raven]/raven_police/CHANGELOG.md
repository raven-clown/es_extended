# Changelog

All notable changes to raven_police. Versions follow [semantic versioning](https://semver.org).

## [1.5.1] - 2026-12-30

In a config you already changed copy `Config.FrameworkDimension` into your `config/functions/config.framework.server.lua`. Without it the jail works as before, and other scripts still do not hear of the change.

### Fixed
- raven_core moves a prisoner into the routing bucket of `Config.Jail.bucket` and back, so `esx:dimensionChanged` is raised and scripts that follow the dimension of a player, such as raven_hold, hear of it

## [1.5.0] - 2026-12-30

`config/functions/config.phone.client.lua` is new. In a config you already changed copy `call_back` of `config/config.locale.lua`.

### Added
- An officer on a case that came from raven_phone 1.11.0 calls back whoever asked for help, from the case. They see that the police calls, and a hidden number stays hidden. Without such a phone the button is not there
- A message to 191 on raven_phone 1.11.0 is a case on the board, and calling and writing are the same one. Taking it, giving it back and closing it on the phone or here is the same thing
- The switch for a kind of case and the page for work notifications on the phone are one choice, kept with the character. What was turned off here before is taken over once. Sound and banner can be turned off alone there, and the phone vibrates for a card. Without such a phone the choice stays on the computer of the player as before
- Exports `openService`, `takeCase`, `leaveCase` and `finishCase` on the server, and `getKinds` on the client

## [1.4.0] - 2026-12-29

### Changed
- A deeper look for the board of cases, the charges, the identity card and the dialogs: two edges and light from the corners, round buttons, lit cards, bars in one plain color with round ends
- What stands on the screen while you play lets the game show through
- Nothing changes in the config, the exports or the messages to the page. Colors in `custom.css` keep working

## [1.3.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.3.0] - 2026-12-27

### Added
- The logs of a search, an escort, an identity card and of putting somebody into a vehicle or taking them out name the person it happened to, so raven_logs shows them on the page of that player. The logs of vehicles name the plate

### Changed
- `Identity card`, `Escort` and `Vehicle` are written down in a new config. In a `config/config.general.lua` you already have they are `false`, give them a color in `Config.Logs` to have them

## [1.2.1] - 2026-12-26

### Changed
- Searching for a person by name is much faster with many characters, with the index of raven_core 3.17.0

In a `config/config.database.lua` you already changed: take the new `Config.DatabaseSearch`

## [1.2.0] - 2026-12-26

In a config you already changed:
- Add the rights `curfew` and `chase` to `Config.Jobs` in `config/config.jobs.lua`, nobody has them by themselves
- Take the new `config/functions/config.framework.client.lua`, or copy `Config.FrameworkInput` and `Config.FrameworkInputClose` into yours. The countdown in raven_notify needs `Countdown` and `StopCountdown` of `config/functions/config.functions.client.lua`
- Copy the new texts of `config/config.locale.lua`

### Added
- Curfews, opened from the menu around the officer in the sizes of `config/config.curfew.lua`, with a name or called like the street. 15 at once at most, ten seconds between two of the same officer, and each ends by itself after 30 minutes
- The circle of a curfew on the map, its edge in the world for who is close to it, and 15 seconds to leave for who walks in
- The countdown to stop a vehicle: the key of the handcuffs in a vehicle, and everybody within 20 meters counts down together. It shows in raven_notify, or in a card without it
- The entry `curfew` for `getActions` and `act`
- Exports `inCurfew`, `getCurfews`, `startCurfew` and `stopCurfew`, events and hooks for all of it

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
