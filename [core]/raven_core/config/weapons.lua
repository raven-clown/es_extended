--@ Weapons the core knows. Skins and upgrades live in config/weaponskins.lua
--@ components = regular attachments (magazines, flashlights, suppressors) { name, label, hash }
--@ ammo = { label, hash } for weapons that use ammo, throwable = true for throwables, tints = list of tints
--@ Saved weapons missing from this list stay in the database but are not given to players. List every weapon your server uses
Config.Weapons = {
    -- Melee
    { name = "WEAPON_DAGGER", label = TranslateCap("weapon_dagger"), components = {} },
    { name = "WEAPON_BAT", label = TranslateCap("weapon_bat"), components = {} },
    { name = "WEAPON_BATTLEAXE", label = TranslateCap("weapon_battleaxe"), components = {} },
    { name = "WEAPON_KNUCKLE", label = TranslateCap("weapon_knuckle"), components = {} },
}
