--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    needs = "esx:status:tick",
    --@ server, each hands over the player id first
    playerLoaded = "esx:playerLoaded",
    playerLogout = "esx:playerLogout",
    setJob = "esx:setJob",
    setDuty = "esx:setDuty",
}

--@ Names of the two needs in the status system of the framework
Config.NeedNames = { food = "hunger", water = "thirst" }

--@ The state of a player that is true while they are down, and the server export that is asked before it: (playerId) as true or false,
--@ false when there is none. It counts while that resource runs
Config.DeadState = { name = "isDead", resource = "raven_ambulance", export = "isDown" }
