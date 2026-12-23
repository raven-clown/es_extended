# Changelog

All notable changes to raven_phone. Versions follow [semantic versioning](https://semver.org).

## [1.0.0] - 2026-12-23

### Added
- The phone as an item, with lock screen, home screen, control centre, notifications, search and a passcode the server checks
- A number for every character, kept when the phone is lost
- Eight apps: contacts, photos, clock, weather, notes, calculator, app store and settings
- Pictures from outside the game by link, from the clipboard or from a file. The server keeps its own copy under a name of twelve letters, so the length of a link does not matter and a link that runs out takes nothing with it
- Pictures as wallpaper, on the profile others see and for contacts
- The time where the player lives and the time in the city, next to each other. Alarms for both, they ring while the phone is put away
- `addApp`: other resources add apps that show up in the app store, made of rows or with a web page of their own. A sample is in `example`
- Notifications, badges and numbers for other scripts through exports
