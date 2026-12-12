Config = Config or {}
Config.Garages = {}
Config.Pounds = {}
Config.Stores = {}

--@ Location files under config/garages, config/pounds and config/stores call these
function AddGarage(def)
    Config.Garages[#Config.Garages + 1] = def
end

function AddPound(def)
    Config.Pounds[#Config.Pounds + 1] = def
end

function AddStore(def)
    Config.Stores[#Config.Stores + 1] = def
end

--@ Key used at garage, pound and store points (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_garage",
    key = "E",
}

--@ Vehicle pictures. Files are looked up by the vehicle display name, as typed and in lower case.
--@ To use pictures from another resource: "nui://my_vehicle_images/html/"
Config.Images = {
    path = "img/vehicles/",
    ext = ".png",
}

--@ Progress ring shown on a card before its action runs (ms). ESC cancels it. 0 runs at once
Config.ActionDelay = 3000

--@ Account used to pay garage and pound fees
Config.Account = "money"

--@ Extra distance the server allows on top of a point radius
Config.DistanceSlack = 2.0

--@ How long a spawned vehicle and its driver pass through other vehicles (ms). 0 turns it off
Config.GhostTime = 5000

--@ A vehicle someone is driving cannot be taken from the pound
Config.BlockPoundWhenDriven = true

--@ Pound reasons that cost nothing to collect (owned_vehicles.pound column)
Config.FreePounds = {
    event = true,
}

--@ Police impound. The command sends the vehicle in front of the officer to the pound
Config.Impound = {
    command = "impound",
    jobs = { police = 0 },
    distance = 5.0,
    reason = "police",
}

--@ Map from owned_vehicles.type to the server vehicle type used when spawning.
--@ Types not listed are looked up from the model the first time and cached by the core
Config.SpawnTypes = {
    boat = "boat",
    aircraft = "plane",
    heli = "heli",
}

--@ Log garage actions to the es_extended Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Garage"
