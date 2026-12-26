--@ Garage, vault, trunk and key scripts the panel works with. Each block talks to the raven one; put the exports of
--@ another script in the bodies to use that one instead. running = false hides the parts of the panel that need it.
--@ A function that raises an error counts as failed

local function started(name)
    return GetResourceState(name) == "started"
end

Config.Garage = {
    running = function()
        return started("raven_garage")
    end,
    --@ A free plate for a given vehicle
    newPlate = function()
        return exports.raven_garage:newPlate()
    end,
    --@ Adds an owned vehicle. garage comes from Config.GiveGarage, expires is a unix time or nil. True when it was added
    add = function(identifier, plate, model, vehicleType, garage, expires, reason)
        return exports.raven_garage:addVehicle(identifier, plate, { model = model }, vehicleType, garage, { expires = expires, reason = reason })
    end,
    --@ Puts a vehicle back into a garage, also when it is out or impounded
    store = function(plate, garage)
        return exports.raven_garage:setGarage(plate, garage)
    end,
    remove = function(plate)
        return exports.raven_garage:removeVehicle(plate)
    end,
    impound = function(plate)
        return exports.raven_garage:impound(plate, "admin")
    end,
    --@ Moves a vehicle to another character, only while it still belongs to from
    move = function(plate, to, from)
        return exports.raven_garage:changeOwner(plate, to, from)
    end,
}

--@ kind is "items", "weapon" or "accounts". A box is { items = { [name] = count }, accounts = {}, weapons = {} } as
--@ raven_vault and raven_trunk return it
Config.Vault = {
    running = function()
        return started("raven_vault")
    end,
    --@ The vault staff gifts go into
    personal = function(identifier)
        return exports.raven_vault:personalId(identifier, "personal")
    end,
    --@ Ids of every personal vault of a character
    list = function(identifier)
        return exports.raven_vault:personalIds(identifier)
    end,
    read = function(id)
        return exports.raven_vault:getVault(id)
    end,
    fits = function(id, kind, name, amount)
        return exports.raven_vault:fits(id, kind, name, amount)
    end,
    add = function(id, kind, name, amount, extra)
        return exports.raven_vault:addItem(id, kind, name, amount, extra)
    end,
    remove = function(id, kind, name, amount)
        return exports.raven_vault:removeItem(id, kind, name, amount)
    end,
    --@ Takes one item out of every vault, or only counts it when dry. { stores = vaults that hold it, total }
    purge = function(kind, name, dry)
        return exports.raven_vault:purge(kind, name, dry)
    end,
}

--@ The same for trunks, by plate
Config.Trunk = {
    running = function()
        return started("raven_trunk")
    end,
    read = function(plate)
        return exports.raven_trunk:getTrunk(plate)
    end,
    add = function(plate, kind, name, amount, extra)
        return exports.raven_trunk:addItem(plate, kind, name, amount, extra)
    end,
    remove = function(plate, kind, name, amount)
        return exports.raven_trunk:removeItem(plate, kind, name, amount)
    end,
    purge = function(kind, name, dry)
        return exports.raven_trunk:purge(kind, name, dry)
    end,
}

--@ The clothes menu for staff. target is the player whose outfit is looked at first, or nil. True when it opened
Config.Clothes = {
    running = function()
        return started("raven_skin")
    end,
    open = function(playerId, target)
        return (exports.raven_skin:openStaff(playerId, target))
    end,
}

--@ Gives staff the key of a vehicle they spawned, for Config.VehicleKeyHours
Config.GiveVehicleKey = function(playerId, plate, hours)
    if started("raven_keys") then
        exports.raven_keys:giveKey(playerId, plate, hours * 3600)
    end
end
