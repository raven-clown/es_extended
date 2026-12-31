Config = Config or {}

--@ Events raven_admin listens to and sends. Change a name here when your framework calls it something else
Config.EventRoute = {
    --@ The notification script, shown by Config.Hooks.Notify. Gets (text, kind, duration, title)
    notify = "esx:showNotification",
    --@ Server: a character is ready. Gets (playerId)
    playerLoaded = "esx:playerLoaded",
    --@ Client: this player left the character and is choosing another one. The panel closes and watching somebody ends
    playerLogout = "esx:onPlayerLogout",
    --@ Server: a character leaves, with the player or without. Gets (playerId)
    playerDropped = "esx:playerDropped",
    --@ Server: a command or a script put a player somewhere else, so watching somebody ends. Gets (playerId, coords, dimension)
    playerMoved = "esx:playerMoved",
    --@ Server: the item list of the framework changed
    itemsRefreshed = "esx:itemsRefreshed",
    --@ Server: the anticheat flagged a player. Gets (playerId, reason, detail)
    playerFlagged = "esx:playerFlagged",
    --@ Client and server: sent after a staff revive brought a dead player back
    playerSpawned = "esx:onPlayerSpawn",
}
