--@ Event names of your framework
Config.EventRoute = {
    notify = "esx:showNotification",
    playerLoaded = "esx:playerLoaded",
    playerLogout = "esx:playerLogout",
    --@ The same on the client
    clientLogout = "esx:onPlayerLogout",
    --@ What can change the tag of a player or a rule about them. Each hands over the player id first
    changed = { "esx:setJob", "esx:setDuty", "esx:setGroup" },
    --@ (playerId, item) on the server, for Config.Item
    itemRemoved = "esx:onRemoveInventoryItem",
}

--@ Names in your voice resource. The client hears from it who talks, raven_radiolist sends nothing for that
Config.VoiceRoute = {
    resource = "pma-voice",
    --@ The state of a player that holds the number of the channel
    state = "radioChannel",
    --@ Server event (channel) with which a client asks for a channel by itself
    request = "pma-voice:setPlayerRadio",
    --@ Command that lets go of the talk key, before the radio opens and before a player is taken off a channel
    release = "-radiotalk",
    --@ Client event (playerId, talking) for everyone on the channel
    talking = "pma-voice:setTalkingOnRadio",
    --@ Client event ({ [playerId] = talking }) for a player who comes to a channel
    joined = "pma-voice:syncRadioData",
    --@ Client events (playerId) for the others on the channel. Who comes or goes is quiet until the next talking
    added = "pma-voice:addPlayerToRadio",
    removed = "pma-voice:removePlayerFromRadio",
    --@ Client event (talking) of the player themself
    self = "pma-voice:radioActive",
}
