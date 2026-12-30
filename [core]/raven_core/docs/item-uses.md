<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Items with a number of uses</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <b>Item uses</b> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

An entry in `config/itemuses.lua` gives an item a number of uses. The bag shows it as one item with a bar and the number that is left, and every page of the suite that shows items draws the same bar. Items without an entry behave as before, in every script.

<p align="center"><img src="../../../docs/media/ui/item-uses.webp" width="760" alt="Vests and watering cans with what is left of them, and the menu with repair and upgrade"></p>

## Set one up

1. The item needs a row in the `items` table like any other, for example `tool_can`. Only this one.
2. Add an entry and run `/refreshitems`, or restart the server.

```lua
Config.ItemUses = {
    tool_can = {
        uses = 5,
        carry = 1,
        images = { empty = "tool_can_empty" },
        refill = { price = { { item = "food_water", count = 1 } } },
    },
}
```

| Option | Default | What it does |
| --- | --- | --- |
| `enabled` | `true` | `false` makes it an ordinary item again. What players have stays |
| `uses` | needed | How often it can be used, 1 to 999. Above 100 the console says that it makes many names |
| `carry` | the limit of the item | How many pieces one player may have, whatever is left in them |
| `stack` | `true` | `false` gives every piece a slot of its own. `true` puts pieces with the same number left together |
| `first` | `"least"` | Which piece a script takes with the main name, the one with the `"least"` or the `"most"` left |
| `ending` | `"empty"` | What the last use leaves: `"empty"` can be refilled, `"broken"` can only be repaired, `"gone"` leaves nothing |
| `low` | `0.25` | The part that is left from which the picture for `low` shows |
| `images` | the picture of the item | Pictures for `full`, `low`, `empty` and `broken`, names as in the picture folder of the bag |
| `refill` | off | `{ price = { ... }, amount = "full" }`. `amount` is how many uses go in for that price. `menu = false` leaves it to scripts |
| `repair` | off | The same. `only = "broken"` repairs nothing that still has uses |
| `upgrades` | none | Steps in order, 9 at most: `{ uses, label, price, images, after, menu }` |
| `was` | none | Names the item had before, `{ old_can = 0, ["old_can_%d"] = "%d" }`. Who has one gets the piece with that many uses when they join. One with more uses than the item can have stays what it is |

A price is a list of `{ item = name, count = n }` and `{ account = "money", count = n }`. A picture that is missing falls back to the one of the step before, and then to the one of the item.

`after` in an upgrade says what happens to the uses that are gone. A vest with 8 uses has 5 left and becomes one with 16:

| `after` | Left | |
| --- | --- | --- |
| `"spent"` | 13 | The three stay gone. The default |
| `"same"` | 5 | As many as before |
| `"share"` | 10 | The same part of it |
| `"full"` | 16 | New |

Refill, repair and upgrade are entries in the menu of the item in raven_inventory. They only show when they would do something.

## How it is stored

Every number that can be left is an item name of its own, which the core makes: `tool_can__0_5` has five uses left, `tool_can__0_0` is empty, `gear_vest__1_12` was upgraded once and has twelve left. Trunks, vaults, the market, trades, drops and logs go on storing a name and a count, so they need no change and nothing was converted. No player ever sees such a name.

These names are not in the `items` table and do not belong there. The table `item_uses` remembers how many uses an item had at most.

**Changing the config takes nothing away.** With fewer uses, pieces with more keep them and count as full. When an entry or an upgrade is removed, players, trunks and vaults keep their pieces, and the item itself is an ordinary one again. The console says once what does not fit any more.

## What the main name means for a script

Scripts that know nothing about uses go on with the main name:

| Call | What happens |
| --- | --- |
| `getInventoryItem("tool_can")`, `hasItem`, `getItemCount` | Counts all pieces, also the empty and broken ones |
| `addInventoryItem("tool_can", 1)` | Gives a full one |
| `removeInventoryItem("tool_can", 1)` | Takes the piece the player used last from the bag, when that was in the last two minutes. Otherwise the one with the least left, empty ones first |
| `canCarryItem`, `limit` | Look at `carry` and at all pieces together |
| `esx:onAddInventoryItem`, `esx:onRemoveInventoryItem` | Come once with the name of the piece. They come again with the main name and the total when the number of pieces changed |
| `ESX.RegisterUsableItem("tool_can", fn)` | `fn(playerId, "tool_can", piece)`, `piece` is the name of the one that was used |

A script that sells for the main name also sells an empty one. Use `getItemLeft` when that matters.

