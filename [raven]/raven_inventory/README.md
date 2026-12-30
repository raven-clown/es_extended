<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_inventory</h1>
<p align="center">The bag, the hotbar and everything that opens next to them.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#configuration">Config</a> | <a href="#exports">Exports</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/inventory.webp" width="860" alt="The bag with its shortcuts"></p>
<p align="center">
  <img src="../../docs/media/ui/inventory-vaults.webp" width="860" alt="Two vaults next to the bag">
</p>
<p align="center"><sub>The bag with its shortcuts, two vaults next to the bag. The names and numbers are samples.</sub></p>

Inventory UI, hotbar and player search for raven_core. The UI is Svelte, built with Vite.

It is a UI layer. Every give, drop and use goes through the core's own server events (`esx:giveInventoryItem`, `esx:removeInventoryItem`, `esx:useItem`), so the core's distance checks, rate limits and canCarry checks apply. The only server code here is player search.

## Features

- Accounts, items and weapons in one grid, with filter tabs, search and favorites (stored per player on their own machine)
- Right-click menu: use, give, drop, favorite. Which buttons each item gets is set in config
- Items with a number of uses show a bar and the number that is left. Refill, repair and upgrade are in their menu, see [Items with a number of uses](../../[core]/raven_core/docs/item-uses.md)
- Drop countdown per item, cancellable
- Hotbar: two rows of 7 slots. Drag items onto it, press 1-7 to use, tap TAB to see the row, double tap TAB to switch rows
- Weapons from the inventory or hotbar play a draw or holster animation, per weapon if needed
- Player search for jobs you choose, on duty only (`Config.Search.duty`), with per-job lists of what may be moved and an optional confiscate mode
- Admin search from any distance with `/inv <id>`
- Robbing: hold an allowed weapon, press G next to a player who is down, has their hands up or is in handcuffs, wait out the bar, then take what the rob list allows
- Hands up on Y, which makes a player robbable and keeps them still
- Items a searcher or robber may not take get a red ring and a cross, with the reason in the tooltip
- Container API so other resources (trunks, vaults, stashes, lockers) can show one or two containers of their own next to the player's items
- Moving things fast: drag, double click, Shift, Ctrl and Alt click, and buttons and keys that take or store everything
- Item pictures from any folder or resource, with a fallback picture
- Expiry badge with time left on timed items and weapons, red near the end (raven_expire)
- Bound items from the core's item rules show a lock, have no give or drop, and cannot go into storages that refuse them
- KEYS tab with every vehicle the player owns or rents (raven_garage): give a vehicle, rent it out, see the owner, renter, end time and rental history (`Config.Keys`)

## Requirements

- This core (`raven_core` 3.7.0 or newer) with `Config.CustomInventory = false` in `config/inventory.lua` (the default). 3.22.0 or newer for items with a number of uses
- [raven_notify](../raven_notify/README.md) (optional) for the messages and the robbery bar. Without it messages go through the core and the bar needs `esx_progressbar`
- [raven_police](../raven_police/README.md) (optional): handcuffs count for robbing and searching, and a robbery is a case on its board
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer (rob rules and the store view)

## Install

1. Copy `raven_inventory` and `raven_lib` into your resources, next to `raven_core`.
2. Add them to `server.cfg` after the core:

   ```
   ensure raven_core
   ensure raven_lib
   ensure raven_inventory
   ```

3. Put item pictures in `html/img/items/<item name>.png`, or point `Config.ImagePath` at a folder in another resource. Pictures are not included. Missing pictures show `unknow.svg`.

The built UI is in `html/`, so nothing needs building to run it.

## Configuration

Settings live in `config/`, one file per topic. Every setting has a comment above it.

