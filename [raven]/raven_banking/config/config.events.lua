--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    playerLogout = "esx:onPlayerLogout",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
    moneyAdded = "esx:addAccountMoney",
    moneyRemoved = "esx:removeAccountMoney",
    moneySet = "esx:setAccountMoney",
    serverSetJob = "esx:setJob",
    serverSetDuty = "esx:setDuty",
    itemGiven = "esx:onGiveInventoryItem",
}
