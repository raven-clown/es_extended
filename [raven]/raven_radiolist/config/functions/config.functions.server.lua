Config.Hooks = Config.Hooks or {}

--@ The name in the list. person is what Config.FrameworkPerson returned
Config.Hooks.Name = function(playerId, person)
    if Config.Name == "character" and GetResourceState("raven_playersname") == "started" then
        return exports.raven_playersname:getName(playerId, "character")
    end
    return Config.Name == "character" and person.name or GetPlayerName(playerId)
end

--@ Return true to keep a player out of the lists of the others. After it would answer differently call
--@ exports.raven_radiolist:refresh(playerId)
--@ Config.Hooks.Hidden = function(playerId, channel, person)
--@     return exports.raven_playersname:isHidden(playerId)
--@ end

--@ Asked when a player chose a channel, not when a script put them on it or let them in. Return false to refuse,
--@ and the key of a text in config.locale.lua or a text that says why
Config.Hooks.CanJoin = function(playerId, channel, person)
    return true
end

--@ A player came to a channel or left it. channel is the new one and before the old one, nil for none
Config.Hooks.OnChannel = function(playerId, channel, before)
end
