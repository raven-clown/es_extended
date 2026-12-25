--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    --@ server, each hands over the player id first
    playerLogout = "esx:playerLogout",
    dimensionChanged = "esx:dimensionChanged",
    --@ from the client of a player who died. Only says when somebody died, for features.rot, not that they are dead
    playerDeath = "esx:onPlayerDeath",
}

--@ The state of a player that is true while they are down. It counts only while the resource that sets it on the server runs,
--@ without it the health the server sees decides. export is a server export of that resource, (playerId) as true or false, that is asked
--@ before the state, false when it has none
Config.DeadState = { name = "isDead", resource = "raven_ambulance", export = "isDown" }
