# Changelog

All notable changes to raven_inventory. Versions follow [semantic versioning](https://semver.org).

## [1.6.0] - 2026-12-13

### Changed
- Vaults and trunks send only what changed. The shared storage library records which entries a move, `add`, `remove`, `wipe` or `purge` touched while someone has the storage open, and `broadcast` sends `{ d = true, i?, a?, w? }` with their new counts instead of the whole store. Opening sends counts only (`Store:compact`), labels come from the client's item catalog. In a vault with 200 item kinds: 11.25 KB to 0.04 KB per move, 11.23 KB to 3.52 KB per open, and 833 us to 29 us of server Lua per move and broadcast
- The UI gets patches. The client compares each list with what the page already shows and sends `{ set, del }` for the entries that changed; the page updates those entries in place, so cards that did not change are not rendered again. Full lists on open are merged the same way
- Motion uses the shared tokens: `--ease: cubic-bezier(0.22, 1, 0.36, 1)`, `--dur-press` 150 ms, `--dur-fast` 180 ms, `--dur` 250 ms, `--dur-slow` 400 ms. The global `* { transition: 0.5s all }` and the other `0.5s all` rules are gone; show and hide animate opacity only, hover fades use explicit properties, closing is faster than opening, and `prefers-reduced-motion` turns motion off

### Added
- `patchContainer(id, payload, title)` export and `openContainer({ store = payload })` for the compact store format. `openContainer({ items })` and `refreshContainer` still work
- `lib/storeview.lua`, the client side of the store format

## [1.5.0] - 2026-12-13

### Added
- `Store:purge(kind, name, dry, touched)` in the shared storage library finds one item or weapon in every storage of a table, both in memory and in the database, a page at a time, and takes it all out, with an item history row for each storage.

## [1.4.0] - 2026-12-13

### Added
- Trunks, vaults and stashes write their own item history through es_extended's `ledgerHolder`: what came in, what went out, what is left and which script did it. Clearing a storage records every item it held.
- Renaming a storage (a plate change) records its contents as handed from the old name to the new one, so traces and the network carry on across the change.
- Searching a player passes `confiscated` or `searched` as the reason of each item taken or given.

### Changed
- A storage move that is refused or fails clears its ledger tag, so the next change by the same resource is not filed under that storage.
- Corners in the UI are a little less round.

## [1.3.1] - 2026-12-13

### Changed
- Item changes while the inventory is closed no longer rebuild and send the item list to the UI. The list is sent when the inventory opens or the hotbar shows.
- The dead check behind the open key and the hotbar keys reads a flag kept in sync by es_extended's events instead of copying the whole PlayerData each press. Loading the hotbar copies PlayerData once instead of once per slot.
- `RavenStorage.MOVE_FIELDS` lists the player fields `Store:move` uses, so vault and trunk can fetch only those.

## [1.3.0] - 2026-12-13

### Added

- Expiry badge on item and weapon cards with the date in the tooltip, red near the end (from raven_expire)
- Bound items show a lock and have no GIVE or DROP, and storages refuse them (es_extended item rules)
- KEYS tab listing owned and rented vehicles from raven_garage, with give, rent out and details (owner, renter, end time, rental history). `Config.Keys`
- `RavenStorage.storable` for storage rules

### Changed

- Blue accent to match the garage, red only for warnings
- Cards redesigned: the count sits in a chip inside the card, the name bar is pinned to the bottom, filter icons turn blue when active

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
