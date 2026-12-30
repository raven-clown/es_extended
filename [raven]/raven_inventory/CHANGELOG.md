# Changelog

All notable changes to raven_inventory. Versions follow [semantic versioning](https://semver.org).

## [1.21.1] - 2026-12-30

### Fixed
- Leaving the character closes the bag with everything that is open in it, such as a trunk, a vault or a search
- A search or a robbery ends at once when one of the two leaves the character, and the next character does not start with the hands up

`playerLogout` and `serverPlayerLogout` in `config.events.lua` are the events of the framework for it. A file without them uses the ones of raven_core.

## [1.21.0] - 2026-12-30

### Added
- Items with a number of uses show a bar and the number that is left, in the bag, the shortcuts, trunks, vaults and a search. Pieces with a different number have a slot of their own. Needs raven_core 3.22.0 or newer, see [Items with a number of uses](../../%5Bcore%5D/raven_core/docs/item-uses.md)
- Refill, repair and upgrade in the menu of such an item, with what it costs. `Config.ItemUses` in `config.items.lua` turns the bar, the number and every entry off one by one
- Hooks `WillWork` and `OnWork`. The other hooks of an item get the main name as before and the one piece as their last value

A `config.framework.client.lua` or `config.framework.server.lua` of your own goes on working without the bar. Copy `FrameworkPiece`, `FrameworkOnPieces`, `FrameworkItemWorks`, `FrameworkWorkItem` and `FrameworkOnItemWorked`, and `piece` of the player on the server, from the new ones before you give items uses.

## [1.20.1] - 2026-12-30

### Fixed
- With `Compat.ItemNetEvents` of raven_core an open bag and the shortcuts follow the items again

## [1.20.0] - 2026-12-29

### Changed
- A deeper look for the bag, the vaults, the keys, the shortcuts, the menus and the dialogs: a window with two edges and light from its corners, round buttons, lit items, bars in one plain color with round ends. The shortcuts on the screen let the game show through
- With many categories the row of tabs scrolls, and the search box gives way first
- The warning color of `Config.Look` also reaches the ring of a favourite
- Nothing changes in the config, the exports or the messages to the page.

## [1.19.0] - 2026-12-27

### Added
- `Config.PrefixCategory`: the first word of an item name picks its tab, so `mat_iron` and `sea_crab` are under Work without a line for each. `Config.ItemCategory` still comes first, and an empty list turns it off

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), in the category, countdown and robbery lists. Keep your own config when your server has the old names, or rename the items yourself. A robbery takes the example materials, catch, food, phone, lockpick and pliers

## [1.18.2] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.18.1] - 2026-12-26

### Changed
- Both players of a search or a robbery are saved at the same time after something moved, with raven_core 3.17.0

In a `config/functions/config.framework.server.lua` you already changed: copy `Config.FrameworkSaveTogether`

## [1.18.0] - 2026-12-26

A config from before works as it is, only players in handcuffs are missing then. For all of it copy `duty` and `council` of `Config.Search`, `jobs` and `offDuty` of `Config.Rob`, the text `search_duty`, `Config.Hooks.IsCuffed`, `CanBeRobbed` and `OnRob` from `config.functions.server.lua`, and the new `config.framework.server.lua`.

### Added
- With raven_police: somebody in handcuffs can be robbed, and searches, robs and moves nothing. A robbery is a case on its board
- `Config.Search.duty`: a job searches only on duty. A search that is open ends with the duty. A job without duty in the core always is
- `Config.Rob.offDuty`: jobs that may rob, but only while they are off duty
- The job `council` in `Config.Search.jobs`
- Hook `IsCuffed` for another handcuff script

### Changed
- `block` is kept for each resource. One that lets the inventory open again no longer lifts what another one holds back, and a resource that stops holds back nothing
- `forbidRob` keeps jobs from searching the player too, also with raven_police, and ends a search that is open. Admins search as before

### Fixed
- `Config.Rob.jobs` had names of jobs that raven_core does not have, so nobody who was off duty could rob

## [1.17.0] - 2026-12-26

### Added
- Server export `forbidRob(playerId, on)`: nobody robs this player until the same resource says `false`. A robbery that runs ends, and a resource that stops leaves nothing behind. Searches of jobs and admins work as before
- Client export `rowKey(state)`: `false` turns off the key that shows and changes the shortcut row, for a resource that needs the key itself, `true` gives it back. The keys of the slots work as before

## [1.16.0] - 2026-12-25

### Added
- Putting cash on somebody while searching them asks the money guards of raven_core 3.10.0, and the player reads why it was refused. Taking cash works as before, and so does an older core. In a config you already changed, copy `Config.Hooks.WillSearchMove` from the new `config.functions.server.lua`

