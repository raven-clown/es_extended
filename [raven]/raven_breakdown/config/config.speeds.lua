--@ How fast a car goes, for features.topspeed. Above its limit the engine pulls less and less until the car is back under it, so
--@ nobody runs into a wall at full speed
--@   speed    km/h where it begins. false: this one has no limit
--@   ease     how fast the power goes away, as part of the full power each second. 0.3 is hardly felt, 6 holds the car at its limit

Config.TopSpeed = {
    --@ Every car that is not in the list below. false: only the cars of the list have a limit
    default = { speed = 320, ease = 12 },

    --@ By spawn name, big or small letters. A number is the speed alone, with the ease of default
    models = {
        coquette4 = { speed = 260, ease = 0.6 },
        elegy = { speed = 250, ease = 0.24 },
        fmj = { speed = 240, ease = 0.24 },
        italigtb = { speed = 210, ease = 0.24 },
        italigtb2 = { speed = 260, ease = 0.24 },
        kuruma = { speed = 265, ease = 6 },
        sultan2 = { speed = 250, ease = 1.5 },
        policeb = { speed = 225, ease = 0.6 },
        wolfsbane = { speed = 225, ease = 0.6 },
        -- krieger = { speed = false },
    },
}
