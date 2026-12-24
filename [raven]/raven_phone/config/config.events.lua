--@ Event names of your framework
Config.EventRoute = {
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    --@ Client: a character left, and an item got less: name, count
    playerLogout = "esx:onPlayerLogout",
    itemRemoved = "esx:removeInventoryItem",
    --@ Server: a character left, by changing it or by leaving the server
    playerDropped = "esx:playerDropped",
    playerLeft = "esx:playerLogout",
}
