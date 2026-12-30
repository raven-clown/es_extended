local Store, Near, Staff, Work = GardenStore, GardenNear, GardenStaff, GardenWork
local settings <const> = GardenSetup.settings

local function standing(id)
    local plant = Store.plants[math.tointeger(tonumber(id)) or 0]
    return plant and not plant.hidden and plant or nil
end

local function identifierOf(who)
    if type(who) == "string" and not tonumber(who) then
        return who
    end
    local player = Config.FrameworkPlayer(math.tointeger(tonumber(who)) or 0)
    return player and player.identifier or nil
end

---@return boolean true once the plants are there
exports("isReady", function()
    return Work.ready
end)

---@return table|nil { id, kind, label, owner, name, coords, percent, grown, water, left, fertiliser, field, age }
exports("getPlant", function(id)
    local plant = standing(id)
    return plant and Store.view(plant) or nil
end)

---@param who integer|string a player id or an identifier
---@return table[]
exports("getPlants", function(who)
    local identifier, out = identifierOf(who), {}
    if identifier and Store.countOf(identifier) > 0 then
        for _, plant in pairs(Store.plants) do
            if plant.owner == identifier and not plant.hidden then
                out[#out + 1] = Store.view(plant)
            end
        end
    end
    return out
end)

---@param who integer|string a player id or an identifier
---@return integer count, integer|nil most nil for somebody who is not here
exports("countPlants", function(who)
    local identifier = identifierOf(who)
    local player = identifier and Config.FrameworkPlayerOf(identifier)
    return identifier and Store.countOf(identifier) or 0, player and Work.most(player.source, player) or nil
end)

---@param radius number up to 200 metres
---@return table[]
exports("getNear", function(coords, radius)
    local at, out = GardenCheck.xyz(coords), {}
    if at then
        Store.grid.near(at.x, at.y, at.z, math.min(tonumber(radius) or 10.0, 200.0), function(plant)
            if not plant.hidden then
                out[#out + 1] = Store.view(plant)
            end
        end)
    end
    return out
end)

---@return string|nil "plant", "water", "feed", "harvest" or "refill"
exports("getWork", function(playerId)
    return Work.of(tonumber(playerId))
end)

---@return boolean stopped
exports("stopWork", function(playerId)
    playerId = tonumber(playerId)
    if not Work.of(playerId) then
        return false
    end
    Work.stop(playerId)
    return true
end)

--@ Waters a plant without a can
---@param seconds integer|nil how long the water lasts, a full watering without it
---@return boolean
exports("water", function(id, seconds)
    local plant = standing(id)
    if not plant or not GardenMoves.free(plant) or Store.plants[plant.id] ~= plant then
        return false
    end
    local full = settings.kinds[plant.kind].full
    Store.settle(plant)
    plant.water = math.max(0, math.min(full, (tonumber(seconds) or full) // 1))
    Store.changed(plant)
    Near.tell(plant)
    return true
end)

--@ Fertilises a plant without taking the item from anybody. true once it is written down
---@param item string one of Config.Fertilisers
---@return boolean
exports("fertilise", function(id, item)
    local plant, food = standing(id), settings.foodOf[item]
    if not plant or not food or not GardenMoves.free(plant) or Store.plants[plant.id] ~= plant or plant.food > 0 or Store.isGrown(plant) then
        return false
    end
    Store.settle(plant)
    plant.hold = true
    local ok, err = pcall(Config.DatabaseFeed, plant.id, item, plant.at, plant.grown, plant.water)
    plant.hold = nil
    if not ok then
        Store.changed(plant)
        Console.error("database", "the fertiliser of plant %d could not be written down: %s", plant.id, tostring(err))
        return false
    end
    plant.food = food
    Store.dress(plant)
    Store.changed(plant)
    Near.tell(plant)
    return true
end)

--@ Staff can restore it with the command as long as Config.Staff.keep says
---@return boolean
exports("remove", function(id)
    local by = GetInvokingResource()
    local plant = standing(id)
    return plant ~= nil and Staff.remove({ plant }, by) == 1
end)

---@return boolean
exports("restore", function(id)
    id = math.tointeger(tonumber(id))
    return id ~= nil and Work.ready and Staff.restore(function(row)
        return row.id == id
    end) == 1
end)
