<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Skin and outfits</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <b>Skin</b> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <a href="weapon-skins.md">Weapon skins</a> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

Configured in `config/skin.lua`. Replaces `esx_skin` and `skinchanger`. Turn those two resources off when `Config.Skin.Enabled = true`.

The data format is the old skinchanger key set (`tshirt_1`, `torso_1`, `mask_1` and so on), so skins already in `users.skin` keep working.

## Ownership

The server owns every player's skin. A client can only save a skin while the server has opened an edit session for that player. This stops menus from saving models, faces or clothes the player never had access to.

Sessions open in three ways:

1. New characters get one automatically (`Edit.NewCharacter`). With `Edit.NewCharacterMenu = true` the built-in editor opens right away. Set it to `false` when an identity or multicharacter resource opens its own menu.
2. A server resource opens one, for example a clothing shop:

   ```lua
   exports.raven_core:openSkinSession(playerId, { keys = 'clothes' })
   ```

   `keys` is `'all'`, `'clothes'`, `'face'` or a list of skin keys. Only those keys are accepted from the client.
3. A client standing inside one of `Edit.Zones` asks for one. Meant for old shops written purely on the client.

Sessions expire after `Edit.Time` seconds.

Some inventories put accessories on and off by sending `esx_skin:save` from the client with no session. Those saves are refused, and flagged `skinSubmit` unless a session closed in the last minute. With `Config.Compat.LegacySkinSave = true` in `config/compat.lua` the core saves the clothes and accessories keys from such an `esx_skin:save` instead, drops face, hair, sex and model without a word, and never flags it. See [Compatibility switches](api.md#compatibility-switches).

### Shops and editors of your own

A resource that checks and charges on its own server side opens the session with `submit = false`. The client can still preview the keys, but nothing it sends is saved, and the built-in editor does not open for such a session. When the player pays, the resource writes the skin itself:

```lua
exports.raven_core:openSkinSession(playerId, { keys = 'clothes', submit = false })

-- after the checks and the payment
exports.raven_core:updatePlayerSkin(playerId, { torso_1 = 55, torso_2 = 0 }, false)
exports.raven_core:savePlayerSkin(playerId, function(saved) end)
exports.raven_core:closeSkinSession(playerId)
```

`savePlayerSkin` answers `false` when the database did not take it.

A resource with a character creator of its own cancels `esx:skin:newCharacter`, so the built-in editor stays closed:

```lua
AddEventHandler('esx:skin:newCharacter', function(playerId)
    CancelEvent()
    -- open your own
end)
```

The event only comes while `Edit.NewCharacter` is on. [raven_skin](../../../[raven]/raven_skin/README.md) works this way: shops, a wardrobe, a character creator and locks on clothes. While it does not run, the built-in editor opens as before.

When a shop with prices or locks runs, look at the other ways into the wardrobe as well: `ClientOutfits`, `Edit.Zones` and `LegacySkinSave` in `config/compat.lua` are there for old scripts and know nothing of its prices. Set them to `'deny'`, an empty list and `false` when no old script needs them.

## Outfits

Ready-made outfits are worn on top of the skin without changing it. Taking one off restores the clothes underneath.

```lua
Outfits = {
    police_patrol = {
        layer = 'uniform',
        item = 'uniform_police',
        require = { jobs = { police = 0 }, duty = true },
        male = { torso_1 = 55, pants_1 = 25, shoes_1 = 25 },
        female = { torso_1 = 48, pants_1 = 34, shoes_1 = 27 },
    },
}
```

- With `item` set, using the item wears the outfit and using it again takes it off.
- `require` uses the shared condition format: `jobs`, `duty`, `groups`, `ranks`, `items`, `meta`, and `any` for alternatives.
- With `strict = true` (the default) the outfit comes off as soon as a condition fails, for example when the player goes off duty.
- Outfits on the same `layer` replace each other.

From other resources: `xPlayer.wearOutfit(name)`, `xPlayer.takeOffOutfit(name)`, `xPlayer.setOutfit(name, data)` for one-off clothes.

`ClientOutfits = 'clothes'` accepts temporary clothes sent by old client scripts (for example `skinchanger:loadClothes`) but never face, hair, sex or model. `'deny'` refuses them entirely.

## Disguise checks

A cheater can change their clothes locally to impersonate another player. With `Verify.Enabled`, nearby clients compare what they actually see with what the server announced and report mismatches.

- A report needs `Strikes` mismatches in a row on the witness side.
- The server needs `Witnesses` different players within `Window` seconds.
- The first confirmed round only resends the correct outfit to the target. A `skin` flag is raised only if witnesses report again after that.
- One witness can report at most `MaxTargets` different players in 10 minutes. More than that flags the witness with `skinReport`, so a cheater cannot frame others by sending false reports.

Hair (2) and bags or parachutes (5) are not checked by default because the game changes them on its own.
