Config.Hooks = Config.Hooks or {}

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "cannot". The other hooks run after it happened. gang = { id, type, name, tag, color, tier, members, leader },
--@ actor = { source, identifier, name, council, script }, source is nil for a script

--@ Before the window opens. page is "mine", "board", "rank", "story" or "council"
Config.Hooks.CanOpen = function(playerId, page)
    return true
end

--@ The place for a list of words nobody may use. gang is nil for a new one
Config.Hooks.WillName = function(actor, name, tag, gang)
    return true
end

--@ Before a gang is founded. fields = { type, tier, name, tag, color, shape, logo, most }
Config.Hooks.WillCreate = function(actor, fields)
    return true
end

Config.Hooks.Created = function(gang, actor)
end

--@ Before somebody joins, asked when they say yes and for the council too
Config.Hooks.WillJoin = function(gang, identifier, playerId, actor)
    return true
end

Config.Hooks.Joined = function(gang, identifier, playerId, actor)
end

--@ Before somebody leaves or is taken out. why is "left" or "kicked"
Config.Hooks.WillLeave = function(gang, identifier, why, actor)
    return true
end

--@ why is "left", "kicked" or "disbanded"
Config.Hooks.Left = function(gang, identifier, playerId, why, actor)
end

Config.Hooks.RankChanged = function(gang, identifier, playerId, rank, reserve, actor)
end

--@ what is a list of what changed: { name = { "old", "new" }, tier = { "B", "A" } }
Config.Hooks.Changed = function(gang, what, actor)
end

--@ Before a gang is disbanded. The place to look whether something of it is still in use
Config.Hooks.WillDisband = function(gang, actor)
    return true
end

Config.Hooks.Disbanded = function(gang, actor)
end

Config.Hooks.Restored = function(gang, actor)
end

--@ The days are over and the council can not bring it back any more
Config.Hooks.Removed = function(gang)
end

--@ Before a vehicle goes into a gang. give is true when it will belong to the gang
Config.Hooks.WillPutCar = function(gang, plate, give, actor)
    return true
end

--@ Before something is bought for tickets. thing = { kind = "item", "account", "weapon" or "vehicle", name, count, price, to }, to is
--@ "gang" or "buyer"
Config.Hooks.WillBuy = function(gang, thing, actor)
    return true
end

Config.Hooks.Bought = function(gang, thing, actor)
end

--@ Before a member signs for the welfare
Config.Hooks.WillSign = function(gang, identifier, playerId)
    return true
end

--@ True when the player is dead
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end
