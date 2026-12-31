# Changelog

All notable changes to this core. Versions follow [semantic versioning](https://semver.org).

## [3.24.0] - 2026-12-31

### Added
- Server event `esx:playerMoved` when `xPlayer.setCoords` or `setDimension` with `coords` puts a player somewhere else. `/goto`, `/bring` and `/tp` go through it
- `keepPosition` takes the dimension of the player as a fourth value. Commands then take them for standing at that place too

### Fixed
- `/goto` to a staff member who watches somebody leads to where they stood before, and `/bring` by them brings to that place. Both led under the map
- `/goto`, `/tp`, `/tpm`, `/car`, `/setdim` and the command for dimensions end a watch and work from the place of before, `/bring` does so for the one who is brought. `/coords` tells that place. Needs raven_admin 1.15.4

### Changed
- `/goto` and `/bring` also take over the direction the other one looks in

## [3.23.0] - 2026-12-30

### Added
- Server export `keepPosition(playerId, coords, ms)`: the place that is saved for a player who is somewhere else for a while. raven_admin uses it while staff watch a player, whose place under the map was saved until now

## [3.22.0] - 2026-12-30

### Added
- Items with a number of uses: a watering can for five plants, a vest for eight hits. An entry in `config/itemuses.lua` gives an item its uses, how many one player may have, pictures for low, empty and broken, refill, repair and upgrades with a price. Two examples are in there, turned off. See [Items with a number of uses](docs/item-uses.md)
- Trunks, vaults, the market, trades and logs store such an item by name and count like any other. Scripts that use the main name go on working: it counts all pieces, gives a full one and takes the one that is used next
- Server exports `spendItem`, `refillItem`, `repairItem`, `upgradeItem`, `setItemLeft`, `getItemLeft`, `getItemPieces` and `describeItem`, the events `esx:itemUsesChanging` and `esx:itemUsesChanged`
- Client exports `GetItemPieces` and `GetItemWorks`, and `lib/itempieces.lua` for pages that show the bar
- `examples.sql`: `tool_can` and `gear_vest`

### Changed
- `GetItemInfo` returns the main name of an item with uses as its fourth value

### Database
- Migration `008_item_uses.sql` adds the table `item_uses`. It remembers how many uses an item had, so nothing a player holds is lost when the config changes. No table of yours changes

An item without an entry behaves as before.

## [3.21.0] - 2026-12-27

### Added
- `examples.sql`: the items and jobs that the configs of the raven scripts name, for a server that has none of its own yet. Without them most example shops, boxes and crafting tables stay closed. It is imported by hand and never changes an item, a job or a grade that is there. See [Installation](docs/installation.md#example-items-and-jobs)

### Changed
- The example items have short names that start with their kind, `food_bread`, `mat_iron`, `box_vip_7d`, and every config of the suite uses the same ones. `bread` and `water` of an older ESX database still fill hunger and thirst

## [3.20.0] - 2026-12-27

The first release of the whole suite, 1.0.0. The suite has a number of its own, every resource keeps its version.

### Added
- The start of the server shows a small mark with the release of the suite. `Start.Mark` and `Start.Name` in `config/console.lua` change it
- Every line of the start table says whether the script is the latest version or which one is out. One request for all scripts together, nothing about the server is sent and nothing is downloaded. `Updates` in `config/console.lua` turns it off or points it to a list of your own
- `console versions` lists every script with its version and asks again

### Changed
- One raven resource alone gets the mark and the table too

See [Console output](docs/console.md#the-start-of-the-server)

## [3.19.0] - 2026-12-26

### Added
- `openSkinSession` takes `submit = false`: the client only previews, and the resource that opened the session saves. For shops that check and charge on the server. See [the manual](docs/skin-and-outfits.md#shops-and-editors-of-your-own)
- Event `esx:skin:newCharacter` before the built-in editor opens for a new character. A resource with a character creator of its own cancels it
- Export `savePlayerSkin(playerId, cb)` writes the skin now and says whether it worked
- `esx:skin:changed` carries the keys a client script put on, as its fourth value for `clientOutfit`

## [3.17.1] - 2026-12-26

### Fixed
- `ESX.Streaming` gives up after 60 seconds and says so in the console when a model, animation, texture, effect or weapon never loads. A name that does not exist kept a loop running every frame for as long as the player stayed. As with an unknown model the answer is nil and the callback is not called. An animation the game does not know is not waited for at all
- `ESX.Game.GetPedMugshot` no longer waits for ever when the game has no room for another picture. It returns nil after 10 seconds
- `ESX.Game.Teleport` and `ESX.Game.SpawnVehicle` go on after 10 seconds without ground. A vehicle that was deleted meanwhile is an error, like a model that does not exist, and is not handed over
- `ESX.Game.SpawnObject` returns nil and does not call back when its model does not exist or never loads. It handed over object 0

## [3.17.0] - 2026-12-26

Your own migrations: the numbers below 1001 belong to this core from now on. When you already have one with the number 7, the new index is not added and the console says so. [Installation](docs/installation.md#migrations) has the line to run

### Added
- Export `SaveTogether(playerId, otherId)` for scripts that move something from one player to the other
- An index on the names of characters, migration `007_name_search.sql`. Searches by name read it instead of every row

### Changed
- Two players who give each other something are saved at the same time
- Ammo, tints and components of a weapon are saved within seconds, as weapons are. They waited for the save of everybody

### Fixed
- Questions to a client that left before it answered no longer stay in memory
- One character that can not be saved no longer stops the quick saves of the others

### Removed
- The event `esx:ReturnVehicleType`, which nothing used

## [3.16.0] - 2026-12-26

### Added
- `Melee.Heads.Often` reports players who hit nearly only the head, reason `headOften`. A guess like the other two: always a log and no points. Off with `Melee.Heads`. See [the manual](docs/anticheat.md#where-melee-hits-land)
- `Melee.Variants`: weapons in `config/weapons.lua` named after one in `Melee.Weapons`, such as `WEAPON_BAT_LV1`, count as that weapon

### Changed
- `Melee.Variants` is on, so `fastMelee` and `meleeReach` look at these weapons from now on. `false` keeps it as it was
- What `Melee.Heads` counted about a player stays for at least 6 hours, also when they leave and come back

## [3.15.0] - 2026-12-26

### Added
- `Melee.Heads` counts where melee hits between players land and from where, and compares every player with the others. Reasons `headNever` and `headWide`, both guesses: always a log and no points. See [the manual](docs/anticheat.md#where-melee-hits-land)
- Command `meleestats` in the server console and export `getMeleeStats` show the numbers

It is off, and without it the command and the export are not there

## [3.14.0] - 2026-12-25

### Added
- `Movement.Vehicles` compares the speed of a driver with what the type of vehicle can do, reason `vehicleSpeed`
- `GodMode.OnHit` reports players whose health and armour never change while several players hit them, reason `godmodeHit`
- `Camera` reports a camera that stays far from the character, reason `cameraFar`. Scripts exempt a player with the new check name `camera`

All three are off, and all three are guesses: they are always a log, `Actions` can only silence them, and they give no points. See [the manual](docs/anticheat.md#guesses)

## [3.13.0] - 2026-12-25

### Added
- `Score` in `config/server/anticheat.lua` adds the flags of a player up, reason `score`, a log or a kick but never a ban. Export `getAntiCheatScore`. See [the manual](docs/anticheat.md#many-small-flags)
- `Trail` sends what the server saw of a player in the last scan rounds along with every flag. Export `getAntiCheatTrail`. See [the manual](docs/anticheat.md#what-happened-before-a-flag)

Both are off

### Fixed
- A kick for another reason is left out while the ban resource still writes the ban of the same player, so it does not cut the ban short

## [3.12.0] - 2026-12-25

### Added
- `Weapons.OnHit` checks the weapon on every hit, reason `weaponHit`. See [the manual](docs/anticheat.md#weapons-on-every-hit)
- `Entities.BlockedSets` and `config/server/modelsets.lua`: ready lists of huge vehicles, scenery and stunt track pieces nobody can create, reason `entityModel`. See [the manual](docs/anticheat.md#model-lists)
- `Entities.Ambient` for servers without random peds and traffic, reason `entityAmbient`. See [the manual](docs/anticheat.md#random-peds-and-traffic)
- `Events.EngineBlock`: events of the game the server throws away. Needs two lines in `server.cfg`. See [the manual](docs/anticheat.md#events-of-the-game-no-script-sees)

All four are off, and the three reasons stay a log until `Actions` names them

### Changed
- `report` answers `true` during the cooldown too, so the resource that asked does not print a line of its own each time. What came meanwhile is written as one line at the end of the cooldown, or when the player leaves
- A `kick` or `ban` that `Actions` names for a reported reason happens once per player, also when many reports come at the same moment

## [3.11.0] - 2026-12-25

### Added
- `Entities.CleanUp` in `config/server/anticheat.lua` deletes what a player's client scripts created when a check kicks or bans them. Off by default. See [the manual](docs/anticheat.md#cleaning-up-after-a-cheater)
- Export `allowServerEntity` for server scripts that create entities on their own
- `false` in `Actions` keeps a check quiet
- Export `report`: a flag that stays a log until `Actions` names its reason, whatever `Action` says
- Checks `crafting`, `gameshop`, `minigames`, `optimize` and `stealjobs`, reported by the resources with these names

## [3.10.0] - 2026-12-25

### Added
- Another resource can be asked before a player gives or drops money, and refuse with a text of its own: export `setMoneyGuard` or the list `Config.MoneyGuards` in `config/server/inventory.lua`. It gets who, which account, how much and for whom. Nothing changes until a resource asks for it, and `false` turns it off. See [the manual](docs/configuration.md#money-guards)
- Export `isMoneyGuarded` for resources that move cash of a player on their own

### Fixed
- Giving and dropping stops as soon as one of the players is logging out

## [3.9.0] - 2026-12-24

### Added
- Another resource can pay the paychecks instead of the core, for example a bank that takes them from the account of a job: exports `setPaycheckPayer` and `finishPaycheck`. The core still counts the time and says how much. Nothing changes until a resource asks for it. See [the manual](docs/status-paycheck-duty-ranks.md#paid-by-another-resource)
- `OthersPay` in `config/server/paycheck.lua`: `false` keeps the core paying in any case

## [3.8.0] - 2026-12-23

### Added
- `ESX.DiscordLog` and `ESX.DiscordLogFields` take who did it, who it was done to and what it is about, for the player history of raven_logs 1.9.0. See [the API](docs/api.md#new-esx-functions-server)
- Event `esx:commandUsed` when staff used a command
- `Config.NewCharacter`: the longest name and the height of a new character

### Fixed
- Stopping raven_core saves every player, however many there are
- The length of a new character's name is counted in letters, so names in Thai and other scripts can be as long as English ones
- Databases that were made with room for 16 letters in `users.firstname` and `users.lastname` get more, a longer name could not be saved there (`006_name_length.sql`)

## [3.7.0] - 2026-12-23

### Added
- [Console output](docs/console.md): what the core and every raven resource print is sorted into eight categories, and `config/console.lua` switches a category, a resource, one part of a resource, or prints only what you name
- A table when the server started: every raven resource with its version, what it loaded, how much and how long it took, and how many errors and warnings it gave
- Players who come in and leave have a line with the time their character took to load or save in ms, a save of everyone has one with the number of players
- The command `console` in the server console changes the switches while the server runs
- `@raven_core/console.lua` for your own resources

### Changed
- Errors say what failed, for whom and why. The same kind of error is counted after 20 lines in 10 seconds instead of filling the console
- A line about a caught player has the name, the id and the detail, and a second one says what was done
- Commands that are not open to players leave a staff line with who used them and what was typed. `Secret` in `config/console.lua` hides what was typed for the commands you name
- `Config.Debug` is for the client only, the info lines of the server are switched in `config/console.lua`
- `/group`, `/job`, `/info` and `/players` answer the player who typed them with a notification
- A player name cannot color a line or start a new one

### Fixed
- An error in a server callback that waited was printed with the name of another callback

## [3.6.0] - 2026-12-22

### Added
- Notifications go to `raven_notify` while it runs, before `esx_notify`. `Config.Compat.Notify.resource` still comes first
- Items the player gets and loses go to `raven_notify` too, with the item name for its picture (`Config.Compat.Notify.items`). Without it the core draws them as before
- `ESX.Progressbar`, `ESX.CancelProgressbar`, `ESX.TextUI` and `ESX.HideUI` use `raven_notify` while it runs, before `esx_progressbar` and `esx_textui`
- `ESX.UI.ShowInventoryItemNotification` takes the item name as a fourth argument

### Fixed
- Names from the character form have a maximum length before they are cleaned

## [3.5.1] - 2026-12-20

### Fixed
- An error while paying one player stopped the paycheck loop for everyone until a restart. The error is now printed with the player id and the loop carries on

## [3.5.0] - 2026-12-20

### Added
- Server exports that read one player without copying the whole xPlayer into the calling resource: `getIdentifier`, `getName`, `getGroup`, `getJob`, `getMoney(playerId, account?)`, `getAccounts`, `getItemCount(playerId, name)`, `getItemCounts(playerId, names?)`, `isAdmin` and `getFields(playerId, fields)`. They return plain values or small tables built for the caller, and `nil` for a player who is not loaded. A player who is leaving is still answered until their final save finishes
- `@raven_core/lib/player.lua`, a server file any resource can load. It keeps the identifier, group, job, account balances and item counts of the players that resource reads as a local copy, so a read is a table lookup. The first read of a player fetches the copy with one `getFields` call. After a write the core says which part changed, the lib marks it stale and the next read asks the core again, so reads made from inside other events already see the change. The copy is dropped when the player leaves or relogs and whenever raven_core stops or starts, and events from other resources are ignored. Writes still go through the core's methods, `RavenPlayer.call(playerId, method, ...)` runs one through `RunStaticPlayerMethod`
- Server event `esx:playerDataChanged` (`playerId, part, item`), fired right after a money, item, job or group write and before the other events of that write
- `ESX.RawAddEventHandler` in resources that load `@raven_core/imports.lua` on the server: `AddEventHandler` without the wrapper that records the event name for the item ledger, for library handlers that must not replace it
- `bench/player_reads.lua` in the repository tools compares reads through `ESX.GetPlayerFromId`, a field filter, `ESX.Player`, the new exports and the lib copy for 2,000 players, and what keeping the copy current costs. Reading the cash of every player once: 901 ms, 48 ms, 17 ms, 7.5 ms and 0.38 ms from a filled copy in the bench (filling it the first time takes 88 ms), see `docs/benchmarks.md`

## [3.4.1] - 2026-12-20

### Fixed
- `ESX.Math.GroupDigits` raised an error for every value since 3.0.1. Giving or throwing away account money, paycheck notifications and the garage money messages went through it, and an error during a paycheck stopped all later paychecks until a restart

## [3.4.0] - 2026-12-20

### Added
- Server export `secureEvent(name, options?, handler?)` and `ESX.SecureEvent`: a resource registers its own net event and the core runs checks on the server before the handler gets `(playerId, ...)`: a rate limit per player and event (burst and refill), a payload limit (argument count, string length, table depth and entries), a loaded character, a living ped, no staff freeze, an optional distance to points or to an entity named by an argument, and an optional `require` table in the core's usual format (jobs, grades, groups and the rest). Each check has an action, `ignore`, `log`, `kick` or `ban`. The event belongs to the calling resource, is removed when it stops, and its name can not be taken by another resource. `removeSecureEvent(name)` removes one early. Defaults in `Config.AntiCheat.SecureEvents`, `Config.Functions.Server.SecureEvent = false` leaves `ESX.SecureEvent` out
- Server export `setFrozen(playerId, on)`, also used by the core's `/freeze` and `/unfreeze` and by raven_admin 1.6.0. Each resource lifts only its own freeze
- `'ban'` as an anti-cheat action next to `'log'` and `'kick'`. It goes to the `autoBan` export of `Config.AntiCheat.BanResource` (default `raven_admin`). When that resource is not started, refuses or fails, the player is kicked and the console says why
- `Config.AntiCheat.Events.Explosions.TypeLimits`: a quota per explosion type on top of the shared explosion quota, with defaults for grenades, the grenade launcher, sticky and pipe bombs, rockets, tank shells, the explosive bullet type, plane rockets, the railgun and fireworks. `false` turns it off
- `bench/secure_event.lua` in the repository tools measures a secured event against a plain one for 2,000 players

### Changed
- `esx:playerFlagged` has a fourth argument, the action the flag carries when it brings its own (secured events). A flag with action `kick` or `ban` is never held back by `FlagCooldown`, secured events apply those once per player and event
- The flag handler and the explosion checks moved to `server/modules/punish.lua` and `server/modules/explosions.lua`, the explosion checks work as before
- `meetsRequirement` no longer builds empty tables for the parts of a `require` table that are left out, so every caller gets a little faster

## [3.2.0] - 2026-12-19

### Added
- `config/compat.lua` with `Config.Compat`, one switch per piece of old behaviour that scripts written for other ESX based cores expect. Switches that only add something are on by default, switches that change behaviour are off. See [Compatibility switches](docs/api.md#compatibility-switches)
- `xPlayer.getBank()`, `xPlayer.addBank(amount, reason)` and `xPlayer.removeBank(amount, reason)` (`BankMethods`, on). They use the `bank` account through `addAccountMoney` and `removeAccountMoney`, so checks, ledger rows and events are the same, and they return what those return. They work through `ESX.Player` and `RunStaticPlayerMethod` and are listed in `config/functions.lua`
- Server events `nc:setPlayerName` (`playerId, name`) and `nc:setPlayerGroup` (`playerId, group, lastGroup`), fired when a player loads (before `esx:playerLoaded`, `lastGroup` is `nil`) and on `setName` and `setGroup` (`NameGroupEvents`, on)
- `LegacySkinSave` (off): `esx_skin:save` with no edit session and outside every edit zone saves the clothes and accessories keys only, drops the rest and never flags the player
- `InventoryOwnsAmmo` (off): the client stops sending `esx:updateWeaponAmmo` and the server ignores that event, for inventories that write ammo on the server through `xPlayer.updateWeaponAmmo` themselves
- `ItemNetEvents` (off): every item change is also sent to the owning client as the net event `esx:addInventoryItem` or `esx:removeInventoryItem` with `name, countAfterChange`, for scripts that listen through `ESX.SecureNetEvent`. While on, the client does not fire those two as local events after `esx:inventorySync`, so each listener hears a change once
- `ClientOnAddItem` (off): the client fires a local `esx:onAddInventoryItem` with `playerId, name, countAfterChange` when an item count goes up
- Client export `Notify(notifyType, length, message, title, position)`, the same arguments as `exports.esx_notify:Notify`
- `Config.Compat.Notify = { resource, export, alias }`: notifications go to the configured resource when it is started, else `esx_notify` when it is started, else the game's own feed. With `alias = true` (default) and `esx_notify` not installed, the core answers `exports.esx_notify:Notify` itself

### Changed
- `ESX.ShowNotification` and `xPlayer.showNotification` go through the new notification routing instead of calling `esx_notify` directly
- Nothing else changes with every switch at its default: item events on the client, ammo reports, skin saves and flags work as in 3.1.0

### Fixed
- `ESX.ShowNotification` raised a "Resource is Missing" error and showed nothing when `esx_notify` was not installed

## [3.1.0] - 2026-12-18

### Added
- `config/itemlimits.lua` with `Config.ItemLimits = { [itemName] = number }`. A value there replaces `items.limit`, items left out keep the database value. `ESX.Items`, the client item catalog and its version carry the result
- `ESX.GetItemLimit(name)` and the server export `getItemLimit(name)`: the limit as a whole number, or `nil` when the item has none (missing, `nil` or negative) or does not exist
- `/refreshitems` (admin, console too) is back: it reads `config/itemlimits.lua` and the items table again while the server runs. A file with an error keeps the limits already loaded and says why. Online players' items get the new label, weight and limit, clients get the new catalog
- `xPlayer.flushInventory()` and the server export `flushInventory(playerId)` send a player's waiting item changes right away
- `Config.InventorySyncPerTick` (default 300): most players whose waiting item changes go out in one server tick, the rest follow on the next tick, oldest first
- `esx:inventorySync` packets carry a running number per player. A client that sees a gap or an older number asks for the whole inventory (`esx:inventoryResync`, at most once per 3 s, and `Config.RateLimits.resync` on the server) and gets `esx:inventoryFull` with `rev, { name = count }`. A request held back by the 3 s gap is sent once the gap has passed. While an answer is on its way the client does not ask again, after 10 s without one it may. On the answer the client sets `ESX.PlayerData.inventory` first, then fires `esx:addInventoryItem` and `esx:removeInventoryItem` for each count that changed, so listeners read the new inventory
- Server event `esx:itemsRefreshed`, fired after every `ESX.RefreshItems()` (boot and `/refreshitems`) once `ESX.Items`, online players' items and the client catalog version are updated. Resources that cache item definitions resync on it
- `Config.CatalogRefreshSpread` (default 15000) in `config/inventory.lua`: after `/refreshitems` each client that already has the item catalog waits a random time below this many ms before it downloads the new one, so a full server does not ask at once. More refreshes during the wait end in one download of the newest. The first download at join is never delayed, `0` downloads at once
- `GetItemInfo(name)` on the client returns `label, weight, limit`
- `bench/inventory_sync.lua` in the repository tools measures queueing and sending of item changes for 2,000 players

### Changed
- `xPlayer.addInventoryItem(name, count, reason, force)` now refuses an add that would pass the item's limit and returns `false, "limit"`. Before, only `canCarryItem` looked at the limit and the add always went through. Pass `force = true` to skip the limit, for refunds, rollbacks and admin tools. Other failures return `false, "invalid"` (unknown item or bad count) or `false, "overflow"` (the total would pass 2,147,483,647). Weight is still not checked here. Scripts that take money or items first and then add should check the result or call `canCarryItem` before
- `xPlayer.canSwapItem` also refuses when the new item would pass its limit, counting what leaves first when both are the same item
- `xPlayer.setInventoryItem` sets the exact count even above the limit
- `/giveitem` respects the limit and tells the admin when it refused
- Giving an item to another player refunds the giver when the receiver can not take it
- Item changes: the first change for a player who got nothing in the last `Config.InventorySyncInterval` ms is sent at once, the ones right after it leave together when that time is up. `Config.InventorySyncInterval = 0` sends every change at once. The `esx:inventorySync` payload is now `{ rev, name, count, ... }`
- Missing or negative item limits are stored as `-1` in `ESX.Items` and the catalog

### Fixed
- Item entries created on the client by `esx:inventorySync` in `@raven_core/imports.lua` and by `esx:addInventoryItem` had no `limit`
- `xPlayer.triggerEvent` could reach the client before item changes made just before it, so a script that gave an item and then opened a menu saw the old count. Waiting changes are sent first now
- `/clearinventory` did nothing, it looped over the inventory as a list while items are keyed by name
- The item catalog version wrote numbers with 6 significant digits, so catalogs that differed only in a large number (a limit of 1000000 or 1000001) or a close fraction got the same version and clients kept the old copy. Whole numbers are now written exactly and others with 14 digits, the precision the cached copy keeps. A catalog with fractional weights gets a new version, so clients download it once more after the update

## [3.0.1] - 2026-12-18

### Changed
- The module loader (`ESX.require`, `ESX.load`, `ESX.loadJson`), the vehicle type overrides, `ESX.Table.TableContains`, `ESX.Table.Sort`, `ESX.Math.GroupDigits` and `String.prototype.format` in `locale.js` were rewritten. Behaviour is the same, now covered by tests
- The default Discord button of `Config.DiscordActivity` is a placeholder to replace with your own invite
- Credits and notes no longer name outside projects

## [3.0.0] - 2026-12-18

### Changed
- The core is now the resource `raven_core`. Its folder moved from `[core]/es_extended` to `[core]/raven_core`. Call `exports.raven_core`, use `@raven_core/imports.lua` and depend on `raven_core`
- `server.cfg` must grant the core's ACE as `resource.raven_core` (`command.add_ace`, `command.add_principal`, `command.remove_principal`), or groups stop syncing
- Console and Discord log lines say `raven_core` instead of `es_extended`
- Item ledger rows for changes the core makes itself now carry the resource `raven_core`. Older rows keep `es_extended`, so filters on the core's own rows should accept both
- Clients download the item catalog once more after the update, because the cached copy is stored per resource name

### Added
- raven_core answers `exports.es_extended:getSharedObject()` itself, so old scripts get the shared object and the core still sees the real calling resource
- `[compat]/es_extended`, a small resource with no code of its own for old scripts that load files from es_extended: `@es_extended/imports.lua`, `@es_extended/locale.lua`, `@es_extended/client/modules/wrapper.lua`, `nui://es_extended/html/js/wrapper.js`, `nui://es_extended/locale.js` and `dependency 'es_extended'`
- `addHoneypot` also refuses event names under `raven_core:`
- Callbacks, secure net events, interactions and item rules the core registers for itself are labelled with the core's own name, so restarting the compat `es_extended` never removes them

### Fixed
- `ESX.require`, `ESX.load` and `ESX.loadJson` without an `@resource/` prefix, used when the ox_lib resource is not started, resolve to the calling resource instead of the core, also when called from inside an `ESX.Point` callback

## [2.10.0] - 2026-12-16

### Added
- Server export `generatePlate(letters?)` for any script that spawns or sells vehicles. It returns a plate like `ABC 123`, `ABC 1234` or `ABCD 123` (3 letters with 3 or 4 digits, or 4 letters with 3 digits, always 8 characters or fewer) that no owned vehicle, no vehicle in the world and no earlier call uses. Pass 3 or 4 letters to fix the start. It waits on the database, and returns nil when 50 draws found nothing free or the database is down

## [2.9.0] - 2026-12-16

### Added
- `exports.es_extended:isReady()` and the server event `esx:ready`. The core fires it once migrations ran and items and jobs are loaded, so a resource that reads `ESX.GetItems()` at start can wait for it instead of reading an empty table on a cold boot.
- `Config.ItemGuards` in `config/server/inventory.lua`: resources asked before a player uses, gives or drops anything through `esx:useItem`, `esx:giveInventoryItem` (the giver) and `esx:removeInventoryItem`. The default asks `raven_inventory`'s `isLocked` export, so a player with hands up or being searched or robbed cannot pass items, money, weapons or ammo away mid-robbery. Only started resources are asked and a guard that errors never blocks. The refusal uses the new `inventory_locked` locale key
- Server export `isItemGuarded(playerId)`, a boolean from the same guards, so resources that take items or cash outside `esx:useItem` can refuse a player who is being robbed

### Changed
- `server.cfg.example` matches current FXServer builds: no `sv_endpointPrivacy` (removed by Cfx.re), no `set onesync on` (an internal convar now, on by default), no `mapmanager` (the core stops it), no `sessionmanager` or `hardcap` (no longer resources), and `esx_lib` before the ESX UI resources that load it. Server list details now live in the Cfx.re portal.

## [2.8.0] - 2026-12-13

### Changed
- The login payload sends items as `{ name = count }` and the client fills label, weight and limit from the item catalog. The server event is now `esx:playerLoad`; the client still fires `esx:playerLoaded` with the full item list, so client scripts see no change. Inventory part of the payload: 3.50 KB to 0.81 KB at 50 items, 7.06 to 1.67 KB at 100, 14.33 to 3.46 KB at 200 (76 to 77% smaller). Filling the list on the client takes 25 to 88 us
- The item catalog is no longer replicated in `GlobalState.Items` (47.29 KB for 600 items, sent to every joining player). `GlobalState["esx:items"]` holds an 8 digit version; a client with no copy or an old one asks once and gets the catalog as a latent event (24.25 KB for 600 items), then keeps it in its resource KVP. Joining with a current copy costs 9 bytes. The client checks the cached copy against the version before using it (2 ms for 600 items, once per join)
- The `job` state bag holds only `{ name, grade }` and is set only when one of them changes: 148 to 31 bytes per set. In a 300 player load test, state bag traffic went from 168 KB to 99 KB. Read the full job from `ESX.GetPlayerData().job` or `xPlayer.job`

### Added
- `exports.es_extended:GetItemCatalog(knownVersion)` on the client returns `catalog, version`, or `nil, version` when the caller's copy is current
- `ESX.CompactCatalog`, `ESX.CatalogVersion`, `ESX.ExpandInventory` and `ESX.RelabelInventory` in the shared script
- [Network and desync](docs/network-and-desync.md): payload sizes, recommended network convars and what helps against desync

### Removed
- `GlobalState.Items`. Use `GetItemInfo` or `GetItemCatalog`

## [2.7.0] - 2026-12-13

### Added
- Anti-cheat checks `fastMelee` (more melee hits in a short time than a person can land) and `meleeReach` (melee hits from further than a punch reaches, as with a big head or a stretched hitbox). Both read the game's damage events on the server, count only melee weapons, allow for the speed of both peds, and only log until `Block` is set.
- `clearTasksPlayer`: soft task clears aimed at another player's ped are logged with the target, and blocked only with `ClearTasks.Block`. Immediate clears stay under `clearTasks` and `BlockClearTasks`, and their detail now names the target player.
- Honeypot net events (`Config.AntiCheat.Honeypot`). Old money exploit events that no installed resource uses flag whoever sends them. A name is never armed while a resource of that name is installed. `exports.es_extended:addHoneypot(name)` adds more.
- Farm timing API: `registerFarm`, `startFarm`, `claimFarm`, `cancelFarm`, `getFarmRemaining`. The server starts the clock, refuses a claim that comes early, from away from the farm spot, from another dimension or without a start, and can flag `farmEarly`, `farmFar` and `farmUnstarted`.
- `server.cfg.example`, the readme and the anti-cheat manual explain `sv_pureLevel 1` or `2` with `sv_enforceGameBuild` against modified game files.

### Changed
- The `clearPedTasksEvent` handler moved from `anticheat.lua` to `combat.lua`.
- Farm rounds belong to the resource that started them: `OneAtATime` and `cancelFarm` without a name only touch that resource's rounds, a running resource keeps its farm names, and a stopped resource leaves no rounds behind. Repeat claims and claims right after a restart are refused without a `farmUnstarted` flag, and farm flags respect `Config.AntiCheat.Enabled`.
- `addHoneypot` refuses `esx:` and `es_extended:` names.
- `meleeReach` also checks attackers on a vehicle or attached to something, with `Reach.MountedExtra` more meters and the speed of what they ride. `setAntiCheatExempt(id, ms, 'melee')` exempts a player from `fastMelee` and `meleeReach`, and the cached admin answer is refreshed on `esx:setGroup`.
- `Config.AntiCheat.Actions` lists the raven_guard reasons as `'log'`, so its client reports never kick even when `Action` is `'kick'`.

## [2.6.0] - 2026-12-13

### Added
- `holdCharacter(identifier, ms?)`, `renewCharacter(identifier, token, ms?)` and `releaseCharacter(identifier, token)` let another resource edit the saved row of a character that is not in game. While the hold lasts, a login of that character waits, so the edit cannot be read too early and then overwritten by the next save. A hold returns a token, or `"online"`, `"loading"`, `"busy"` or `"bad"`. Only the token's owner can renew or release it, and a forgotten hold runs out after 60 seconds at most
- The first login of a new player no longer keeps its loading mark for a minute when creating the `users` row fails

### Fixed
- When raven_logs is not running, the player name sent straight to Discord could carry a link or formatting. It is now shown as plain text on one line

## [2.5.0] - 2026-12-13

### Added
- `exports.es_extended:flag(playerId, reason, detail)` so other resources can raise an anti-cheat flag through the same cooldown, log and `Actions` setting as the core checks.
- Anti-cheat checks `logsStopped`, `captureStopped` and `captureBlocked`, raised by raven_logs. `logsStopped` and `captureStopped` kick by default.
- `ESX.DiscordLog` and `ESX.DiscordLogFields` take an optional player id as the last argument and add that player's details to the log.
- Item ledger. Every item, account and weapon change on a player is recorded with the resource that made it, the net event and the player who sent it, the file and line when es_extended itself made it, a reason and a place. A removal and an add of the same amount on two players in the same tick are linked as one hand-over. The records go to raven_logs, which stores them and traces an item from where it came from to where it went. Nothing is kept when raven_logs is not running.
- `xPlayer.addInventoryItem` and `xPlayer.removeInventoryItem` take an optional `reason` as the last argument, stored with the ledger record.
- `exports.es_extended:ledgerContext({ place = "trunk:ABC 123", reason = "store" })` tags the next changes made by the calling resource in the same tick, so items that pass through a trunk, a vault or a stash can be followed.
- Money moved between a player's own accounts in the same tick, such as cash deposited to the bank, is linked as one transfer. It is never linked across two players, and two changes sent by different players are never linked as a hand-over.
- `exports.es_extended:ledgerHolder({ holder = "society:police", kind = "account", name = "money", delta = 5000, after = 125000 })` records a change on something that is not a player, such as a trunk, a vault or a society account.
- `ESX.GetPlayerFromId(source, filter, event, by)` takes the event and the player behind the call. Resources that load `@es_extended/imports.lua` pass them on their own.

### Changed
- When raven_logs is running, `ESX.DiscordLog` and `ESX.DiscordLogFields` hand every log to it (SQL first, rate limited Discord copy, screenshots). Without it they post to Discord as before, and `Enabled = false` in the Discord log config no longer stops them from reaching raven_logs.
- Resources that load `@es_extended/imports.lua` wrap `RegisterNetEvent` and `AddEventHandler` to note which event is running, for the ledger. The handlers run unchanged.

## [2.4.0] - 2026-12-13

### Added
- `esx_playerSavedEvent` convar. Set it to 0 to stop firing `esx:playerSaved` with the whole xPlayer after every save when no resource listens to it. The default stays 1.

### Changed
- `ESX.Streaming.Request*` checks every frame instead of every 500 ms, so a model or animation that loads in 50 ms is used 50 ms later, not 500 ms later.
- Resources that load `@es_extended/imports.lua` read `ESX.GetPlayerData()` and `ESX.IsPlayerLoaded()` from their own synced copy once the player is loaded, instead of copying the whole PlayerData out of es_extended on every call.
- `ESX.OneSync.SpawnVehicle` stops at the first player in range when it checks for a nearby owner, instead of building a list of every player.
- A save that is skipped because nothing changed no longer encodes the metadata JSON a second time.

## [2.3.1] - 2026-12-13

### Fixed

- Item rules are no longer dropped when the resource that set them stops, so restarting raven_expire never opens a window to give bound items away
- `clearItemRules` export removes the calling resource's rules on purpose

## [2.3.0] - 2026-12-13

### Added

- Item rules: per item or weapon, whether it may be given or dropped and where it may be stored (`none`, `personal` or `any`). Set with `ESX.SetItemRules` or `exports.es_extended:setItemRules`, read with `getItemRules` and `itemAllowed`, shared to clients in `GlobalState["esx:itemRules"]`
- Giving and dropping in the core check the rules

## [2.2.1] - 2026-12-13

### Fixed

- `ESX.OneSync.SpawnVehicle` deletes the vehicle it created when it gives up waiting for a network owner, so a failed spawn no longer leaves a free car in the world.

## [2.2.0] - 2026-12-12

### Added

- QuickSave: players whose money, items, weapons, job or group change are written to the database within about 5 seconds, batched and rate limited (`Config.Database.QuickSave`). In a simulated power loss at 2,048 fight-heavy players, the most any player lost dropped from 359 seconds of play to 5.2 seconds, and money that would have rolled back to players dropped from 8.1 million to 89 thousand.
- A failed player save is queued again for QuickSave instead of waiting for the next periodic save.
- `Core.GetUnsavedSince(playerId)` and `Core.GetPendingSaves()` for monitoring how much unsaved state is in memory.
- Database migrations in `migrations/`, applied at start and tracked in `esx_migrations` (`Config.Database.AutoMigrate`).
- English documentation in `docs/`, this changelog, security policy and the GPL-3.0 license text.
- `server.cfg.example` at the repository root: every setting the core needs, with a comment on each line.
- Measurement tools in the repository's `tools/` folder (SQL benchmark and server load test).

### Changed

- Project name strings are now `es_extended` everywhere (manifest, startup line, connection messages, Discord footer).
- Config comments are in English.
- The `use` rate limit default is now 10 in a burst, one more every 100 ms, so fights that use 3 to 4 items every half second are not throttled.
- Login loads the user row with one query instead of two.
- Spawn crowd checks use a 64 meter grid instead of scanning every online player per login.
- Command suggestions sent to regular players contain only the commands they can use (6.3 KB down to 0.7 KB per login).

### Fixed

- Server-authorized `setCoords` could be flagged as a teleport when a scan round took longer than the exemption.
- Death followed by a respawn could be flagged as a teleport when the death notice and the health sync arrived in different scan rounds.
- Unknown server callback names flooded the console. Each name is now printed once.
- Weapons missing from `config/weapons.lua` were dropped at login and erased by the next save. They are now kept in the database and a warning is printed.

### Security

- A client could fake a death by setting its own health to zero, then revive to get 15 seconds without movement checks. A respawn now allows a single long jump, only after the server saw the player dead for `RespawnMinDead` ms (default 10 seconds), and every other check keeps running. In the load test the fake death teleport went from undetected to flagged, with no flags on normal players. Servers that respawn players far away sooner than that should lower `RespawnMinDead` or move them with `xPlayer.setCoords`, which is always exempt.
- Weapon skin reports now use the same protections as appearance reports: witnesses are counted by identifier, one witness can report at most `MaxTargets` players in 10 minutes (more flags the witness with `weaponskinReport`), and the first confirmed round only resyncs the target before `Action` can run.
- `/playtime` was registered twice.
- `xVehicle.setProps` passed its query parameters in the wrong form.

## [2.1.0]

Base of this fork: ESX Legacy with the skin system, special ranks, dimensions with portals and spawn overflow, status system, playtime and last login, server-side anti-cheat, negative balances, duty, paychecks, Discord logs and weapon skins.
