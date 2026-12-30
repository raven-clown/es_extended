Config = Config or {}

--@ "kmh" or "mph". With mph the height of planes is in feet
Config.Units = "kmh"

--@ How full the tank reads. "percent" is 0 to 100 for every vehicle, what raven_garage and most fuel scripts write into the vehicle.
--@ "tank" counts in liters of the vehicle's own tank, for servers where nothing changes the fuel. For a script that keeps its fuel
--@ somewhere else see Fuel in config/functions/config.functions.client.lua
Config.FuelScale = "percent"

--@ The engine health, 0 to 1000, at which the bar is empty. Raise it when a damage script stops the engine before 0
Config.EngineDead = 0

--@ d or dd, m or mm, yy or yyyy, in any order. The date is the one of the player's computer, the time next to it is the one of the game
Config.DateFormat = "dd/mm/yyyy"
--@ 9:14 PM instead of 21:14
Config.Clock12 = false

Config.Mode = {
    --@ "corner": three dials on the right. "middle": one plate at the bottom
    default = "corner",
    --@ true keeps everybody on the default
    lock = false,
    --@ The choice of a player is still there the next time
    remember = true,
    --@ /hud changes it, /hud corner and /hud middle choose one
    command = "hud",
}

--@ Command and usual key. Players change the key in the settings of the game. false leaves the key out, the exports still work
Config.Keys = {
    panel = { command = "carpanel", key = "M" },
    belt = { command = "belt", key = "B" },
}

--@ ms between two looks at the game. The page only gets what changed and moves its needles by itself
Config.Update = {
    foot = 250,
    vehicle = 100,
    --@ Doors and seats while the car panel is open
    panel = 250,
}

Config.Belt = {
    --@ From this speed the sign turns red without it, in Config.Units like every speed here
    moving = 5,
    --@ Above this speed it beeps, so many times with so many ms between, then it is quiet until the vehicle stood once
    speed = 40,
    times = 3,
    every = 1000,
    --@ Who crashes without it at this speed or faster flies out of the windscreen. throwForce is how hard the hit has to be,
    --@ 2000 is what the game uses by itself, lower throws more easily
    throwSpeed = 70,
    throwForce = 500,
}

Config.Panel = {
    --@ What a passenger works: "side" for the doors and windows of their side, "door" only for their own
    reach = "side",
    --@ Above this speed nobody changes seats
    seatSpeed = 30,
    --@ Above this speed nobody gets on or off the seat of the driver
    standing = 3,
    --@ ms between two presses, at least the refill of Config.RateLimit
    pause = 400,
}

--@ Jobs that count for the two numbers at the lower right. Who is off duty does not count
Config.Duty = {
    police = { "police" },
    medics = { "ambulance" },
}
--@ The server sends the two numbers at most once in so many ms, and only when one changed
Config.DutyEvery = 2000

--@ 0.0 to 1.0. The sounds are made by the page, there are no files to change
Config.Sounds = { volume = 0.5 }

--@ How often one player may use the car panel and the belt: burst at once, then one more every refill ms
Config.RateLimit = { burst = 6, refill = 400 }

--@ How the messages look, each on its own by its key in config.locale.lua, false leaves one out
Config.Notify = {
    default = { duration = 4000 },
}
