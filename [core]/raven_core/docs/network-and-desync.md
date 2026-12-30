<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Network and desync</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <b>Network</b> | <a href="benchmarks.md">Benchmarks</a></p>

What the core sends, how to keep it small, and what actually helps when players see different things (one player lands a hit from behind, the other saw it from the front).

## What the core sends

| Payload | How | Size |
| --- | --- | --- |
| Login (`esx:playerLoad`) | Normal event, items as `{ name = count }` only. The client fills label, weight and limit from the item catalog, then fires the usual `esx:playerLoaded` | 0.8 KB for 50 items, 3.5 KB for 200 (was 3.5 and 14.3 KB) |
| Item catalog | `GlobalState["esx:items"]` holds only an 8 digit version. A client with an older or missing copy asks once and gets the catalog as a latent event, then keeps it in its resource KVP. After `/refreshitems`, clients that already have a copy ask after a random wait below `Config.CatalogRefreshSpread` ms (default 15000), so the downloads spread out instead of arriving together | 9 bytes per join when cached, about 24 KB for 600 items on a miss (was 47 KB to every joining player) |
| Job state bag `job` | `{ name, grade }`, set only when either changes | 31 bytes (was 148) |
| Item changes (`esx:inventorySync`) | Totals with a running number per player. The first change after a quiet moment goes at once, the ones right after it wait up to `Config.InventorySyncInterval` ms and leave together, at most `Config.InventorySyncPerTick` players per tick. See [Inventory sync](api.md#inventory-sync) | About 15 bytes for one item, 234 for 20 (as JSON) |
| Items with uses | The rules of `config/itemuses.lua` come with the catalog, the client makes the names itself. See [what it costs](item-uses.md#what-it-costs) | 6.8 KB for 20 items with 680 names (38.6 KB with every name) |
| Vault and trunk moves | Only the entries that changed, as `{ d = true, i?, a?, w? }`. Opening sends counts only, labels come from the client catalog | 0.04 KB per move in a 200 item vault (was 11.25 KB) |

The login stays a normal event on purpose: inventory packets that follow it must not overtake it. Only the catalog, which nothing depends on in order, goes latent.

### For script authors

- `esx:playerLoaded` on the client is unchanged. It still gets the full `xPlayer` table with `label` and `weight` on every item. Listen to it, not to `esx:playerLoad`.
- `GlobalState.Items` is gone. Use `exports.raven_core:GetItemInfo(name)` for `label, weight, limit`, or `exports.raven_core:GetItemCatalog(knownVersion)` for the whole catalog (`name -> { label, weight, limit }`). It returns `nil, version` when your copy is current.
- `Player(id).state.job` now holds `{ name, grade }`. Read label, salary or duty from `ESX.GetPlayerData().job` (own player) or `xPlayer.job` (server).
- Vault and trunk clients call `exports.raven_inventory:openContainer({ store = payload, ... })` and `exports.raven_inventory:patchContainer(id, payload, title)`. `openContainer({ items = list })` and `refreshContainer(id, list, title)` still work for other resources.

## Recommended server.cfg

Keep:

OneSync is on by default in current FXServer builds (`set onesync` in server.cfg is ignored; use `+set onesync on` on the command line if it is off).

```cfg
set onesync_population false
set sv_filterRequestControl 2
set sv_stateBagStrictMode true
sv_enforceGameBuild 3095
```

Add:

```cfg
sv_pureLevel 1          # or 2
```

Once every vehicle is spawned on the server (`CreateVehicleServerSetter`, `ESX.OneSync.SpawnVehicle`):

```cfg
set sv_entityLockdown relaxed
```

Leave out `onesync_workaround763185`, current builds do not need it.

## Desync

Most of it comes from the two players' ping plus server hitches. What works:

- Host close to the players (Bangkok or Singapore for Thai players).
- Keep the server tick smooth. Watch `resmon` and the hitch warnings; one slow resource delays every packet.
- Cut client loops. `Wait(0)` loops that run all the time steal frames and delay the client's own sync.
- Put wars and events in their own routing bucket (see [Dimensions and spawn](dimensions-and-spawn.md)) so fewer entities are synced to each player.
- Set ped and vehicle density to 0 and clear abandoned cars regularly.

Not recommended: `SetPlayerCullingRadius`. Cfx.re marks it as deprecated and it causes entity ownership bugs.

## NUI

The inventory and garage UIs update only the cards that changed: the client sends `{ set, del }` patches and the page updates entries in place, so unchanged cards are not rendered again. Motion uses one curve, `--ease: cubic-bezier(0.22, 1, 0.36, 1)`, with `--dur-press` 150 ms, `--dur-fast` 180 ms, `--dur` 250 ms and `--dur-slow` 400 ms. Show and hide animate `opacity` and `transform` only, there is no `transition: all`, and `prefers-reduced-motion` turns motion off.
