--@ Component based weapon skins (swapped on the same weapon, no objects attached to hands)
--@ The game syncs components to other players itself, so there is no skin broadcast event
--@
--@ One skin
--@   label      display name
--@   rarity     rarity tier (a name in Rarities)
--@   component  main component of the skin (CWeaponComponentVariantModelInfo in components/*.meta)
--@   parts      components that come with the skin, for example magazines, suppressors
--@   tint       tint number forced for this skin
--@   effect     effect name from Effects, attached to the component (or the first part) of the same entry, so other players see it too
--@              entries with an effect need their own component or parts. An empty component (no Model) works as a level marker
--@   variants   colour variants { [name] = { label, component, parts, tint, effect, locked } }
--@              locked = true must be unlocked with xPlayer.unlockWeaponSkinVariant first
--@   defaultVariant starting variant
--@   levels     look per skin level { [2] = { component, parts, tint, effect, variants }, [3] = ... }
--@              level 1 is the base. Levels not set use the closest lower level
--@   maxLevel   highest level (left out = the highest level set in levels)
--@
--@ Look resolution order: levels[lv].variants[colour] > levels[lv] > variants[colour] > the skin itself
--@
--@ upgrades are weapon upgrade tracks (independent of skins), one weapon may have several tracks
--@   [track] = { label, levels = { [1] = { component, parts, effect }, [2] = ... } }
--@   For upgrades that add damage, set DamageModifier on that component in the meta file, the game applies it on every machine
Config.WeaponSkins = {
    Enabled = true,

    --@ Equip a skin automatically when it is the first skin for that weapon. Default | true @boolean
    AutoEquipFirst = true,
    --@ A duplicate skin from addWeaponSkin adds a level instead. Default | true @boolean
    DuplicateAddsLevel = true,

    --@ Command names, false disables a command
    Commands = {
        use = { "weaponskin", "wskin" }, --@ /weaponskin [skin|default] [variant] players apply to the weapon in hand
        give = "giveweaponskin", --@ /giveweaponskin id weapon skin [level]
        remove = "removeweaponskin", --@ /removeweaponskin id weapon skin
        level = "setweaponskinlevel", --@ /setweaponskinlevel id weapon skin level
        variant = "unlockweaponskinvariant", --@ /unlockweaponskinvariant id weapon skin variant
        upgrade = "setweaponupgrade", --@ /setweaponupgrade id weapon track level
        roll = "rollweaponskin", --@ /rollweaponskin id pool
    },

    --@ Illegal skin detection (cheaters setting components on the client)
    Verify = {
        Enabled = true,
        --@ Nearby clients check other players' components against the server signature every this many ms. Default | 2000 @number
        Interval = 2000,
        --@ Consecutive mismatches before reporting, covers the moment a skin is changing. Default | 2 @number
        Strikes = 2,
        --@ Different witnesses needed within Window seconds before it counts. Default | 2 @number
        Witnesses = 2,
        Window = 60,
        --@ Different players one witness may report in 10 minutes, beyond that reports are ignored and the witness is flagged 'weaponskinReport'. Default | 5 @number
        MaxTargets = 5,
        --@ Longest distance between witness and target, meters. Default | 80.0 @number
        MaxDistance = 80.0,
        --@ What to do when confirmed. The server first resyncs the target and needs a second round of witnesses. 'log' | 'strip' (remove the components) | 'kick'. Default | 'log' @string
        Action = 'log',
    },

    --@ Weapon effect rendering
    Render = {
        Interval = 500, --@ Nearby player scan, ms
        Distance = 25.0, --@ Range at which other players' effects are visible, meters
        MaxPlayers = 12, --@ Most players with effects drawn at once
    },

    Rarities = {
        common = { label = "Common", color = { 170, 170, 170 }, order = 1 },
        rare = { label = "Rare", color = { 70, 140, 255 }, order = 2 },
        epic = { label = "Epic", color = { 170, 80, 255 }, order = 3 },
        legendary = { label = "Legendary", color = { 255, 180, 40 }, order = 4 },
        mythic = { label = "Mythic", color = { 255, 70, 90 }, order = 5 },
    },

    --@ Particle effects attached to the weapon
    --@ dict/name = ptfx names, offset/rot = position relative to the weapon, scale, color = { r, g, b }, alpha = 0.0-1.0
    Effects = {
        spark_blue = { dict = "core", name = "ent_amb_elec_crackle_sp", offset = vector3(0.0, 0.0, 0.0), rot = vector3(0.0, 0.0, 0.0), scale = 0.4, color = { 80, 160, 255 } },
        ember_gold = { dict = "core", name = "ent_amb_torch_fire", offset = vector3(0.0, 0.0, 0.0), rot = vector3(0.0, 0.0, 0.0), scale = 0.2, color = { 255, 200, 60 }, alpha = 0.8 },
    },

    --@ Unlock items
    --@   mode = 'consume' use the item, one is removed, the reward is permanent (if nothing new is gained, the item is not taken)
    --@   mode = 'hold'    just carrying the item allows the skin, the skin is removed as soon as the item is gone (skins only)
    --@   skin + weapon          grants the skin (level = starting level)
    --@   skin + variant         unlocks a variant of that skin (the skin must be owned)
    --@   skin + addLevel        adds skin levels (the skin must be owned)
    --@   upgrade + addLevel     adds levels to a weapon upgrade track
    --@   roll                   rolls from a gacha pool
    Items = {
        -- skin_knuckle_king = { mode = 'consume', weapon = "WEAPON_KNUCKLE", skin = "king" },
        -- card_knuckle_diamond = { mode = 'hold', weapon = "WEAPON_KNUCKLE", skin = "diamond" },
        -- paint_crybaby_pink = { mode = 'consume', weapon = "WEAPON_DAGGER", skin = "crybaby", variant = "pink" },
        -- stone_emerald = { mode = 'consume', weapon = "WEAPON_DAGGER", skin = "emerald", addLevel = 1 },
        -- core_knuckle_power = { mode = 'consume', weapon = "WEAPON_KNUCKLE", upgrade = "power", addLevel = 1 },
        -- ticket_weaponskin = { mode = 'consume', roll = "standard" },
    },

    --@ Gacha pools, used by xPlayer.rollWeaponSkin(pool) or the roll command
    --@ rates = weight per rarity, weapons = limit the pool to these weapons (left out = every weapon), duplicates add levels per DuplicateAddsLevel
    Pools = {
        standard = {
            rates = { common = 70, rare = 22, epic = 6, legendary = 1.8, mythic = 0.2 },
        },
    },

    Weapons = {
        ["WEAPON_KNUCKLE"] = {
            skins = {
                pimp = { label = "The Pimp", rarity = "common", component = `COMPONENT_KNUCKLE_VARMOD_PIMP` },
                ballas = { label = "The Ballas", rarity = "common", component = `COMPONENT_KNUCKLE_VARMOD_BALLAS` },
                dollar = { label = "The Hustler", rarity = "rare", component = `COMPONENT_KNUCKLE_VARMOD_DOLLAR` },
                diamond = { label = "The Rock", rarity = "epic", component = `COMPONENT_KNUCKLE_VARMOD_DIAMOND` },
                hate = { label = "The Hater", rarity = "rare", component = `COMPONENT_KNUCKLE_VARMOD_HATE` },
                love = { label = "The Lover", rarity = "rare", component = `COMPONENT_KNUCKLE_VARMOD_LOVE` },
                player = { label = "The Player", rarity = "epic", component = `COMPONENT_KNUCKLE_VARMOD_PLAYER` },
                king = { label = "The King", rarity = "legendary", component = `COMPONENT_KNUCKLE_VARMOD_KING` },
                vagos = { label = "The Vagos", rarity = "common", component = `COMPONENT_KNUCKLE_VARMOD_VAGOS` },
            },

            --@ Example upgrade tracks, using components from an add-on weapon pack (knuckle.meta)
            -- upgrades = {
            --     power = {
            --         label = "Power",
            --         levels = {
            --             [1] = { component = `COMPONENT_KNUCKLE_UPGRADE_1_1` },
            --             [2] = { component = `COMPONENT_KNUCKLE_UPGRADE_1_2`, effect = "spark_blue" },
            --             [3] = { component = `COMPONENT_KNUCKLE_UPGRADE_1_3`, effect = "ember_gold" },
            --         },
            --     },
            --     speed = {
            --         label = "Speed",
            --         levels = {
            --             [1] = { component = `COMPONENT_KNUCKLE_UPGRADE_2_1` },
            --             [2] = { component = `COMPONENT_KNUCKLE_UPGRADE_2_2` },
            --             [3] = { component = `COMPONENT_KNUCKLE_UPGRADE_2_3` },
            --         },
            --     },
            -- },
        },

        --@ Example skin with variants and a look per level (enable once the add-on components are streamed)
        -- ["WEAPON_DAGGER"] = {
        --     skins = {
        --         crybaby = {
        --             label = "Crybaby",
        --             rarity = "epic",
        --             defaultVariant = "blue",
        --             variants = {
        --                 blue = { label = "Blue", component = `COMPONENT_DAGGER_SKIN_CRYBABY_BLUE` },
        --                 green = { label = "Green", component = `COMPONENT_DAGGER_SKIN_CRYBABY_GREEN`, locked = true },
        --                 pink = { label = "Pink", component = `COMPONENT_DAGGER_SKIN_CRYBABY_PINK`, locked = true },
        --             },
        --         },
        --         emerald = {
        --             label = "Emerald",
        --             rarity = "legendary",
        --             component = `COMPONENT_DAGGER_SKIN_EMERALD`,
        --             maxLevel = 3,
        --             levels = {
        --                 [2] = { parts = { `COMPONENT_DAGGER_SKIN_EMERALD_LV2` }, effect = "spark_blue" },
        --                 [3] = { parts = { `COMPONENT_DAGGER_SKIN_EMERALD_LV3` }, effect = "ember_gold" },
        --             },
        --         },
        --     },
        -- },
        --
        --@ Example skin with extra parts
        -- ["WEAPON_REVOLVER"] = {
        --     skins = {
        --         emerald = {
        --             label = "Emerald",
        --             rarity = "legendary",
        --             component = `COMPONENT_REVOLVER_SKIN_EMERALD`,
        --             parts = { `COMPONENT_REVOLVER_SKIN_EMERALD_CLIP`, `COMPONENT_REVOLVER_SKIN_EMERALD_SUPP` },
        --         },
        --     },
        -- },
    },
}
