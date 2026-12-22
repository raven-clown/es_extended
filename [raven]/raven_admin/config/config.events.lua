Config = Config or {}

--@ Events raven_admin listens to and sends. Change a name here when your framework calls it something else
Config.EventRoute = {
    --@ The notification script, shown by Config.Hooks.Notify. Gets (text, kind, duration, title)
    notify = "esx:showNotification",
    --@ Server: a character is ready. Gets (playerId)
    playerLoaded = "esx:playerLoaded",
    --@ Server: the item list of the framework changed
    itemsRefreshed = "esx:itemsRefreshed",
    --@ Server: the anticheat flagged a player. Gets (playerId, reason, detail)
    playerFlagged = "esx:playerFlagged",
    --@ Client and server: sent after a staff revive brought a dead player back
    playerSpawned = "esx:onPlayerSpawn",
}
