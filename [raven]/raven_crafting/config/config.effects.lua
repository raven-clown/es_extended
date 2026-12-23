--@ What a player does while crafting, by name. Use the name in a recipe or a table: act = "bench"
--@ anim      { dict = "...", clip = "...", flag = 1 }
--@ scenario  "PROP_HUMAN_BBQ", instead of an animation
--@ prop      { model = "prop_tool_hammer", bone = 57005, pos = vector3(...), rot = vector3(...) }
--@ freeze    true holds the player in place
Config.Acts = {
    bench = {
        anim = { dict = "mini@repair", clip = "fixing_a_ped", flag = 1 },
        freeze = true,
    },
    hammer = {
        anim = { dict = "amb@world_human_hammering@male@base", clip = "base", flag = 1 },
        prop = { model = "prop_tool_hammer", bone = 57005, pos = vector3(0.1, 0.05, 0.0), rot = vector3(80.0, 180.0, 180.0) },
        freeze = true,
    },
    cook = {
        scenario = "PROP_HUMAN_BBQ",
        freeze = true,
    },
}

--@ What is seen and heard, by name. Use the name in a recipe or a table:
--@   effects = { start = "work", success = "shine", failed = "smoke" }
--@ Moments: start (every craft), success, guaranteed (success when missing), failed, protected (failed when missing), stop
--@ particles  one or a list of { dict, name, duration, bone, offset, rotation, color = { r, g, b }, scale }
--@            duration in ms lets it run that long. Leave it out for one that ends by itself, like an explosion of sparks
--@            bone 0 is the middle of the player, 31086 the head, 57005 the right hand
--@ sound      a name in config.sounds.lua of raven_notify, a file like "nui://my_sounds/anvil.ogg", or a game sound { name, set }
--@ volume     0.0 to 1.0, only for files
--@ distance   how far the sound is heard, in metres
--@ nearby     false shows it only to the player who crafts
Config.Effects = {
    shine = {
        particles = {
            dict = "core", name = "ent_dst_elec_fire_sp", bone = 0,
            offset = vector3(0.0, 0.6, 0.1), scale = 0.8,
        },
        sound = "success",
        distance = 6.0,
    },
    smoke = {
        particles = {
            dict = "core", name = "exp_grd_bzgas_smoke", duration = 1500, bone = 0,
            offset = vector3(0.0, 0.6, 0.0), scale = 0.15,
        },
        sound = "error",
        distance = 6.0,
    },
    --@ Only the player hears it
    click = {
        sound = "click",
        nearby = false,
    },
}