A script that takes pieces and gives them back with `force = true`, because a trade or a craft failed, gives back the same pieces. It has half an hour for that. Later, or after a relog, the core does not know them any more and a full one comes in.

### One for each person

`carry = 1` counts every piece of the item, and it holds on every way into the bag: shops, crafting, other players, the ground, trunks, vaults, the market, garages, rewards, staff and other scripts. `force = true` does not get past it, only what the same script took a moment ago goes back in. When something was to be given with `force` and `carry` was in the way, `addInventoryItem` answers `false, "limit"` and the console says who was to get what. Staff who change the bag of somebody who is offline are not held to `carry`. Whoever has more already keeps them and gets no more. Storages are not the bag, a player can have more in a vault.

`xPlayer.addInventoryItem` answers `false, "limit"` then. A script that does not look at the answer has taken the money already, the same as with any other limit.

## For scripts

Server exports. `name` is the main name or one piece, with the main name the core picks the first one that fits.

| Export | Returns |
| --- | --- |
| `spendItem(playerId, name, amount?, options?)` | `true, left, piece` or `false, reason` |
| `refillItem(playerId, name, options?)` | The same. `options` is `{ amount, pay, reason }`, `pay = true` takes the price from the config |
| `repairItem(playerId, name, options?)` | The same |
| `upgradeItem(playerId, name, options?)` | The same |
| `setItemLeft(playerId, name, left, options?)` | The same. Any number there is, `options.tier` picks the step |
| `getItemLeft(playerId, name)` | `left, max, piece` of the one that is used next, nil without one that has something left |
| `getItemPieces(playerId, name)` | `{ { name, count, left, max, tier, state }, ... }` in the order they are used up |
| `describeItem(name)` | `{ base, name, left, max, tier, state }`, nil for an ordinary item |

Reasons: `invalid`, `none`, `no_uses`, `not_enough`, `empty`, `broken`, `not_broken`, `full`, `highest`, `price`, `off`, `refused`, `failed`.

One piece becomes another one in a single step on the server, together with its price, and both are saved in the same row. Two requests at the same moment are two uses, never one piece twice.

```lua
ESX.RegisterUsableItem("tool_can", function(playerId, _, piece)
    local ok, left = exports.raven_core:spendItem(playerId, piece, 1, { reason = "Watered a plant" })

    if not ok then
        return TriggerClientEvent("my_garden:empty", playerId)
    end

    TriggerClientEvent("my_garden:water", playerId, left)
end)
```

Two server events: `esx:itemUsesChanging` with `playerId, how, piece, tier, left` comes before a change, and `CancelEvent()` refuses it. `esx:itemUsesChanged` with `playerId, how, before, after` comes afterwards. `how` is `spend`, `refill`, `repair`, `upgrade` or `set`, and `after` is nil when nothing is left of the piece.

On the client `GetItemPieces(knownVersion)` returns `pieces, version` with `pieces[name] = { base, tier, left, max, state, pictures }`, and `GetItemInfo(name)` has the main name as its fourth value.

### The bar on a page of your own

Load the bridge in the manifest:

```lua
client_scripts { "@raven_core/lib/itempieces.lua" }
```

The page then asks for the list with the NUI callback `itemPieces` and hears `{ action = "itemPieces" }` when there is a new one. `ui/uses.js` and `ui/UsesBar.svelte` of the repository do both and draw the bar. In Lua there are `RavenPieces.of(name)` and `RavenPieces.base(name)`.

## What it costs

Players download the rule and not the names, and make the list themselves. With 600 items:

| Items with uses | Names | Download | With every name instead | Time on the client | Memory on the client |
| --- | --- | --- | --- | --- | --- |
| 10 with 10 uses and an upgrade | 220 | 3.4 KB | 12.1 KB | 0.5 ms | 52 KB |
| 20 with 16 uses and an upgrade | 680 | 6.8 KB | 38.6 KB | 1.2 ms | 134 KB |
| 40 with 20 uses and an upgrade | 1,680 | 13.7 KB | 96.5 KB | 2.4 ms | 310 KB |

The download comes with the item list, once for each version of it, and is kept like the list. Measured with `tools/bench/item_uses.lua` as JSON.

## Not supported

- Weapon skins and outfits that are items look for their exact name, leave them without uses. The phone of raven_phone does too
- With `ItemNetEvents` in `config/compat.lua` the pieces are sent as net events. The main name still comes as a local event on the client, for `AddEventHandler`
- Crafting that takes ingredients out of a vault counts exact names there. An ingredient with uses has to be in the bag
