--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    playerLogout = "esx:onPlayerLogout",
    --@ on the client when the gangs of the player changed
    gang = "raven_gangsystem:gang",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
    moneyAdded = "esx:addAccountMoney",
    moneyRemoved = "esx:removeAccountMoney",
    moneySet = "esx:setAccountMoney",
    serverSetJob = "esx:setJob",
    serverSetDuty = "esx:setDuty",
    --@ (gangId, "tickets", "welfare" or "rewards")
    market = "raven_gangsystem:market",
}

--@ What raven_market tells other scripts on the server. what = { popup, place, shop, kind, name, count, price }:
--@   raven_market:bought       (playerId, what)            what.tax and what.account in a shop for money, what.gang and what.to in one for tickets
--@   raven_market:returned     (gangId, what)              a purchase could not be finished, the gang has its tickets back
--@   raven_market:signed       (playerId, gangId)
--@   raven_market:taken        (playerId, gangId, thing)   out of the welfare store
--@   raven_market:rewarded     (playerId, gangId, id)
