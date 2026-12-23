--@ What a player does during a theft, by name. Use the name in a job: act = "search". A list picks one of them each time
--@ anim      { dict = "...", clip = "...", flag = 1 }
--@ scenario  "PROP_HUMAN_BUM_BIN", instead of an animation
--@ prop      { model = "prop_tool_hammer", bone = 57005, pos = vector3(...), rot = vector3(...) }
--@ freeze    true holds the player in place
--@ face      false does not turn the player to what they steal from
Config.Acts = {
    search = {
        scenario = "PROP_HUMAN_BUM_BIN",
        freeze = true,
    },
    grab = {
        anim = { dict = "anim@heists@ornate_bank@grab_cash", clip = "grab", flag = 1 },
        freeze = true,
    },
    crouch = {
        anim = { dict = "amb@medic@standing@kneel@base", clip = "base", flag = 1 },
        freeze = true,
    },
    tinker = {
        anim = { dict = "mini@repair", clip = "fixing_a_ped", flag = 1 },
        freeze = true,
    },
    weld = {
        scenario = "WORLD_HUMAN_WELDING",
        freeze = true,
    },
    shocked = {
        anim = { dict = "stungun@standing", clip = "damage", flag = 1 },
        face = false,
    },
}

--@ What is seen and heard, by name. Use the name in a job: effects = { work = "rummage", failed = { "shock", "alarm" } }. A list plays
--@ all of them.
--@
--@ MOMENTS
--@ start       once at the beginning
--@ work        goes on until the theft is over
--@ success, failed
--@ stop        the player gave up or walked away
--@
--@ FIELDS
--@ particles   one or a list of { dict, name, duration, loop, at, bone, offset, rotation, color = { r, g, b }, scale }
--@             duration in ms lets it run that long, loop = true as long as the theft goes on. Leave both out for one that ends by
--@             itself. bone 0 is the middle of the player, 31086 the head, 57005 the right hand.
--@             at = "target" puts it on the prop or ped of the place instead of the player
--@ object      the prop of the place moves: { move = "shake" }, "press" (down and up), "lift" (up and down), "spin" or "sway". A model
--@             with an animation of its own plays it: { dict = "...", clip = "..." }, stay = true leaves it in the last picture.
--@             size is metres (degrees for sway), speed the ms of one move
--@ ped         the ped of the place does { dict, clip, flag } or { scenario = "..." }, then goes back to its own animation
--@ anim        a gesture of the player: { dict, clip, duration }, on top of act
--@ light       { color = { r, g, b }, range = 3.0, strength = 4.0, flicker = true, at = "target", offset }
--@ sound       a name in config.sounds.lua of raven_notify, a file like "nui://my_sounds/glass.ogg", or a game sound { name, set }.
--@             A list plays one of them, another one each time
--@ loop        true repeats the sound as long as the theft goes on
--@ volume      0.0 to 1.0, only for files
--@ distance    how far the sound is heard, in metres
--@ camera      0.05 to 0.3 shakes the camera of the player who steals
--@ duration    in ms, for object, ped and light. Without it they last as long as the theft, or a moment
--@ every       ms, in work: does it again and again
--@ delay       ms to wait first
--@ nearby      false shows it only to the player who steals
Config.Effects = {
    rummage = {
        every = 900,
        object = { move = "shake", size = 0.006, speed = 100, duration = 220 },
        sound = { "click", "select" },
        distance = 8.0,
    },
    rattle = {
        object = { move = "shake", size = 0.004, speed = 110 },
    },
    sparks = {
        every = 800,
        particles = { dict = "core", name = "ent_brk_sparking_wires", at = "target", offset = vector3(0.0, 0.0, 0.6), scale = 0.6 },
        light = { color = { 255, 190, 90 }, range = 2.5, strength = 3.0, duration = 180, at = "target", offset = vector3(0.0, 0.0, 0.7) },
    },
    done = {
        sound = "success",
        distance = 5.0,
    },
    shock = {
        particles = { dict = "core", name = "ent_dst_elec_fire_sp", bone = 0, scale = 0.9 },
        light = { color = { 130, 190, 255 }, range = 4.0, strength = 7.0, duration = 500, flicker = true },
        sound = "error",
        distance = 10.0,
        camera = 0.15,
    },
    --@ Only the player hears it
    click = {
        sound = "click",
        nearby = false,
    },
}
