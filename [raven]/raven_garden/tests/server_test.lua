load_module("raven_garden/tests/world.lua")

local HOUR <const> = 3600 * 1000

local function start(change, bag)
    W.fresh()
    W.boot(change)
    W.character("ann", bag or { farm_seed_cabbage = 9, farm_seed_corn = 2, farm_fert = 2, farm_fert_fast = 1, tool_wateringcan_5 = 1 })
    W.character("bob", { farm_seed_cabbage = 9, farm_fert = 1, tool_wateringcan_5 = 1 })
    W.enter(1, "ann")
    W.enter(2, "bob")
    W.run(100)
end

--@ Lets the only plant grow to its end without anybody's work
local function ripe()
    local id, plant = W.only()
    local kind = GardenSetup.settings.kinds[plant.kind]
    GardenStore.settle(plant)
    plant.grown = kind.need
    GardenStore.changed(plant)
    W.run(20000)
    return id, plant
end

local function quiet()
    eq(W.errors, {}, "errors in threads")
    eq(W.console, {}, "nothing in the console")
    eq(W.flags, {}, "nobody is reported")
end

test("from_the_seed_to_the_harvest", function()
    start()
    eq(W.plant(1, 1, 0), "planted")
    eq(W.count(1, "farm_seed_cabbage"), 8)
    local id = W.only()
    eq({ W.exports.getPlant(id).percent, W.exports.getPlant(id).water, W.exports.getPlant(id).owner }, { 0, 0, "ann" })
    eq(W.work(1, "WATER", id), "watered")
    eq({ W.count(1, "tool_wateringcan_5"), W.count(1, "tool_wateringcan_4") }, { 0, 1 }, "the water left the can")
    W.minutes(10)
    eq({ W.exports.getPlant(id).percent, W.exports.getPlant(id).water // 60 }, { 16, 5 })
    eq(W.work(1, "HARVEST", id), "not_grown")
    W.minutes(60)
    eq({ W.exports.getPlant(id).percent, W.exports.getPlant(id).water }, { 25, 0 }, "it stands where the water ran out")
    for _ = 1, 3 do
        eq(W.work(1, "WATER", id), "watered")
        W.minutes(15)
    end
    eq(W.exports.getPlant(id).grown, true)
    eq({ W.work(1, "WATER", id), W.work(1, "FEED", id, 1) }, { "is_grown", "is_grown" })
    eq(W.work(1, "HARVEST", id), "harvested")
    local got = W.count(1, "farm_cabbage")
    eq({ got >= 2 and got <= 4, W.exports.getPlant(id), next(GardenStore.plants) }, { true })
    eq(W.work(1, "HARVEST", id), "gone")
    W.minutes(1)
    eq({ W.rows(), GardenMoves.count(), W.players[1].meta.raven_garden, W.count(1, "farm_cabbage") }, { 0, 0, nil, got }, "nothing is left open")
    quiet()
end)

test("fertiliser_counts_from_then_on_and_once", function()
    start()
    W.plant(1, 1, 0)
    local id = W.only()
    W.work(1, "WATER", id)
    W.minutes(5)
    local before = W.exports.getPlant(id).percent
    eq(W.work(1, "FEED", id, GardenSetup.settings.foodOf.farm_fert_fast), "fed")
    eq({ W.count(1, "farm_fert_fast"), W.exports.getPlant(id).percent - before <= 1 }, { 0, true })
    W.minutes(9)
    eq(W.exports.getPlant(id).percent, 38, "five minutes and then nine of double speed")
    eq(W.work(1, "FEED", id, GardenSetup.settings.foodOf.farm_fert), "food_there")
    eq(W.count(1, "farm_fert"), 2)
    W.minutes(1)
    eq({ W.plants[id].food, W.plants[id].op }, { "farm_fert_fast", 0 })
    eq(W.work(1, "FEED", id, GardenSetup.settings.foodOf.farm_fert_fast), "no_food")
    quiet()
end)

test("rich_fertiliser_level_and_theft_change_the_harvest", function()
    start(function(c)
        c.Plants.cabbage.harvest = { { item = "farm_cabbage", count = 10 }, { item = "farm_seed_cabbage", count = 1, fixed = true } }
        c.Features.theft = { share = 0.5 }
    end)
    W.state.raven_alljob, W.levels[1] = "started", 10
    W.plant(1, 1, 0)
    local id = ripe()
    W.export("fertilise", id, "farm_fert_rich")
    local plant = GardenStore.plants[id]
    plant.food = GardenSetup.settings.foodOf.farm_fert_rich
    eq(W.work(1, "HARVEST", id), "harvested")
    local got = W.count(1, "farm_cabbage")
    eq({ got == 16 or got == 17, W.count(1, "farm_seed_cabbage"), W.xp }, { true, 9, { { 1, "rice", 10 } } }, "10 times 1.5 times 1.1")
    W.plant(1, 1, 0)
    id = ripe()
    eq(W.work(2, "HARVEST", id), "harvested")
    eq({ W.count(2, "farm_cabbage"), W.count(2, "farm_seed_cabbage"), #W.xp }, { 5, 10, 1 }, "half of it, and no xp")
    eq(W.logs[#W.logs].title, "Stolen")
end)

test("only_the_owner_harvests", function()
    start()
    W.plant(1, 1, 0)
    local id = W.only()
    eq({ W.work(2, "WATER", id), W.work(2, "FEED", id, 1) }, { "watered", "fed" }, "others may help")
    ripe()
    eq(W.work(2, "HARVEST", id), "not_yours")
    start(function(c) c.Features.help = false end)
    W.plant(1, 1, 0)
    id = W.only()
    eq({ W.work(2, "WATER", id), W.work(2, "FEED", id, 1), W.count(2, "farm_fert") }, { "not_yours", "not_yours", 1 })
end)

test("the_place_has_to_be_right", function()
    start()
    eq(W.plant(1, 3.3, 0), "planted", "within reach")
    eq(W.plant(1, 3.0, 0.5), "too_close")
    eq({ W.plant(1, 3.6, 0), W.plant(1, 30, 0) }, { "too_far", "too_far" })
    eq(W.flags, {}, "a few metres are only told")
    eq({ W.work(1, "PLANT", 1, 0, 0, 0, 12345), W.work(1, "PLANT", 1, 0, 0, 340, W.GRASS) }, { "ground", "slope" })
    eq(W.work(1, "PLANT", 1, 0, 100, 0, -1286696947), "planted", "the number with a sign is the same ground")
    W.players[1].coords = vector3(195.0, -934.0, 31.0)
    eq(W.work(1, "PLANT", 1, 19500, -93400, 3000, W.GRASS), "zone")
    eq(W.plant(1, 0, 0), "too_far")
    eq(#W.flags, 1, "a kilometre is reported")
    eq(W.count(1, "farm_seed_cabbage"), 7)
end)

test("fields_have_rules_of_their_own", function()
    start(function(c)
        c.Zones = { { name = "field", coords = vector3(0, 0, 0), radius = 20, ground = false, kinds = { "cabbage" }, most = 2, spacing = 2.0, speed = 2.0 } }
        c.Plants.corn.zones = { "other" }
        c.Zones[2] = { name = "other", coords = vector3(100, 0, 0), radius = 5 }
        c.Features.open = false
    end)
    eq({ W.work(1, "PLANT", 1, 0, 0, 0, 99), W.plant(1, 1.5, 0), W.plant(1, 2, 0, "corn") }, { "planted", "too_close", "zone_kind" })
    eq({ W.plant(1, 2, 0), W.plant(1, 0, 2) }, { "planted", "zone_full" })
    eq(GardenStore.plants[1].rate, 2000)
    W.players[1].coords = vector3(50, 0, 1)
    eq(W.plant(1, 50, 0), "zone")
    W.players[1].coords = vector3(100, 0, 1)
    eq(W.plant(1, 100, 0, "corn"), "planted")
end)

test("so_many_plants_and_not_more", function()
    start(function(c) c.Limits.person = 2 end)
    eq({ W.plant(1, 0, 0), W.plant(1, 1, 0), W.plant(1, 2, 0) }, { "planted", "planted", "person_full" })
    eq(W.last(1, "notify")[2], 2, "the text says how many")
    W.players[1].bag.card_vip = 1
    eq({ W.plant(1, 2, 0), W.plant(1, 0, 1), W.plant(1, 1, 1) }, { "planted", "planted", "person_full" }, "two more with the card")
    W.state.raven_alljob, W.levels[1] = "started", 12
    eq({ W.plant(1, 1, 1), W.plant(1, 2, 1) }, { "planted", "person_full" }, "one more with the level")
    eq({ W.exports.countPlants(1) }, { 5, 5 })
    start(function(c) c.Limits.areaMost = 1 end)
    eq({ W.plant(1, 0, 0), W.plant(2, 2, 0) }, { "planted", "area_full" })
end)

test("a_level_for_a_plant", function()
    start(function(c) c.Plants.cabbage.level = 5 end)
    eq(W.plant(1, 0, 0), "planted", "nobody counts levels")
    W.state.raven_alljob, W.levels[1] = "started", 4
    eq(W.plant(1, 1, 0), "level")
    W.levels[1] = 5
    eq(W.plant(1, 1, 0), "planted")
end)

test("not_now", function()
    start()
    W.plant(1, 1, 0)
    local id = W.only()
    local function all()
        return { W.plant(1, 0, 0), W.work(1, "WATER", id), W.work(1, "REFILL", 0) }
    end
    for name, value in pairs({ dead = "nothing", guarded = "hands", cuffed = "hands", locked = "hands", match = "elsewhere", vehicle = "vehicle" }) do
        W.state = { raven_police = "started", raven_inventory = "started", raven_battleworld = "started" }
        W[name][1] = true
        if name ~= "dead" then
            eq(all(), { value, value, value }, name)
        else
            eq({ all() }, { {} }, "the core does not let events of the dead through")
        end
        W[name][1] = nil
    end
    W.bucket[1] = 5
    eq(all(), { "elsewhere", "elsewhere", "elsewhere" })
    W.bucket[1] = nil
    eq({ W.work(1, "WATER", id), W.count(1, "farm_seed_cabbage") }, { "watered", 8 })
end)

test("what_happens_during_the_work_counts", function()
    start()
    local function during(run)
        W.sent = {}
        W.send(1, "begin", GardenWire.PLANT, 1, 0, 0, 0, W.GRASS)
        W.run(100)
        local token = W.last(1, "work")[1]
        run()
        W.run(4000)
        W.send(1, "done", token)
        W.run(100)
        return W.told(1)
    end
    eq(during(function() W.cuffed[1], W.state.raven_police = true, "started" end), "hands")
    W.cuffed[1] = nil
    eq(during(function() W.players[1].coords = vector3(9, 0, 1) end), "too_far")
    W.players[1].coords = vector3(0, 0, 1)
    eq(during(function() W.players[1].bag.farm_seed_cabbage = 0 end), "no_seed")
    W.players[1].bag.farm_seed_cabbage = 5
    eq(during(function() W.plant(2, 0.5, 0) end), "too_close", "somebody else was faster")
    eq({ W.rows(), W.count(1, "farm_seed_cabbage") }, { 1, 5 })
end)

test("the_time_is_measured", function()
    start()
    W.send(1, "begin", GardenWire.PLANT, 1, 0, 0, 0, W.GRASS)
    W.run(1000)
    local token = W.last(1, "work")[1]
    W.send(1, "done", token + 1)
    W.run(10)
    eq(W.told(1), nil, "a number nobody gave out")
    W.send(1, "done", token)
    W.run(100)
    eq({ W.told(1), W.flags, W.rows() }, { "failed", { "early" }, 0 })
    W.send(1, "done", token)
    W.run(100)
    eq(W.rows(), 0, "it is used up")
    W.send(2, "begin", GardenWire.PLANT, 1, 0, 0, 0, W.GRASS)
    W.run(10)
    W.send(2, "begin", GardenWire.PLANT, 1, 100, 0, 0, W.GRASS)
    W.run(10)
    eq(W.told(2), "busy")
    W.send(2, "stop")
    W.run(5000)
    W.send(2, "done", token + 1)
    W.run(100)
    eq({ W.rows(), W.last(2, "over") ~= nil }, { 0, true }, "stopped is stopped")
end)

test("forged_requests", function()
    start()
    W.plant(1, 1, 0)
    local id = W.only()
    W.minutes(1)
    local rows, seeds = W.copy(W.plants), W.count(1, "farm_seed_cabbage")
    local nan, inf = 0 / 0, 1 / 0
    local bad = {
        {}, { "PLANT" }, { 0 }, { 6 }, { 1.5 }, { nan }, { true },
        { 1 }, { 1, 1 }, { 1, 1, nil, 0, 0, W.GRASS }, { 1, 1, 0, 0, 0 }, { 1, 9, 0, 0, 0, W.GRASS }, { 1, "1", 0, 0, 0, W.GRASS }, { 1, 1, 0.5, 0, 0, W.GRASS },
        { 1, 1, nan, 0, 0, W.GRASS }, { 1, 1, inf, 0, 0, W.GRASS }, { 1, 1, "0", 0, 0, W.GRASS }, { 1, 1, 0, 0, 0, "grass" }, { 1, 1, math.maxinteger, 0, 0, W.GRASS },
        { 1, 1, math.mininteger, math.mininteger, math.mininteger, math.mininteger }, { 1, nan, 0, 0, 0, W.GRASS },
        { 2 }, { 2, "1" }, { 2, 0 }, { 2, -1 }, { 2, nan }, { 2, 1.5 }, { 2, math.maxinteger }, { 2, {} },
        { 3, id }, { 3, id, 99 }, { 3, id, "farm_fert" }, { 3, id, nan }, { 3, id, -1 },
        { 4 }, { 4, {} }, { 4, inf },
        { 5 }, { 5, 1 }, { 5, -1 }, { 5, "0" }, { 5, nan },
    }
    for i, args in ipairs(bad) do
        W.clear()
        W.send(1, "begin", table.unpack(args, 1, 6))
        W.run(100)
        eq({ i, W.last(1, "work") and W.last(1, "work")[1], W.told(1), #W.flags, W.errors, W.console }, { i, 0, "failed", 1, {}, {} })
    end
    for _, args in ipairs({ {}, { nan, nan }, { "a", {} }, { 1e300, 1 }, { math.mininteger, math.maxinteger }, { 5000, 5000 } }) do
        W.send(1, "look", table.unpack(args, 1, 2))
        W.run(100)
        eq({ W.last(1, "area")[1], W.last(1, "area")[2] }, { 0, 0 }, "the server takes the square it sees")
    end
    for _, value in ipairs({ nan, "1", -1, 0, {}, math.maxinteger }) do
        W.send(1, "done", value)
    end
    W.send(1, "done")
    W.run(100)
    eq({ W.plants, W.count(1, "farm_seed_cabbage"), W.errors, W.console }, { rows, seeds, {}, {} }, "nothing happened to anything")
end)

test("a_harvest_comes_once", function()
    start(function(c)
        c.Features.theft = {}
        c.Plants.cabbage.harvest = { { item = "farm_cabbage", count = 3 } }
    end)
    W.plant(1, 1, 0)
    local id = ripe()
    W.sent = {}
    W.send(1, "begin", GardenWire.HARVEST, id)
    W.send(2, "begin", GardenWire.HARVEST, id)
    W.run(5000)
    local a, b = W.last(1, "work")[1], W.last(2, "work")[1]
    for _ = 1, 3 do
        W.send(1, "done", a)
        W.send(2, "done", b)
    end
    W.run(500)
    eq((W.players[1].bag.farm_cabbage or 0) + (W.players[2].bag.farm_cabbage or 0), 3, "two at the same moment")
    local told = { [W.told(1)] = true, [W.told(2)] = true }
    eq({ told.harvested, told.wait or told.gone }, { true, true })
    W.minutes(2)
    eq({ W.rows(), W.players[1].meta.raven_garden, W.players[2].meta.raven_garden }, { 0 })
    eq({ W.work(1, "HARVEST", id), W.work(2, "HARVEST", id) }, { "gone", "gone" })
end)

test("a_full_bag_keeps_the_plant", function()
    start(function(c) c.Plants.cabbage.harvest = { { item = "farm_cabbage", count = { 5, 500 } }, { item = "farm_leaf", count = 1 } } end)
    W.plant(1, 1, 0)
    local id = ripe()
    W.players[1].most = 10
    eq({ W.work(1, "HARVEST", id), W.count(1, "farm_cabbage") }, { "no_space", 0 })
    W.players[1].most = 100000
    local luck = W.copy(GardenStore.plants[id].luck)
    W.items.limit.farm_leaf = 0
    eq({ W.work(1, "HARVEST", id), GardenStore.plants[id].luck }, { "no_space", luck }, "trying again never rolls again")
    W.items.limit.farm_leaf = nil
    W.change = "full"
    eq({ W.work(1, "HARVEST", id), W.count(1, "farm_cabbage"), GardenStore.plants[id] ~= nil }, { "no_space", 0, true }, "the bag of the core said no at the last moment")
    W.change = nil
    W.minutes(1)
    eq({ W.plants[id].op, W.players[1].meta.raven_garden }, { 0 })
    eq({ W.work(1, "HARVEST", id), W.count(1, "farm_leaf") }, { "harvested", 1 })
end)

test("a_seed_goes_back_when_planting_fails", function()
    start()
    W.away = true
    eq({ W.plant(1, 1, 0), W.count(1, "farm_seed_cabbage"), next(GardenStore.plants) }, { "failed", 9 })
    W.away = nil
    W.change = "stuck"
    eq({ W.plant(1, 1, 0), W.count(1, "farm_seed_cabbage"), next(GardenStore.plants) }, { "no_seed", 9 })
    W.change = nil
    W.minutes(1)
    eq({ W.rows(), GardenMoves.count(), W.players[1].meta.raven_garden }, { 0, 0 })
    eq(W.plant(1, 1, 0), "planted", "the spot is free again")
end)

test("the_export_fertilises_only_what_is_written_down", function()
    start()
    W.plant(1, 1, 0)
    local id = W.only()
    W.work(1, "WATER", id)
    W.minutes(2)
    W.away = true
    eq({ W.export("fertilise", id, "farm_fert_fast"), W.exports.getPlant(id).fertiliser }, { false, nil })
    W.away = nil
    W.minutes(12)
    local before = W.exports.getPlant(id).percent
    W.plants[id].at, W.plants[id].grown, W.plants[id].water = W.plants[id].born, 0, 900
    eq({ W.export("fertilise", id, "farm_fert_fast"), W.export("fertilise", id, "farm_fert") }, { true, false })
    W.crash(nil, 1)
    W.run(1000)
    local after = W.exports.getPlant(id)
    eq({ after.percent - before <= 1, after.fertiliser }, { true, "farm_fert_fast" }, "it does not count for the time before it")
end)

test("a_dry_plant_has_no_time_left", function()
    start()
    W.plant(1, 1, 0)
    local id = W.only()
    eq(W.exports.getPlant(id).left, -1)
    W.work(1, "WATER", id)
    eq(W.exports.getPlant(id).left > 0, true)
    ripe()
    eq(W.exports.getPlant(id).left, 0)
end)

test("who_is_frozen_at_the_end_gets_nothing_and_is_free_again", function()
    start()
    W.send(1, "begin", GardenWire.PLANT, 1, 100, 0, 0, W.GRASS)
    W.run(50)
    local work = W.last(1, "work")
    W.run(work[3])
    W.frozen = 1
    W.send(1, "done", work[1])
    W.run(100)
    eq({ W.rows(), W.count(1, "farm_seed_cabbage"), GardenWork.of(1) }, { 0, 9, "plant" })
    W.send(1, "stop")
    W.run(100)
    eq({ W.last(1, "over")[1], GardenWork.of(1) }, { work[1] })
    W.frozen = nil
    eq(W.plant(1, 1, 0), "planted")
end)

test("cans_do_not_mix", function()
    start(nil, { farm_seed_cabbage = 3, tool_wateringcan_5 = 1, tool_wateringcan_1 = 1, tool_wateringcan = 1 })
    for x = 0, 2 do
        W.plant(1, x, 0)
    end
    eq(W.work(1, "WATER", 1), "watered")
    eq({ W.count(1, "tool_wateringcan_5"), W.count(1, "tool_wateringcan_1"), W.count(1, "tool_wateringcan") }, { 1, 0, 2 }, "the emptier one first")
    eq(W.work(1, "WATER", 2, 5), "watered", "the one that was used from the bag")
    eq(W.work(1, "WATER", 2), "wet")
    eq({ W.work(1, "REFILL", 0), W.count(1, "tool_wateringcan"), W.count(1, "tool_wateringcan_5") }, { "refilled", 1, 1 })
    W.players[1].bag.card_vip = 1
    eq({ W.work(1, "REFILL", 0), W.count(1, "tool_wateringcan_10") }, { "refilled", 1 }, "a VIP fills in more")
    W.players[1].bag = { tool_wateringcan = 1 }
    eq(W.work(1, "WATER", 3), "empty")
    W.players[1].bag = {}
    eq({ W.work(1, "WATER", 3), W.work(1, "REFILL", 0) }, { "no_can", "no_can" })
    W.players[1].bag = { tool_wateringcan_5 = 1 }
    eq(W.work(1, "REFILL", 0), "can_full")
end)

test("a_can_the_core_counts", function()
    start(nil, { farm_seed_cabbage = 4, tool_can__0_1 = 1, tool_wateringcan_3 = 1 })
    W.uses = { tool_can = 5 }
    for x = 0, 3 do
        W.plant(1, x, 0)
    end
    eq({ W.work(1, "WATER", 1), W.count(1, "tool_can__0_1"), W.count(1, "tool_can__0_0") }, { "watered", 0, 1 })
    eq({ W.work(1, "WATER", 2), W.count(1, "tool_wateringcan_2"), W.count(1, "tool_can__0_0") }, { "watered", 1, 1 }, "a can from before goes on working")
    W.players[1].bag.card_vip = 1
    eq({ W.work(1, "REFILL", 0), W.count(1, "tool_can__0_5"), W.count(1, "tool_wateringcan_2") }, { "refilled", 1, 1 }, "what fits, also for a VIP")
    W.ESX.usable.tool_can(1, "tool_can", "tool_can__0_5")
    eq(W.last(1, "use"), table.pack(2, 5))
    W.ESX.usable.tool_can(1, "tool_can", "tool_can__0_0")
    eq(W.last(1, "use"), table.pack(5, 0))
    W.change = "stuck"
    eq({ W.work(1, "WATER", 3, 5), W.count(1, "tool_can__0_5"), W.count(1, "tool_can__0_4") }, { "failed", 1, 0 }, "no water without the change")
    W.change = nil
    eq({ W.work(1, "WATER", 3, 5), W.count(1, "tool_can__0_4") }, { "watered", 1 })
    quiet()
end)

test("a_core_that_does_not_count_changes_nothing", function()
    start(nil, { farm_seed_cabbage = 1, tool_wateringcan_1 = 1 })
    W.plant(1, 0, 0)
    eq({ W.work(1, "WATER", 1), W.count(1, "tool_wateringcan") }, { "watered", 1 })
    eq({ W.work(1, "REFILL", 0), W.count(1, "tool_wateringcan_5") }, { "refilled", 1 })
    quiet()
end)

test("the_old_names_are_not_missed_with_a_can_the_core_counts", function()
    start()
    W.known = setmetatable({}, { __index = function(_, name) return not name:find("wateringcan") and {} or nil end })
    W.uses = { tool_can = 5 }
    W.restart()
    eq(W.console, {})
    W.uses = nil
    W.restart()
    W.known = nil
    eq({ #W.console, W.console[1]:find("tool_wateringcan", 1, true) ~= nil }, { 1, true })
end)

test("places_with_water", function()
    start(function(c)
        c.Features.natural = false
        c.WaterPlaces = { { coords = vector3(5, 0, 1), radius = 2 } }
    end, { tool_wateringcan = 1 })
    eq({ W.work(1, "REFILL", 0), W.work(1, "REFILL", 1) }, { "no_water", "too_far" })
    W.players[1].coords = vector3(3, 0, 1)
    eq(W.work(1, "REFILL", 1), "refilled")
end)

test("rain_waters_every_plant", function()
    start()
    W.state.raven_weather = "started"
    W.plant(1, 1, 0)
    local id = W.only()
    W.weather = "RAIN"
    W.run(5000)
    eq({ W.last(1, "rain"), GardenClock.raining() > 0 }, { nil, true }, "who knows no plants hears nothing")
    W.send(1, "look", 0, 0)
    W.run(100)
    W.minutes(30)
    eq({ W.exports.getPlant(id).percent, W.exports.getPlant(id).water }, { 50, 900 })
    W.weather = "CLEAR"
    W.run(5000)
    eq({ W.last(1, "rain")[2] > W.last(1, "rain")[1], GardenClock.raining() }, { true, 0 }, "it ended")
    W.minutes(60)
    eq({ W.exports.getPlant(id).percent, W.exports.getPlant(id).water }, { 75, 0 })
    W.restart()
    eq({ W.exports.getPlant(id).percent }, { 75 }, "the rain is written down")
    quiet()
end)

test("a_restart_in_the_middle_changes_nothing", function()
    for _, how in ipairs({ "restart", "crash" }) do
        start()
        W.plant(1, 1, 0)
        local id = W.only()
        W.work(1, "WATER", id)
        W.minutes(5)
        W.saveAll()
        if how == "restart" then
            W.restart()
        else
            W.crash(nil, 60)
            W.run(2000)
        end
        W.minutes(3)
        eq({ how, W.loaded, W.exports.getPlant(id).percent }, { how, 1, how == "restart" and 13 or 15 })
        W.minutes(100)
        eq({ W.exports.getPlant(id).percent, W.exports.getPlant(id).water }, { 25, 0 })
    end
end)

test("the_time_can_stand_still_while_the_server_is_off", function()
    for offline, percent in pairs({ [true] = 25, [false] = 8 }) do
        local function change(c) c.Features.offline = offline end
        start(change)
        W.plant(1, 1, 0)
        local id = W.only()
        W.work(1, "WATER", id)
        W.minutes(5)
        W.restart(change, 86400)
        eq({ offline, W.exports.getPlant(id).percent }, { offline, percent })
    end
end)

test("only_what_changed_is_written_and_many_at_once", function()
    start(function(c) c.Save.batch = 2 end)
    for x = 0, 4 do
        W.plant(1, x * 0.0 + x - 2, 0)
    end
    W.minutes(1)
    W.saved, W.queries = 0, 0
    W.minutes(1)
    eq({ W.saved, W.queries }, { 0, 4 }, "nothing but the clock")
    for id = 1, 5 do
        W.export("water", id)
    end
    W.queries = 0
    W.run(15000)
    eq({ W.saved, W.queries }, { 5, 4 }, "three commands for five plants, and the clock")
    W.export("water", 1, 60)
    W.away = true
    W.run(16000)
    W.away = nil
    W.run(16000)
    eq(W.plants[1].water, 60, "a command that failed is written the next time")
    W.export("water", 2, 77)
    W.fire("onResourceStop", "raven_garden")
    eq(W.plants[2].water, 77, "and what is open when it stops")
end)

test("players_hear_what_is_near", function()
    start()
    W.players[1].coords = vector3(49, 0, 1)
    W.plant(1, 49, 0)
    W.sent = {}
    W.send(2, "look", 0, 0)
    W.run(10)
    local area = W.last(2, "area")
    eq({ area[1], area[2], area[4], area[5], #area[6] }, { 0, 0, 0, 2, 29 }, "one plant next door, and their own number")
    W.players[2].coords = vector3(60, 0, 1)
    W.send(2, "look", 1, 0)
    W.run(10)
    eq(#W.last(2, "area")[6], 0, "it is known already")
    W.export("water", 1)
    eq({ W.last(2, "plant") ~= nil, W.last(1, "plant") }, { true }, "only who looks there hears of it")
    W.players[2].coords = vector3(500, 0, 1)
    W.send(2, "look", 10, 0)
    W.run(10)
    W.sent = {}
    W.export("water", 1, 10)
    eq(#W.sent, 0)
    W.send(2, "look", 0, 0)
    W.run(10)
    eq(W.last(2, "area")[1], 10, "far from where they say")
    W.players[2].coords = vector3(0, 0, 1)
    W.send(2, "look", 0, 0)
    W.run(10)
    eq(#W.last(2, "area")[6], 29)
    W.bucket[2] = 3
    W.fire("esx:dimensionChanged", 2)
    W.sent = {}
    W.export("remove", 1)
    W.run(10)
    eq(#W.sent, 0, "another dimension has no plants")
    W.bucket[2] = 0
    W.fire("esx:dimensionChanged", 2)
    eq(#W.last(2, "area")[6], 0)
    W.quit(2)
    eq(next(GardenStore.plants), nil)
end)

test("items_from_the_bag", function()
    start()
    W.ESX.usable.farm_seed_corn(1)
    eq(W.last(1, "use"), table.pack(1, 2))
    W.ESX.usable.tool_wateringcan_3(1)
    eq(W.last(1, "use"), table.pack(2, 3))
    W.ESX.usable.tool_wateringcan(1)
    eq(W.last(1, "use"), table.pack(5, 0))
    W.known = { farm_corn = {} }
    W.restart()
    W.known = nil
    eq({ #W.console, W.console[1]:find("farm_fert", 1, true) ~= nil }, { 1, true })
end)

test("staff_look_remove_and_restore", function()
    start()
    W.plant(1, 1, 0)
    W.plant(1, 2, 0)
    local function command(id, ...)
        W.sent = {}
        W.command.run(id, { ... })
        W.run(500)
        return W.told(id)
    end
    eq({ command(2, "look"), command(2, "remove"), command(2, "restore") }, { "no_right", "no_right", "no_right" })
    W.players[2].group = "admin"
    eq({ command(2), command(2, "dance"), command(2, "look"), command(2, "look", "1") }, { "staff_usage", "staff_usage", "staff_look", "staff_count" })
    W.state.raven_admin = "started"
    eq(command(2, "look"), "no_right", "raven_admin decides while it runs")
    W.may[2] = "world"
    W.export("water", 1)
    W.minutes(5)
    eq(command(2, "remove", "50"), "staff_removed")
    eq({ next(GardenStore.plants), W.rows(), W.plants[1].gone > 0 }, { nil, 2, true })
    eq(command(2, "remove"), "no_plant")
    W.minutes(60)
    eq(command(2, "restore", "50"), "staff_restored")
    eq({ W.exports.getPlant(1).percent, (W.exports.getPlant(1).water + 30) // 60, (W.exports.countPlants("ann")) }, { 8, 10, 2 },"the time stood still for it")
    eq({ command(2, "restore"), command(2, "remove", "nan"), command(2, "remove", "-5") }, { "staff_none", "staff_removed", "staff_removed" })
    W.restart()
    eq(W.loaded, 0)
    W.sleep(8 * 86400)
    W.minutes(61)
    eq(W.rows(), 0, "gone for good after a week")
    W.command.run(0, { "look" })
    eq(W.console[#W.console], "Only in the game")
    eq(W.errors, {})
end)

test("hooks_can_refuse_and_change", function()
    start()
    local heard = {}
    Config.Hooks.WillPlant = function(_, where) return where.kind ~= "corn", "elsewhere" end
    Config.Hooks.WillWater = function() return false, "Not on a Sunday" end
    Config.Hooks.WillFertilise = function() return false end
    Config.Hooks.WillHarvest = function() error("a mistake") end
    Config.Hooks.Planted = function(id, plant) heard[#heard + 1] = { id, plant.kind } end
    Config.Hooks.Most = function() return 1 end
    eq({ W.plant(1, 0, 0, "corn"), W.plant(1, 0, 0), W.plant(1, 1, 0) }, { "elsewhere", "planted", "person_full" })
    W.work(1, "WATER", 1)
    eq({ W.last(1, "notify")[1], W.work(1, "FEED", 1, 1), heard }, { "Not on a Sunday", "failed", { { 1, "cabbage" } } })
    ripe()
    eq({ W.work(1, "HARVEST", 1), #W.console }, { "failed", 1 }, "a rule with a mistake lets nobody through")
end)

test("a_game_at_the_end", function()
    start(function(c) c.Features.games = { plant = { game = "circle" } } end)
    eq(W.plant(1, 0, 0), "planted", "without raven_minigames there is none")
    W.state.raven_minigames, W.game = "started", false
    eq({ W.plant(1, 1, 0), W.count(1, "farm_seed_cabbage") }, { "lost", 8 })
    W.game = "broken"
    eq({ W.plant(1, 1, 0), W.count(1, "farm_seed_cabbage") }, { "game_failed", 8 })
    W.game = true
    eq(W.plant(1, 1, 0), "planted")
    W.game = nil
    eq(W.plant(1, 2, 0), nil, "it is still on")
    W.send(1, "stop")
    W.run(100)
    eq({ W.count(1, "farm_seed_cabbage"), W.last(1, "over") ~= nil, GardenWork.of(1) }, { 7, true })
    eq(W.errors, {})
end)

test("what_is_off_is_refused", function()
    start(function(c)
        for name in pairs(c.Features) do
            c.Features[name] = name == "zones"
        end
        c.Zones = { { name = "field", coords = vector3(0, 0, 0), radius = 5 } }
    end)
    eq({ W.plant(1, 0, 0), W.work(1, "FEED", 1, 1), W.work(1, "REFILL", 0), W.command }, { "planted", "off", "no_water" })
    W.players[1].coords = vector3(20, 0, 1)
    eq(W.plant(1, 20, 0), "zone", "ordinary ground is off")
    W.state.raven_weather, W.weather = "started", "RAIN"
    W.minutes(1)
    eq({ GardenClock.raining(), next(W.rains) }, { 0 })
end)

test("neighbours_that_are_not_there_or_break", function()
    start()
    W.state = { raven_police = "started", raven_alljob = "started", raven_logs = "started" }
    eq(W.plant(1, 0, 0), "planted")
    eq({ W.logs[1].event, W.logs[1].category }, { "garden:planted", "garden" })
    W.state = {}
    eq(W.plant(1, 1, 0), "planted")
    eq({ W.logs[2].title, W.logs[2].event }, { "Planted" }, "the logs of the core")
    quiet()
end)

test("a_kind_that_left_the_config_waits", function()
    start()
    W.plant(1, 0, 0)
    W.minutes(1)
    W.restart(function(c) c.Plants.cabbage = nil end)
    eq({ W.loaded, W.rows(), #W.console }, { 0, 1, 1 })
    W.restart()
    eq(W.loaded, 1)
end)

test("a_database_that_is_late", function()
    W.fresh()
    W.away = true
    W.boot()
    W.character("ann", { farm_seed_cabbage = 1 })
    W.enter(1, "ann")
    eq({ W.plant(1, 0, 0), W.exports.isReady() }, { "starting", false })
    W.away = nil
    W.run(10000)
    eq({ W.plant(1, 0, 0), W.exports.isReady() }, { "planted", true })
end)

test("the_files_an_owner_kept_from_before_go_on_with_the_old_cans", function()
    local plain = load_module
    load_module = function(name)
        plain(name)
        if name:find("config.framework.server.lua", 1, true) then
            local player = Config.FrameworkPlayer
            Config.FrameworkUses = nil
            Config.FrameworkPlayer = function(...)
                local self = player(...)
                if self then self.pieces, self.level = nil, nil end
                return self
            end
        end
    end
    start(nil, { farm_seed_cabbage = 1, tool_wateringcan_1 = 1 })
    load_module = plain
    W.plant(1, 0, 0)
    eq({ W.work(1, "WATER", 1), W.count(1, "tool_wateringcan") }, { "watered", 1 })
    eq({ W.work(1, "REFILL", 0), W.count(1, "tool_wateringcan_5") }, { "refilled", 1 })
    quiet()
end)