| File | What it sets |
| --- | --- |
| `config.general.lua` | Open key and command, hotbar, picture folder, give distance, vehicle keys tab, double click, clicks and keys that move things (`MoveClicks`, `MoveKeys`, `StoreAll`), search box, cooldowns, sounds, animations, messages (`Notify`), size and colours (`Look`), logs (`LogName`, `Logs`) |
| `config.filters.lua` | Filter tabs with their icons, sort order |
| `config.items.lua` | Item categories, by the first word of a name (`mat_iron` is work) or for a single item, which buttons items get, drop countdowns, items that close the UI on use, descriptions, rarity, entries of your own (`CustomItems`) |
| `config.accounts.lua` | Hidden accounts (bank by default), account buttons |
| `config.weapons.lua` | Weapon categories, weapon buttons, draw and holster animations |
| `config.search.lua` | Which jobs may search, from which grade, and what they may move |
| `config.rob.lua` | Robbing on or off, who may rob, who may only off duty, the weapons a robber needs, safe zones, how long before the same player can be robbed again (`cooldown`), what may be taken, hands up |
| `config.locale.lua` | Every text shown in the game and in the UI |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.*.lua` | How the player, items, money, messages and logs are reached in the framework |
| `functions/config.functions.client.lua` | Hooks: messages, robbery progress bar, can the inventory open, opened, closed, custom item use, before and after use, drop and give, before a move, overweight |
| `functions/config.functions.server.lua` | Hooks: can a search start, search started and ended, confiscated items, before and after every search move, who counts as dead or robbable, can a robbery start or go on (`CanBeRobbed` and `CanRob` run again every second of a robbery), a robbery opened |

Button lists use one format everywhere:

```lua
give = { type = "blacklist", list = { "money" } }  -- everything except money
give = { type = "whitelist", list = { "money" } }  -- only money
```

Icons are [Iconify](https://icon-sets.iconify.design/) names, for example `mdi:pistol`.

## Moving things fast

With a vault, a trunk or a search open:

| Input | What it does | Setting |
| --- | --- | --- |
| Double click | Asks how many and moves them | `Config.DoubleClick` |
| Shift, Ctrl or Alt click | Moves the whole stack, half of it or one at once | `Config.MoveClicks` |
| `1`, `2`, `3` | With two containers: sends those clicks to the bag, the first or the second one | `Config.MoveKeys` |
| `R` | Takes everything out of the container under the mouse | `Config.MoveKeys` |
| `F` | Puts everything in the bag away | `Config.MoveKeys`, `Config.StoreAll` |

Favorites stay in the bag, and only what the filter and the search show is moved. The resource behind the container decides what fits.

## Your own notifications

Every message goes through `Config.Hooks.Notify` in `config/functions/config.functions.client.lua`. Put your own script there, nothing else has to change:

```lua
Config.Hooks.Notify = function(text, kind, code)
    exports.my_notify:Show(text, kind)
