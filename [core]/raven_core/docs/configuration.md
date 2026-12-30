<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Configuration</h1>
<p align="center"><a href="installation.md">Installation</a> | <b>Configuration</b> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

Every file in `config/` is commented. This page maps the files and points out the settings most servers change. Comments starting with `--@` describe a setting and its default.

Files in `config/server/` are server scripts only. Clients never download them, so thresholds and webhook names stay private.

## Files

| File | Side | Contents |
| --- | --- | --- |
| `general.lua` | shared | Debug, locale, identifier type, save interval, multicharacter, what a new character may be (`NewCharacter`), Discord rich presence |
| `player.lua` | shared | Money accounts, starting money, non-transferable accounts, default spawns, max weight, admin groups |
| `game.lua` | shared | Game toggles (regen, drops, dispatch, PVP, HUD components, densities) |
| `inventory.lua` | shared | Custom inventory switch, give distance, ammo limits, inventory sync timing (`InventorySyncInterval`, `InventorySyncPerTick`), item catalog download spread after `/refreshitems` (`CatalogRefreshSpread`), client event rate limits |
| `compat.lua` | shared | Switches for scripts written for older ESX based cores: bank methods, `nc:setPlayerName` / `nc:setPlayerGroup`, old `esx_skin:save`, ammo owned by the inventory, per item net events, client `esx:onAddInventoryItem`, where notifications go. See [Compatibility switches](api.md#compatibility-switches) |
| `itemlimits.lua` | shared | Per item limits that replace `items.limit`, see [Item limits](api.md#item-limits) |
| `itemuses.lua` | shared | Items with a number of uses: how many, pictures, refill, repair, upgrades. See [Items with a number of uses](item-uses.md) |
| `weapons.lua` | shared | Weapons the core knows |
| `weaponskins.lua` | shared | Weapon skins, see [Weapon skins](weapon-skins.md) |
| `skin.lua` | shared | Character skin and outfits, see [Skin and outfits](skin-and-outfits.md) |
| `dimensions.lua` | shared | Dimensions, portals, spawn points and overflow, see [Dimensions and spawn](dimensions-and-spawn.md) |
| `status.lua` | shared | Max health, statuses and consumable items, see [Status, paycheck, duty and ranks](status-paycheck-duty-ranks.md) |
| `functions.lua` | shared | Turn individual `ESX.*` and `xPlayer.*` functions on or off |
| `commands.lua` | shared | Disable core commands or change who may use them |
| `console.lua` | server | What the core and the raven resources print in the server console, see [Console output](console.md) |
| `server/anticheat.lua` | server | Anti-cheat, see [Anti-cheat](anticheat.md) |
| `server/database.lua` | server | Auto migrations and QuickSave, see [Saving and data safety](saving-and-data-safety.md) |
| `server/duty.lua` | server | Duty system |
| `server/inventory.lua` | server | Item guards, resources that can block use, give and drop |
| `server/logs.lua` | server | Discord logs, batching, admin command logging |
| `server/paycheck.lua` | server | Paychecks |
| `server/ranks.lua` | server | Special ranks |

## Settings most servers change

### Identity and saving

```lua
Config.Identifier = 'steam'   -- 'steam' | 'license' | 'license2' | 'discord' | 'fivem'
Config.SaveInterval = 10      -- minutes between full saves
```

Changing `Config.Identifier` on a live server makes every player look new, because characters are bound to that identifier.

`Config.SaveInterval` only controls the full save of position, status and playtime. Money, items, weapons, job and group are saved within seconds by QuickSave:

```lua
Config.Database.QuickSave = {
    Enabled = true,
    Delay = 5,            -- seconds, changes inside this window become one write
    MaxPerSecond = 400,   -- queue limit so the oxmysql pool never fills
}
```

### Money accounts

```lua
Config.Accounts = {
    { name = 'bank', label = TranslateCap("account_bank"), negative = true },
    { name = 'money', label = TranslateCap("account_money"), negative = true },
}
```

`negative = true` lets `removeAccountMoney` and `setAccountMoney` take a balance below zero, for fines and debt. Giving or dropping money between players always requires enough balance, whatever this setting says. Add `round = false` to allow decimals.

### Rate limits for client events

```lua
Config.RateLimits = {
    give = { burst = 3, refill = 333 },
    remove = { burst = 3, refill = 333 },
    use = { burst = 10, refill = 100 },
    ammo = { burst = 10, refill = 100 },
    weaponskin = { burst = 2, refill = 1000 },
}
```

A token bucket per player and event. `burst` events may arrive in a row, then one more is allowed every `refill` ms. The `use` default allows about 10 item uses per second, enough for fights where players use 3 to 4 items every half second. Set an entry to `false` to remove the limit.

### Item guards

```lua
Config.ItemGuards = {
    { resource = 'raven_inventory', export = 'isLocked' },
}
```

Before `esx:useItem`, `esx:giveInventoryItem` (checked for the giver) and `esx:removeInventoryItem` do anything, the core calls `exports[resource][export](playerId)` on every listed resource that is started. If one returns `true`, the action is refused with the `inventory_locked` notice. This covers items, money, weapons and ammo. A stopped resource is skipped and a guard that throws an error never blocks. With raven_inventory, players with their hands up or being searched or robbed cannot use, hand over or drop anything. Set it to `{}` to turn guards off. Other resources ask the same guards through the `isItemGuarded` export.

### Money guards

```lua
Config.MoneyGuards = {}
```

Before a player gives or drops money with `esx:giveInventoryItem` or `esx:removeInventoryItem`, every listed resource that is started is asked: `exports[resource][export](playerId, account, amount, target)`. `target` is `nil` when the money is dropped. `true` refuses, and a text as the second answer is shown to the player instead of the `money_guarded` notice. The list looks like `{ { resource = "my_script", export = "keepsMoney" } }`.

A resource can also ask for it itself when it starts, then it needs no line in the list:

```lua
exports("keepsMoney", function(playerId, account, amount, target)
    if account == "money" and amount > 5000 then
        return true, "Not more than $5,000 at once"
    end
    return false
end)
exports.raven_core:setMoneyGuard("keepsMoney")
```

Nobody is asked and nothing changes until somebody asks for it. A resource in the list that also asks for it itself is asked once. A stopped resource is skipped and a guard that throws an error never blocks.

Answer without waiting: while a guard waits the player can move no other money, and afterwards the core looks again at who is here and how much they have. Without an answer after 10 seconds the money stays where it is. A guard that did not answer three times in a row is broken: the console names it, and it is left out for a minute or until it calls `setMoneyGuard` again. A restart of the core forgets what was asked for with `setMoneyGuard`, so call it again when `raven_core` starts.

`Config.MoneyGuards = false` asks nobody at all. With `Config.CustomInventory` the core has no giving and dropping of its own, then only `isMoneyGuarded` asks. Resources that move cash on their own ask the same guards through the `isMoneyGuarded` export.

### Function toggles

`config/functions.lua` lists every `ESX.*` server function and every `xPlayer.*` function. Setting one to `false` stops it from loading. Functions marked `required` are used by the core itself and must stay on.

### Commands

```lua
Config.Commands = {
    ["tpm"] = { group = { "admin", "mod" } },
    ["playtime"] = false,
}
```

Works for core commands and for commands other resources register through `ESX.RegisterCommand`.

## Language

The core ships `locales/en.lua`. Copy it to a file with the name of your language, translate the values and set `Config.Locale = 'th'`.
