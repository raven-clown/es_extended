--@ The game has no temperature, so every weather has its own: the coldest at 5 in the morning and the warmest at 3 in the afternoon
Config.Weather = {
    unit = "C",
    --@ Hours and days of the forecast the app shows, and minutes until it asks for a new one
    hours = 24,
    days = 7,
    every = 10,
    --@ sky is the picture of the app: sun, cloud, rain, storm, fog or snow
    types = {
        EXTRASUNNY = { sky = "sun", low = 24, high = 36 },
        CLEAR = { sky = "sun", low = 22, high = 33 },
        NEUTRAL = { sky = "sun", low = 21, high = 31 },
        CLEARING = { sky = "cloud", low = 20, high = 28 },
        CLOUDS = { sky = "cloud", low = 20, high = 29 },
        OVERCAST = { sky = "cloud", low = 18, high = 26 },
        SMOG = { sky = "fog", low = 22, high = 32 },
        FOGGY = { sky = "fog", low = 14, high = 21 },
        RAIN = { sky = "rain", low = 17, high = 24 },
        THUNDER = { sky = "storm", low = 16, high = 23 },
        HALLOWEEN = { sky = "storm", low = 9, high = 15 },
        SNOW = { sky = "snow", low = -6, high = 1 },
        SNOWLIGHT = { sky = "snow", low = -3, high = 3 },
        BLIZZARD = { sky = "snow", low = -12, high = -4 },
        XMAS = { sky = "snow", low = -5, high = 2 },
    },
}
