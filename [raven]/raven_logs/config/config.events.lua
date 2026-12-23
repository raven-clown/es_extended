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
}
