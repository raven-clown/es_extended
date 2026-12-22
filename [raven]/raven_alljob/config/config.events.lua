Config = Config or {}

--@ Events raven_alljob listens to and sends. Change a name here when your framework calls it something else
Config.EventRoute = {
    --@ The notification script, shown by Config.Hooks.Notify. Gets (text, kind, duration, title)
    notify = "esx:showNotification",
    --@ Server: a character is ready. Gets (playerId, player), player has the identifier
    playerLoaded = "esx:playerLoaded",
    --@ Server: a character left while the player stays on the server. Gets (playerId)
    playerLogout = "esx:playerLogout",
    --@ Server: the item list of the framework is loaded, or changed
    ready = "esx:ready",
    itemsRefreshed = "esx:itemsRefreshed",
    --@ Client: the character left
    clientLogout = "esx:onPlayerLogout",
}
