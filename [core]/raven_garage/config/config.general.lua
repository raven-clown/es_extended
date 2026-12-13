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

--@ Vehicles with an end date (event or reward vehicles, see addVehicle) and rentals are checked this often (ms)
Config.ExpirySweep = 30000

--@ Seconds before an end date when garage cards turn red
Config.Warn = 86400

--@ What happens when a vehicle with an end date expires
--@ "shell":  it stays in the garage it was last parked in but cannot be taken out. The owner can only
--@           empty its trunk from the garage menu; once the trunk is empty the vehicle is deleted
--@ "vault":  the trunk goes into the owner's personal vault (raven_vault), what does not fit stays in the shell
--@ "delete": the vehicle and its trunk are deleted at once
--@ A vehicle with an empty trunk is always deleted at once
Config.ExpiredTrunk = "shell"

--@ Garage used for expired shells and rental returns when a vehicle has no last garage
Config.DefaultGarage = "main"

--@ Player to player rentals. The owner keeps the vehicle; the renter can use it until the time runs out.
--@ fee and feePercent are paid by the owner when the renter accepts (fee + price * feePercent / 100).
--@ The renter pays price to the owner. Models in blacklist cannot be rented out
--@ historyDays: finished rentals older than this are removed from the history (0 keeps them forever)
Config.Rent = {
    enabled = true,
    account = "bank",
    fee = 15000,
    feePercent = 0,
    maxHours = 168,
    maxPrice = 10000000,
    distance = 10.0,
    timeout = 30,
    blacklist = {},
    endCommand = "rentend",
    historyDays = 90,
}

--@ Giving a vehicle to another player from its key in the inventory. The giver pays fee (Config.Account).
--@ Models in blacklist cannot be given. A single vehicle can also be locked with exports.raven_garage:setLocks(plate, { give = true, rent = true })
--@ passRental lets a renter hand a rented vehicle to someone else for the rest of the time; it still goes back to the owner at the end
--@ cooldown: seconds before the same vehicle can be given or passed on again
Config.Transfer = {
    enabled = true,
    fee = 0,
    distance = 5.0,
    blacklist = {},
    passRental = true,
    cooldown = 60,
}

--@ Log garage actions to the es_extended Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Garage"
