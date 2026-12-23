--@ Event names of your framework
Config.EventRoute = {
    playerLoaded = "esx:playerLoaded",
    playerLogout = "esx:playerLogout",
    --@ What can put a player on a squad or take them off. Each hands over the player id first
    changed = { "esx:setJob", "esx:setDuty", "esx:setGroup" },
}
