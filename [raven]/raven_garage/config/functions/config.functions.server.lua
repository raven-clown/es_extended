Config.Hooks = Config.Hooks or {}

--@ Return false to stop a player using a garage, pound or store point. kind is "garage", "pound" or "store"
---@param playerId integer the server id of the player
---@param kind string "garage", "pound" or "store"
---@param def table its entry in config/garages, config/pounds or config/stores
---@return boolean|nil false refuses it
Config.Hooks.CanUse = function(playerId, kind, def)
    return true
end

--@ True when the player may not pay, give a vehicle away or open a trunk right now, for example while being robbed.
--@ The default asks raven_core's item guards. A stopped core or an error never blocks
---@param playerId integer the server id of the player
---@return boolean true while the player may not use items
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ Final price of a garage or pound action. Return 0 for free. player is the one Config.FrameworkPlayer builds
---@param player table the player as Config.FrameworkPlayer reads them
---@param kind string "garage" or "pound"
---@param action string "repair", "refuel", "retrieve" and so on
---@param price integer the price from the config
---@param def table its entry in config/garages or config/pounds
---@return integer the price that is taken, 0 for free
Config.Hooks.Price = function(player, kind, action, price, def)
    if kind == "pound" and action == "retrieve" and def.discount and player.count(def.discount.item) > 0 then
        return math.min(price, def.discount.price)
    end
    return price
end

--@ A new plate nobody uses yet, or nil. letters is how many letters the plate starts with, nil uses the default
---@param letters integer|nil how many letters it starts with, nil for the usual
---@return string|nil a plate nobody has, nil when there is none
Config.Hooks.GeneratePlate = function(letters)
    return exports.raven_core:generatePlate(letters)
end

--@ Will hooks run before something happens and before any money is taken. Return false to stop it, and a text or a key of
--@ config.locale.lua to say why: return false, "no_access". The hooks without Will run after it happened and was saved.
--@ def is the entry in config/garages, config/pounds or config/stores

--@ kind is "garage" or "pound"
---@param playerId integer the server id of the player
---@param kind string "garage" or "pound"
---@param plate string the plate of the vehicle
---@param def table its entry in config/garages or config/pounds
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSpawn = function(playerId, kind, plate, def)
    return true
end

---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param entity integer the handle of the entity
---@param kind string "garage" or "pound"
---@param def table its entry in config/garages or config/pounds
Config.Hooks.OnSpawned = function(playerId, plate, entity, kind, def)
end

--@ owner is false when the player only rents the vehicle, or when it is one of their group
---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param entity integer the handle of the entity
---@param def table the entry in config/stores
---@param owner boolean false for a rented vehicle or one of their group
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillStore = function(playerId, plate, entity, def, owner)
    return true
end

---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param garage string the name of the garage it is in now
---@param def table the entry in config/stores
---@param owner boolean false for a rented vehicle or one of their group
Config.Hooks.OnStored = function(playerId, plate, garage, def, owner)
end

--@ A pound sends the vehicle to a garage instead of spawning it. garage is the name of that garage
---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param garage string the name of the garage it goes to
---@param def table the entry in config/pounds
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSend = function(playerId, plate, garage, def)
    return true
end

---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param garage string the name of the garage it went to
---@param def table the entry in config/pounds
Config.Hooks.OnSent = function(playerId, plate, garage, def)
end

--@ service is "repair", "refuel" or "rename"
---@param playerId integer the server id of the player
---@param service string "repair", "refuel" or "rename"
---@param plate string the plate of the vehicle
---@param def table the entry in config/garages
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillService = function(playerId, service, plate, def)
    return true
end

---@param playerId integer the server id of the player
---@param service string "repair", "refuel" or "rename"
---@param plate string the plate of the vehicle
---@param def table the entry in config/garages
Config.Hooks.OnService = function(playerId, service, plate, def)
end

--@ Opening the trunk from the garage window
---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param def table the entry in config/garages
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillOpenTrunk = function(playerId, plate, def)
    return true
end

---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param def table the entry in config/garages
Config.Hooks.OnTrunkOpened = function(playerId, plate, def)
end

--@ The impound command. plate is nil for a vehicle without a readable plate
---@param playerId integer the server id of the player
---@param plate string|nil the plate of the vehicle, nil when nobody can read it
---@param entity integer the handle of the entity
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillImpound = function(playerId, plate, entity)
    return true
end

---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
Config.Hooks.OnImpounded = function(playerId, plate)
end
