--@ Event names of your framework
Config.EventRoute = {
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    --@ Client: the player left the character and is choosing another one
    playerLogout = "esx:onPlayerLogout",
    --@ Server: the character leaves, with the player or without. It is saved after this
    playerDropped = "esx:playerDropped",
    setJob = "esx:setJob",
    itemsChanged = { "esx:ready", "esx:itemsRefreshed" },
}
