--@ What somebody does while they work, by name: act = "stir" in a recipe, a place or a station
--@ anim      { dict = "...", clip = "...", flag = 1 }
--@ scenario  "PROP_HUMAN_BBQ", instead of an animation
--@ prop      { model = "prop_tool_hammer", bone = 57005, pos = vector3(...), rot = vector3(...) } in the hand
--@ freeze    true holds them in place
--@ face      false does not turn them to the prop of the place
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
    watch = {
        scenario = "WORLD_HUMAN_CLIPBOARD",
        freeze = true,
    },
}

--@ What is seen and heard, by name: effects = { work = "grinding", round = "done" } in a recipe, a place or a station.
--@
--@ MOMENTS
--@ start   the work begins
--@ work    goes on until it ends
--@ round   every round that is done
--@ lucky   a round that gave one more
--@ stop    the work is over
--@
--@ FIELDS
--@ particles   one or a list of { dict, name, duration, loop, at, bone, offset, rotation, color = { r, g, b }, scale }
--@             duration in ms lets it run that long, loop = true as long as the work goes on. at = "target" puts it on the prop of the
--@             place, or on the point when it has none. Everything else is on the player
--@ object      the prop moves: { move = "shake" }, "press", "lift", "spin" or "sway", with size and speed, or { dict, clip }
--@ ped         the ped of the place does { dict, clip, flag } or { scenario = "..." }
--@ anim        a gesture of the player: { dict, clip, duration }
--@ light       { color = { r, g, b }, range = 3.0, strength = 4.0, flicker = true, at = "target", offset }
--@ sound       a name of config.sounds.lua of raven_notify, a file like "nui://my_sounds/mill.ogg", or { name, set } of the game. A list
--@             plays one of them
--@ loop        true repeats the sound as long as the work goes on
--@ volume      0.0 to 1.0, only for files
--@ distance    how far the sound is heard, in metres
--@ every       ms, in work: does it again and again
--@ delay       ms to wait first
--@ nearby      false shows it only to who works
Config.Effects = {
    grinding = {
        every = 900,
        object = { move = "shake", size = 0.004, speed = 90, duration = 400 },
        particles = { dict = "core", name = "ent_sht_flour", at = "target", offset = vector3(0.0, 0.0, 0.9), scale = 0.5 },
        distance = 8.0,
    },
    sparks = {
        every = 700,
        particles = { dict = "core", name = "ent_brk_sparking_wires", at = "target", offset = vector3(0.0, 0.0, 0.9), scale = 0.6 },
        light = { color = { 255, 170, 80 }, range = 2.5, strength = 3.0, duration = 180, at = "target", offset = vector3(0.0, 0.0, 1.0) },
    },
    fire = {
        light = { color = { 255, 140, 60 }, range = 3.0, strength = 3.0, flicker = true, at = "target", offset = vector3(0.0, 0.0, 1.0) },
        particles = { dict = "core", name = "exp_grd_bzgas_smoke", loop = true, at = "target", offset = vector3(0.0, 0.0, 1.2), scale = 0.1 },
    },
    splash = {
        every = 1200,
        particles = { dict = "core", name = "ent_sht_water", at = "target", offset = vector3(0.0, 0.0, 0.9), scale = 0.4 },
    },
    done = {
        sound = "beep",
        distance = 5.0,
    },
    shine = {
        particles = { dict = "core", name = "ent_dst_elec_fire_sp", bone = 0, offset = vector3(0.0, 0.6, 0.1), scale = 0.6 },
        sound = "success",
        distance = 6.0,
    },
}
