GardenStore = {}

--@ Every plant that stands somewhere. Nothing here runs by itself: how far a plant is comes from Growth when somebody asks

local Store, Growth, Clock, Wire = GardenStore, GardenGrowth, GardenClock, GardenWire
local settings <const> = GardenSetup.settings
local BLOCK <const> = 1000

--@ The squares are as large as the plants are seen, so the nine around a player hold everything they can see
Store.grid = GardenGrid.new(settings.draw.distance)
Store.plants = {}

local grid, plants = Store.grid, Store.plants
local owners, numbers, fields = {}, {}, {}
local dirty, packed = {}, {}
local count, given = 0, 0
local ids, taken = 0, 0
local reserving <const> = RavenLocks.new()

---@param identifier string
---@return integer number Stands for the player on the way to the clients, until the resource stops
function Store.number(identifier)
    local number = numbers[identifier]
    if not number then
        given = given + 1
        number = given
        numbers[identifier] = number
    end
    return number
end

---@return integer
function Store.count()
    return count
end

---@return integer
function Store.countOf(identifier)
    return owners[identifier] or 0
end

---@return integer
function Store.countIn(zone)
    return fields[zone.index] or 0
end

function Store.startIds(state, highest)
    ids = math.max(state.ids, highest)
    taken = ids
end

--@ The number of a new plant. No number is ever used twice, a mark of a player from an earlier plant would count for the new one
---@return integer
function Store.nextId()
    if ids >= taken then
        reserving.run({ "ids" }, function()
            if ids >= taken then
                local till = taken + BLOCK
                Config.DatabaseIds(till)
                taken = till
            end
        end)
    end
    ids = ids + 1
    return ids
end

--@ Gives a plant what the config says for it right now
function Store.dress(plant)
    plant.number = Store.number(plant.owner)
    plant.zone = GardenZones.at(settings.zones, plant.x, plant.y, plant.z)
    plant.rate = GardenSettings.rate(settings, plant.food, plant.zone)
    return plant
end

local function tally(plant, by)
    count = count + by
    local left = (owners[plant.owner] or 0) + by
    owners[plant.owner] = left > 0 and left or nil
    if plant.zone then
        fields[plant.zone.index] = (fields[plant.zone.index] or 0) + by
    end
end

function Store.add(plant)
    plants[plant.id] = plant
    packed[grid.add(plant)] = nil
    tally(plant, 1)
end

function Store.remove(plant)
    if plants[plant.id] ~= plant then
        return
    end
    plants[plant.id], dirty[plant.id] = nil, nil
    packed[grid.remove(plant)] = nil
    tally(plant, -1)
end

--@ Reading them failed halfway and starts over
function Store.empty()
    for _, list in ipairs({ plants, grid.cells, owners, fields, dirty, packed }) do
        for key in pairs(list) do
            list[key] = nil
        end
    end
    count = 0
end

---@return integer grown, integer water as they are now
function Store.look(plant, now)
    local kind = settings.kinds[plant.kind]
    return Growth.at(plant.at, plant.grown, plant.water, now or Clock.now(), kind.need, plant.rate, kind.full, Clock.rains)
end

--@ Writes down how far it is, before something about it changes
function Store.settle(plant)
    local now = Clock.now()
    plant.grown, plant.water = Store.look(plant, now)
    plant.at = now
end

--@ save = false leaves the writing to somebody else
function Store.changed(plant, save)
    packed[grid.keyAt(plant.x, plant.y)] = nil
    if save ~= false then
        dirty[plant.id] = plant
    end
end

---@return boolean
function Store.isGrown(plant)
    return Store.look(plant) >= settings.kinds[plant.kind].need
end

local function pack(plant, now)
    local grown, water = Store.look(plant, now)
    return Wire.pack(plant, grown, now, water)
end

function Store.pack(plant)
    return pack(plant, Clock.now())
end

--@ The plants of a square as they travel. The text is kept until one of them changes, so a hundred players who walk in cost one
---@return string|nil
function Store.cell(key)
    local cell = grid.cells[key]
    if not cell then
        return nil
    end
    local text = packed[key]
    if not text then
        local parts, now = {}, Clock.now()
        for _, plant in pairs(cell) do
            if not plant.hidden then
                parts[#parts + 1] = pack(plant, now)
            end
        end
        text = table.concat(parts)
        packed[key] = text
    end
    return text ~= "" and text or nil
end

--@ The text of a square is only right as long as the weather stays
function Store.weather()
    packed = {}
end

--@ What others get to see of a plant
---@return table
function Store.view(plant)
    local kind, now = settings.kinds[plant.kind], Clock.now()
    local grown, water = Store.look(plant, now)
    return {
        id = plant.id, kind = kind.name, label = kind.label, owner = plant.owner, name = plant.name, coords = vector3(plant.x, plant.y, plant.z),
        percent = Growth.percent(grown, kind.need), grown = grown >= kind.need, water = water,
        left = water <= 0 and grown < kind.need and -1 or Growth.left(grown, kind.need, plant.rate),
        fertiliser = plant.food > 0 and settings.foods[plant.food].item or nil, field = plant.zone and plant.zone.name or nil, age = math.max(0, now - plant.born),
    }
end

local function rows(most, stopping)
    local out = {}
    for id, plant in pairs(dirty) do
        --@ A plant with an open step has its numbers in the row of that step already
        if not plant.pending and not plant.hold then
            dirty[id] = nil
            out[#out + 1] = plant
            if #out >= most and not stopping then
                break
            end
        end
    end
    return out
end

local function numbersOf(list, first, last)
    local out = {}
    for i = first, math.min(last, #list) do
        local plant = list[i]
        out[#out + 1] = { id = plant.id, at = plant.at, grown = plant.grown, water = plant.water }
    end
    return out
end

--@ Everything that changed since the last time, a part in one command
---@return integer written
function Store.flush()
    local written = 0
    while true do
        local list = rows(settings.save.batch)
        if #list == 0 then
            return written
        end
        local ok, err = pcall(Config.DatabaseSave, numbersOf(list, 1, #list))
        if not ok then
            for _, plant in ipairs(list) do
                if plants[plant.id] == plant then
                    dirty[plant.id] = plant
                end
            end
            error(err, 0)
        end
        written = written + #list
    end
end

--@ The same for the moment the resource stops: everything at once and without waiting
function Store.stop()
    local list, batch = rows(0, true), settings.save.batch
    for first = 1, #list, batch do
        Config.DatabaseSaveNow(numbersOf(list, first, first + batch - 1))
    end
end

return Store
