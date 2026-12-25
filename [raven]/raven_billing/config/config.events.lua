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
    moneyAdded = "esx:addAccountMoney",
    moneyRemoved = "esx:removeAccountMoney",
    moneySet = "esx:setAccountMoney",
    itemGiven = "esx:onGiveInventoryItem",
    serverSetJob = "esx:setJob",
    serverSetDuty = "esx:setDuty",
}

--@ What raven_billing tells other scripts on the server, bill is a table like the export getBills gives:
--@   raven_billing:created     (bill)
--@   raven_billing:paid        (bill, amount, byItself, payer)  every time something was paid, bill.state is "paid" with the last of it.
--@                                                         payer is an identifier when somebody else paid. Cancel the event when you
--@                                                         tell the player yourself
--@   raven_billing:overdue     (bill)                        its time is over
--@   raven_billing:cancelled   (bill, reason, refund)
--@   raven_billing:changed     (bill, was, reason, refund)   staff or a script gave it another amount, was is what it cost before
--@   raven_billing:disputed    (bill, text)
--@   raven_billing:judged      (bill, verdict, text, refund) verdict is "keep", "lower" or "cancel"
