--@ Garage, vault, trunk and key scripts the panel works with. Each block talks to the raven one; put the exports of
--@ another script in the bodies to use that one instead. running = false hides the parts of the panel that need it.
--@ A function that raises an error counts as failed

local function started(name)
    return GetResourceState(name) == "started"
end

Config.Garage = {
    ---@return boolean
    running = function()
        return started("raven_garage")
    end,
    --@ A free plate for a given vehicle
    ---@return string|nil
    newPlate = function()
        return exports.raven_garage:newPlate()
    end,
    --@ Adds an owned vehicle. garage comes from Config.GiveGarage, expires is a unix time or nil. True when it was added
    ---@param identifier string the identifier of the character
    ---@param plate string the plate of the vehicle
    ---@param model integer|string the model
    ---@param vehicleType string one of the types of raven_garage
    ---@param garage string the name of the garage
    ---@param expires integer|nil when it goes away, seconds since 1970
    ---@param reason string what the log says
    ---@return boolean
    add = function(identifier, plate, model, vehicleType, garage, expires, reason)
        return exports.raven_garage:addVehicle(identifier, plate, { model = model }, vehicleType, garage, { expires = expires, reason = reason })
    end,
    --@ Puts a vehicle back into a garage, also when it is out or impounded
    ---@param plate string the plate of the vehicle
    ---@param garage string the name of the garage
    ---@return boolean
    store = function(plate, garage)
        return exports.raven_garage:setGarage(plate, garage)
    end,
    ---@param plate string the plate of the vehicle
    ---@return boolean
    remove = function(plate)
        return exports.raven_garage:removeVehicle(plate)
    end,
    ---@param plate string the plate of the vehicle
    ---@return boolean
    impound = function(plate)
        return exports.raven_garage:impound(plate, "admin")
    end,
    --@ Moves a vehicle to another character, only while it still belongs to from
    ---@param plate string the plate of the vehicle
    ---@param to string the identifier of the new owner
    ---@param from string the identifier of the owner now
    ---@return boolean
    move = function(plate, to, from)
        return exports.raven_garage:changeOwner(plate, to, from)
    end,
}

--@ kind is "items", "weapon" or "accounts". A box is { items = { [name] = count }, accounts = {}, weapons = {} } as
--@ raven_vault and raven_trunk return it
Config.Vault = {
    ---@return boolean
    running = function()
        return started("raven_vault")
    end,
    --@ The vault staff gifts go into
    ---@param identifier string the identifier of the character
    ---@return string|nil the id of the vault
    personal = function(identifier)
        return exports.raven_vault:personalId(identifier, "personal")
    end,
    --@ Ids of every personal vault of a character
    ---@param identifier string the identifier of the character
    ---@return string[] the ids of the vaults
    list = function(identifier)
        return exports.raven_vault:personalIds(identifier)
    end,
    ---@param id string the id of the vault
    ---@return table|nil { items, accounts and so on }, nil when there is none
    read = function(id)
        return exports.raven_vault:getVault(id)
    end,
    ---@param id string the id of the vault
    ---@param kind string "items", "accounts" or "weapon"
    ---@param name string its name
    ---@param amount integer how much
    ---@return boolean
    fits = function(id, kind, name, amount)
        return exports.raven_vault:fits(id, kind, name, amount)
    end,
    ---@param id string the id of the vault
    ---@param kind string "items", "accounts" or "weapon"
    ---@param name string its name
    ---@param amount integer how much
    ---@param extra table|nil what belongs to a weapon
    ---@return boolean
    add = function(id, kind, name, amount, extra)
        return exports.raven_vault:addItem(id, kind, name, amount, extra)
    end,
    ---@param id string the id of the vault
    ---@param kind string "items", "accounts" or "weapon"
    ---@param name string its name
    ---@param amount integer how much
    ---@return boolean
    remove = function(id, kind, name, amount)
        return exports.raven_vault:removeItem(id, kind, name, amount)
    end,
    --@ Takes one item out of every vault, or only counts it when dry. { stores = vaults that hold it, total }
    ---@param kind string "items", "accounts" or "weapon"
    ---@param name string its name
    ---@param dry boolean true only counts
    ---@return table { stores, total }
    purge = function(kind, name, dry)
        return exports.raven_vault:purge(kind, name, dry)
    end,
}

--@ The same for trunks, by plate
Config.Trunk = {
    ---@return boolean
    running = function()
        return started("raven_trunk")
    end,
    ---@param plate string the plate of the vehicle
    ---@return table|nil { items, accounts and so on }, nil when there is none
    read = function(plate)
        return exports.raven_trunk:getTrunk(plate)
    end,
    ---@param plate string the plate of the vehicle
    ---@param kind string "items", "accounts" or "weapon"
    ---@param name string its name
    ---@param amount integer how much
    ---@param extra table|nil what belongs to a weapon
    ---@return boolean
    add = function(plate, kind, name, amount, extra)
        return exports.raven_trunk:addItem(plate, kind, name, amount, extra)
    end,
    ---@param plate string the plate of the vehicle
    ---@param kind string "items", "accounts" or "weapon"
    ---@param name string its name
    ---@param amount integer how much
    ---@return boolean
    remove = function(plate, kind, name, amount)
        return exports.raven_trunk:removeItem(plate, kind, name, amount)
    end,
    ---@param kind string "items", "accounts" or "weapon"
    ---@param name string its name
    ---@param dry boolean true only counts
    ---@return table { stores, total }
    purge = function(kind, name, dry)
        return exports.raven_trunk:purge(kind, name, dry)
    end,
}

--@ The clothes menu for staff. target is the player whose outfit is looked at first, or nil. True when it opened
Config.Clothes = {
    ---@return boolean
    running = function()
        return started("raven_skin")
    end,
    ---@param playerId integer the server id of the player
    ---@param target integer the server id of the player who gets dressed
    ---@return boolean
    open = function(playerId, target)
        return (exports.raven_skin:openStaff(playerId, target))
    end,
}

--@ Gives staff the key of a vehicle they spawned, for Config.VehicleKeyHours
---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param hours number how long the key works
Config.GiveVehicleKey = function(playerId, plate, hours)
    if started("raven_keys") then
        exports.raven_keys:giveKey(playerId, plate, hours * 3600)
    end
end
