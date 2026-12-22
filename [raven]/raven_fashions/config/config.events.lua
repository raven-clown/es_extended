Config = Config or {}

--@ Events raven_fashions listens to and sends. Change a name here when your framework or script calls it something else
Config.EventRoute = {
    --@ The notification script, shown by Config.Hooks.Notify. Gets (text, kind)
    notify = "esx:showNotification",
    --@ Server: a character is ready. Gets (playerId, player)
    playerLoaded = "esx:playerLoaded",
    --@ Server: a character left. Gets (playerId)
    playerDropped = "esx:playerDropped",
    --@ Server: gets (playerId, job)
    setJob = "esx:setJob",
    --@ Server: items were taken from a player. Gets (playerId, item name, how many are left)
    itemRemoved = "esx:onRemoveInventoryItem",
    --@ Server: the item list of the framework is loaded
    ready = "esx:ready",
    --@ Client: the player got a new ped, their props are put on again
    playerSpawned = "esx:onPlayerSpawn",
    skinLoaded = "skinchanger:modelLoaded",
}
