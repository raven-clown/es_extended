--@ Category of each weapon, anything not listed is "combat"
Config.WeaponCategory = {}

--@ Weapons that show no ammo count
Config.NoAmmoWeapons = {
    WEAPON_DAGGER = true,
    WEAPON_KNUCKLE = true,
}

--@ Which buttons weapons get in the UI, same format as Config.ItemActions
Config.WeaponActions = {
    shortcut = { type = "blacklist", list = { "GADGET_PARACHUTE" } },
    use = { type = "blacklist", list = { "GADGET_PARACHUTE" } },
    drop = { type = "whitelist", list = {} },
    give = { type = "whitelist", list = {} },
}

--@ Draw and holster animations when a weapon is used from the inventory or hotbar
Config.WeaponAnimation = {
    enabled = true,
    default = {
        draw_dict = "reaction@intimidation@1h",
        draw_clip = "intro",
        holster_dict = "reaction@intimidation@1h",
        holster_clip = "outro",
        draw_ms = 2700,
        holster_ms = 2100,
        flag = 48,
        vehicle = false,
    },
    weapons = {
        WEAPON_DOUBLEACTION = {
            holster_dict = "anim@weapons@pistol@doubleaction_holster",
            holster_clip = "holster",
            holster_ms = 1800,
            holster_wait = 500,
        },
    },
}
