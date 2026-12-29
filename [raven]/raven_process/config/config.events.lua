--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    playerLogout = "esx:onPlayerLogout",
    setJob = "esx:setJob",
    --@ each of these reads the bag again while something is shown
    itemAdded = "esx:addInventoryItem",
    itemRemoved = "esx:removeInventoryItem",
    accountChanged = "esx:setAccountMoney",
    --@ server
    playerDropped = "esx:playerDropped",
    itemsChanged = { "esx:ready", "esx:itemsRefreshed" },
}

--@ What raven_process tells other scripts on the server. work = { place, recipe, way, rounds, done }:
--@   raven_process:started     (playerId, work)
--@   raven_process:made        (playerId, work, things)     every time somebody gets something, things = { { kind, name, count }, ... }
--@   raven_process:stopped     (playerId, work, why)        why is a key of config.locale.lua or nil
--@   raven_process:filled      (playerId, work, slot)       a furnace
--@   raven_process:emptied     (playerId, work, slot, things)
