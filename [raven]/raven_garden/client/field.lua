GardenField = {}

--@ The plants the server told about: those of the nine squares around the player. How far they are is worked out here the same way

local Field, Growth, Wire = GardenField, GardenGrowth, GardenWire

--@ Mistakes in the config are told by the server
Field.settings = GardenSettings.read(Config, function()
end)

local settings <const> = Field.settings
Field.grid = GardenGrid.new(settings.draw.distance)
Field.plants = {}

local grid, plants = Field.grid, Field.plants
local rains = {}
local mine, shift = 0, 0
--@ The square in the middle, as the server sees it
Field.cx, Field.cy = nil, nil

---@return integer seconds of the clock of the garden
function Field.now()
    return GetGameTimer() // 1000 + shift
end

local function clock(now)
    shift = now - GetGameTimer() // 1000
end

--@ since is when the rain began that falls right now, 0 without one
local function weather(since)
    local last = rains[#rains]
    if since == 0 then
        if last and not last.till then
            last.till = Field.now()
        end
    elseif not last or last.from ~= since then
        if last and not last.till then
            last.till = since
        end
        rains[#rains + 1] = { from = since }
    end
end

function Field.rain(from, till)
    if till == 0 then
        return weather(from)
    end
    for i = #rains, 1, -1 do
        if rains[i].from == from then
            rains[i].till = till
            return
        end
    end
end

local function forget(plant)
    plants[plant.id] = nil
    grid.remove(plant)
end

local function take(plant)
    local before = plants[plant.id]
    if before then
        --@ Its object stays until it looks different
        plant.shown = before.shown
        forget(before)
    end
    local kind = settings.kinds[plant.kind]
    if kind then
        plant.zone = GardenZones.at(settings.zones, plant.x, plant.y, plant.z)
        plant.rate = GardenSettings.rate(settings, plant.food, plant.zone)
        plants[plant.id] = plant
        grid.add(plant)
    end
end

--@ Rain that ended before every plant was written down
local function tidy()
    if #rains < 20 then
        return
    end
    local oldest = Field.now()
    for _, plant in pairs(plants) do
        oldest = math.min(oldest, plant.at)
    end
    while rains[1] and rains[1].till and rains[1].till <= oldest do
        table.remove(rains, 1)
    end
end

--@ The player is in another square. me 0 means there is nothing where they are
function Field.area(cx, cy, now, since, me, data)
    clock(now)
    weather(since)
    mine = me
    Field.cx, Field.cy = cx, cy
    for _, plant in pairs(plants) do
        local x, y = grid.cell(plant.x, plant.y)
        if me == 0 or math.abs(x - cx) > 1 or math.abs(y - cy) > 1 then
            forget(plant)
        end
    end
    Wire.read(data, take)
    tidy()
end

function Field.plant(now, since, data)
    clock(now)
    weather(since)
    Wire.read(data, take)
end

function Field.gone(id)
    if plants[id] then
        forget(plants[id])
    end
end

function Field.clear()
    for _, plant in pairs(plants) do
        forget(plant)
    end
    Field.cx, Field.cy, mine = nil, nil, 0
end

---@return table { kind, food, mine, grown, water }
function Field.look(plant)
    local kind = settings.kinds[plant.kind]
    local grown, water = Growth.at(plant.at, plant.grown, plant.water, Field.now(), kind.need, plant.rate, kind.full, rains)
    return { kind = kind, food = plant.food, mine = plant.number == mine and mine ~= 0, grown = grown, water = water }
end

--@ For other resources
---@return table
function Field.view(plant)
    local look = Field.look(plant)
    local dry = look.water <= 0 and look.grown < look.kind.need
    return {
        id = plant.id, kind = look.kind.name, label = look.kind.label, coords = vector3(plant.x, plant.y, plant.z), mine = look.mine,
        percent = Growth.percent(look.grown, look.kind.need), grown = look.grown >= look.kind.need, water = look.water,
        left = dry and -1 or Growth.left(look.grown, look.kind.need, plant.rate), fertiliser = settings.foods[plant.food] and settings.foods[plant.food].item or nil,
    }
end

return Field
