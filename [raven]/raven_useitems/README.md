# raven_useitems

Usable items that feel instant but are decided by the server. It replaces the old `raven_useitems`.

## How a use works

1. The player uses an item. The client checks what it can (in a vehicle, a target in front, in the water) and starts the animation and progress bar at once.
2. At the same moment it tells the server. The server checks that the player really holds the item, is alive, is not too fast, has the job (`require`), stands in the area (`area`), and that the target exists, is close enough and fits (an empty driver seat, a player who is down). It notes the time.
3. When the time is up the client says so. The server checks that the use time really passed, checks everything again (still holding the item, still near the target, has not walked off), then takes the item and applies the effect.
4. If the server refuses at any point, the client stops the animation and shows why.

The 50 to 100 ms round trip hides inside the animation, so the player feels no delay. An item with `duration = 0` is checked and used in one round trip.

Pressing X, dying or the server saying no cancels a use, and the item is kept. If an effect fails after the item was taken, the item is given back.

## Changes from the old version

- `raven_useitems:addInventory`, `raven_useitems:addAmmo` and `raven_useitems:removeInventory` are gone. Anyone could fire them to get items or ammo, or to delete any item. Item boxes, ammo and the item cost are now handled on the server
- The item is taken when the use finishes, not when it starts, so a cancelled repair no longer loses the kit
- Jobs, the council area, ammo caps and distances are checked on the server

## Requirements

- This core (`raven_core` 3.7.0 or newer)
- [raven_inventory](../raven_inventory/README.md) for the instant start. Other inventories work through the core's `esx:useItem`, with one more round trip before the animation
- [raven_lib](../../[core]/raven_lib/README.md) 1.1.0 or newer
- [raven_logs](../raven_logs/README.md) is optional, every use is written to the `useitems` category
- [raven_skin](../raven_skin/README.md) is optional, `card_reskin` opens its character creator. Without raven_skin the slider menu of the core opens. The card is taken when the creator opens, and comes back when it can not, also when the creator is turned off with `creation = false`

## Install

1. Replace the old `raven_useitems` folder with this one.
2. Set the `council` area in `Config.Areas` to your council zone.
3. Check the hooks in `config/functions` against your ambulance, jail, skin and oxygen resources. With [raven_ambulance](../raven_ambulance/README.md) nothing has to be changed. `Config.Hooks.IsDead` counts a player as down at `Config.DeadHealth` (0) or below, as esx_ambulancejob leaves them; a script that keeps downed players alive at low health needs its own check there, or body bags and revives find nobody.
4. Keep it in `server.cfg` after the inventory:

   ```
   ensure raven_lib
   ensure raven_inventory
   ensure raven_useitems
   ```

## Configuration

| File | What it sets |
| --- | --- |
| `config.general.lua` | Agency jobs, timing tolerance, gap between uses, cancel key, areas, arrow colour (`TargetColor`), messages (`Notify`), log category |
| `config.items.lua` | Every usable item: time, animation, blocked controls, target, distance, job, area and effect |
| `config.locale.lua` | Messages |
| `config.events.lua` | Event names of the framework |
| `functions/config.framework.server.lua` | How the player, items, money, messages and logs are reached in the framework |
| `functions/config.functions.server.lua` | Who counts as down, how to revive, what makes a character again, area check, item guard (players being robbed cannot use items), before and after a use |
| `functions/config.functions.client.lua` | Messages, client checks, client effects (unjail, ped menu, oxygen, body bag), the progress bar, before, at the start and at the end of a use |

Effects: `give`, `ammo`, `heal`, `armour`, `repair`, `revive`, `revive_near`, `reskin` and `client`. The header of `config.items.lua` lists every field.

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
| `use(name)`, `UseItems(name)` | Start using an item |
| `isBusy()`, `IsUse()`, `CheckUseItem()` | True while a use runs |
| `cancel()` | Cancel the current use |

Server:

| Export | Use |
| --- | --- |
| `isUsing(playerId)` | Name of the item being used, or nil |
| `cancel(playerId)` | Cancel a player's use, the item is kept |
