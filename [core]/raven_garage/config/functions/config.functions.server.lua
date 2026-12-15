Config.Hooks = Config.Hooks or {}

--@ Return false to stop a player using a garage, pound or store point. kind is "garage", "pound" or "store"
Config.Hooks.CanUse = function(playerId, kind, def)
    return true
end

--@ True when the player may not pay, give a vehicle away or open a trunk right now, for example while being robbed.
--@ The default asks es_extended's item guards. A stopped core or an error never blocks
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.es_extended:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ Final price of a garage or pound action. Return 0 for free
Config.Hooks.Price = function(xPlayer, kind, action, price, def)
    if kind == "pound" and action == "retrieve" and def.discount then
        local item = xPlayer.getInventoryItem(def.discount.item)
        if item and item.count > 0 then
            return math.min(price, def.discount.price)
        end
    end
    return price
end

--@ Runs after a vehicle is spawned from a garage or pound
Config.Hooks.OnSpawned = function(playerId, plate, entity, kind)
end

--@ Runs after a vehicle is stored
Config.Hooks.OnStored = function(playerId, plate, garage)
end
