--@ Vehicles a gang uses together, with raven_garage. cars = true in Config.Features turns them on, and what each part does has a
--@ switch there too. Without raven_garage nothing of it is in the window.
--@ Members take them out and store them in the window of raven_garage. Who took one out last is the only one who locks it and opens
--@ its trunk. Whether a trunk has to be empty, and models that can not go in, are in Config.Groups of raven_garage
Config.Garage = {
    --@ The resource with the vehicles. For another one also change config/functions/config.garage.server.lua and the rights
    resource = "raven_garage",

    --@ Vehicles for each gang. cars = 8 in a tier of config/types counts instead
    most = 5,

    --@ What happens to vehicles that were given to a gang once it can not be brought back any more (Config.KeepDisbanded):
    --@ "leader": they go to the last leader, "delete": they are gone. Lent ones go back to their owners as soon as it is disbanded,
    --@ and one that is locked to the gang waits until an admin unlocks it
    gone = "leader",

    --@ Rows of the history of a vehicle at a time. It is kept as long as Config.History.days
    page = 20,

    --@ Pictures of vehicles, the same as in raven_garage. One without a picture is drawn by its kind
    images = GetConvar("raven_vehicle_images", "nui://raven_garage/html/img/vehicles/"),
    ext = ".png",
}
