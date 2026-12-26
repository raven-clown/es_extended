--@ The arenas. center and radius are the ring players may not leave, bases the middle of each base with the way people look there, base
--@ how wide a base is. A base may touch the ring or lie outside of it: nobody loses health there before a round starts.
--@ low and high are how many meters below and above the center still count as inside, for arenas on more than one floor. victory is where
--@ a side stands in line at the end, the base of the winners when it is left out. Only add new ones at the end
Config.Arenas = {
    {
        name = "airport",
        center = vec3(-1336.0, -3044.0, 13.94),
        radius = 45.0,
        base = 7.0,
        bases = { vec4(-1378.0, -3044.0, 13.94, 270.0), vec4(-1294.0, -3044.0, 13.94, 90.0) },
    },
    {
        name = "airplane",
        center = vec3(2400.0, 3085.0, 48.15),
        radius = 38.0,
        base = 6.0,
        bases = { vec4(2400.0, 3120.0, 48.15, 180.0), vec4(2400.0, 3050.0, 48.15, 0.0) },
    },
    {
        name = "soldier",
        center = vec3(-2138.0, 3248.0, 32.81),
        radius = 45.0,
        base = 7.0,
        bases = { vec4(-2168.0, 3277.0, 32.81, 226.0), vec4(-2108.0, 3219.0, 32.81, 46.0) },
    },
    {
        name = "prison",
        center = vec3(1690.0, 2530.0, 45.56),
        radius = 36.0,
        base = 6.0,
        bases = { vec4(1666.0, 2553.0, 45.56, 226.0), vec4(1714.0, 2507.0, 45.56, 46.0) },
    },
    {
        name = "braddock",
        center = vec3(2310.0, 4885.0, 41.81),
        radius = 45.0,
        base = 7.0,
        bases = { vec4(2280.0, 4857.0, 41.81, 314.0), vec4(2340.0, 4913.0, 41.81, 134.0) },
    },
}
