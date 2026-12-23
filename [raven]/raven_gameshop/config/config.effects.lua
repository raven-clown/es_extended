--@ What a player does at a machine, by name: act = "turn" in a machine
--@ anim      { dict = "...", clip = "...", flag = 1 }
--@ scenario  "PROP_HUMAN_BBQ", instead of an animation
--@ freeze    true holds the player in place
Config.Acts = {
    press = {
        anim = { dict = "anim@mp_radio@garage@low", clip = "action_a", flag = 48 },
    },
    turn = {
        anim = { dict = "mini@repair", clip = "fixing_a_ped", flag = 49 },
    },
}

--@ What is seen and heard at a machine, by name: effects = { start = "rattle", won = "shine", rare = { "shine", "sparks" } }
--@ start is when somebody pays, work goes on until the prize is there, won when it comes out, rare when it is a big one (won when
--@ missing). The fields are the same as in config.effects.lua of raven_crafting: particles, object, ped, anim, light, sound,
--@ distance, camera, every, delay, nearby. at = "table" puts them on the prop of the machine
Config.Effects = {
    rattle = {
        object = { move = "shake", size = 0.006, speed = 110 },
        light = { color = { 120, 190, 255 }, range = 2.0, strength = 1.5, flicker = true, at = "table", offset = vector3(0.0, 0.0, 1.2) },
    },
    coin = {
        sound = "click",
        distance = 5.0,
    },
    shine = {
        light = { color = { 255, 210, 120 }, range = 3.0, strength = 4.0, duration = 900, at = "table", offset = vector3(0.0, 0.0, 1.2) },
        sound = "success",
        distance = 10.0,
    },
    sparks = {
        particles = { dict = "core", name = "ent_brk_sparking_wires", at = "table", offset = vector3(0.0, 0.0, 1.3), scale = 0.8 },
        light = { color = { 255, 170, 80 }, range = 4.0, strength = 5.0, duration = 1400, flicker = true, at = "table", offset = vector3(0.0, 0.0, 1.3) },
        sound = "announce",
        distance = 20.0,
    },
}
