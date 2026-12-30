--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    playerLogout = "esx:onPlayerLogout",
    --@ client and server: sent after somebody got up
    playerSpawned = "esx:onPlayerSpawn",
    --@ server
    playerDeath = "esx:onPlayerDeath",
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
    serverSetJob = "esx:setJob",
    serverSetDuty = "esx:setDuty",
    --@ raven_phone: somebody called a service. (playerId, service, call), call = { number = the one of the caller, hidden, rings, request }.
    --@ With a request the phone opens the case itself, through the export openService
    serviceCalled = "raven_phone:serviceCalled",
    --@ the bills of raven_billing, to know what was paid
    billPaid = "raven_billing:paid",
    billCancelled = "raven_billing:cancelled",
    billChanged = "raven_billing:changed",
    billJudged = "raven_billing:judged",
}

--@ What raven_ambulance tells other scripts on the server:
--@   raven_ambulance:ready       ()                                every player is known again after a start, modes have to be set again
--@   raven_ambulance:downed      (playerId, down)                  down is what the export getDown answers
--@   raven_ambulance:revived     (playerId, how, by, down)         how is "medic", "group", "expired", "giveup", "respawn", "leave",
--@                                                                 "admin", "item", "script" or "accepted" (Config.Death.others), by a
--@                                                                 player id or nil
--@   raven_ambulance:expired     (playerId, down)                  the time was over, revived comes right after it
--@   raven_ambulance:called      (playerId, who, down)             who is "medic", "gang" or "team"
--@   raven_ambulance:chose       (playerId, mode, action, kind)    the names a script gave with setMode, after it happened
--@   raven_ambulance:treated     (medicId, playerId, what)         "heal" or "saline"
--@   raven_ambulance:taken       (medicId, case)                   a medic is on the way, case is what getCases answers for one
--@   raven_ambulance:arrived     (medicId, id)                     they are there
--@   raven_ambulance:released    (medicId, id, why)                they do not go there any more: "stalled", "down", "left" or "gave_up"
--@   raven_ambulance:closed      (case)                            written down, case is what getHistory answers for one
--@ On the client:
--@   raven_ambulance:state       (true or false)                   the own player went down or got up
