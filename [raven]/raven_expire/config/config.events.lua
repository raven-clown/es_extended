Config = Config or {}

--@ Events raven_expire listens to and sends. Change a name here when your framework or script calls it something else
Config.EventRoute = {
    --@ The notification script, shown by Config.Hooks.Notify. Gets (text, kind)
    notify = "esx:showNotification",
    --@ Server: a character is ready. Gets (playerId)
    playerLoaded = "esx:playerLoaded",
    --@ Server: a character left. Gets (playerId)
    playerDropped = "esx:playerDropped",
    --@ Server: items were taken from a player. Gets (playerId, item name)
    itemRemoved = "esx:onRemoveInventoryItem",
    --@ Server: the item list of the framework is loaded
    ready = "esx:ready",
    --@ Client: the inventory shows the times. Gets { now, warn, item = { [name] = unix }, weapon = { [name] = unix } }
    expiry = "raven_inventory:expiry",
}
