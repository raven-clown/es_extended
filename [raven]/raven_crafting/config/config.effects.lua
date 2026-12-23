--@ What a player does while crafting, by name. Use the name in a recipe or a table: act = "bench"
--@ anim      { dict = "...", clip = "...", flag = 1 }
--@ scenario  "PROP_HUMAN_BBQ", instead of an animation
--@ prop      { model = "prop_tool_hammer", bone = 57005, pos = vector3(...), rot = vector3(...) }
--@ freeze    true holds the player in place
--@ face      false does not turn the player to the prop or ped of the table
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
    weld = {
        scenario = "WORLD_HUMAN_WELDING",
        freeze = true,
    },
    check = {
        scenario = "WORLD_HUMAN_CLIPBOARD",
        freeze = true,
    },
}

--@ What is seen and heard, by name. Use the name in a table, a recipe or a method, so every table can have its own:
--@   effects = { work = "hammering", success = "shine", failed = { "smoke", "facepalm" } }
--@ A list plays all of them. A recipe without its own uses the ones of its table, moment by moment.
--@
--@ MOMENTS
--@ start       every craft
--@ work        goes on from the start of a craft until it is over
--@ success, failed, guaranteed (success when missing), protected (failed when missing)
--@ stop        the player stopped or walked away
--@
--@ FIELDS
--@ particles   one or a list of { dict, name, duration, loop, at, bone, offset, rotation, color = { r, g, b }, scale }
--@             duration in ms lets it run that long, loop = true as long as the work goes on. Leave both out for one that ends by
--@             itself, like an explosion of sparks. bone 0 is the middle of the player, 31086 the head, 57005 the right hand.
--@             at = "table" puts it on the prop or ped of the table instead of the player
--@ object      the prop of the table moves. A model with an animation of its own plays it: { dict = "...", clip = "..." }, stay = true
--@             leaves it in the last picture. Every other model can { move = "shake" }, "press" (down and up), "lift" (up and
--@             down), "spin" or "sway". size is metres (degrees for sway), speed the ms of one move
--@ ped         the ped of the table does { dict, clip, flag } or { scenario = "..." }, then goes back to its own animation
--@ anim        a gesture of the player who crafts: { dict, clip, duration }, on top of act
--@ light       { color = { r, g, b }, range = 3.0, strength = 4.0, flicker = true, at = "table", offset }
--@ sound       a name in config.sounds.lua of raven_notify, a file like "nui://my_sounds/anvil.ogg", or a game sound { name, set }.
--@             A list plays one of them, another one each time
--@ loop        true repeats the sound as long as the work goes on
--@ volume      0.0 to 1.0, only for files
--@ distance    how far the sound is heard, in metres
--@ camera      0.05 to 0.3 shakes the camera of the player who crafts
--@ duration    in ms, for object, ped and light. Without it they last as long as the work, or a moment
--@ every       ms, in work: does it again and again, like the blows of a hammer
--@ delay       ms to wait first
--@ nearby      false shows it only to the player who crafts
Config.Effects = {
    --@ While somebody works
    hammering = {
        every = 1000,
        delay = 400,
        particles = { dict = "core", name = "ent_brk_metal_frag", at = "table", offset = vector3(0.0, 0.0, 0.9), scale = 0.4 },
        object = { move = "shake", size = 0.004, speed = 90, duration = 180 },
        sound = { "click", "select" },
        distance = 8.0,
    },
    sparks = {
        every = 700,
        particles = { dict = "core", name = "ent_brk_sparking_wires", at = "table", offset = vector3(0.0, 0.0, 0.9), scale = 0.6 },
        light = { color = { 255, 170, 80 }, range = 2.5, strength = 3.0, duration = 180, at = "table", offset = vector3(0.0, 0.0, 1.0) },
    },
    pressing = {
        object = { move = "press", size = 0.04, speed = 900 },
    },
    rattle = {
        object = { move = "shake", size = 0.006, speed = 110 },
        light = { color = { 120, 190, 255 }, range = 2.0, strength = 1.5, flicker = true, at = "table", offset = vector3(0.0, 0.0, 1.0) },
    },

    --@ It worked
    shine = {
        particles = {
            dict = "core", name = "ent_dst_elec_fire_sp", bone = 0,
            offset = vector3(0.0, 0.6, 0.1), scale = 0.8,
        },
        sound = "success",
        distance = 6.0,
    },
    thumbs_up = {
        anim = { dict = "anim@mp_player_intcelebrationmale@thumbs_up", clip = "thumbs_up", duration = 1800 },
    },
    done = {
        light = { color = { 120, 220, 255 }, range = 3.0, strength = 5.0, duration = 500, at = "table", offset = vector3(0.0, 0.0, 1.0) },
        object = { move = "lift", size = 0.02, speed = 300, duration = 300 },
        sound = "beep",
        distance = 6.0,
    },

    --@ It did not
    smoke = {
        particles = {
            dict = "core", name = "exp_grd_bzgas_smoke", duration = 1500, bone = 0,
            offset = vector3(0.0, 0.6, 0.0), scale = 0.15,
        },
        sound = "error",
        distance = 6.0,
    },
    facepalm = {
        anim = { dict = "anim@mp_player_intcelebrationmale@face_palm", clip = "face_palm", duration = 2200 },
    },
    broken = {
        particles = { dict = "core", name = "ent_brk_metal_frag", at = "table", offset = vector3(0.0, 0.0, 0.9), scale = 0.9 },
        light = { color = { 255, 80, 50 }, range = 3.0, strength = 6.0, duration = 350, at = "table", offset = vector3(0.0, 0.0, 1.0) },
        object = { move = "shake", size = 0.015, speed = 70, duration = 350 },
        sound = "error",
        distance = 8.0,
        camera = 0.08,
    },
    --@ Only the player hears it
    click = {
        sound = "click",
        nearby = false,
    },
}
