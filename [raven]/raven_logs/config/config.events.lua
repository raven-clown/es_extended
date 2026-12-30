--@ Framework events this resource listens to
Config.EventRoute = {
    playerLoaded = "esx:playerLoaded",
    playerDeath = "esx:onPlayerDeath",
    chat = "chatMessage",
    --@ Only for Config.Record. false leaves one out
    characterLeft = "esx:playerDropped",
    setJob = "esx:setJob",
    setDuty = "esx:setDuty",
    setGroup = "esx:setGroup",
    rankChanged = "esx:rankChanged",
    commandUsed = "esx:commandUsed",
    dimensionChanged = "esx:dimensionChanged",
    skinChanged = "esx:skin:changed",
    skinRolled = "esx:onRollWeaponSkin",
    --@ raven_voice and pma-voice both raise it: who, by whom, on or off, seconds
    playerMuted = "pma-voice:playerMuted",
    --@ Requests to the police, the medics and every other service, from raven_phone 1.11.0
    requestOpened = "raven_phone:requestOpened",
    requestTaken = "raven_phone:requestTaken",
    requestBack = "raven_phone:requestBack",
    requestClosed = "raven_phone:requestClosed",
}
