<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Server API</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <b>API</b> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

Everything from ESX Legacy is still there: `ESX.GetPlayerFromId`, `ESX.RegisterServerCallback`, `ESX.RegisterUsableItem`, `xPlayer.addInventoryItem`, `xPlayer.setJob` and the rest work as documented at [docs.esx-framework.org](https://docs.esx-framework.org). This page lists what this core adds or changes.

Get the shared object as usual:

```lua
local ESX = exports.raven_core:getSharedObject()
```

or add `shared_script '@raven_core/imports.lua'` to your manifest. Older scripts keep working: raven_core answers `exports.es_extended:getSharedObject()` itself, and the `[compat]/es_extended` resource serves `@es_extended/imports.lua` and the other old file paths.

## Exports

Server side, called as `exports.raven_core:name(...)`. The compat resource does not forward these, so call them on `raven_core`.

| Export | Arguments | Notes |
| --- | --- | --- |
| `isReady` | | `true` once migrations ran and items and jobs are loaded. Check it at start, and listen to `esx:ready` for the moment it turns `true` |
| `SavePlayer` | `playerId, cb?` | Forced save of one player |
| `SaveTogether` | `playerId, otherId` | Call it after something went from one player to the other: whoever is saved first takes the other one along |
| `SavePlayers` | `cb?, force?` | Save everyone in batches of 25 every 50 ms |
| `keepPosition` | `playerId, coords, ms, bucket?` | This place is saved for the player instead of where they are, for `ms` milliseconds. `coords` is a `vector3`, a `vector4` or `{ x, y, z, heading }`, and `nil` ends it. Call it again before the time is over to go on. A player who leaves meanwhile is saved there too. Returns `false` when nothing was taken: no such player, already leaving, or no real place or time. With `bucket`, their own dimension, `/goto`, `/bring` and the other commands take the player for standing there too, for 20 seconds after each call at most (3.24.0). New in 3.23.0 |
| `setAntiCheatExempt` | `playerId, ms, check?` | See [Anti-cheat](anticheat.md) |
| `authorizeEntity` | `playerId, model, count?, ms?` | See [Anti-cheat](anticheat.md) |
| `allowServerEntity` | `model, count?, ms?` | A server script is about to create this with `CreateObject`, `CreatePed` or `CreateVehicle`. It counts for no player. New in 3.11.0 |
| `flag` | `playerId, reason, detail?` | Raise an anti-cheat flag through the same cooldown, log and `Actions` as the core checks |
| `report` | `playerId, reason, detail?` | The same for things an honest player can run into, through lag for example: it stays a log until `Actions` names the reason, whatever `Action` says. Returns `true` when the core took it, also when `Actions` ignores it. What comes within `FlagCooldown` is counted and written as one line at its end. `false` means nobody will hear of it: the player is not here or a value does not fit. A kick or ban named in `Actions` happens once per player and reason, later ones are only logged. New in 3.11.0, the line at the end of the cooldown in 3.12.0 |
| `getAntiCheatScore` | `playerId` | Points and a table `[reason] = points`, see [Many small flags](anticheat.md#many-small-flags). Only there while `Score` is on. New in 3.13.0 |
| `getAntiCheatTrail` | `playerId` | What the server saw in the last scan rounds, see [What happened before a flag](anticheat.md#what-happened-before-a-flag). Only there while `Trail` is on. New in 3.13.0 |
| `getMeleeStats` | | `{ hits, heads, parts, angle, side, distance }` of all melee hits between players, see [Where melee hits land](anticheat.md#where-melee-hits-land). `parts` is `[body part] = hits`. The others are lists of `{ hits, on the head }`, 30 degrees each for `angle` (attacker) and `side` (target), half a meter each for `distance`, the last one takes the rest. Only there while `Melee.Heads` is on. New in 3.15.0 |
| `addHoneypot` | `eventName` | Arm one more fake net event. Returns `false` when the name is taken or anti-cheat is off |
| `secureEvent` | `name, options?, handler?` | Registers a net event of the calling resource with server checks, see [Secured net events](#secured-net-events). Returns `true`, or `false` and a reason |
| `removeSecureEvent` | `name` | Removes one of the calling resource's secured events. Returns `false` for an event it does not own |
| `setFrozen` | `playerId, on` | Marks a player as frozen by staff, so secured events refuse them. Each resource lifts only its own freeze, and a freeze stays when that resource stops, until it lifts it or the player leaves. The core's `/freeze` and the raven_admin panel use it. Player state bags are not read |
| `registerFarm` | `name, { duration, points?, coords?, radius?, maxAge?, bucket? }` | A farm spot for the timing API, see [Anti-cheat](anticheat.md#farm-timing) |
| `startFarm` | `playerId, name, spec?` | Starts the round's clock on the server. Returns `true`, or `false` and `"bad"`, `"unknown"`, `"offline"`, `"far"`, `"bucket"` |
| `claimFarm` | `playerId, name` | `true` when the round is done and the player is still at the spot. Otherwise `false` and `"none"`, `"early"` (plus ms left), `"expired"`, `"offline"`, `"far"`, `"bucket"` |
| `cancelFarm` / `getFarmRemaining` | `playerId, name?` | Drop a round (without `name`, every round the calling resource started), or the ms left until it can be claimed |
| `setDimension` | `playerId, target, options?` | `target` is a dimension name or bucket number |
| `getDimension` | `playerId` | |
| `getDimensionCount` / `getDimensionPlayers` | `name` | |
| `getDimensions` / `getAvailableDimensions` | `playerId?` | |
| `canEnterDimension` | `playerId, name` | |
| `setRank` | `playerId, name, level, seconds?, extend?` | `level = 0` removes |
| `getRank` / `hasRank` / `removeRank` / `getRanks` | `playerId, name, level?` | |
| `meetsRequirement` | `playerId, require` | Same `require` tables as outfits and dimensions |
| `getStatus` / `getStatuses` / `setStatus` / `addStatus` / `removeStatus` / `clearStatus` | `playerId, name, value?` | |
| `getPlayerStats` | `playerId` | Playtime, first and previous login, login count |
| `getOfflinePlayerStats` | `identifier, cb` | Same, read from the database |
| `getItemLimit` | `name` | Most of the item one player may hold, a whole number, or `nil` when the item has no limit or does not exist. `Config.ItemLimits` already applied |
| `flushInventory` | `playerId` | Sends the player's waiting item changes now. Call it after giving items when your next client event needs the client to see them, see [Inventory sync](#inventory-sync) |
| `setPaycheckPayer` | `run, options?` | Your resource pays the paychecks instead of the core, see [Paid by another resource](status-paycheck-duty-ranks.md#paid-by-another-resource). Returns `true`, or `false` and `"off"`, `"bad"` or `"taken"` |
| `finishPaycheck` | `playerId, ticket, amount` | Your resource is done with a paycheck it took. Returns `false` for a ticket that is not waiting |
| `getPlayerSkin` / `getPlayerAppearance` | `playerId` | |
| `setPlayerSkin` / `updatePlayerSkin` | `playerId, skin, save?` | |
| `savePlayerSkin` | `playerId, cb` | Writes the skin to the database now. `cb` gets `true`, or `false` when it was not written |
| `openSkinSession` / `closeSkinSession` / `isSkinSessionOpen` | `playerId, options?` | Lets the client submit a skin, or only preview one with `submit = false`, see [Skin and outfits](skin-and-outfits.md) |
| `setPlayerOutfit` / `removePlayerOutfit` / `hasPlayerOutfit` / `clearPlayerOutfits` | `playerId, name, data?` | Temporary clothes on top of the skin |
| `wearOutfit` / `takeOffOutfit` / `canWearOutfit` / `getWornOutfits` / `getWearableOutfits` | `playerId, name?` | Ready-made outfits from `Config.Skin.Outfits` |
| `holdCharacter` | `identifier, ms?` | Before editing the saved row of a character that is not in game. Returns a number token, or `"online"`, `"loading"`, `"busy"`, `"bad"`. A login of that character waits until `releaseCharacter` or the hold runs out (60 s at most) |
| `renewCharacter` | `identifier, token, ms?` | Call right before writing. Returns `false` when the hold ran out or is someone else's; do not write then |
| `releaseCharacter` | `identifier, token` | Ends your hold. Returns `false` for a token that no longer owns it |
| `getIdentifier` / `getName` / `getGroup` | `playerId` | Plain values, see [Reading player data](#reading-player-data) |
| `getJob` | `playerId` | A copy of the job: `id, name, label, grade, grade_name, grade_label, grade_salary, onDuty` |
| `getMoney` | `playerId, account?` | Balance of one account, `"money"` when left out. `nil` for an account that does not exist |
| `getAccounts` | `playerId` | `{ [account] = balance }` |
| `getItemCount` | `playerId, name` | Count held, `0` when the player has none |
| `getItemCounts` | `playerId, names?` | `{ [name] = count }` for the names given (`0` for none held), or every item held |
| `isAdmin` | `playerId` | Same answer as `xPlayer.isAdmin()` |
| `getFields` | `playerId, fields` | Several reads in one call. `fields` is a name or a list of `identifier`, `name`, `group`, `job`, `accounts`, `items`, `weight`, `maxWeight`, `isAdmin`, `dropping` (`true` while the player is leaving); other names are skipped |
| `RunStaticPlayerMethod` | `playerId, method, ...` | Call an xPlayer method from another resource |
| `setItemRules` | `kind, name, { give?, drop?, store? }` | `kind` is `item` or `weapon`, `store` is `none`, `personal` or `any`. `nil` clears the rule. Shared to clients in `GlobalState["esx:itemRules"]` |
| `clearItemRules` | | Removes every rule the calling resource set and returns how many. Rules are kept when that resource stops, so restarting it never lets bound items slip out |
| `getItemRules` | `kind, name` | The rule or nil |
| `itemAllowed` | `kind, name, action, personal?` | `action` is `give`, `drop` or `store`. Giving and dropping in the core check this |
| `isItemGuarded` | `playerId` | `true` when a guard in `Config.ItemGuards` blocks this player from using, giving or dropping right now, see [Item guards](configuration.md#item-guards). Resources that spend or move items outside `esx:useItem` call it to refuse the same way. Wrap it in `pcall` so a stopped core never blocks |
| `isMoneyGuarded` | `playerId, account, amount, target?` | `true` and maybe a text when a guard says that this money may not leave the player right now, see [Money guards](configuration.md#money-guards). For resources that move cash of a player on their own. Wrap it in `pcall` so a stopped core never blocks |
| `setMoneyGuard` | `export?` | The core asks this export of the calling resource before a player gives or drops money, see [Money guards](configuration.md#money-guards). `nil` ends it. Returns `false, "off"` when `Config.MoneyGuards` is `false` |
| `spendItem`, `refillItem`, `repairItem`, `upgradeItem`, `setItemLeft`, `getItemLeft`, `getItemPieces`, `describeItem` | | Items with a number of uses, see [Items with a number of uses](item-uses.md#for-scripts) |
| `generatePlate` | `letters?` | A free plate like `ABC 123`, `ABC 1234` or `ABCD 123`: 3 letters with 3 or 4 digits, or 4 letters with 3 digits. `letters` (3 or 4 of A-Z) fixes the start, anything else draws random letters. No owned vehicle, no vehicle in the world and no earlier call has it. It waits on the database, so call it from a thread. Returns nil when 50 draws found nothing free or the database is down |

Client side: `getDimension`, `getStatus`, `getStatuses`, `getSkin`, `getSavedSkin`, `openSkinEditor`, `requestSkinSession`, `submitSkin`, `previewSkin`, `resetSkin`, `closeSkinSession`, `isSkinSessionOpen`, `GetItemInfo`, `GetItemCatalog`, `GetItemPieces`, `GetItemWorks`, `Notify`.

`Notify(notifyType, length, message, title, position)` takes the same arguments as `exports.esx_notify:Notify` and shows the notification the way `ESX.ShowNotification` does, see [Notifications](#notifications).

`GetItemInfo(name)` returns `label, weight, limit` from the client's cached item catalog (`limit` is `-1` or missing for no limit). `GetItemCatalog(knownVersion)` returns `catalog, version` with `catalog[name] = { label, weight, limit }`, or `nil, version` when `knownVersion` is already current. The catalog version is in `GlobalState["esx:items"]`; see [Network and desync](network-and-desync.md).

## New ESX functions (server)

| Function | Notes |
| --- | --- |
| `ESX.GetItemLimit(name)` | Same as the `getItemLimit` export |
| `ESX.Transaction(queries)` | Runs `{ { query = ..., values = {...} }, ... }` in one database transaction. Returns `true` only if every query succeeded |
| `ESX.DiscordLog(name, title, color, message, actor?, extra?)` | Queued and batched per webhook, see `config/server/logs.lua`. `actor` is the server id or identifier of who did it. `extra` is for raven_logs: `target` (who it was done to), `refs` (what it is about, `{ "plate:ABC 123" }`), `event`, `data`, and `discord = false` to keep it out of Discord |
| `ESX.DiscordLogFields(name, title, color, fields, actor?, extra?)` | Same, with embed fields |
| `ESX.SetAntiCheatExempt`, `ESX.AuthorizeEntity` | Same as the exports |
| `ESX.SecureEvent(name, options?, handler?)` | Same as the `secureEvent` export. `Config.Functions.Server.SecureEvent = false` leaves it out |
| `ESX.SetItemRules`, `ESX.GetItemRules`, `ESX.ItemAllowed` | Same as the exports |
| `ESX.GetDimension`, `ESX.SetDimension`, `ESX.CanEnterDimension`, `ESX.GetDimensions`, `ESX.GetAvailableDimensions`, `ESX.GetDimensionCount`, `ESX.GetDimensionPlayers` | Same as the exports |

## New xPlayer methods

| Area | Methods |
| --- | --- |
| Skin and outfits | `getSkin`, `getAppearance`, `setSkin`, `updateSkin`, `setOutfit`, `removeOutfit`, `hasOutfit`, `clearOutfits`, `openSkinEditor`, `closeSkinEditor`, `canWearOutfit`, `wearOutfit`, `takeOffOutfit`, `getWornOutfits` |
| Weapon skins | `addWeaponSkin`, `removeWeaponSkin`, `hasWeaponSkin`, `getWeaponSkin`, `getWeaponSkins`, `setWeaponSkin`, `getWeaponSkinLevel`, `setWeaponSkinLevel`, `addWeaponSkinLevel`, `unlockWeaponSkinVariant`, `setWeaponSkinVariant`, `getWeaponUpgrade`, `setWeaponUpgrade`, `getWeaponCosmetics`, `rollWeaponSkin` |
| Ranks | `getRank`, `hasRank`, `getRanks`, `setRank`, `removeRank` |
| Dimensions | `getDimension`, `setDimension`, `canEnterDimension` |
| Status and stats | `getStatus`, `getStatuses`, `setStatus`, `addStatus`, `removeStatus`, `clearStatus`, `getStats`, `getLastLogin`, `getPlayTime` |
| Duty | `setDuty`, `isOnDuty` |
| Paycheck | `isPaycheckEnabled`, `togglePaycheck` |
| Inventory | `flushInventory` |
| Bank | `getBank`, `addBank`, `removeBank` (with `Config.Compat.BankMethods`, on by default) |

`getBank()` returns the `bank` balance as a number (`0` when the account does not exist). `addBank(amount, reason?)` and `removeBank(amount, reason?)` are `addAccountMoney("bank", ...)` and `removeAccountMoney("bank", ...)`: same checks, ledger rows and events, and they return what those return (`true` when done, `false` or `nil` when refused). They work through `ESX.Player(playerId)` and `RunStaticPlayerMethod` like every other method, and each can be turned off in `config/functions.lua`.

Changed behaviour:

- `addInventoryItem(name, count, reason?, force?)` refuses an add that would take the player over the item's limit. It returns `true`, or `false` and a reason:

  | Reason | When |
  | --- | --- |
  | `"limit"` | The player would hold more than the item's limit (`items.limit`, or `Config.ItemLimits` in `config/itemlimits.lua`). `force = true` skips this check only, for refunds, rollbacks and admin tools |
  | `"invalid"` | Unknown item, or a count that is not a whole number of 1 or more |
  | `"overflow"` | The total would pass 2,147,483,647 |

  Weight is not checked here, call `canCarryItem` first as before. Check the return value wherever the item was paid for or taken from somewhere else, so nothing is lost when the add is refused.
- `canSwapItem(first, firstCount, test, testCount)` also refuses when `test` would pass its limit. When both are the same item, the `firstCount` that leaves is counted first.
- `setInventoryItem` sets the exact count even above the limit, but not above `carry` of an item with uses.
- An item with uses is counted, given and taken by its main name, see [what the main name means](item-uses.md#what-the-main-name-means-for-a-script).
- `triggerEvent` sends the player's waiting item changes before the event, so the client sees the items first.

- `removeAccountMoney` and `setAccountMoney` may go below zero when the account has `negative = true`. With `negative = false` a removal that would go negative returns `false`.
- Money, item, weapon, job and group changes queue the player for QuickSave. Nothing to call, see [Saving and data safety](saving-and-data-safety.md).
- `setCoords` exempts the player from the teleport check for that move.

## Events

Server events the core fires (listen with `AddEventHandler`):

| Event | Arguments |
| --- | --- |
| `esx:ready` | none. Fired once the database is migrated and `ESX.GetItems()` and `ESX.GetJobs()` are filled, again after every core restart |
| `esx:itemsRefreshed` | none. Fired after every `ESX.RefreshItems()`, at boot and on `/refreshitems`, once `ESX.Items`, online players' items and the client catalog version hold the new values. A resource that caches item definitions reads them again here |
| `esx:playerLoaded` | `playerId, xPlayer, isNew` |
| `esx:playerDropped` | `playerId, reason` |
| `esx:playerSaved` | `playerId, xPlayer` |
| `esx:playerDataChanged` | `playerId, part, item`. `part` is `accounts`, `items`, `job` or `group`, `item` only with `items`. Fired right after a write, before the other events of that write, so a copy of player data can drop what it holds before a handler of those events reads it |
| `esx:setJob` | `playerId, job, lastJob` |
| `esx:setDuty` | `playerId, onDuty, job` |
| `esx:setGroup` | `playerId, group, lastGroup` |
| `nc:setPlayerName` | `playerId, name`. When a player loads (after `ESX.GetPlayerFromId` can find them, before `esx:playerLoaded`) and on `setName`. Needs `Config.Compat.NameGroupEvents`, on by default |
| `nc:setPlayerGroup` | `playerId, group, lastGroup`. When a player loads (`lastGroup` is `nil`, fired right after `nc:setPlayerName`) and on `setGroup` after `esx:setGroup`. Same switch |
| `esx:addAccountMoney` / `esx:removeAccountMoney` | `playerId, account, amount, reason` |
| `esx:setAccountMoney` | `playerId, account, balance, reason` |
| `esx:onAddInventoryItem` / `esx:onRemoveInventoryItem` | `playerId, item, countAfterChange` |
| `esx:onGiveInventoryItem` / `esx:onDiscardInventoryItem` | giver, target and item details |
| `esx:playerInventoryCleared` / `esx:playerLoadoutCleared` | `playerId` |
| `esx:statusChanged` | `playerId, name, value` |
| `esx:rankChanged` | `playerId, name, level` |
| `esx:commandUsed` | `playerId, command, typed, targetId`. A command that is not open to players was used by staff in the game. `typed` is only the name for commands in `Secret` of `config/console.lua`, `targetId` the first player among its arguments or `nil` |
| `esx:dimensionChanged` | `playerId, bucket, previousBucket, name` |
| `esx:playerMoved` | `playerId, coords, bucket?`. `xPlayer.setCoords`, which `/goto`, `/bring` and `/tp` use too, or `setDimension` with `coords` put the player somewhere else. `coords` is `{ x, y, z, heading }`. `bucket` is the dimension the place is in, when it was named: with `setDimension`, or as `bucket` next to `x`, `y` and `z` for `setCoords`. New in 3.24.0 |
| `esx:skin:changed` | `playerId, kind, outfitName?, keys?` (`kind` is `skin`, `outfit` or `clientOutfit`, `keys` is what a client script put on, only for the last one) |
| `esx:skin:newCharacter` | `playerId`. Before the built-in editor opens for a new character. Cancel it to open your own, see [Skin and outfits](skin-and-outfits.md#shops-and-editors-of-your-own) |
| `esx:onPaycheck` | `playerId, money, jobName, items`. When another resource pays, once it is done and with what the player got |
| `esx:onWeaponCosmetics` / `esx:onRollWeaponSkin` | weapon skin details |
| `esx:playerFlagged` | `playerId, reason, detail, action?` (`action` is set when the flag carries its own, as secured events do) |
| `esx:massTeleport` | `coords, players` |
| `esx:jobsRefreshed` / `esx:jobRefreshed` | |

Check the source in `server/` for the exact payload of an event before depending on a field.

Client events from the server worth knowing: `esx:dimensionChanged`, `esx:status:tick` (every status, for HUDs), `esx:inventorySync` (item totals, see below), `esx:inventoryFull`, `esx:setAccountMoney`, `esx:setJob`.

## Secured net events

`exports.raven_core:secureEvent(name, options, handler)` (or `ESX.SecureEvent`) registers a net event of your resource. The core runs the checks below on the server for every call, and calls `handler(playerId, ...)` only when all of them pass. The event belongs to the calling resource: it is removed when that resource stops, another resource can not take the name, and the owner can register it again to change the options. A name has the form `resource:action`; names without a colon, and names starting with `esx:`, `es_extended:`, `raven_core:`, `txAdmin:` or `__cfx_`, are refused. The handler is a function, or a function reference passed from another resource.

```lua
exports.raven_core:secureEvent("myshop:buy", {
    rate = { burst = 3, refill = 1000 },
    payload = { args = 2, string = 32 },
    distance = { coords = vector3(25.7, -1347.3, 29.5), max = 5.0 },
    require = { jobs = { shop = 0 } },
    action = { payload = "kick" },
}, function(playerId, itemName, count)
    -- every check passed
end)
```

| Option | Default | Check |
| --- | --- | --- |
| `rate` | `SecureEvents.Rate` (5 calls, one back every 1000 ms) | `{ burst, refill }` per player per event, `false` = off |
| `payload` | `SecureEvents.Payload` (8 arguments, strings up to 1024, tables 3 deep with 64 entries over all arguments) | `{ args, string, depth, entries }`, `false` = off. `string` also applies to table keys, keys other than strings and numbers are refused |
| `loaded` | `true` | The player has a loaded character |
| `notFrozen` | `true` | No staff freeze (`/freeze`, the raven_admin panel or the `setFrozen` export) |
| `alive` | `true` | The player's health, as the server sees it, is above `Movement.DeadHealth` |
| `require` | none | The same `require` table as `meetsRequirement`, outfits and dimensions (`jobs`, `duty`, `groups`, `ranks`, `items`, `meta`, `any`) |
| `distance` | none | `{ coords = vector3 or a list of them, max }` (any point within `max` meters), or `{ netId = n, max }` where argument `n` is the network id of an entity that must exist and be within `max` meters (anything that is not a whole positive number fails the check). The player's ped position is read on the server |
| `action` | `SecureEvents.Actions` | `'ignore'`, `'log'`, `'kick'` or `'ban'` for every check, or a table per check (`rate`, `payload`, `loaded`, `alive`, `frozen`, `distance`, `require`). Checks left out keep the config default |
| `handler` | | The handler, when it is not passed as the third argument |

Checks run in the order of the table, cheapest first, and stop at the first failure. A failure raises the flag `secureEvent` with the event name and the check (`myshop:buy distance`) and then applies the action. The log cooldown (`FlagCooldown`) counts per player, event and check. A `kick` or `ban` acts once per player and event, until the player leaves. The handler never runs after a failure, whatever the action. Calls the server makes itself (`TriggerEvent` with no player) are ignored.

A handler registered from another resource is called across resources, like an export, so it gets plain values: the player id first, then the arguments as sent.

`tools/bench/secure_event.lua` measures the overhead against a plain `RegisterNetEvent`, see [Benchmarks](benchmarks.md#secured-net-events).

## Reading player data

`ESX.GetPlayerFromId(playerId)` called from another resource copies the whole xPlayer into that resource, every method included, just to read one value. Two lighter ways read the same data.

**Exports.** `getIdentifier`, `getName`, `getGroup`, `getJob`, `getMoney`, `getAccounts`, `getItemCount`, `getItemCounts`, `isAdmin` and `getFields` (see [Exports](#exports)) read straight from the core's own player and return plain values or small tables. They return `nil` for a player who is not loaded, and never hand out the core's own tables. A player who is leaving is still answered until their final save finishes, like `ESX.GetPlayerFromId`.

```lua
local cash = exports.raven_core:getMoney(playerId)
local bank = exports.raven_core:getMoney(playerId, "bank")
local bread = exports.raven_core:getItemCount(playerId, "food_bread")
local data = exports.raven_core:getFields(playerId, { "identifier", "job", "isAdmin" })
```

**`@raven_core/lib/player.lua`.** For a resource that reads the same players often, such as a check that runs every second. Load it on the server:

```lua
server_scripts {
    '@raven_core/lib/player.lua',
    'server/main.lua',
}
```

It keeps a copy of each player's identifier, group, job, account balances and item counts inside your resource, so a read is a table lookup. The first read of a player fetches the copy with one `getFields` call. Right after a write, before `esx:setJob`, the money and item events and the others, the core fires `esx:playerDataChanged`. The lib only marks that part as stale and the next read of it asks the core again, so a read made from inside any of those events, in your resource or in one it calls, already sees the change. The copy of a player is dropped on `esx:playerDropped`, which also covers a relog, and every copy whenever raven_core stops or starts. Events sent by any other resource are ignored. The file does nothing on the client.

A player function override inside raven_core that writes a value itself, without calling the original method, must fire `esx:playerDataChanged`, or the lib does not see the change. Overrides registered by other resources write through the core's methods, which fire it. When the resource also loads `@raven_core/imports.lua`, list `imports.lua` in `shared_scripts` as usual: the lib's handlers then stay out of the event name recorded in the item ledger.

| Function | Returns |
| --- | --- |
| `RavenPlayer.isLoaded(playerId)` | `true` when the core has the player |
| `RavenPlayer.getIdentifier(playerId)` / `getGroup` / `getJobName` / `getJobGrade` | Plain values |
| `RavenPlayer.getJob(playerId)` | A copy of the job |
| `RavenPlayer.getMoney(playerId, account?)` | Balance, `"money"` when left out |
| `RavenPlayer.getAccounts(playerId)` | A copy, `{ [account] = balance }` |
| `RavenPlayer.getItemCount(playerId, name)` | Count, `0` when none held |
| `RavenPlayer.hasItem(playerId, name, count?)` | `true` when the player holds at least `count` (default 1) |
| `RavenPlayer.getItemCounts(playerId, names?)` | A copy, like the export |
| `RavenPlayer.call(playerId, method, ...)` | Runs an xPlayer method in the core through `RunStaticPlayerMethod`, for writes |

Reads return `nil` (`false` for `hasItem`) for a player the core does not have, and also while raven_core is stopped. A leaving player can still be read, also inside your own `esx:playerDropped` handler, until their final save finishes; those reads ask the core each time. Every write still goes through the core's methods, with their checks, saving and item ledger: `RavenPlayer.call(playerId, "addAccountMoney", "bank", 500, "salary")`, `ESX.Player(playerId)` or `xPlayer`. A read after the method returns sees the change. A write through `RavenPlayer.call`, like one through `ESX.Player`, records the calling resource in the item ledger but not the event it was handling. `isAdmin` is not in the copy, because admin rights can change through ACE without an event; use the export.

Measured with `tools/bench/player_reads.lua` (2,000 players, the boundary between resources modelled by a Lua msgpack codec under wasm, so treat the times as a comparison and not as server timings): reading the cash of every player once took 901 ms through `ESX.GetPlayerFromId`, 17 ms through `ESX.Player(playerId).getMoney()`, 7.5 ms through the `getMoney` export and 0.38 ms from a lib copy that is already filled. Filling an empty copy for all 2,000 players takes 88 ms once, more than the export, so the lib pays off where the same players are read again and again. Each money, item, job or group write costs the core one small extra event (about 1.5 us to pack in the bench). In a resource that loads the lib a change then costs about 1 us to handle plus one export call on the next read of that value. See [Benchmarks](benchmarks.md#player-reads).

## Inventory sync

The server sends item changes to the owning client as totals, never as plus or minus, so a late packet can not leave a wrong count behind.

- A player who got nothing in the last `Config.InventorySyncInterval` ms (default 50) gets the change at once. Changes right after it wait until that time is up and leave as one packet. `0` sends every change at once.
- `esx:inventorySync` carries `{ rev, name, count, name, count, ... }`. `rev` goes up by one per packet for that player. The client applies `rev = last + 1` as usual, applies a newer packet after a gap but asks for the whole inventory, and drops an older one and asks too. Requests are limited to one per 3 s on the client and by `Config.RateLimits.resync` on the server. A request held back by the 3 s gap is sent once the gap has passed, one at a time. While an answer is on its way the client does not ask again; after 10 s without one it may.
- The answer is `esx:inventoryFull` with `rev, { name = count }`. The client rebuilds `ESX.PlayerData.inventory` and fires `esx:setPlayerData` for `inventory` first, then `esx:addInventoryItem` or `esx:removeInventoryItem` for each count that changed, so a listener that reads `ESX.PlayerData.inventory` sees the new counts.
- Waiting changes go out for at most `Config.InventorySyncPerTick` players per server tick (default 300), oldest first, the rest on the next tick. A timer that fires late sends everything that is due, nothing is dropped. A player who leaves is forgotten.
- `xPlayer.triggerEvent`, `xPlayer.flushInventory()` and the `flushInventory` export send the waiting changes right away. A script that gives items and then calls `TriggerClientEvent` itself should call `flushInventory(playerId)` between the two.
- Every new entry built on the client, in the core and through `@raven_core/imports.lua`, carries `limit` from the item catalog. `GetItemInfo(name)` returns `label, weight, limit`.

## Item limits

`config/itemlimits.lua` holds `Config.ItemLimits = { [itemName] = number }`. A value there replaces the `limit` column of the `items` table, items left out keep it, `-1` means no limit. `ESX.Items`, the item catalog sent to clients and its version carry the result.

`/refreshitems` (admin, also from the server console) reads `config/itemlimits.lua` and the `items` table again while the server runs. A file with an error keeps the limits already loaded and says why. Clients pick up the new catalog on their own, entries already on their screen get the new label, weight and limit. Items held by online players get them too, and their weight is counted again. The server then fires `esx:itemsRefreshed`.

Clients do not all download the new catalog at the same moment. Each one that already has a catalog waits a random time below `Config.CatalogRefreshSpread` ms (default 15000, in `config/inventory.lua`) before it asks, so a full server spreads the downloads over that window. A second `/refreshitems` during the wait ends in one download of the newest catalog. The first download at join is never delayed, and `0` turns the wait off. Until a client has the new copy, `GetItemInfo` answers from the old one.

`/giveitem` respects the limit and tells the admin when it refused.

## Compatibility switches

`config/compat.lua` holds `Config.Compat`, one switch per piece of old behaviour that scripts written for other ESX based cores expect. Switches that only add something are on by default, switches that change how the core behaves are off.

| Switch | Default | What it does |
| --- | --- | --- |
| `BankMethods` | `true` | Adds `xPlayer.getBank()`, `addBank(amount, reason)`, `removeBank(amount, reason)`, see [New xPlayer methods](#new-xplayer-methods) |
| `NameGroupEvents` | `true` | Fires the server events `nc:setPlayerName` and `nc:setPlayerGroup`, see [Events](#events) |
| `LegacySkinSave` | `false` | `esx_skin:save` from a client with no edit session and outside every edit zone is saved for clothes and accessories only, the rest is dropped, and the player is not flagged. Off, such a save is refused and flagged `skinSubmit` as before. An open session or an edit zone keeps its own key rules either way, and `esx:skin:submit` without a session is always refused and flagged |
| `InventoryOwnsAmmo` | `false` | The core's client stops sending `esx:updateWeaponAmmo` (weapon in hand and parachute), and the server ignores `esx:updateWeaponAmmo`. The inventory writes ammo on the server with `xPlayer.updateWeaponAmmo`. Turn it on only with an inventory that does that |
| `ItemNetEvents` | `false` | Every item change is also sent to the owning client as the net event `esx:addInventoryItem` or `esx:removeInventoryItem` with `name, countAfterChange`, see below |
| `ClientOnAddItem` | `false` | The client fires a local `esx:onAddInventoryItem` with `playerId, name, countAfterChange` (the arguments of the server event, `playerId` is the player's own server id) whenever an item count goes up, from `esx:inventorySync`, `esx:inventoryFull` or a net `esx:addInventoryItem` |
| `Notify` | `{ resource = nil, export = 'Notify', alias = true, items = true }` | Where notifications go, see [Notifications](#notifications) |

### Item events on the client

The client always gets item changes through `esx:inventorySync` (see [Inventory sync](#inventory-sync)). After applying a packet it fires `esx:addInventoryItem` or `esx:removeInventoryItem` with `name, countAfterChange` as local events, the same arguments older cores sent as net events per change: the count is the new total, not the difference. Listeners added with `AddEventHandler`, or `RegisterNetEvent` with a handler, get them without any switch.

`ESX.SecureNetEvent` handlers ignore local events, so a script that listens to these two through `ESX.SecureNetEvent` hears nothing. For such scripts turn on `ItemNetEvents`: the server then sends every change as the net event as well, right when it happens and before the `esx:inventorySync` packet that carries it. The client applies whichever arrives first, notifies once, and stops firing the local copies after `esx:inventorySync`, so every listener hears each change once. `esx:inventoryFull` still fires local events, it has no net copy. The cost is one more packet per item change.

### Notifications

`ESX.ShowNotification(message, notifyType, length, title, position)`, `xPlayer.showNotification` and the client export `Notify(notifyType, length, message, title, position)` pick the first of these:

1. `Config.Compat.Notify.resource` when it is set, started and is not the core itself, through its export `Config.Compat.Notify.export` with the same arguments
2. `raven_notify` when it is started
3. `esx_notify` when it is started
4. The game's own feed, with the title on the line above the message

Before, notifications were lost with an error when `esx_notify` was not installed. With `alias = true` and `esx_notify` not installed, the core also answers `exports.esx_notify:Notify(...)`, so old scripts that call it directly still show their notifications. The choice is made per notification, no thread runs for it.

Items the player gets and loses go to `raven_notify` too while it runs, with their name for the picture. `items = false`, or `Config.Items.enable = false` in raven_notify, keeps them as the plain text the core draws itself. `ESX.UI.ShowInventoryItemNotification(add, label, count, name)` takes the item name as its fourth argument.

`ESX.Progressbar`, `ESX.CancelProgressbar`, `ESX.TextUI` and `ESX.HideUI` use `raven_notify` while it runs, otherwise `esx_progressbar` and `esx_textui`.
