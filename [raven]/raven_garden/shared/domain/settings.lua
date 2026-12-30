GardenSettings = {}

--@ The whole config, read once and the same way on both sides. Kinds and fertilisers get a number by the order of their names, so
--@ the server can send that instead of the name

local Settings, Check, Growth = GardenSettings, GardenCheck, GardenGrowth

local KIND <const> = {
    label = true, seed = true, minutes = true, water = true, stages = true, harvest = true, level = true, xp = true, zones = true, marks = true,
}
local WORK <const> = { plant = 4000, water = 3500, feed = 3000, harvest = 5000, refill = 5000 }
--@ A byte carries the place of a kind, and one of a fertiliser
local MOST <const> = 255

local function stagesOf(raw, say)
    local out = {}
    for _, stage in ipairs(type(raw) == "table" and raw or {}) do
        local model = type(stage) == "table" and stage.model
        if type(model) == "string" and model ~= "" or math.type(model) == "integer" then
            local at = Check.number(stage.at, 0, 1) and stage.at or #out == 0 and 0 or nil
            if not at or #out > 0 and at <= out[#out].at then
                say("has a stage that starts before the one ahead of it, it is left out")
            else
                out[#out + 1] = {
                    at = #out == 0 and 0 or at,
                    model = model,
                    up = Check.number(stage.up, 0.02, 1) and stage.up or 1.0,
                    lift = Check.number(stage.lift, -5, 5) and stage.lift or 0.0,
                }
            end
        else
            say("has a stage without a model, it is left out")
        end
    end
    return out
end

local function harvestOf(raw, say)
    local out = {}
    for _, entry in ipairs(type(raw) == "table" and raw or {}) do
        local count = type(entry) == "table" and entry.count or 1
        local least, most
        if type(count) == "table" then
            least, most = math.tointeger(count[1]), math.tointeger(count[2])
        else
            least, most = math.tointeger(count), math.tointeger(count)
        end
        if type(entry) ~= "table" or not Check.item(entry.item) or not least or not most or least < 0 or most < least or most > 10000 then
            say("has a harvest that is no item with a count, it is left out")
        else
            out[#out + 1] = {
                item = entry.item, least = least, most = most, fixed = entry.fixed == true,
                chance = Check.number(entry.chance, 0, 100) and entry.chance or 100,
            }
        end
    end
    return out
end

local function kindsOf(raw, minutes, say)
    local kinds, kindOf, seedOf = {}, {}, {}
    if type(raw) ~= "table" then
        say("Config.Plants has to be a table, nothing grows")
        raw = {}
    end
    for _, name in ipairs(Check.names(raw)) do
        local entry = raw[name]
        local function tell(text, ...)
            say("Config.Plants." .. name .. " " .. text, ...)
        end
        local stages = stagesOf(type(entry) == "table" and entry.stages, tell)
        local harvest = harvestOf(type(entry) == "table" and entry.harvest, tell)
        if type(entry) ~= "table" or not name:find("^[%w_]+$") or #name > 32 then
            tell("needs a table and a short name of letters, numbers and _. It is left out")
        elseif not Check.item(entry.seed) then
            tell("needs seed, the name of an item. It is left out")
        elseif seedOf[entry.seed] then
            tell("has the seed of %s. It is left out", kinds[seedOf[entry.seed]].name)
        elseif #stages == 0 or #harvest == 0 then
            tell("needs stages and a harvest. It is left out")
        elseif #kinds == MOST then
            tell("is one more than %d. It is left out", MOST)
        else
            for option in pairs(entry) do
                if not KIND[option] then
                    tell("does not know %s", tostring(option))
                end
            end
            local numbers = Check.numbers({ minutes = entry.minutes, water = entry.water, level = entry.level, xp = entry.xp }, {
                minutes = { 60, 1, 43200 }, water = { minutes, 1, 1000 }, level = { 0, 0, 1000 }, xp = { 0, 0, 100000 },
            }, tell)
            local kind = {
                name = name, index = #kinds + 1, label = type(entry.label) == "string" and entry.label or name, seed = entry.seed,
                need = math.floor(numbers.minutes * 60) * Growth.UNIT, full = math.floor(numbers.water * 60),
                stages = stages, harvest = harvest, level = numbers.level, xp = numbers.xp,
                zones = entry.zones ~= nil and Check.set(entry.zones, tell) or nil,
                marks = Check.number(entry.marks, 0, 10) and entry.marks or nil,
            }
            kinds[kind.index], kindOf[name], seedOf[kind.seed] = kind, kind.index, kind.index
        end
    end
    return kinds, kindOf, seedOf
end

local function foodsOf(raw, on, say)
    local foods, foodOf = {}, {}
    if raw ~= nil and type(raw) ~= "table" then
        say("Config.Fertilisers has to be a table, there is none")
    end
    for _, item in ipairs(Check.names(on and type(raw) == "table" and raw or {})) do
        local entry = raw[item]
        local function tell(text, ...)
            say("Config.Fertilisers." .. item .. " " .. text, ...)
        end
        if type(entry) ~= "table" or not Check.item(item) or #foods == MOST then
            tell("needs a table and the name of an item. It is left out")
        else
            local numbers = Check.numbers(entry, { speed = { 1.0, 0.1, 20 }, yield = { 1.0, 0, 20 } }, tell, { label = true })
            foods[#foods + 1] = {
                index = #foods + 1, item = item, label = type(entry.label) == "string" and entry.label or item, speed = numbers.speed, yield = numbers.yield,
            }
            foodOf[item] = #foods
        end
    end
    return foods, foodOf
end

