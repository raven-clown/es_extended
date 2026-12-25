Config = Config or {}
Config.Shops = {}
Config.GangShops = {}

--@ The files in config/goods call these once for each shop. A place in config.places.lua names the shop it sells from
local function add(list, name, def)
    if type(name) ~= "string" or name == "" or #name > 40 or type(def) ~= "table" then
        print(("^1[raven_market] a shop in config/goods needs a name of 40 letters at most and a table, %s is left out^7"):format(tostring(name)))
    elseif list[name] then
        print(("^1[raven_market] the shop %s is there twice, the first one is used^7"):format(name))
    else
        list[name] = def
    end
end

function AddShop(name, def)
    add(Config.Shops, name, def)
end

function AddGangShop(name, def)
    add(Config.GangShops, name, def)
end

--@ What players pay with, accounts of the framework
Config.Pay = {
    cash = "money",
    bank = "bank",

    --@ Percent on top of a payment from the bank, 0 to 100. A shop or a place can have its own. It is rounded up to whole money
    tax = 5,
}

--@ The sign before every amount, it also replaces the $ of every $%s in config.locale.lua
Config.Currency = "$"

--@ Vehicles of the gang shop. They need raven_garage
Config.Garage = {
    --@ For another one also change config/functions/config.garage.server.lua
    resource = "raven_garage",

    --@ The garage new cars stand in, a name of config/garages in raven_garage. A shop or a vehicle can name another one. Anything but a
    --@ car has to name its own
    garage = "main",
}

--@ Item pictures, <name>.png. The replicated convar raven_item_images overrides it. A thing without a picture is drawn by its kind
--@   setr raven_item_images "nui://my_images/items"
Config.ImagePath = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items")

--@ Pictures of vehicles, the same as in raven_garage
Config.VehicleImages = { path = GetConvar("raven_vehicle_images", "nui://raven_garage/html/img/vehicles/"), ext = ".png" }

--@ The folder of the logos gangs can have in raven_gangsystem. A gang without one has a badge of its tag, shape and color
Config.GangLogos = "nui://raven_gangsystem/html/logos/"

--@ Where each popup is. side is "left", "center" or "right", scale 0.8 to 1.3 makes everything smaller or larger
Config.Look = {
    scale = 1.0,
    shop = "center",
    gangshop = "center",
    welfare = "center",
    rewards = "right",
}

--@ Seconds without a click until a popup closes. false never closes it
Config.IdleSeconds = 180

Config.UseWhileDead = false

--@ Meters further than the radius of a place the server still accepts, for lag
Config.DistanceSlack = 2.0

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = {
    burst = 6,
    refill = 400,
}

--@ Purchases with tickets that could not be finished at once, because the database was gone or a player left, are looked at again
Config.Settle = {
    every = 60,         --@ seconds
    giveUp = 900,       --@ seconds until the gang gets its tickets back when the buyer left before it was saved
    days = 30,          --@ days a finished purchase stays in the table
}

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Shop" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "market"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Bought"] = "green",
    ["Bought with tickets"] = "blue",
    ["Tickets given back"] = "yellow",
    ["Welfare signed"] = false,
    ["Welfare taken"] = "blue",
    ["Reward taken"] = "blue",
}
