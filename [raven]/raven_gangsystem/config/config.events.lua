--@ Event names of your framework
Config.EventRoute = {
    notify = "esx:showNotification",
    --@ Client and server: a character is there
    playerLoaded = "esx:playerLoaded",
    --@ Client: the character left
    playerLogout = "esx:onPlayerLogout",
    --@ Server: a character left, by changing it or by leaving the server
    playerDropped = "esx:playerDropped",
    --@ Server: the items are loaded or changed
    itemsChanged = { "esx:ready", "esx:itemsRefreshed" },
}
