GardenPlate = {}

--@ The small plate at the plant, or the place with water, the player stands at. The page gets numbers and only what is new, where it is
--@ on the screen goes to it on its own

local Plate, Field, Target, Wire = GardenPlate, GardenField, GardenTarget, GardenWire
local settings <const> = Field.settings
local features <const>, can <const>, draw <const> = settings.features, settings.can, settings.draw
local BAG_MS <const> = 1000

local ready, following = false, false
--@ { plant or place, use, feed, at = { x, y, z } }
local target, work = nil, nil
local sent, sentX, sentY = nil, nil, nil
local bag, cans, bagAt = {}, { most = 0 }, -BAG_MS

local function truthy(value)
    return value and value ~= 0
end

local function round(value)
    return math.floor(value * 10000 + 0.5) / 10000
end

--@ What is written on the key the player really uses
local function keyOf(name)
    local key = Config.Keys[name]
    local text = GetControlInstructionalButton(0, joaat("+" .. key.command) | 0x80000000, true)
    return type(text) == "string" and text:match("^t_(.+)$") or key.key
end

local function held(item)
    return bag[item] or 0
end

---@return table counts
function Plate.bag(fresh)
    local now = GetGameTimer()
    if fresh or now - bagAt >= BAG_MS then
        local pieces
        bag, pieces = Config.FrameworkBag(can.item)
        cans, bagAt = GardenCan.bag(can, held, pieces), now
    end
    return bag
end

---@return integer|nil index of the fertiliser the key uses
function Plate.food()
    Plate.bag()
    for _, food in ipairs(settings.foods) do
        if held(food.item) > 0 then
            return food.index
        end
    end
end

local function hasNow()
    Plate.bag()
    local uses = GardenCan.pour(cans)
    local _, any = GardenCan.fill(cans, 0)
    return { water = uses ~= nil, can = uses ~= nil or any, food = Plate.food() ~= nil }
end

---@return table|nil the place of Config.WaterPlaces the player stands at
function Plate.placeAt(coords)
    for _, place in ipairs(settings.places) do
        local dx, dy, dz = place.x - coords.x, place.y - coords.y, place.z - coords.z
        if dx * dx + dy * dy + dz * dz <= place.radius * place.radius then
            return place
        end
    end
end

local function atPlant(coords)
    local plant = Field.grid.nearest(coords.x, coords.y, coords.z - 1.0, draw.plate)
    if not plant then
        return nil
    end
    local look = Field.look(plant)
    local use, text, feed = Target.offer(settings, look, hasNow())
    local model = Target.numbers(settings, look, plant.rate)
    model.id, model.kind, model.food, model.other = plant.id, plant.kind, plant.food, not look.mine
    model.use, model.text, model.feed = use ~= nil, text, feed
    local silent = not features.plate or model.other and not features.plate.others
    return { plant = plant, use = use, feed = feed, at = plant, model = model, silent = silent }
end

local function atPlace(coords)
    local place = features.places and Plate.placeAt(coords)
    if not place then
        return nil
    end
    Plate.bag()
    local _, any = GardenCan.fill(cans, 0)
    return {
        place = place, use = any and Wire.REFILL or nil, at = place, silent = not features.places.hint,
        model = { id = -place.index, place = place.index, use = any, text = any and "do_refill" or "can_none" },
    }
end

local function same(a, b)
    for key, value in pairs(a) do
        if b[key] ~= value then
            return false
        end
    end
    for key in pairs(b) do
        if a[key] == nil then
            return false
        end
    end
    return true
end

local function visible()
    if work and not work.own or not work and (not target or target.silent) then
        return false
    end
    return not RavenHooks.blocks("PlateHidden")
end

---@return number x, number y from 0 to 1, -1 when it is not on the screen
local function onScreen(at)
    local seen, x, y = GetScreenCoordFromWorldCoord(at.x + 0.0, at.y + 0.0, at.z + Config.Look.height)
    if not truthy(seen) then
        return -1, -1
    end
    return round(x), round(y)
end

--@ A plate brings its place with it, so it never shows up somewhere else for a moment
local function show(model, at)
    if not ready or model and sent and same(model, sent) or not model and not sent then
        return
    end
    sent = model
    if model then
        sentX, sentY = onScreen(at)
    end
    SendNUIMessage({ action = "plate", plate = model, x = sentX, y = sentY })
end

local function place(at)
    local x, y = onScreen(at)
    if x ~= sentX or y ~= sentY then
        sentX, sentY = x, y
        SendNUIMessage({ action = "at", x = x, y = y })
    end
end

local function follow()
    if following then
        return
    end
    following = true
    CreateThread(function()
        while sent do
            local at = work and work.at or target and target.at
            if at then
                place(at)
            end
            Wait(0)
        end
        following = false
    end)
end

local function refresh()
    if not visible() then
        return show(nil)
    end
    if work then
        show({ id = work.at.id or 0, work = work.text, duration = work.duration }, work.at)
    else
        show(target.model, target.at)
    end
    if sent then
        follow()
    end
end

--@ Looks for what the player stands at
function Plate.update(coords)
    target = coords and (atPlant(coords) or atPlace(coords)) or nil
    refresh()
end

---@return table|nil what the keys work on
function Plate.target()
    return target
end

--@ The work without raven_notify, shown here
function Plate.work(text, duration, at)
    work = { text = text, duration = duration, at = at, own = true }
    refresh()
end

--@ Something else shows it, the plate stays away meanwhile
function Plate.away()
    work = { own = false }
    refresh()
end

function Plate.free()
    work = nil
    bagAt = -BAG_MS
    refresh()
end

function Plate.clear()
    target, work = nil, nil
    refresh()
end

function Plate.keys()
    if ready then
        SendNUIMessage({ action = "keys", keys = { use = keyOf("use"), feed = keyOf("feed"), stop = keyOf("stop") } })
    end
end

RegisterNUICallback("ready", function(_, cb)
    ready, sent = true, nil
    local kinds, foods, places = {}, {}, {}
    for i, kind in ipairs(settings.kinds) do
        kinds[i] = kind.label
    end
    for i, food in ipairs(settings.foods) do
        foods[i] = food.label
    end
    for i, one in ipairs(settings.places) do
        places[i] = one.label or Config.Locale.place
    end
    cb({
        texts = Config.Locale, kinds = kinds, foods = foods, places = places, look = Config.Look, fertiliser = settings.features.fertiliser ~= false,
        keys = { use = keyOf("use"), feed = keyOf("feed"), stop = keyOf("stop") },
    })
    refresh()
end)

return Plate