## [1.15.1] - 2026-12-23

### Changed
- Searching and robbing somebody is in the history of both players in raven_logs 1.9.0. In a config you already changed, copy `Config.FrameworkLog` from the new `config.framework.server.lua`

## [1.15.0] - 2026-12-23

### Added
- Two containers next to each other with the bag beside them, and moving things straight from one into the other
- Shift, Ctrl and Alt click move the whole stack, half of it or one at once: `Config.MoveClicks`
- Keys `1`, `2` and `3` and the switch below the bag say where such a click sends an item. `R` empties the vault under the mouse, `F` puts the bag away: `Config.MoveKeys`
- Buttons to take and store everything. `Config.StoreAll` says what stays in the bag
- A list to pick a container from, and pages for the history, the people, upgrades and settings of a container
- The number of slots in use next to the weight
- A container you may not take from is dimmed and says what you may do with it
- Exports `openPicker`, `dropContainer`, `setContainerInfo` and `setContainerPage`, more options for `openContainer`, and the events `containerAll` and `containerPanel`

### Changed
- `containerAction` has a sixth value with what else the player asked for. Handlers from before work as they are
- A weapon can be moved in and out of a container with the new clicks as well
- A `config.general.lua` or `config.locale.lua` from before works, the new clicks, keys and texts use their defaults

## [1.14.0] - 2026-12-23

### Changed
- Lines in the server console have a category and a part and are switched in [`config/console.lua` of raven_core](../../[core]/raven_core/docs/console.md)
- Needs raven_core 3.7.0

## [1.13.0] - 2026-12-22

### Changed
- `Progress` and `ProgressStop` (the robbery bar) use `raven_notify` while it runs, before `esx_progressbar`. To get this in a config you already changed, copy the two hooks from the new `config.functions.client.lua`

## [1.12.0] - 2026-12-22

### Added
- Hooks before and after use, drop and give, before every move, when the player gets overweight and when they no longer are. The server has `OnSearchStarted`, `OnSearchEnded` and `WillSearchMove`
- `Config.Hooks.Notify`, `Progress` and `ProgressStop`: every message and the robbery bar go through `config.functions.client.lua`, so other scripts go in one place
- Double click on an item uses it, or moves it when a vault, trunk or search is open. It is on, set `Config.DoubleClick` to `{ use = false, move = false }` to keep the old way
- `Config.SearchBox`, `Config.ActionCooldown`, `Config.Sounds`, `Config.Animations` and `Config.UseWhileDead`. Sounds and animations are off until you turn them on
- `Config.ItemDescription`, `Config.Rarity` and `Config.CustomItems` (entries of your own that are not server items)
- `adminGroup` in `config.search.lua`, and `Config.LogName`
- `Config.Notify`: how long each message shows, its title, or `false` to hide it
- `Config.Look`: size and colours of the window
- `Config.Logs`: turn one kind of log off, or give it a colour

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.1.0
- Every framework call moved into `config/functions/config.framework.*.lua` and every event name into `config.events.lua`
- Copy the new config files together with the code: `config.events.lua`, `functions/config.framework.*.lua` and the new `functions/config.functions.*.lua`
- Messages from the server travel as a number and the client reads the text from its own `config.locale.lua`, so far fewer bytes are sent. Texts you wrote yourself in a hook still arrive as they are

## [1.11.0] - 2026-12-20

### Changed
- Needs [raven_lib](../../[core]/raven_lib/README.md) 1.0.0. The shared libraries `lib/storage.lua`, `lib/points.lua`, `lib/storeview.lua` and `lib/robrules.lua` moved there with their tests. raven_inventory loads the rob rules and the store view from `@raven_lib/shared/domain/`. Start raven_lib before raven_inventory

### Removed
- The `@raven_inventory/lib/...` files. Resources that loaded them now load `@raven_lib/...` instead

## [1.10.0] - 2026-12-18

### Changed
- Needs raven_core 3.1.0, which enforces item limits in `addInventoryItem`. Taking from a vault or trunk that the core refuses leaves the item in storage and answers `player_full`
- A police search or robbery move the core refuses gives the item back to its owner (with `force`) and says "Not enough space"
- Vault, trunk and search moves send the player's inventory before the storage or search view updates (`flushInventory`), so the item never shows in both places or in neither. `RavenStorage.MOVE_FIELDS` carries `flushInventory`
- The inventory already shows count and limit (for example 32 / 50) for items with a limit; with 3.1.0 that limit includes `Config.ItemLimits`
- The shared storage library resyncs its item list when the core reloads items (`esx:itemsRefreshed`), so vaults and trunks use a changed limit, weight or label without a restart. `esx:ready` still resyncs too

