--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    playerLogout = "esx:onPlayerLogout",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
}

--@ What raven_travel tells other scripts on the server:
--@   raven_travel:left       (playerId, name)            somebody is on the way to a destination, its name in config.destinations.lua
--@   raven_travel:arrived    (playerId, name, price)     they are there
--@   raven_travel:stopped    (playerId, name, why)       they did not go. why is a key of config.locale.lua
