--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    playerLogout = "esx:onPlayerLogout",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
    serverSetJob = "esx:setJob",
    serverSetDuty = "esx:setDuty",
    --@ raven_phone: somebody called a service. (playerId, service, call), call = { number = the one of the caller, hidden, rings, request }.
    --@ With a request the phone opens the case itself, through the export openService
    serviceCalled = "raven_phone:serviceCalled",
    --@ raven_ambulance: somebody got up. (playerId, how)
    revived = "raven_ambulance:revived",
    --@ raven_billing: something happened to a bill. (bill), bill = { id, agency, amount, paid }
    billPaid = "raven_billing:paid",
    billChanged = "raven_billing:changed",
    billCancelled = "raven_billing:cancelled",
    --@ raven_battleworld: somebody went into a match or is out of it. (playerId)
    matchEntered = "raven_battleworld:entered",
    matchLeft = "raven_battleworld:left",
}

--@ What raven_police tells other scripts on the server. case is what the export getCases answers for one:
--@   raven_police:ready        ()                              the tables were read, handcuffs and old cases are known
--@   raven_police:cuffed       (playerId, on, by)              by is the player id of the officer or nil
--@   raven_police:caseAdded    (case)
--@   raven_police:caseTaken    (case, playerId)
--@   raven_police:caseLeft     (case, playerId)                they do not go there any more
--@   raven_police:caseClosed   (case)                          written down, case is what getHistory answers for one
--@   raven_police:charged      (record, playerId)              written down, record is one of the records of getRecord
--@   raven_police:jailed       (identifier, playerId, minutes, by)
--@   raven_police:released     (identifier, playerId, how, by)  how is "time", "officer" or "script", playerId nil for who is away
--@   raven_police:wanted       (entry, on)                     entry = { kind, identifier, name, reason, at, till, by, byName }, off when it ended
--@   raven_police:curfew       (area, on, playerId)            area is what getCurfews answers for one, playerId nil without an officer
--@ On the client:
--@   raven_police:state        (true or false)                 the own player got handcuffs or lost them
--@   raven_police:prisoner     (true or false)                 the own player went to jail or left it
--@   raven_police:inCurfew     (name or false)                 the own player walked into a curfew or out of it
