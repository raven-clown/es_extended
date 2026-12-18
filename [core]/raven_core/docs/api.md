# Server API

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
| `SavePlayers` | `cb?, force?` | Save everyone in batches of 25 every 50 ms |
| `setAntiCheatExempt` | `playerId, ms, check?` | See [Anti-cheat](anticheat.md) |
| `authorizeEntity` | `playerId, model, count?, ms?` | See [Anti-cheat](anticheat.md) |
| `flag` | `playerId, reason, detail?` | Raise an anti-cheat flag through the same cooldown, log and `Actions` as the core checks |
| `addHoneypot` | `eventName` | Arm one more fake net event. Returns `false` when the name is taken or anti-cheat is off |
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
| `getPlayerSkin` / `getPlayerAppearance` | `playerId` | |
| `setPlayerSkin` / `updatePlayerSkin` | `playerId, skin, save?` | |
| `openSkinSession` / `closeSkinSession` / `isSkinSessionOpen` | `playerId, options?` | Lets the client submit a skin, see [Skin and outfits](skin-and-outfits.md) |
| `setPlayerOutfit` / `removePlayerOutfit` / `hasPlayerOutfit` / `clearPlayerOutfits` | `playerId, name, data?` | Temporary clothes on top of the skin |
| `wearOutfit` / `takeOffOutfit` / `canWearOutfit` / `getWornOutfits` / `getWearableOutfits` | `playerId, name?` | Ready-made outfits from `Config.Skin.Outfits` |
| `holdCharacter` | `identifier, ms?` | Before editing the saved row of a character that is not in game. Returns a number token, or `"online"`, `"loading"`, `"busy"`, `"bad"`. A login of that character waits until `releaseCharacter` or the hold runs out (60 s at most) |
| `renewCharacter` | `identifier, token, ms?` | Call right before writing. Returns `false` when the hold ran out or is someone else's; do not write then |
| `releaseCharacter` | `identifier, token` | Ends your hold. Returns `false` for a token that no longer owns it |
| `RunStaticPlayerMethod` | `playerId, method, ...` | Call an xPlayer method from another resource |
| `setItemRules` | `kind, name, { give?, drop?, store? }` | `kind` is `item` or `weapon`, `store` is `none`, `personal` or `any`. `nil` clears the rule. Shared to clients in `GlobalState["esx:itemRules"]` |
| `clearItemRules` | | Removes every rule the calling resource set and returns how many. Rules are kept when that resource stops, so restarting it never lets bound items slip out |
| `getItemRules` | `kind, name` | The rule or nil |
| `itemAllowed` | `kind, name, action, personal?` | `action` is `give`, `drop` or `store`. Giving and dropping in the core check this |
| `isItemGuarded` | `playerId` | `true` when a guard in `Config.ItemGuards` blocks this player from using, giving or dropping right now, see [Item guards](configuration.md#item-guards). Resources that spend or move items outside `esx:useItem` call it to refuse the same way. Wrap it in `pcall` so a stopped core never blocks |
| `generatePlate` | `letters?` | A free plate like `ABC 123`, `ABC 1234` or `ABCD 123`: 3 letters with 3 or 4 digits, or 4 letters with 3 digits. `letters` (3 or 4 of A-Z) fixes the start, anything else draws random letters. No owned vehicle, no vehicle in the world and no earlier call has it. It waits on the database, so call it from a thread. Returns nil when 50 draws found nothing free or the database is down |

Client side: `getDimension`, `getStatus`, `getStatuses`, `getSkin`, `getSavedSkin`, `openSkinEditor`, `requestSkinSession`, `submitSkin`, `previewSkin`, `resetSkin`, `closeSkinSession`, `isSkinSessionOpen`, `GetItemInfo`, `GetItemCatalog`.

`GetItemInfo(name)` returns `label, weight, limit` from the client's cached item catalog (`limit` is `-1` or missing for no limit). `GetItemCatalog(knownVersion)` returns `catalog, version` with `catalog[name] = { label, weight, limit }`, or `nil, version` when `knownVersion` is already current. The catalog version is in `GlobalState["esx:items"]`; see [Network and desync](network-and-desync.md).

## New ESX functions (server)

| Function | Notes |
| --- | --- |
| `ESX.GetItemLimit(name)` | Same as the `getItemLimit` export |
| `ESX.Transaction(queries)` | Runs `{ { query = ..., values = {...} }, ... }` in one database transaction. Returns `true` only if every query succeeded |
| `ESX.DiscordLog(name, title, color, message)` | Queued and batched per webhook, see `config/server/logs.lua` |
| `ESX.DiscordLogFields(name, title, color, fields)` | Same, with embed fields |
| `ESX.SetAntiCheatExempt`, `ESX.AuthorizeEntity` | Same as the exports |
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

Changed behaviour:

- `addInventoryItem(name, count, reason?, force?)` refuses an add that would take the player over the item's limit. It returns `true`, or `false` and a reason:

  | Reason | When |
  | --- | --- |
  | `"limit"` | The player would hold more than the item's limit (`items.limit`, or `Config.ItemLimits` in `config/itemlimits.lua`). `force = true` skips this check only, for refunds, rollbacks and admin tools |
  | `"invalid"` | Unknown item, or a count that is not a whole number of 1 or more |
  | `"overflow"` | The total would pass 2,147,483,647 |

  Weight is not checked here, call `canCarryItem` first as before. Check the return value wherever the item was paid for or taken from somewhere else, so nothing is lost when the add is refused.
- `canSwapItem(first, firstCount, test, testCount)` also refuses when `test` would pass its limit. When both are the same item, the `firstCount` that leaves is counted first.
- `setInventoryItem` sets the exact count even above the limit.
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
| `esx:setJob` | `playerId, job, lastJob` |
| `esx:setDuty` | `playerId, onDuty, job` |
| `esx:setGroup` | `playerId, group, lastGroup` |
| `esx:addAccountMoney` / `esx:removeAccountMoney` | `playerId, account, amount, reason` |
| `esx:setAccountMoney` | `playerId, account, balance, reason` |
| `esx:onAddInventoryItem` / `esx:onRemoveInventoryItem` | `playerId, item, countAfterChange` |
| `esx:onGiveInventoryItem` / `esx:onDiscardInventoryItem` | giver, target and item details |
| `esx:playerInventoryCleared` / `esx:playerLoadoutCleared` | `playerId` |
| `esx:statusChanged` | `playerId, name, value` |
| `esx:rankChanged` | `playerId, name, level` |
| `esx:dimensionChanged` | `playerId, bucket, previousBucket, name` |
| `esx:skin:changed` | `playerId, kind, outfitName?` (`kind` is `skin`, `outfit` or `clientOutfit`) |
| `esx:onPaycheck` | `playerId, money, jobName, items` |
| `esx:onWeaponCosmetics` / `esx:onRollWeaponSkin` | weapon skin details |
| `esx:playerFlagged` | `playerId, reason, detail` |
| `esx:massTeleport` | `coords, players` |
| `esx:jobsRefreshed` / `esx:jobRefreshed` | |

Check the source in `server/` for the exact payload of an event before depending on a field.

Client events from the server worth knowing: `esx:dimensionChanged`, `esx:status:tick` (every status, for HUDs), `esx:inventorySync` (item totals, see below), `esx:inventoryFull`, `esx:setAccountMoney`, `esx:setJob`.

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
