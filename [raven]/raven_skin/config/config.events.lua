--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    playerLogout = "esx:onPlayerLogout",
    --@ raven_core opened or closed the character for changes, the first value says which
    skinSession = "esx:skin:sessionChanged",
    --@ on the client when the gangs of the player changed
    gang = "raven_gangsystem:gang",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
    playerDeath = "esx:onPlayerDeath",
    moneyAdded = "esx:addAccountMoney",
    moneyRemoved = "esx:removeAccountMoney",
    moneySet = "esx:setAccountMoney",
    serverSetJob = "esx:setJob",
    serverSetDuty = "esx:setDuty",
    rankChanged = "esx:rankChanged",
    --@ raven_core asks who takes a new character, whoever cancels it does
    newCharacter = "esx:skin:newCharacter",
    skinChanged = "esx:skin:changed",
}

--@ What raven_skin tells other scripts on the server. changes = { [skin key] = value }, parts = { "torso", ... }:
--@   raven_skin:created     (playerId, again)     again is true when the character was finished before
--@   raven_skin:bought      (playerId, { shop, parts, changes, price, account })
--@   raven_skin:worn        (playerId, outfitId)
--@   raven_skin:slotBought  (playerId, slots)
--@   raven_skin:sent        (fromId, toId, name)
--@   raven_skin:locked      (staffId, lock)       lock = { id, sex, part, piece, colour, who }, colour is -1 for all of them
--@   raven_skin:unlocked    (staffId, lock)
