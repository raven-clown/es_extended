--@ The ground where plants grow, by the number the game gives a material. Only the game of a player can see the ground, so the server
--@ checks that the number is in this list and that the spot is within reach, and has to believe the rest.
--@ /gardenground in the game shows the number under your feet while Config.ShowGround is true
Config.Ground = {
    1333033863,   --@ grass
    -1286696947,  --@ short grass
    -461750719,   --@ long grass
    581794674,    --@ bushes
}

Config.ShowGround = false

--@ Places with rules of their own. A place is a circle, coords and radius, or a shape, points = { vector2(x, y), ... } with low and high as
--@ the least and the greatest height.
--@   name      for the logs and for zones in config.plants.lua
--@   plant     false: nobody plants here. Such a place always wins
--@   ground    false: any ground will do
--@   kinds     { "corn", ... } only these grow here
--@   most      plants in the whole place
--@   spacing   metres between two plants
--@   speed     how much faster they grow
Config.Zones = {
    { name = "legion", coords = vector3(195.2, -934.0, 30.7), radius = 90.0, plant = false },
    { name = "mission row", coords = vector3(440.1, -981.9, 30.7), radius = 70.0, plant = false },
    { name = "pillbox", coords = vector3(300.0, -585.0, 43.3), radius = 70.0, plant = false },

    -- { name = "grapeseed", coords = vector3(2035.0, 4900.0, 42.0), radius = 80.0, ground = false, speed = 1.1, most = 400 },
}
