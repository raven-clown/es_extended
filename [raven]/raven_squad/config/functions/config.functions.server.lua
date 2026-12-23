Config.Hooks = Config.Hooks or {}

--@ The name on the map. person is what Config.FrameworkPerson returned, nil without a character
Config.Hooks.Name = function(playerId, person)
    if Config.Name == "character" and GetResourceState("raven_playersname") == "started" then
        return exports.raven_playersname:getName(playerId, "character")
    end
    return Config.Name == "character" and person and person.name or GetPlayerName(playerId)
end

--@ Is this player down. Asked for every member once an update, so keep it short
Config.Hooks.Dead = function(playerId, ped)
    return Player(playerId).state.isDead == true or GetEntityHealth(ped) <= 0
end

--@ Return true to keep a member off the map, for staff who hide or a member without a tracker. Asked as often as Dead.
--@ Nothing about them is sent, not even the name.
--@ Config.Hooks.Hidden = function(playerId, ped, squad)
--@     return exports.raven_playersname:isHidden(playerId)
--@ end

--@ Is this player on the squad. It may wait for a database and always has to answer, nothing counts as no. fits is what its rule says. Runs when the job, duty or group of the player changes,
--@ and when a script calls exports.raven_squad:refresh(playerId)
--@ Config.Hooks.IsMember = function(playerId, squad, fits, person)
--@     return fits
--@ end

--@ A player came to a squad or left it
Config.Hooks.OnMember = function(playerId, squad, joined)
end
