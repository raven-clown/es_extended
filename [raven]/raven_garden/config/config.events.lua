--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    playerLogout = "esx:onPlayerLogout",
    --@ server, each hands over the player id first
    serverPlayerLoaded = "esx:playerLoaded",
    serverPlayerLogout = "esx:playerLogout",
    dimensionChanged = "esx:dimensionChanged",
}