end
```

`code` is the key of the text in `config.locale.lua`. `Config.Notify` sets how long a message shows, or hides one. The server sends only the number of a text, the client reads it from its own `config.locale.lua`.

## Exports

Client:

| Export | Use |
| --- | --- |
| `searchPlayer(serverId)` | Ask the server to search a player (same checks as the command) |
| `openContainer({ id, items, block, title, label, icon })` | Open the inventory with your own items on the right. Returns false when it cannot open |
| `refreshContainer(id, items, title)` | Replace the items of your container while it is open |
| `patchContainer(id, payload, title)` | The same with what the storage library of raven_lib sends, only the rows that changed |
| `openPicker({ id, names, rows, new })` | A list to pick a container from, see below |
| `dropContainer(id)` | Take one of two containers off the screen. The last one closes the window |
| `setContainerInfo(id, { info, label, slots })` | A new name, level, rights or slot limit |
| `setContainerPage(id, page, data)` | The answer to a page that asked, `people` or `history` |
| `buildList({ accounts, inventory, loadout })` | Turn ESX player data into the item list `openContainer` takes |
| `registerClientUse(name, fn)` | Handle an item's use on the client. `fn(name, piece)`, `piece` is the one that is used when the item has a number of uses. Return true from `fn` to stop the core's use |
| `close()`, `isOpen()` | Close the UI, check if it is open |
| `block(state)` | Stop the inventory and hotbar from opening (true) or allow them again (false). Every resource lifts only its own |
| `rowKey(state)` | `false` turns off only the key that shows and changes the shortcut row, until the same resource says `true` or stops |
| `setImage(itemName, src)` | Change one item's picture at runtime |

Server:

| Export | Use |
| --- | --- |
| `searchPlayer(searcherId, targetId, asAdmin)` | Start a search from your own script (handcuff menus, interaction menus) |
| `endSearch(searcherId)` | End a search |
| `isSearched(targetId)` | Is someone searching this player right now |
| `isRobbing(playerId)` | Is this player robbing somebody, a robbery that has not begun yet included |
| `isHandsUp(playerId)`, `setHandsUp(playerId, up)` | Whether their hands are up, and to put them up or down. They stay up while somebody robs the player |
| `forbidRob(playerId, on)` | Nobody can rob this player and no job can search them until the same resource says `false`, for example during an event. Staff still can |
| `isLocked(playerId)` | True while the player has their hands up, is in handcuffs or is being searched by police or robbed, a pending robbery included. An admin inspecting the player does not lock them. Reads the server's own tables, never state bags. A second value carries the notice text. Vaults and trunks refuse every move from a locked player; if the call itself fails they let the move through |

### Containers

The inventory only shows container items. Your resource keeps them and decides what happens on a move:

```lua
exports.raven_inventory:openContainer({
    id = "trunk:" .. plate,
    items = exports.raven_inventory:buildList({ inventory = trunkItems }),
    title = plate,
    label = "TRUNK",
    icon = "mdi:car-back",
})

AddEventHandler("raven_inventory:containerAction", function(id, act, kind, name, amount)
    -- act is "put" or "take", kind is "items", "accounts" or "weapon"
    TriggerServerEvent("my_trunk:move", id, act, kind, name, amount)
end)

