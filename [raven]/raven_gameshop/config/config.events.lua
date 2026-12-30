--@ Event names of your framework
Config.EventRoute = {
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    --@ Client: the player left the character and is choosing another one
    playerLogout = "esx:onPlayerLogout",
    setJob = "esx:setJob",
    playerDropped = "esx:playerDropped",
    itemsChanged = { "esx:ready", "esx:itemsRefreshed" },
}
