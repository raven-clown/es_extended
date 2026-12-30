--@ Event names of your framework
Config.EventRoute = {
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    --@ Client: a character left, and an item got less: name, count
    playerLogout = "esx:onPlayerLogout",
    itemRemoved = "esx:removeInventoryItem",
    --@ Server: a character left, by changing it or by leaving the server
    playerDropped = "esx:playerDropped",
    playerLeft = "esx:playerLogout",
    --@ Server: the job of a player is another one, and they went on or off duty. The player id comes first in both
    serverSetJob = "esx:setJob",
    serverSetDuty = "esx:setDuty",
}

--@ What raven_phone tells other scripts on the server. request is what the export getRequests answers for one:
--@   raven_phone:serviceCalled    (playerId, service, call)     call = { number, hidden, rings, request = the number of the request, nil without one,
--@                                                              located = false when the place of the caller is not to be used, see locate in config.requests.lua }
--@   raven_phone:requestOpened    (request)
--@   raven_phone:requestTaken     (request, playerId)
--@   raven_phone:requestBack      (request)                     whoever took it does not go there any more
--@   raven_phone:requestClosed    (request, playerId)           playerId nil when nobody did it on the phone
--@   raven_phone:workChanged      (playerId)                    their work notifications are different, ask with the export getWork
--@ On the client:
--@   raven_phone:work             ()                            the same for the own player