AddEventHandler("raven_inventory:containerClosed", function(id) end)
```

Check every move again on your server: the player, the container, the distance and the amounts. Then call `refreshContainer` with the new list.

More fields of `openContainer`, all optional:

| Field | What it does |
| --- | --- |
| `slots` | The slot limit, shown next to the weight. `0` or nothing is no limit |
| `unit` | The unit behind the capacity in the title, for example `kg` |
| `part` | `true`: a move may be a part of a stack. The sixth value of `containerAction` then has `part = true` |
| `all` | `true`: shows the buttons that move everything, which send `containerAll` |
| `slot` | `2` puts it next to the one you have open, `1` takes the place of the first |
| `info` | Name, owner, rights, levels and pages of the container |

`info` turns on the pages and buttons it has something for:

```lua
info = {
    name = "Garage crew", owner = "Malee", mine = false,
    rights = { put = true, take = true, craft = false, history = true, manage = false },
    crafting = true,                              -- false leaves crafting out of the filters of the history
    list = true,                                  -- a button back to the list, sends "list"
    two = true,                                   -- a button for a second one, sends "list"
    share = { offer = 15, most = 15, range = 5.0 }, -- people. offer is a sum of 1 put, 2 take, 4 history, 8 manage, 16 craft
    rename = { least = 2, most = 24 },
    leave = true, delete = false,
    level = 1, start = { capacity = 1000, slots = 40 },
    levels = { { capacity = 2000, slots = 60, price = { { kind = "accounts", name = "money", count = 200000 } } } },
}
```

What the player does there comes back as `raven_inventory:containerPanel(id, act, data)`:

| `act` | `data` |
| --- | --- |
| `pick`, `create` | `{ index, slot }`, `{ key, name, slot }` from the list |
| `list`, `close`, `people`, `leave`, `delete` | nothing |
| `share`, `rights`, `remove` | `{ target }`, `{ member, right, on }` with one right at a time, `{ member }` |
| `rename`, `upgrade` | `{ name }`, `{ level }`, the level it has now |
| `history` | `{ before, person, act }`, `act` is 1 put, 2 take, 3 used for crafting, 4 given back |

[`client/screen.lua` of raven_vault](../raven_vault/client/screen.lua) uses all of it.

### Shared libraries

The storage library (server storages with batched saving and move checks) and the points library (markers, blips, props and one key binding) are in [raven_lib](../../[core]/raven_lib/README.md). Load them from `@raven_lib/...` as its README shows.

### Events

| Event | Side | When |
| --- | --- | --- |
| `raven_inventory:containerAction` | client | A player moved something into or out of your container. The sixth value is `{ part, to }`; with `act` `"pass"` it goes into the container `to` |
| `raven_inventory:containerAll` | client | A player moves everything: `id, act, list, to`, with `list` as `{ { kind, name, count }, ... }`, 200 at most |
| `raven_inventory:containerPanel` | client | A player used the list or a page of your container |
| `raven_inventory:containerClosed` | client | Your container was closed |
| `searched` state bag on the player | both | `Player(id).state.searched` is true while someone searches or robs them |
| `handsUp` state bag on the player | both | `Player(id).state.handsUp` is true while their hands are up. Only the server sets it |

## Search security

The server decides everything in a search. The client only sends what to move.

- A search needs an allowed job and grade, the target within `Config.Search.distance` in the same routing bucket, and the `CanSearch` hook to agree
- One searcher per target. A player being searched cannot search
- Every move checks the session, the distance, the job's lists, the amount (whole number, 1 to 2,147,483,647) and what the player really has
- Hidden accounts can never be moved
- Cash that is put on somebody asks the [money guards](../../[core]/raven_core/docs/configuration.md#money-guards) of raven_core 3.10.0 first. `Config.Hooks.WillSearchMove` does that, change it there
- A search ends when the searcher walks away, dies, closes the UI, loses the job or grade, goes off duty (or loses admin, for `/inv`) or either player leaves
- Moves are rate limited and sent to the core's Discord log as `Inventory` (the default webhook unless you set one for that name)
- A robbery checks on the server, at the start and again when the bar ends: robbing is on, the robber's job, the weapon in the robber's hands, both players on foot, the robber outside every safe zone, the distance, the target dead, hands up or in handcuffs (`CanBeRobbed`), nobody else searching them, and `CanRob`. A bar that ends early is refused
- A robber can only take, never put, unless `Config.Rob.put` is true. Bound items stay with their owner. The session ends after `Config.Rob.maxTime` seconds or as soon as any start rule fails: the robber dies, walks away, puts the weapon away, gets in a vehicle, enters a safe zone or loses an allowed job, the target is no longer dead, hands up or in handcuffs, or `CanRob` says no
- When a robbery ends for any reason, or a progress bar is cancelled, the target's hands go down unless they are dead, and nobody can rob them for `Config.Rob.cooldown` seconds
- A player with hands up, in handcuffs or being searched by police or robbed cannot rob, start a police search, move items in a search, or move items in a vault or trunk. An admin inspection does not lock the player being inspected, and a locked admin can still open and use an admin search
- `IsDead`, `CanBeRobbed` and `CanRob` run inside a protected call. An error is printed and counts as false, so a robbery is refused or ends instead of hanging. The server's one second check handles each session on its own, so one failure cannot stop the others

## Building the UI

Only needed when you change files in `web/`.

```
cd web
npm install
npm run build
```

`npm run build` writes to `html/`. `npm run dev` opens the UI in a browser with sample items; add `?search`, `?trunk`, `?vaults` or `?vaults=mine,family` to the address to see the other views.

## Credits

See [CREDITS.md](CREDITS.md).

## License

GPL-3.0, the same as the core. See the repository's [LICENSE](../../LICENSE).
