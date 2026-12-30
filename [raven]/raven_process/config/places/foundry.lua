--@ A chain: the pieces go from station to station and are done at the last one. Every option is explained in rice_mill.lua.
--@
--@ STATION
--@ label       what players read, a short word for what they do there
--@ icon        "water", "flame", "mould", "cut", "press", "mix", "dry" or "pack"
--@ points      where it is. The points of the first station are the ones on the map
--@ duration    ms, left out takes the one of the recipe
--@ game        a small game at this station. Won is three stars, lost is one. Without a game it is how soon the player came
--@ act, effects, radius, object, ped, marker, text    like in a place
AddPlace({
    name = "foundry",
    label = "Foundry",
    way = "chain",
    stations = {
        { label = "Wash", icon = "water", points = { vector3(1084.89, -1979.03, 31.47) }, duration = 5000, act = "bench", effects = { work = "splash" } },
        { label = "Smelt", icon = "flame", points = { vector3(1087.36, -2001.94, 30.88) }, duration = 8000, act = "watch", effects = { work = "fire" }, game = { name = "ring", difficulty = "normal" } },
        { label = "Cast", icon = "mould", points = { vector3(1073.41, -2008.33, 32.08) }, duration = 5000, act = "hammer", effects = { work = "sparks" } },
    },
    blip = { sprite = 648, color = 17, scale = 0.7, label = "Foundry" },
    --@ With all stars
    extra = 20,
    recipes = {
        {
            name = "parts",
            takes = { { item = "mat_iron", count = 2 } },
            gives = { { item = "mat_parts", count = 1 } },
            most = 5,
            tools = { { item = "tool_hammer", breaks = 1 } },
        },
    },
})
