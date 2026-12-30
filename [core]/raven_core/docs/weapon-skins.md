<p align="center"><a href="../../../README.md"><img src="../../../docs/media/mark.svg" width="64" alt="raven core"></a></p>
<h1 align="center">Weapon skins</h1>
<p align="center"><a href="installation.md">Installation</a> | <a href="configuration.md">Configuration</a> | <a href="api.md">API</a> | <a href="saving-and-data-safety.md">Saving</a> | <a href="anticheat.md">Anti-cheat</a> | <a href="console.md">Console</a> | <a href="dimensions-and-spawn.md">Dimensions</a> | <a href="skin-and-outfits.md">Skin</a> | <a href="status-paycheck-duty-ranks.md">Status and pay</a> | <b>Weapon skins</b> | <a href="item-uses.md">Item uses</a> | <a href="network-and-desync.md">Network</a> | <a href="benchmarks.md">Benchmarks</a></p>

Configured in `config/weaponskins.lua`. Skins are weapon components swapped on the weapon itself. No objects are attached to hands, and the game syncs components to other players, so there is no broadcast event per skin change.

## Skins

```lua
Weapons = {
    ["WEAPON_KNUCKLE"] = {
        skins = {
            king = { label = "The King", rarity = "legendary", component = `COMPONENT_KNUCKLE_VARMOD_KING` },
        },
    },
}
```

A skin can have:

- `parts`: extra components, for example a magazine and a suppressor.
- `tint`: a forced tint.
- `effect`: a particle effect from `Effects`, attached to the component so other players see it.
- `variants`: colour variants. `locked = true` variants need `xPlayer.unlockWeaponSkinVariant` first.
- `levels`: a different look per level. Unset levels use the closest lower level.

The look is resolved in this order: `levels[level].variants[colour]`, `levels[level]`, `variants[colour]`, the skin itself.

## Upgrades

Upgrade tracks belong to the weapon, not the skin. A weapon can have several tracks, each with levels of components. For upgrades that add damage, set `DamageModifier` on the component in its meta file and the game applies it everywhere.

## Getting skins

- From code: `xPlayer.addWeaponSkin(weapon, skin, level)`, `addWeaponSkinLevel`, `setWeaponUpgrade`, `rollWeaponSkin(pool)`.
- From items in `Items`: `mode = 'consume'` uses up the item for a permanent reward, `mode = 'hold'` grants the skin only while the item is carried.
- From gacha pools in `Pools`, weighted by rarity. Duplicates add a level when `DuplicateAddsLevel = true`.

Players apply skins with `/weaponskin [skin|default] [variant]` on the weapon in hand.

## Illegal skin detection

The server publishes a signature of every player's legal components. Nearby clients compare it with what they see. A report needs `Strikes` mismatches in a row, and the server needs `Witnesses` different witnesses within `Window` seconds within `MaxDistance` meters. The first confirmed round only resends the legal components to the target. `Action` runs only if witnesses report again after that, and is `'log'`, `'strip'` (remove the components) or `'kick'`. One witness can report at most `MaxTargets` different players in 10 minutes; past that their reports are ignored and they are flagged with `weaponskinReport`. Keep `Action` on `'log'` unless you trust the witness count, since two colluding players can still report the same target.
