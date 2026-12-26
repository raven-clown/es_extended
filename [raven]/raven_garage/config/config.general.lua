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
--@ The replicated convar raven_vehicle_images overrides path (setr raven_vehicle_images "nui://my_vehicle_images/html/")
Config.Images = {
    path = GetConvar("raven_vehicle_images", "img/vehicles/"),
    ext = ".png",
}

--@ Progress ring shown on a card before its action runs (ms). ESC cancels it. 0 runs at once.
--@ One number for every action, or one per action: spawn, repair, refuel, trunk, retrieve, retrieve_repair, send.
--@ default is for the ones not listed
Config.ActionDelay = {
    default = 3000,
    -- repair = 5000,
}

--@ Percent of fuel, engine and body where a card shows the value in red (low) and yellow (mid)
Config.WarningLevel = { low = 25, mid = 60 }

--@ Account used to pay garage and pound fees. A garage, pound or store point can have its own: account = "bank"
Config.Account = "money"

--@ A spawn spot is free when no vehicle stands this close to it (metres)
Config.SpawnSafeRadius = 3.0

--@ Garages a vehicle cannot be taken out of from another garage (the transfer option)
Config.NoTransferFrom = {
    -- police = true,
}

--@ true lets a dead player use garages, pounds and store points
Config.UseWhileDead = false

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
    duty = true,        --@ only on duty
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

--@ The lowest group that can use the end command of rentals
Config.AdminGroup = "admin"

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

--@ Vehicles a gang uses together, with raven_gangsystem 1.2.0. Members see them in the garage window next to their own. Who took one
--@ out last is the only one who locks it and opens its trunk. Which script the groups come from: functions/config.groups.server.lua
--@ enabled false: a vehicle somebody lent is one like any other again, one that was given waits until this is on again
--@ emptyFirst: the trunk has to be empty before a vehicle goes into a group. emptyStore: before a vehicle of a group is parked too
--@ fetchHeld: members collect a vehicle at the pound while the one who took it out is on the server and it stands somewhere
--@ blacklist: models that cannot go into a group
Config.Groups = {
    enabled = true,
    emptyFirst = true,
    emptyStore = false,
    fetchHeld = false,
    blacklist = {},
}

--@ Log garage actions to the raven_core Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Garage"

--@ Turn one kind of log off with false, or give it a colour for Discord: "red", "green", "orange", ...
Config.Logs = {
    -- ["Garage spawn"] = false,
    -- ["Garage store"] = false,
    -- ["Garage copy"] = false,
    -- ["Garage model mismatch"] = false,
    -- ["Impound"] = false,
    -- ["Impound copy"] = false,
    -- ["Pound"] = false,
    -- ["Pound send"] = false,
    -- ["Give"] = false,
    -- ["Group vehicle"] = false,
    -- ["Rent"] = false,
    -- ["Rent offer"] = false,
    -- ["Rent pass"] = false,
    -- ["Rent end"] = false,
    -- ["Expired"] = false,
    -- ["Expired trunk"] = false,
    -- ["Expired trunk lost"] = false,
    -- ["Offline payment"] = false,
    -- ["Offline refund"] = false,
}

--@ Send each vehicle's story to raven_logs: where it came from, owners, renters, plate, model and name changes, impounds and removal
--@ Shops and gacha scripts can tag a new car right before addVehicle:
--@ exports.raven_garage:vehicleContext({ reason = "gacha: gold box", price = 50000 })
Config.History = {
    Enabled = true, --@ false stops sending vehicle history. Default | true @boolean
    MaxBuffer = 20000, --@ records held while raven_logs is not taking them. Default | 20000 @number
}

--@ Check owned cars on the road from the server. A driver in a car with an owned plate that the garage did not spawn is written to the car's history and the Garage log: a copy, a different model, a car that is parked, in the pound or expired. Nobody is kicked
--@ Cars spawned by other scripts with an owned plate are reported too, unless that script calls exports.raven_garage:register(entity, plate)
--@ Other resources can act on it: AddEventHandler("raven_garage:suspect", function(playerId, plate, reason, entity) end)
Config.Watch = {
    Enabled = true, --@ false turns the check off. Default | true @boolean
    Interval = 10000, --@ ms between checks of every driver. Default | 10000 @number
    Batch = 100, --@ drivers checked per frame before yielding. Default | 100 @number
    MaxLookups = 20, --@ database reads per check for cars whose owner is offline, the rest wait for the next check. Default | 20 @number
    Recheck = 300, --@ seconds before a car that looked fine is checked again. Default | 300 @number
    Cooldown = 600, --@ seconds before the same plate and reason is written again. Default | 600 @number
}

--@ The table that holds the vehicles. It is created when it is missing and gets the columns raven_garage needs.
--@ raven_core and raven_admin read owned_vehicles too, so another name here needs the same change in their queries:
--@ raven_core/server/modules/plates.lua, raven_core/server/classes/vehicle.lua and raven_admin/config/config.database.lua
Config.VehicleTable = "owned_vehicles"

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- renamed = false,
}

--@ Size and colours of the window. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, window, backdrop, written like "#0aaffb" or "rgba(10, 12, 18, 0.72)"
Config.Look = {
    scale = 1.0,
    colors = {
        accent = "#0aaffb",
    },
}
