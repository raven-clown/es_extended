Config.VehicleRules = Config.VehicleRules or {}
local Rules = Config.VehicleRules
local Logic = AllJobLogic

--@ Rules decide which vehicle may take the items of a job. Turn them on in Config.Trunk.rules
--@ (every job) or in a job's trunk = { rules = { ... } } (config.jobs.lua). The key is the name of
--@ a function below and the value is passed to it:
--@   rules = { boat = true }                      only boats
--@   rules = { bike = true, level = 10 }          only motorbikes, from job level 10
--@   rules = { models = { "rebel", "bison" } }    only these models
--@   rules = { block = { "adder", "zentorno" } }  any vehicle except these models
--@   rules = { vip = true }                       only for VIP card holders
--@ Every rule that is on must pass. In a job, car = false turns off a rule set in Config.Trunk.rules.
--@
--@ Each rule is function(vehicle, value, ctx) and returns true to allow the vehicle. Return false,
--@ or false and a reason, to skip it. The HUD shows the locale text trunk_<reason>, and the rule
--@ name is the reason when none is given. Edit the rules here or add your own, then use the new
--@ name in rules = { ... }.
--@   vehicle  { plate, model (hash), type, garage, stored, renter, where }
--@            type: "automobile", "bike", "boat", "heli", "plane", "trailer", "train", "submarine"
--@            garage: the raven_garage garage it was taken out of (where = "nearby") or is
--@            parked in (where = "garage"). stored: true while it is in a garage
--@            where: "nearby" for a vehicle parked close by, "garage" for one picked in the job board
--@   value    what the rule was set to in rules = { ... }
--@   ctx      { player (as in config.framework.server.lua), job (id), vip (bool), level (job level) }

--@ Cars only. rules = { car = true }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@return boolean
Rules.car = function(vehicle)
    return vehicle.type == "automobile"
end

--@ Motorbikes and bicycles only. rules = { bike = true }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@return boolean
Rules.bike = function(vehicle)
    return vehicle.type == "bike"
end

--@ Boats only. rules = { boat = true }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@return boolean
Rules.boat = function(vehicle)
    return vehicle.type == "boat"
end

--@ Helicopters and planes only. rules = { air = true }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@return boolean
Rules.air = function(vehicle)
    return vehicle.type == "heli" or vehicle.type == "plane"
end

--@ Any of these vehicle types. rules = { types = { "automobile", "bike" } }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@param list string[] the types that may
---@return boolean
Rules.types = function(vehicle, list)
    return Logic.listHas(list, vehicle.type)
end

--@ Only these models. rules = { models = { "rebel", "bison" } }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@param list string[] the models that may
---@return boolean
Rules.models = function(vehicle, list)
    return Logic.modelIn(list, vehicle.model, joaat)
end

--@ Every model except these. rules = { block = { "adder", "zentorno" } }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@param list string[] the models that may not
---@return boolean
Rules.block = function(vehicle, list)
    return not Logic.modelIn(list, vehicle.model, joaat)
end

--@ Only vehicles taken out of, or parked in, one of these raven_garage garages.
--@ rules = { garages = { "mine_lot" } }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@param list string[] the names of the garages
---@return boolean
Rules.garages = function(vehicle, list)
    return Logic.listHas(list, vehicle.garage)
end

--@ A nearby vehicle must have been taken out of a garage, not spawned some other way.
--@ rules = { from_garage = true }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@return boolean
Rules.from_garage = function(vehicle)
    return vehicle.where == "garage" or (vehicle.stored == false and vehicle.garage ~= nil)
end

--@ Only for players holding the VIP card (Config.Vip). rules = { vip = true }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@param ctx table { player, job, vip, level }
---@return boolean
Rules.vip = function(vehicle, _, ctx)
    return ctx.vip == true
end

--@ From this job level. rules = { level = 10 }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@param min integer the lowest level that may
---@param ctx table { player, job, vip, level }
---@return boolean
Rules.level = function(vehicle, min, ctx)
    return (tonumber(ctx.level) or 0) >= (tonumber(min) or 0)
end

--@ No rented vehicles. rules = { no_rental = true }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@return boolean
Rules.no_rental = function(vehicle)
    return vehicle.renter == nil
end

--@ Plates that start with this text. rules = { plate = "JOB" }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@param prefix string what the plate starts with
---@return boolean
Rules.plate = function(vehicle, prefix)
    prefix = tostring(prefix):upper()
    return vehicle.plate:sub(1, #prefix) == prefix
end

--@ The player must hold this item. rules = { item = "work_permit" }
---@param vehicle table { plate, model, type, garage, stored, renter, where }
---@param name string the name of the item
---@param ctx table { player, job, vip, level }
---@return boolean
Rules.item = function(vehicle, name, ctx)
    return ctx.player.count(name) > 0
end
