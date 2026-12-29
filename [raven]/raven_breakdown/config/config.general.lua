Config = {}

--@ What can happen to a car is in config.features.lua, how tough each kind of vehicle is in config.classes.lua

--@ Health as the game counts it: 1000 is new, an engine burns at 0
Config.Health = {
    --@ The engine never falls below this. At this value it is dead. 10 to 400
    floor = 100,
    --@ The tank never falls below this. The game lets a tank leak from about 650 on, and a leaking tank can burn. 0 to 1000
    tank = 700,
}

--@ How often the driver's own game looks at the car, in ms. Nothing runs on foot
Config.Checks = {
    --@ While driving
    calm = 250,
    --@ While the engine runs out after a hard crash
    fast = 100,
    --@ For passengers, who only wait for the moment to get out
    passenger = 1000,
    --@ After sitting down. A garage puts the old damage of a car on it a moment after it spawned, and that is no crash
    settle = 2000,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 6000 },
    -- broken = { title = "Car", duration = 8000 },
}
