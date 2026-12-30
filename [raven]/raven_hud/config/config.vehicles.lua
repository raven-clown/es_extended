--@ Where the dial ends, in Config.Units. A vehicle that is faster gets a longer one by itself
Config.Tops = {
    car = 280,
    bike = 280,
    boat = 160,
    plane = 400,
}

--@ Models that are something else than their class says. kind is "car", "bike", "boat", "plane" or "slow" (only the speed),
--@ belt says whether it has seat belts, top where its dial ends
Config.Models = {
    -- caddy = { belt = false },
    -- blazer5 = { kind = "boat" },
    -- t20 = { top = 400 },
}
