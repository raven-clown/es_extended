Config = Config or {}

--@ Opens and closes the window. Players can set another key in the settings of the game, key = "" leaves it free. false for no command,
--@ then scripts open it with exports.raven_hub:open()
Config.Open = { command = "hub", key = "I" }

--@ The name of your city, for the welcome on the front page
Config.City = "Los Santos"

--@ side is "left", "center" or "right", scale 0.8 to 1.3 makes everything smaller or larger
Config.Look = { side = "center", scale = 1.0 }

--@ Services with people on duty, at most four of them fit
--@   name       police and medics have their own switch in config.features.lua
--@   label      shown when the pointer is on it
--@   icon       a name of the list in config.buttons.lua
--@   resource, export    who counts them. While that resource is not running they are counted by job
--@   jobs       everybody on duty in one of these jobs
Config.Duty = {
    { name = "police", label = "Police", icon = "shield", resource = "raven_police", export = "countPolice", jobs = { "police" } },
    { name = "medics", label = "Medics", icon = "cross", resource = "raven_ambulance", export = "countMedics", jobs = { "ambulance" } },
    { name = "council", label = "Council", icon = "scales", jobs = { "council" } },
}

--@ Pictures of the banners, the announcements and the events. image = "summer" is <path>summer<ext>, an address of its own works as well.
--@ Put them in the folder images of this resource and restart it
Config.Images = { path = "nui://raven_hub/images/", ext = ".webp" }

--@ Item pictures of the rewards, <name>.png. The replicated convar raven_item_images overrides it
--@   setr raven_item_images "nui://my_images/items"
Config.ItemImages = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items")

--@ How messages to the staff are sent: the command of raven_admin, or of another script that takes a text after its command.
--@ least and most are the letters it accepts and wait the seconds between two of them, the same as in Config.Reports there. resource is
--@ who has to run for it. That script tells the player whether it arrived
Config.Report = { resource = "raven_admin", command = "report", least = 5, most = 300, wait = 60 }

--@ Seconds until an open window asks for new numbers, and how long the server keeps what is the same for everybody
Config.Refresh = { every = 30, keep = 5 }

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = { burst = 4, refill = 1000 }

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "City" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
}
