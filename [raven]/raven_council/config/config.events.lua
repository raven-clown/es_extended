--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    playerLogout = "esx:onPlayerLogout",
    playerSpawned = "esx:onPlayerSpawn",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
}

--@ What raven_council tells other scripts on the server. service is { id, identifier, name, playerId = nil while they are away, total, done,
--@ left, reason, place, by = identifier of who gave it, byName, at }. order is { by, byName, count }, by is nil for a script:
--@   raven_council:ready        ()                    the services that are open are known, exports work from now on
--@   raven_council:given        (service, order)
--@   raven_council:changed      (service, order)      count is what was added, below 0 what was taken off
--@   raven_council:taskDone     (service)             one task is finished
--@   raven_council:ended        (service, order, how) how is "done" or "cancelled"
