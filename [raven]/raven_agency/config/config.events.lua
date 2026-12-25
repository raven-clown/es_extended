--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    playerLogout = "esx:onPlayerLogout",
    playerDeath = "esx:onPlayerDeath",
    playerSpawned = "esx:onPlayerSpawn",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
    serverSetJob = "esx:setJob",
    serverSetDuty = "esx:setDuty",
    --@ The pay of the framework itself, only to say that members get both
    serverPaycheck = "esx:onPaycheck",
    jobsChanged = { "esx:jobsRefreshed", "esx:jobRefreshed" },
}

--@ What raven_agency tells other scripts on the server. agency is the name of the job, identifier the character. who is
--@ { playerId = nil when they are away, name, grade } and what is written next to the event:
--@   raven_agency:joined         (agency, identifier, who)     by = identifier of who asked them, nil for an admin or a script
--@   raven_agency:rankChanged    (agency, identifier, who)     before = the old grade, by
--@   raven_agency:left           (agency, identifier, who)     how = "kicked", "quit" or "changed" (an admin, a script, or yes to another agency), by, reason
--@   raven_agency:shiftStarted   (agency, identifier, who)     shift = its number, since
--@   raven_agency:shiftEnded     (agency, identifier, who)     shift, since, till, seconds = what counts of it, why = "off", "gone",
--@                                                             "left" or "idle"
--@   raven_agency:paid           (agency, identifier, who)     amount, run = its number. The money is in the bank, also of somebody who is away
