TrunkRules = {}

local PLATE_MAX <const> = 12

local function trim(text)
    return (tostring(text):gsub("^%s*(.-)%s*$", "%1"))
end

---@return string|nil the plate the way trunks are stored
function TrunkRules.plate(plate)
    if type(plate) ~= "string" then
        return nil
    end
    plate = string.upper(trim(plate))
    if plate == "" or #plate > PLATE_MAX then
        return nil
    end
    return plate
end

local function modelKey(model, hash)
    if type(model) == "string" then
        model = hash(model)
    end
    model = math.tointeger(model)
    return model and model & 0xFFFFFFFF or nil
end

--@ Config.Capacity with models keyed by hash and plates in stored form
function TrunkRules.caps(capacity, hash)
    local models, plates = {}, {}
    for model, size in pairs(capacity.models or {}) do
        local key = modelKey(model, hash)
        if key then
            models[key] = size
        end
    end
    for plate, size in pairs(capacity.plates or {}) do
        plates[string.upper(trim(plate))] = size
    end
    return { default = capacity.default, types = capacity.types or {}, models = models, plates = plates, hash = hash }
end

--@ Config.Capacity.slots: one number for every vehicle, or a table built like Config.Capacity
function TrunkRules.slotCaps(slots, hash)
    if type(slots) == "table" then
        return TrunkRules.caps(slots, hash)
    end
    return TrunkRules.caps({ default = tonumber(slots) }, hash)
end

--@ Config.SpecialRules with models keyed by hash and plates in stored form
function TrunkRules.specials(list, hash)
    local out = {}
    for i, entry in ipairs(list or {}) do
        local models, types, plates = {}, {}, {}
        for _, model in ipairs(entry.models or {}) do
            models[modelKey(model, hash) or 0] = true
        end
        for _, vtype in ipairs(entry.types or {}) do
            types[vtype] = true
        end
        for _, plate in ipairs(entry.plates or {}) do
            plates[TrunkRules.plate(plate) or ""] = true
        end
        out[i] = { models = models, types = types, plates = plates, hash = hash }
    end
    return out
end

---@return integer|nil the place of the first entry that matches
function TrunkRules.specialOf(specials, plate, model, vtype)
    for i = 1, #specials do
        local entry = specials[i]
        local key = model and modelKey(model, entry.hash)
        if entry.plates[plate] or (key and entry.models[key]) or (vtype and entry.types[vtype]) then
            return i
        end
    end
    return nil
end

--@ What is wrong with the vehicle right now. The state is asked only when a rule needs it
---@param rules table|nil Config.Vehicle
---@param state { engine: fun(): number, occupied: fun(): boolean, speed: fun(): number }
---@return "wrecked"|"occupied"|"moving"|nil
function TrunkRules.unusable(rules, state)
    if not rules then
        return nil
    end
    if rules.wrecked == false and state.engine() <= 0 then
        return "wrecked"
    end
    if rules.occupied == false and state.occupied() then
        return "occupied"
    end
    if rules.maxSpeed and state.speed() > rules.maxSpeed then
        return "moving"
    end
    return nil
end

local function sizeOf(caps, plate, model, vtype)
    local key = model and modelKey(model, caps.hash)
    return caps.plates[plate] or (key and caps.models[key]) or (vtype and caps.types[vtype]) or caps.default
end

--@ What a trunk without a limit holds, for scripts that count with the capacity
TrunkRules.ENDLESS = 1000000000

---@return number|nil capacity 0 or nil is no trunk, ENDLESS is no limit (-1 in the config)
function TrunkRules.capacityOf(caps, plate, model, vtype)
    local size = sizeOf(caps, plate, model, vtype)
    return size and size < 0 and TrunkRules.ENDLESS or size
end

---@return integer|nil slots nil is no limit
function TrunkRules.slotsOf(caps, plate, model, vtype)
    local slots = tonumber(sizeOf(caps, plate, model, vtype))
    return slots and slots > 0 and math.floor(slots) or nil
end

--@ who = { identifier, job, admin = function }. locked is asked only when it matters
---@return "owner"|"admin"|"job"|"unlocked"|nil
function TrunkRules.via(access, who, owner, locked)
    if access.owner and owner and owner == who.identifier then
        return "owner"
    end
    if access.admin and who.admin() then
        return "admin"
    end
    if not owner and not access.unowned then
        return nil
    end
    local rule = access.jobs and access.jobs[who.job]
    if rule == "locked" then
        return "job"
    end
    if not locked() and (access.unlocked or rule == "unlocked") then
        return "unlocked"
    end
    return nil
end

--@ Is the right a trunk was opened with still held
function TrunkRules.still(access, who, via, locked)
    if via == "owner" or via == "remote" then
        return true
    end
    if via == "admin" then
        return who.admin()
    end
    local rule = access.jobs and access.jobs[who.job]
    if via == "job" then
        return rule == "locked"
    end
    return not locked() and (access.unlocked or rule == "unlocked") == true
end

--@ How many of count go into free space when each takes per. per 0 takes no space
function TrunkRules.room(count, free, per)
    if per <= 0 then
        return count
    end
    return math.min(count, math.max(0, math.floor(free / per + 1e-9)))
end

--@ How many of count a player can still carry. freeWeight and owned are asked only when the item needs them
function TrunkRules.fits(count, item, freeWeight, owned)
    if not item then
        return 0
    end
    local fit = count
    if item.weight and item.weight > 0 then
        fit = math.min(fit, math.floor(freeWeight() / item.weight))
    end
    if item.limit and item.limit >= 0 then
        fit = math.min(fit, item.limit - owned())
    end
    return math.max(0, fit)
end
