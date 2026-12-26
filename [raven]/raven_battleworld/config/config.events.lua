--@ Event names of your framework and of the resources raven_battleworld listens to
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    playerSpawned = "esx:onPlayerSpawn",
    playerLogout = "esx:onPlayerLogout",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    --@ Their own game says that they stand in the world
    serverPlayerSpawned = "esx:onPlayerSpawn",
    playerDropped = "esx:playerDropped",
    useItem = "esx:useItem",
    itemRemoved = "esx:onRemoveInventoryItem",
    --@ raven_ambulance
    downed = "raven_ambulance:downed",
    revived = "raven_ambulance:revived",
    chose = "raven_ambulance:chose",
    ambulanceReady = "raven_ambulance:ready",
}

--@ What raven_battleworld tells other scripts on the server. code is the code of the match, side is 1 or 2, 0 is nobody:
--@   raven_battleworld:started     (code, match)                 match is what the export getRoom answers
--@   raven_battleworld:roundStart  (code, round)
--@   raven_battleworld:died        (code, death)                 { round, killer, victim, weapon, head, distance }, player ids
--@   raven_battleworld:roundOver   (code, round, side)
--@   raven_battleworld:over        (code, side, scoreA, scoreB)
--@   raven_battleworld:cancelled   (code)
--@   raven_battleworld:entered     (playerId, code, side)
--@   raven_battleworld:left        (playerId, code)
--@   raven_battleworld:replay      (code, round)                 the round is played again, its kills do not count
--@   raven_battleworld:council     (playerId, code, on)          somebody came into council mode or left it
--@   raven_battleworld:reported    (playerId, code, id, text)    somebody asked the council
--@   raven_battleworld:corrected   (code, name, by, playerId, reason)  name is what was done, see the export correct in the README
--@   raven_battleworld:amended     (code, scoreA, scoreB, by, reason)  the result of a match that is over was put right
