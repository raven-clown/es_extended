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
    --@ raven_phone: somebody called a service. (playerId, service, call), call = { number = the one of the caller, hidden, rings }
    serviceCalled = "raven_phone:serviceCalled",
    --@ raven_ambulance: somebody got up. (playerId, how)
    revived = "raven_ambulance:revived",
}

--@ What raven_police tells other scripts on the server. case is what the export getCases answers for one:
--@   raven_police:ready        ()                              the tables were read, handcuffs and old cases are known
--@   raven_police:cuffed       (playerId, on, by)              by is the player id of the officer or nil
--@   raven_police:caseAdded    (case)
--@   raven_police:caseTaken    (case, playerId)
--@   raven_police:caseLeft     (case, playerId)                they do not go there any more
--@   raven_police:caseClosed   (case)                          written down, case is what getHistory answers for one
--@ On the client:
--@   raven_police:state        (true or false)                 the own player got handcuffs or lost them
