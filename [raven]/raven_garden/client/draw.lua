GardenDraw = {}

--@ The closest plants as objects only this player has. They are made a few at a time, and taken away as soon as they are too far

local Draw, Field, Growth = GardenDraw, GardenField, GardenGrowth
local settings <const> = Field.settings
local draw <const>, effects <const> = settings.draw, settings.features.effects
local LOAD_MS <const>, SPHERE <const> = 2000, 28

--@ { [id] = { object, stage, dry } }
local shown = {}
local sizes, broken = {}, {}
local dots, dotting = {}, false

local function truthy(value)
    return value and value ~= 0
end

---@return integer|nil model once it can be used
local function ready(name)
    local model = type(name) == "number" and name or joaat(name)
    if broken[model] then
        return nil
    elseif not truthy(IsModelInCdimage(model)) then
        broken[model] = true
        print(("^3raven_garden: there is no model %s, its plants can not be seen^7"):format(tostring(name)))
        return nil
    end
    RequestModel(model)
    local limit = GetGameTimer() + LOAD_MS
    while not truthy(HasModelLoaded(model)) do
        if GetGameTimer() > limit then
            SetModelAsNoLongerNeeded(model)
            return nil
        end
        Wait(10)
    end
    return model
end

local function sizeOf(model)
    if not sizes[model] then
        local low, high = GetModelDimensions(model)
        sizes[model] = { low = low.z, tall = high.z - low.z }
    end
    return sizes[model]
end

local function remove(id)
    local entry = shown[id]
    if entry then
        shown[id] = nil
        if truthy(DoesEntityExist(entry.object)) then
            DeleteEntity(entry.object)
        end
    end
end

---@return integer|nil object
local function create(plant, stage, dry)
    local model = ready(stage.model)
    if not model then
        return nil
    end
    local size = sizeOf(model)
    --@ A young plant is the grown one that still stands mostly in the ground
    local z = plant.z + stage.lift - size.low - (1.0 - stage.up) * size.tall
    local object = CreateObjectNoOffset(model, plant.x, plant.y, z, false, false, false)
    SetModelAsNoLongerNeeded(model)
    if not truthy(object) then
        return nil
    end
    SetEntityCollision(object, false, false)
    FreezeEntityPosition(object, true)
    SetEntityRotation(object, dry and effects and effects.lean + 0.0 or 0.0, 0.0, plant.heading * 360.0 / 256.0, 2, true)
    return object
end

local function nearest(coords)
    local list = {}
    Field.grid.near(coords.x, coords.y, coords.z, draw.distance, function(plant, gap)
        list[#list + 1] = { plant = plant, gap = gap }
    end)
    table.sort(list, function(a, b)
        return a.gap < b.gap
    end)
    return list
end

local function dot(look, plant, stage)
    local ripe = look.grown >= look.kind.need
    if not ripe and look.water > 0 then
        return nil
    end
    local up = look.kind.marks
    if not up then
        local size = sizes[type(stage.model) == "number" and stage.model or joaat(stage.model)]
        up = (size and size.tall * stage.up or 0.5) + 0.25
    end
    return { id = plant.id, x = plant.x, y = plant.y, z = plant.z + up, color = Config.Look.marks[ripe and "ready" or "dry"] }
end

local function marking()
    if dotting then
        return
    end
    dotting = true
    CreateThread(function()
        while #dots > 0 do
            local size = Config.Look.marks.size + 0.0
            for i = 1, #dots do
                local at = dots[i]
                DrawMarker(SPHERE, at.x, at.y, at.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, size, at.color[1], at.color[2], at.color[3], at.color[4],
                    false, false, 2, false, nil, nil, false)
            end
            Wait(0)
        end
        dotting = false
    end)
end

--@ Only over what still stands there, a model that loaded meanwhile took its time
local function mark(list)
    local standing = {}
    for _, at in ipairs(list) do
        if shown[at.id] and Field.plants[at.id] then
            standing[#standing + 1] = at
        end
    end
    dots = standing
end

--@ One look at what is near. Waits for models, so it needs a thread
function Draw.update(coords)
    local list = nearest(coords)
    local wanted, new, marks = {}, 0, {}
    for i = 1, math.min(#list, draw.most // 1) do
        local plant = list[i].plant
        local look = Field.look(plant)
        wanted[plant.id] = true
        local stage = Growth.stage(look.kind.stages, look.grown, look.kind.need)
        local dry = look.water <= 0 and look.grown < look.kind.need
        local entry = shown[plant.id]
        if not entry or entry.stage ~= stage or entry.dry ~= dry or entry.kind ~= plant.kind then
            if new < draw.each then
                new = new + 1
                local object = create(plant, look.kind.stages[stage], dry)
                --@ It can be gone since, a model takes its time
                if object and Field.plants[plant.id] then
                    remove(plant.id)
                    shown[plant.id] = { object = object, stage = stage, dry = dry, kind = plant.kind }
                elseif object then
                    DeleteEntity(object)
                end
            end
        end
        if effects and effects.marks and #marks < effects.most and list[i].gap <= effects.distance and shown[plant.id] then
            marks[#marks + 1] = dot(look, plant, look.kind.stages[stage])
        end
    end
    for id in pairs(shown) do
        if not wanted[id] or not Field.plants[id] then
            remove(id)
        end
    end
    mark(marks)
    if #dots > 0 then
        marking()
    end
end

function Draw.gone(id)
    remove(id)
    mark(dots)
end

function Draw.clear()
    for id in pairs(shown) do
        remove(id)
    end
    dots = {}
end

---@return integer
function Draw.count()
    local count = 0
    for _ in pairs(shown) do
        count = count + 1
    end
    return count
end

return Draw
