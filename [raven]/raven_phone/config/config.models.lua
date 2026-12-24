--@ Phones a player can hold. The item is the phone, the data belongs to the character: a new phone has the old number and
--@ everything on it
Config.Models = {
    {
        item = "phone_pro_max",
        label = "R18 Pro Max",
        --@ What others see in the hand. A model of your own goes into stream/ of any resource
        prop = "prop_npc_phone_02",
        bone = 28422,
        offset = vector3(0.0, 0.0, 0.0),
        rotation = vector3(0.0, 0.0, 0.0),
    },
}

--@ Colours of the body: the edge, its light side and its dark side. The first one is what a new phone has
Config.Finishes = {
    { name = "wine", edge = "#54222d", light = "#d79aa4", dark = "#3b151e" },
    { name = "steel", edge = "#86837c", light = "#f1efe9", dark = "#5d5a54" },
    { name = "ink", edge = "#2b2f38", light = "#8f96a5", dark = "#14161b" },
    { name = "tide", edge = "#24465f", light = "#93bdd6", dark = "#122635" },
}

--@ Holding it. Players far away see the same through their own game, nothing is spawned on the server
Config.Hold = {
    enable = true,
    foot = { dict = "cellphone@", enter = "cellphone_text_in", idle = "cellphone_text_read_base", leave = "cellphone_text_out" },
    car = { dict = "anim@cellphone@in_car@ps", enter = "cellphone_text_in", idle = "cellphone_text_read_base", leave = "cellphone_text_out" },
    --@ At the ear, out of the same two lists: somebody talks and has put the phone away
    call = "cellphone_call_listen_base",
    --@ Metres at which others see the phone and its light
    distance = 40.0,
    light = { distance = 14.0, brightness = 5.0, radius = 22.0, color = { 255, 246, 226 } },
}