## [1.9.1] - 2026-12-18

### Changed
- Credits and notes no longer name outside projects

## [1.9.0] - 2026-12-18

### Changed
- Needs raven_core 3.0.0, the core's new name. Every core export, the manifest dependency and the dead flag check now use `raven_core`. Storage history calls `ledgerHolder` and `ledgerContext` on raven_core directly, since the `es_extended` compat resource does not forward them

## [1.8.0] - 2026-12-14

### Added
- Robbing players. A robber holding one of `Config.Rob.weapons`, with a job in `Config.Rob.jobs`, presses G next to a player who is dead or has their hands up, waits out a 7 second progress bar and then gets the target's inventory. The server checks the job, the weapon in hand, distance, vehicles, safe zones and the target's state on start and again when the bar ends, so a modified client cannot skip a rule. The robber can only take what `Config.Rob.take` allows and cannot plant items unless `put = true`. The session ends after `maxTime` seconds
- Hands up on Y (`Config.HandsUp`). The player kneels with hands behind the head, cannot move, use items or open the inventory, and cannot lower them while being robbed. The state lives in the `handsUp` player state bag, set only by the server
- Hooks `IsDead`, `CanBeRobbed`, `CanRob` and `OnRob`, and exports `isRobbing` and `setHandsUp`
- `Config.Header` turns the id, the character name and the weight bar in the inventory header on or off
- Export `isLocked(playerId)`: true while the player has hands up or is being searched by police or robbed, a pending robbery included. An admin inspecting a player does not lock them. It reads server tables only, never state bags. The shared storage library asks it before every vault or trunk move and refuses a locked player before anything changes; if the export call fails, the player counts as not locked, the same as es_extended and raven_economy. `RavenStorage.MOVE_FIELDS` now carries `source`
- `Config.Rob.cooldown` (60 seconds): after a robbery ends, or a progress bar is dropped, nobody can rob that player again until it runs out

### Changed
- The second pane of a search says what kind it is: Search for police, Inspect for admins, Rob for robbers, with the target's server id next to it
- Items that cannot be taken get a red ring, a grey picture and a red cross, and the tooltip says why. Dragging an item the other side refuses greys that side out
- `searchOpen` gets a fourth argument `{ mode, put, takeBound, putBound, id }`
- A robbery runs every start rule again each second while the inventory is open: the weapon in hand, safe zones, the robber on foot, distance, the target still dead or hands up (`CanBeRobbed`) and `CanRob`. Before, only the time, the robber's death and job were checked. The session closes with the reason that failed
- A player with hands up or being searched by police or robbed cannot rob, start a police search or move items in someone else's search. An admin search (`/inv` or `searchPlayer` with `asAdmin`) still opens and works for a locked admin
- A hook that throws in `IsDead`, `CanBeRobbed` or `CanRob` no longer breaks robbing: the error is printed, `IsDead` counts as false, and `CanBeRobbed` or `CanRob` count as no, so the robbery is refused or ends

### Fixed
- The client read the core's item rules as strings while the core sends booleans, so every item with any rule showed a lock and lost give and drop. Only items with `give = false` or `drop = false` count as bound now
- A robbed player kept their hands up forever after the robbery ended. Their hands now go down when the session ends for any reason, or when a pending robbery is dropped or finishes without opening, unless they are dead
- A pending robbery that finished without opening could leave the target marked as searched
- An error in one session, pending robbery or hands up check stopped the server's one second loop for good, leaving robbed players held forever. Each entry is now checked on its own; a session or pending robbery whose check fails is ended

## [1.7.0] - 2026-12-14

### Changed
- Stored weapons show one card each in vaults and trunks, with that weapon's own ammo, instead of one card per weapon kind with a count. The store format sends `w = { NAME = { ammo, ammo, ... } }` in storage order, and stored weapon entries carry `slot`, so their keys are `weapon::name#slot`
- Taking a stored weapon takes the one the player picked. The client sends `{ slot, ammo }` as the amount; if another player took a weapon first and the slots moved, the server looks for the same ammo, and takes nothing if it is gone. A plain number still takes the last stored, as before
- In `count` mode each stored weapon counts as 1 toward capacity, and a full storage refuses more weapons

### Fixed
- The shared storage library read the item list from the core snapshot taken when the resource loaded, which is empty after a cold start. It now refreshes it on `esx:ready` and through `RavenStorage.item(name)`. Needs es_extended 2.9.0
- A key placed on the hotbar locks or unlocks its own car through raven_keys `togglePlate`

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
