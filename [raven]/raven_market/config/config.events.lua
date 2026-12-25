--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    setJob = "esx:setJob",
    playerLogout = "esx:onPlayerLogout",
    --@ each of these looks at the bag again while a shop is open
    itemAdded = "esx:addInventoryItem",
    itemRemoved = "esx:removeInventoryItem",
    weaponAdded = "esx:addLoadoutItem",
    weaponRemoved = "esx:removeLoadoutItem",
    setMaxWeight = "esx:setMaxWeight",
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
    --@ (gangId, "tickets", "welfare" or "rewards"), (false, "rewards", playerId) for what somebody won without a gang
    market = "raven_gangsystem:market",
    gangsReady = "raven_gangsystem:ready",
}

--@ What raven_market tells other scripts on the server. what = { popup, place, shop, price, goods = { { kind, name, count, price }, ... } }:
--@   raven_market:bought       (playerId, what)            what.tax and what.account in a shop for money, what.gang and what.to in one for tickets
--@   raven_market:returned     (gangId, what)              a purchase could not be finished, the gang has its tickets back
--@   raven_market:signed       (playerId, gangId)
--@   raven_market:taken        (playerId, gangId, thing)   out of the welfare store
--@   raven_market:rewarded     (playerId, gangId, id)      gangId is false for what they won without a gang