local function placesOf(raw, on, say)
    local out = {}
    for i, entry in ipairs(on and type(raw) == "table" and raw or {}) do
        local at = type(entry) == "table" and Check.xyz(entry.coords)
        if not at then
            say("Config.WaterPlaces %s needs coords, it is left out", tostring(i))
        else
            out[#out + 1] = {
                index = #out + 1, x = at.x, y = at.y, z = at.z, radius = Check.number(entry.radius, 0.5, 100) and entry.radius or 2.0,
                label = type(entry.label) == "string" and entry.label or nil,
            }
        end
    end
    return out
end

--@ What a level gives, the highest one that is reached counts and carries what the ones below had
local function stepsOf(raw, say)
    local out = {}
    for _, entry in ipairs(type(raw) == "table" and raw or {}) do
        if type(entry) == "table" and Check.number(entry.level, 0, 1000) then
            out[#out + 1] = entry
        else
            say("Config.Levels.steps has an entry without a level, it is left out")
        end
    end
    table.sort(out, function(a, b)
        return a.level < b.level
    end)
    local plants, yield = 0, 1.0
    for i, entry in ipairs(out) do
        plants = Check.number(entry.plants, 0, 10000) and entry.plants // 1 or plants
        yield = Check.number(entry.yield, 0, 20) and entry.yield or yield
        out[i] = { level = entry.level, plants = plants, yield = yield }
    end
    return out
end

local function workOf(raw, say)
    local out = {}
    raw = type(raw) == "table" and raw or {}
    for name in pairs(raw) do
        if not WORK[name] then
            say("Config.Work does not know %s", tostring(name))
        end
    end
    for name, ms in pairs(WORK) do
        local entry = type(raw[name]) == "table" and raw[name] or {}
        if entry.time ~= nil and not Check.number(entry.time, 0, 120000) then
            say("Config.Work.%s.time has to be a number from 0 to 120000, %d is used", name, ms)
        end
        out[name] = { time = Check.number(entry.time, 0, 120000) and entry.time // 1 or ms, act = entry }
    end
    return out
end

---@param config table Config
---@param say fun(text: string, ...)
---@return table
function Settings.read(config, say)
    local function part(name)
        return function(text, ...)
            say("Config." .. name .. " " .. text, ...)
        end
    end
    local out = { features = GardenFeatures.read(config.Features, part("Features")) }
    local features = out.features
    out.water = Check.numbers(config.Water, { minutes = { 15, 1, 1000 }, again = { 0.9, 0.05, 1 } }, part("Water"))
    out.kinds, out.kindOf, out.seedOf = kindsOf(config.Plants, out.water.minutes, say)
    out.foods, out.foodOf = foodsOf(config.Fertilisers, features.fertiliser, say)
    out.can = GardenCan.read(config.Can, part("Can"))
    if not features.vip then
        out.can.vip = out.can.uses
    end
    out.zones = GardenZones.read(features.zones and config.Zones or nil, out.kindOf, part("Zones"))
    out.places = placesOf(config.WaterPlaces, features.places, say)
    out.work = workOf(config.Work, say)
    out.limits = Check.numbers(config.Limits, {
        person = { 5, 0, 10000 }, spacing = { 1.0, 0, 50 }, areaRadius = { 25.0, 1, 200 }, areaMost = { 80, 1, 10000 }, reach = { 2.0, 0.5, 10 },
        room = { 1.5, 0, 10 }, height = { 2.5, 0.5, 20 }, report = { 40.0, 0, 10000 },
    }, part("Limits"))
    out.draw = Check.numbers(config.Draw, { distance = { 50.0, 10, 150 }, most = { 60, 1, 300 }, each = { 4, 1, 50 }, plate = { 2.2, 0.5, 10 } }, part("Draw"))
    out.save = Check.numbers(config.Save, { every = { 15, 1, 600 }, settle = { 30, 5, 3600 }, batch = { 100, 1, 500 } }, part("Save"))
    local vip = type(config.Vip) == "table" and config.Vip or {}
    out.vip = features.vip and { item = Check.item(vip.item) and vip.item or "card_vip", plants = Check.number(vip.plants, 0, 10000) and vip.plants // 1 or 2 } or nil
    local levels = type(config.Levels) == "table" and config.Levels or {}
    out.levels = features.levels and { track = type(levels.track) == "string" and levels.track or "rice", steps = stepsOf(levels.steps, say) } or nil
    out.ground = {}
    for value in pairs(Check.set(config.Ground, part("Ground"))) do
        if math.type(value) == "integer" then
            out.ground[Check.ground(value)] = true
        else
            say("Config.Ground has an entry that is no number: %s", tostring(value))
        end
    end
    --@ Of a kind that grows only in some fields, the fields have to be there
    for _, kind in ipairs(out.kinds) do
        for name in pairs(kind.zones or {}) do
            local found = false
            for _, zone in ipairs(out.zones) do
                found = found or zone.plant and zone.name == name
            end
            if not found then
                say("Config.Plants.%s names the field %s that is not in config.zones.lua", kind.name, tostring(name))
            end
        end
    end
    return out
end

--@ Units each second for a plant with this fertiliser in this field
---@param food integer 0 for none
---@return integer
function Settings.rate(settings, food, zone)
    local speed = (settings.foods[food] and settings.foods[food].speed or 1.0) * (zone and zone.speed or 1.0)
    return math.max(1, math.floor(Growth.UNIT * speed + 0.5))
end

--@ What a level gives: more plants and a larger harvest
---@param level integer|nil nil when nobody counts levels
---@return integer plants, number yield
function Settings.step(settings, level)
    local plants, yield = 0, 1.0
    for _, step in ipairs(level and settings.levels and settings.levels.steps or {}) do
        if level >= step.level then
            plants, yield = step.plants, step.yield
        end
    end
    return plants, yield
end

return Settings
