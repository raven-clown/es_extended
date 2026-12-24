Config.Hooks = Config.Hooks or {}

--@ Return false to stop a player using a garage, pound or store point. kind is "garage", "pound" or "store"
Config.Hooks.CanUse = function(playerId, kind, def)
    return true
end

--@ True when the player may not pay, give a vehicle away or open a trunk right now, for example while being robbed.
--@ The default asks raven_core's item guards. A stopped core or an error never blocks
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ Final price of a garage or pound action. Return 0 for free. player is the one Config.FrameworkPlayer builds
Config.Hooks.Price = function(player, kind, action, price, def)
    if kind == "pound" and action == "retrieve" and def.discount and player.count(def.discount.item) > 0 then
        return math.min(price, def.discount.price)
    end
    return price
end

--@ A new plate nobody uses yet, or nil. letters is how many letters the plate starts with, nil uses the default
Config.Hooks.GeneratePlate = function(letters)
    return exports.raven_core:generatePlate(letters)
end

--@ Will hooks run before something happens and before any money is taken. Return false to stop it, and a text or a key of
--@ config.locale.lua to say why: return false, "no_access". The hooks without Will run after it happened and was saved.
--@ def is the entry in config/garages, config/pounds or config/stores

--@ kind is "garage" or "pound"
Config.Hooks.WillSpawn = function(playerId, kind, plate, def)
    return true
end

Config.Hooks.OnSpawned = function(playerId, plate, entity, kind, def)
end

--@ owner is false when the player only rents the vehicle, or when it is one of their group
Config.Hooks.WillStore = function(playerId, plate, entity, def, owner)
    return true
end

Config.Hooks.OnStored = function(playerId, plate, garage, def, owner)
end

--@ A pound sends the vehicle to a garage instead of spawning it. garage is the name of that garage
Config.Hooks.WillSend = function(playerId, plate, garage, def)
    return true
end

Config.Hooks.OnSent = function(playerId, plate, garage, def)
end

--@ service is "repair", "refuel" or "rename"
Config.Hooks.WillService = function(playerId, service, plate, def)
    return true
end

Config.Hooks.OnService = function(playerId, service, plate, def)
end

--@ Opening the trunk from the garage window
Config.Hooks.WillOpenTrunk = function(playerId, plate, def)
    return true
end

Config.Hooks.OnTrunkOpened = function(playerId, plate, def)
end

--@ The impound command. plate is nil for a vehicle without a readable plate
Config.Hooks.WillImpound = function(playerId, plate, entity)
    return true
end

Config.Hooks.OnImpounded = function(playerId, plate)
end
