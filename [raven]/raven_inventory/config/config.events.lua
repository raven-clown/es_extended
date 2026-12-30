--@ Event names of your framework
Config.EventRoute = {
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    --@ The player left the character and is choosing another one, on the client and on the server
    playerLogout = "esx:onPlayerLogout",
    serverPlayerLogout = "esx:playerLogout",
    playerDeath = "esx:onPlayerDeath",
    setJob = "esx:setJob",
    setGroup = "esx:setGroup",
    setMaxWeight = "esx:setMaxWeight",
    --@ Each of these redraws the open inventory
    itemAdded = "esx:addInventoryItem",
    itemRemoved = "esx:removeInventoryItem",
    accountChanged = "esx:setAccountMoney",
    weaponAdded = "esx:addLoadoutItem",
    weaponRemoved = "esx:removeLoadoutItem",
}
