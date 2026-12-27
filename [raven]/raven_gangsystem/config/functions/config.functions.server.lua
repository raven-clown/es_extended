Config.Hooks = Config.Hooks or {}

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "cannot". The other hooks run after it happened. gang = { id, type, name, tag, color, tier, members, leader },
--@ actor = { source, identifier, name, council, script }, source is nil for a script

--@ Before the window opens. page is "mine", "board", "rank", "story" or "council"
---@param playerId integer the server id of the player
---@param page string "mine", "board", "rank", "story" or "council"
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(playerId, page)
    return true
end

--@ The place for a list of words nobody may use. gang is nil for a new one
---@param actor table { source, identifier, name, council, script }
---@param name string the name they want
---@param tag string the tag they want
---@param gang table|nil { id, type, name, tag and so on }, nil for a new one
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillName = function(actor, name, tag, gang)
    return true
end

--@ Before a gang is founded. fields = { type, tier, name, tag, color, shape, logo, most }
---@param actor table { source, identifier, name, council, script }
---@param fields table { type, tier, name, tag, color, shape, logo, most }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCreate = function(actor, fields)
    return true
end

---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param actor table { source, identifier, name, council, script }
Config.Hooks.Created = function(gang, actor)
end

--@ Before somebody joins, asked when they say yes and for the council too
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param identifier string the identifier of the character
---@param playerId integer|nil the server id of the player, nil when they are not here
---@param actor table { source, identifier, name, council, script }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillJoin = function(gang, identifier, playerId, actor)
    return true
end

---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param identifier string the identifier of the character
---@param playerId integer|nil the server id of the player, nil when they are not here
---@param actor table { source, identifier, name, council, script }
Config.Hooks.Joined = function(gang, identifier, playerId, actor)
end

--@ Before somebody leaves or is taken out. why is "left" or "kicked"
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param identifier string the identifier of the character
---@param why string "left" or "kicked"
---@param actor table { source, identifier, name, council, script }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillLeave = function(gang, identifier, why, actor)
    return true
end

--@ why is "left", "kicked" or "disbanded"
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param identifier string the identifier of the character
---@param playerId integer|nil the server id of the player, nil when they are not here
---@param why string "left", "kicked" or "disbanded"
---@param actor table { source, identifier, name, council, script }
Config.Hooks.Left = function(gang, identifier, playerId, why, actor)
end

---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param identifier string the identifier of the character
---@param playerId integer|nil the server id of the player, nil when they are not here
---@param rank integer the number of the rank, 1 is the leader
---@param reserve boolean true for a reserve
---@param actor table { source, identifier, name, council, script }
Config.Hooks.RankChanged = function(gang, identifier, playerId, rank, reserve, actor)
end

--@ what is a list of what changed: { name = { "old", "new" }, tier = { "B", "A" } }
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param what table<string, table> { name = { "old", "new" } }
---@param actor table { source, identifier, name, council, script }
Config.Hooks.Changed = function(gang, what, actor)
end

--@ Before a gang is disbanded. The place to look whether something of it is still in use
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param actor table { source, identifier, name, council, script }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillDisband = function(gang, actor)
    return true
end

---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param actor table { source, identifier, name, council, script }
Config.Hooks.Disbanded = function(gang, actor)
end

---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param actor table { source, identifier, name, council, script }
Config.Hooks.Restored = function(gang, actor)
end

--@ The days are over and the council can not bring it back any more
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
Config.Hooks.Removed = function(gang)
end

--@ Before a vehicle goes into a gang. give is true when it will belong to the gang
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param plate string the plate of the vehicle
---@param give boolean true when it will belong to the gang
---@param actor table { source, identifier, name, council, script }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPutCar = function(gang, plate, give, actor)
    return true
end

--@ Before something is bought for tickets. thing = { kind = "item", "account", "weapon" or "vehicle", name, count, price, to }, to is
--@ "gang" or "buyer"
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param thing table { kind, name, count, price, to }
---@param actor table { source, identifier, name, council, script }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillBuy = function(gang, thing, actor)
    return true
end

---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param thing table { kind, name, count, price, to }
---@param actor table { source, identifier, name, council, script }
Config.Hooks.Bought = function(gang, thing, actor)
end

--@ Before a member signs for the welfare
---@param gang table { id, type, name, tag, tier, color, shape, logo, members, reserves, leader, created, protected, marks }
---@param identifier string the identifier of the character
---@param playerId integer the server id of the player
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSign = function(gang, identifier, playerId)
    return true
end

--@ True when the player is dead
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end
