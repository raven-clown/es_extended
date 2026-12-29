--@ Event names of your framework
Config.EventRoute = {
    --@ client
    notify = "esx:showNotification",
    playerLogout = "esx:onPlayerLogout",
    --@ server
    serverPlayerLoaded = "esx:playerLoaded",
    playerDropped = "esx:playerDropped",
}

--@ What raven_rewards tells other scripts on the server:
--@   raven_rewards:claimed     (playerId, what)      what = { kind = "today", "calendar" or "streak", minutes, hours or days, premium,
--@                                                   things = { { kind, name, count }, ... } }
--@   raven_rewards:premium     (owner, till)         premium was given until this second, or taken away with false
