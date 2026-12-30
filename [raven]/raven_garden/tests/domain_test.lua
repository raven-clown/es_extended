for _, name in ipairs({ "check", "features", "growth", "grid", "zones", "can", "wire", "yield", "settings" }) do
    load_module("raven_garden/shared/domain/" .. name .. ".lua")
end

function vector3(x, y, z)
    return { x = x, y = y, z = z }
end

local Growth, Grid, Zones, Can, Wire, Yield, Settings, Features = GardenGrowth, GardenGrid, GardenZones, GardenCan, GardenWire, GardenYield, GardenSettings, GardenFeatures
local HOUR <const>, WATER <const>, USUAL <const> = 3600 * 1000, 900, 1000

local function grow(water, now, rate, spans, need)
    return { Growth.at(0, 0, water, now, need or HOUR, rate or USUAL, WATER, spans or {}) }
end

local function config(change)
    Config = {}
    for _, name in ipairs({ "general", "features", "plants", "tools", "zones" }) do
        load_module("raven_garden/config/config." .. name .. ".lua")
    end
    if change then
        change(Config)
    end
    local said = {}
    local out = Settings.read(Config, function(text, ...)
        said[#said + 1] = text:format(...)
    end)
    return out, said
end

test("it_grows_only_while_it_has_water", function()
    eq(grow(0, 5000), { 0, 0 }, "nobody watered it")
    eq(grow(900, 600), { 600000, 300 }, "ten minutes")
    eq(grow(900, 900), { 900000, 0 }, "the water just ran out")
    eq(grow(900, 90000), { 900000, 0 }, "a day later it still stands there")
end)

test("a_fertiliser_makes_it_faster_not_the_water", function()
    eq(grow(900, 600, 1500), { 900000, 300 })
    eq(grow(900, 600, 2000), { 1200000, 300 })
end)

test("grown_is_grown_and_keeps_the_water_it_had", function()
    eq(grow(900, 5000, USUAL, nil, 600000), { 600000, 300 })
    eq(grow(900, 600, USUAL, nil, 600000), { 600000, 300 })
    eq(grow(900, 599, USUAL, nil, 600000), { 599000, 301 })
    eq(grow(900, 5000, 1500, nil, 1000000), { 1000000, 233 }, "667 seconds, the last one only in part")
end)

test("rain_keeps_it_wet_and_fills_it_up", function()
    eq(grow(0, 1000, USUAL, { { from = 500 } }), { 500000, 900 }, "it rains since 500")
    eq(grow(0, 1000, USUAL, { { from = 100, till = 200 } }), { 900000, 100 }, "100 of rain and 800 after it")
    eq(grow(0, 3000, USUAL, { { from = 100, till = 200 } }), { 1000000, 0 })
    eq(grow(900, 50, USUAL, { { from = 100, till = 200 } }), { 50000, 850 }, "not yet")
    eq(grow(0, 1000, USUAL, { { from = 10, till = 10 }, { from = 20, till = 30 }, { from = 400, till = 500 } }), { 980000, 400 }, "wet from the first rain that lasted")
    eq({ Growth.at(600, 0, 0, 1000, HOUR, USUAL, WATER, { { from = 100, till = 200 }, { from = 700, till = 710 } }) }, { 300000, 610 }, "rain before it was written down does not count")
end)

--@ The heart of it: looking at a plant never changes how it grows
test("looking_often_changes_nothing", function()
    local seed = 7
    local function random(most)
        seed = (seed * 48271) % 2147483647
        return seed % most
    end
    for round = 1, 300 do
        local spans, t = {}, random(400)
        for i = 1, random(5) do
            local from = t + random(700)
            t = from + random(500)
            spans[i] = { from = from, till = t }
        end
        if round % 3 == 0 then
            spans[#spans + 1] = { from = t + random(300) }
        end
        local rate, need, water, till = 500 + random(2500), 200000 + random(3000000), random(901), 1 + random(5000)
        local once = { Growth.at(0, 0, water, till, need, rate, WATER, spans) }
        local at, grown, left = 0, 0, water
        while at < till do
            local now = math.min(till, at + 1 + random(300))
            grown, left = Growth.at(at, grown, left, now, need, rate, WATER, spans)
            at = now
        end
        eq({ grown, left }, once, "round " .. round)
    end
end)

test("stages_percent_and_time_left", function()
    local stages = { { at = 0 }, { at = 0.35 }, { at = 0.7 }, { at = 1.0 } }
    eq({ Growth.stage(stages, 0, 100), Growth.stage(stages, 35, 100), Growth.stage(stages, 99, 100), Growth.stage(stages, 100, 100) }, { 1, 2, 3, 4 })
    eq({ Growth.percent(0, HOUR), Growth.percent(HOUR - 1, HOUR), Growth.percent(HOUR, HOUR) }, { 0, 99, 100 })
    eq({ Growth.left(0, HOUR, USUAL), Growth.left(0, HOUR, 2000), Growth.left(HOUR, HOUR, USUAL), Growth.left(1, 1001, 999) }, { 3600, 1800, 0, 2 })
end)

test("the_grid_finds_what_is_near", function()
    local grid = Grid.new(50)
    local function plant(id, x, y, z)
        local one = { id = id, x = x, y = y, z = z or 0 }
        grid.add(one)
        return one
    end
    local a, b = plant(1, 49.9, 0), plant(2, 50.1, 0)
    plant(3, -1200.5, 6000)
    eq({ grid.count(50, 0, 1), grid.count(50, 0, 0.05), grid.count(-1200, 6000, 1) }, { 2, 0, 1 }, "over the edge of a square")
    eq({ grid.nearest(50.0, 0, 0, 5, function(one) return one ~= a end) }, { b, 50.1 - 50.0 })
    plant(4, 50, 0, 30)
    eq({ grid.count(50, 0, 1), (grid.nearest(50, 0, 30, 2)).id }, { 3, 4 }, "the height only counts when it is asked for")
    grid.remove(a)
    grid.remove(a)
    eq({ grid.count(50, 0, 1), grid.cells[grid.keyAt(49.9, 0)] == nil }, { 2, true })
    eq({ grid.place(grid.key(-25, 120)) }, { -25, 120 })
    eq({ #grid.around(0, 0), grid.gap(60, 10, 0, 0), grid.gap(10, 10, 0, 0) }, { 9, 10, 0 })
end)

test("a_place_nobody_plants_in_always_wins", function()
    local said = {}
    local list = Zones.read({
        { name = "field", coords = vector3(0, 0, 0), radius = 50, speed = 1.5, most = 3 },
        { name = "park", points = { vector3(10, 10, 0), vector3(20, 10, 0), vector3(20, 20, 0), vector3(10, 20, 0) }, low = -5, high = 5, plant = false },
        { name = "bad", coords = vector3(0, 0, 0) },
        { name = "odd", coords = vector3(0, 0, 0), radius = 5, kinds = { "corn", "gold" }, colour = 1, speed = "fast" },
    }, { corn = 1 }, function(text, ...) said[#said + 1] = text:format(...) end)
    eq(#list, 3)
    table.sort(said)
    eq(said, {
        "bad needs coords and a radius, or three points or more. It is left out",
        "odd does not know colour",
        "odd has speed that is no number from 0.1 to 20, it is left out",
        "odd names the plant gold that is not in config.plants.lua",
    })
    eq({ Zones.at(list, 15, 15, 0) }, { nil, true })
    eq({ (Zones.at(list, 15, 15, 9)).name, select(2, Zones.at(list, 15, 15, 9)) }, { "field", false }, "above the park")
    eq({ (Zones.at(list, 1, 1, 0)).name, Zones.at(list, 500, 0, 0) }, { "field", nil, false })
end)

test("every_use_of_a_can_is_an_item", function()
    local can = Can.read({ empty = "can", filled = "can_%d", uses = 5, vip = 10 }, error)
    eq({ can.most, can.items[0], can.items[10], can.levels.can_7 }, { 10, "can", "can_10", 7 })
    local bag = {}
    local function held(pieces) return Can.bag(can, function(item) return bag[item] or 0 end, pieces) end
    eq({ Can.pour(held()), Can.fill(held(), 5) }, { nil, nil, false }, "no can at all")
    bag = { can = 1 }
    eq({ Can.pour(held()) == nil, Can.fill(held(), 5) }, { true, 0, true, 5 })
    bag = { can_5 = 1, can_2 = 1 }
    eq({ Can.pour(held()), Can.pour(held(), 5), Can.pour(held(), 4), Can.fill(held(), 5) }, { 2, 5, 2, 2, true, 5 })
    bag = { can_5 = 2 }
    eq({ Can.fill(held(), 5) }, { nil, true }, "all of them are full")
    eq({ Can.fill(held(), 10) }, { 5, true, 10 }, "but a VIP fills in more")
    eq(can.item, nil, "a config from before has only the names")
    local said = {}
    can = Can.read({ empty = "a b", filled = "x", uses = 0, colour = 1 }, function(text, ...) said[#said + 1] = text:format(...) end)
    eq({ can.items[1], can.uses, #said }, { "tool_wateringcan_1", 5, 4 })
end)

test("cans_the_core_counts_and_old_ones_together", function()
    local said = {}
    local can = Can.read({ item = "tool_can", empty = "can", filled = "can_%d", uses = 5, vip = 10 }, error)
    local bag = { can_1 = 1, can_3 = 1 }
    local function held(pieces) return Can.bag(can, function(item) return bag[item] or 0 end, pieces) end
    local both = held({ { name = "p3", left = 3, max = 5, count = 1 }, { name = "gone", left = 2, max = 5, count = 0 } })
    eq({ Can.pour(both), both[1].name, both[1].max, both[3].name, both[2] }, { 1, "can_1", nil, "p3" }, "the piece comes before the old name of it")
    bag = {}
    eq({ Can.fill(held({ { name = "p3", left = 3, max = 5, count = 1 } }), 10) }, { 3, true, 5 }, "never more than fits, also for a VIP")
    eq({ Can.fill(held({ { name = "p5", left = 5, max = 5, count = 1 } }), 10) }, { nil, true })
    eq({ Can.fill(held({ { name = "p5", left = 5, max = 12, count = 1 } }), 10) }, { 5, true, 10 })
    local large = held({ { name = "p20", left = 20, max = 20, count = 1 } })
    eq({ Can.pour(large), Can.pour(large, 20), Can.fill(large, 5) }, { 20, 20, nil, true }, "more than the config knows")
    eq(held({ { name = "small", left = 4, max = 5, count = 1 }, { name = "big", left = 4, max = 10, count = 1 } })[4].name, "big")
    eq(Can.read({ item = "a b" }, function(text) said[#said + 1] = text end).item, "tool_can")
    eq({ Can.read({ item = false, empty = "can", filled = "can_%d" }, error).item, #said > 0 }, { nil, true })
end)

test("a_harvest_is_what_the_luck_says", function()
    local harvest = { { item = "a", least = 2, most = 4, chance = 100 }, { item = "seed", least = 1, most = 1, chance = 35, fixed = true }, { item = "a", least = 1, most = 1, chance = 50 } }
    eq(Yield.of(harvest, { 0, 0, 0, 0.36, 0, 0, 0.6, 0, 0 }, 1), { { item = "a", count = 2 } })
    eq(Yield.of(harvest, { 0, 0.99, 0, 0.34, 0, 0, 0.4, 0, 0 }, 1), { { item = "a", count = 5 }, { item = "seed", count = 1 } }, "the same item only once")
    eq(Yield.of(harvest, { 0, 0.5, 0.49, 0.34, 0, 0, 0.9, 0, 0 }, 1.5), { { item = "a", count = 5 }, { item = "seed", count = 1 } }, "3 times 1.5, the half came")
    eq(Yield.of(harvest, { 0, 0.5, 0.51, 0.34, 0, 0, 0.9, 0, 0 }, 1.5), { { item = "a", count = 4 }, { item = "seed", count = 1 } })
    eq(Yield.of(harvest, { 0, 0, 0.99, 0.9, 0, 0, 0.9, 0, 0 }, 0), {})
    eq(#Yield.luck(harvest, function() return 0.5 end), 9)
end)

test("a_plant_travels_in_29_bytes", function()
    local text = Wire.pack({ id = 4294967295, kind = 3, food = 2, x = -4321.07, y = 8000.12, z = -12.5, heading = 255, number = 2001 }, 6300000, 1798000000, 900)
    eq({ #text, Wire.SIZE }, { 29, 29 })
    local out = {}
    Wire.read(text .. Wire.pack({ id = 1, kind = 1, food = 0, x = 0, y = 0, z = 0, heading = 0, number = 1 }, 0, 0, 0) .. "rest", function(plant) out[#out + 1] = plant end)
    eq(out, {
        { id = 4294967295, kind = 3, food = 2, x = -4321.07, y = 8000.12, z = -12.5, heading = 255, number = 2001, grown = 6300000, at = 1798000000, water = 900 },
        { id = 1, kind = 1, food = 0, x = 0.0, y = 0.0, z = 0.0, heading = 0, number = 1, grown = 0, at = 0, water = 0 },
    })
    eq({ Wire.centimetres(0 / 0), Wire.centimetres("1"), Wire.centimetres(1e9) }, {})
end)

test("the_delivered_config_has_no_mistake", function()
    local settings, said = config()
    eq(said, {})
    eq({ #settings.kinds, settings.kinds[1].name, settings.kinds[1].need, settings.kinds[1].full }, { 3, "cabbage", HOUR, 900 })
    eq({ settings.limits.person, settings.vip.plants, settings.can.uses, settings.can.vip }, { 5, 2, 5, 10 }, "what the plan says")
    for _, kind in ipairs(settings.kinds) do
        eq({ kind.need >= HOUR, kind.need <= 105 * 60000, #kind.stages >= 4, kind.stages[#kind.stages].at }, { true, true, true, 1.0 }, kind.name)
    end
    eq({ settings.foods[settings.foodOf.farm_fert].speed, settings.foods[settings.foodOf.farm_fert_fast].speed, settings.foods[settings.foodOf.farm_fert_rich].yield }, { 1.5, 2.0, 1.5 })
    eq({ settings.features.theft, settings.features.games, settings.features.offline, settings.features.natural }, { false, false, {}, {} })
    eq({ settings.ground[1333033863], settings.ground[-1286696947 & 0xFFFFFFFF], settings.ground[1] }, { true, true })
end)

test("mistakes_are_told_and_left_out", function()
    local settings, said = config(function(c)
        c.Plants = {
            good = { seed = "s", stages = { { model = "m" }, { at = 0.5, model = "n" }, { at = 0.4, model = "o" }, {} }, harvest = { { item = "a", count = { 3, 1 } }, { item = "b" } }, minutes = "x", colour = 1, zones = { "nowhere" } },
            twin = { seed = "s", stages = { { model = "m" } }, harvest = { { item = "b" } } },
            ["no name"] = { seed = "t", stages = { { model = "m" } }, harvest = { { item = "b" } } },
            bare = { seed = "u" },
        }
        c.Limits = { person = -1, far = 2 }
        c.Fertilisers = { x = 1, y = { speed = 0 } }
        c.Work = { dance = {}, water = { time = "long" } }
        c.Ground = { "grass" }
        c.Vip, c.Levels, c.WaterPlaces = nil, nil, { {} }
        c.Features = { offline = "yes", rain = { every = 0, colour = 1 }, dance = true }
    end)
    eq({ #settings.kinds, settings.kinds[1].need, #settings.kinds[1].stages, settings.kinds[1].harvest }, { 1, HOUR, 2, { { item = "b", least = 1, most = 1, fixed = false, chance = 100 } } })
    eq({ settings.limits.person, #settings.foods, settings.work.water.time, settings.vip.item, #settings.places }, { 5, 1, 3500, "card_vip", 0 })
    eq({ settings.features.offline, settings.features.rain, settings.features.theft, settings.features.games, settings.features.help }, { false, { every = 5 }, false, false, {} })
    eq(#said, 21,table.concat(said, "\n"))
end)

test("a_feature_that_is_off_is_not_in_the_settings", function()
    local settings = config(function(c)
        c.Features.fertiliser, c.Features.zones, c.Features.places, c.Features.vip, c.Features.levels = false, false, false, false, false
        c.WaterPlaces = { { coords = vector3(1, 2, 3) } }
    end)
    eq({ #settings.foods, #settings.zones, #settings.places, settings.vip, settings.levels, settings.can.vip }, { 0, 0, 0, nil, nil, 5 })
end)

test("fertiliser_and_field_make_the_speed", function()
    local settings = config()
    local fast = settings.foodOf.farm_fert_fast
    eq({ Settings.rate(settings, 0), Settings.rate(settings, fast), Settings.rate(settings, fast, { speed = 1.1 }), Settings.rate(settings, 0, {}) }, { 1000, 2000, 2200, 1000 })
    eq({ Settings.step(settings, nil) }, { 0, 1.0 })
    eq({ { Settings.step(settings, 4) }, { Settings.step(settings, 12) }, { Settings.step(settings, 99) } }, { { 0, 1.0 }, { 1, 1.1 }, { 3, 1.3 } })
end)

test("a_broken_feature_table_turns_everything_off", function()
    local said = 0
    local out = Features.read("on", function() said = said + 1 end)
    local on = 0
    for _, value in pairs(out) do on = on + (value and 1 or 0) end
    eq({ said, on }, { 1, 0 })
end)
