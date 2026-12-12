# Changelog

All notable changes to raven_inventory. Versions follow [semantic versioning](https://semver.org).

## [1.2.0] - 2026-12-13

### Added

- `Store:loadMany(ids)` in `lib/storage.lua`: loads many storages in one query per 100 ids, for lists such as a garage reading every trunk at once

## [1.1.0] - 2026-12-13

### Added

- `lib/storage.lua`: server storage engine for other resources, with batched saving and move validation
- `lib/points.lua`: client interaction points with markers, blips, streamed props, a text prompt and one key binding

## [1.0.0] - 2026-12-13

First public version, rewritten from the private server version for this core.

### Added

- Svelte UI built with Vite into `html/`, keeping the original look
- Config split by topic in `config/`, with hook functions in `config/functions/`
- Per-job search rules with whitelist or blacklist per items, weapons and accounts, and a confiscate mode
- Admin search command (`/inv <id>` by default)
- Container API: `openContainer`, `refreshContainer`, `buildList` and the `raven_inventory:containerAction` event
- `registerClientUse`, `block`, `setImage` and server `searchPlayer`, `endSearch`, `isSearched` exports
- English locale for every text in the game and the UI

### Changed

- Give, drop and use go through the core's own server events instead of the inventory's
- Drop countdown is set per item in seconds; items not listed drop at once

### Removed

- Server-specific integrations: vehicle keys, rentals, masks, generators, ID cards, vault and trunk scripts, and their item pictures
- jQuery, jQuery UI and Tilt

### Security

- Search now needs an allowed job and grade, distance and the same routing bucket, checked on the server for the whole session. Losing the job, the grade or admin ends the search at once
- The search code is no longer shared through GlobalState, which every client can read
- The server picks the search target from the session, not from the client
- Amounts are checked as whole numbers from 1 to 2,147,483,647, so NaN and fractions are refused
- Every search action is rate limited
