load_module("raven_garden/tests/world.lua")

--@ Whatever goes wrong at whatever moment: a seed is either in the bag or in the ground, a fertiliser in the bag or at the plant, a
--@ harvest in the bag or on the plant. Never both and never neither

local SEED <const>, FOOD <const>, CROP <const> = "farm_seed_cabbage", "farm_fert", "farm_cabbage"

local function owner(c)
    c.Plants.cabbage.harvest = { { item = CROP, count = 3 } }
end

local function start()
    W.fresh()
    W.boot(owner)
    W.character("ann", { [SEED] = 1, [FOOD] = 1 })
    W.enter(1, "ann")
    W.run(100)
end

--@ A plant that is closed, saved and grown
local function grown()
    W.plant(1, 1, 0)
    W.minutes(1)
    local id, plant = W.only()
    GardenStore.settle(plant)
    plant.grown = GardenSetup.settings.kinds[plant.kind].need
    GardenStore.changed(plant)
    W.minutes(1)
    W.saveAll()
    return id
end

local function standing()
    W.plant(1, 1, 0)
    W.minutes(1)
    W.saveAll()
    return (W.only())
end

local function plants()
    local count = 0
    for _ in pairs(GardenStore.plants) do
        count = count + 1
    end
    return count
end

local function fed()
    local count = 0
    for _, plant in pairs(GardenStore.plants) do
        count = count + (plant.food > 0 and 1 or 0)
    end
    return count
end

local WAYS <const> = {
    plant = {
        ready = function() end,
        run = function() W.plant(1, 1, 0) end,
        whole = function(bag) return (bag[SEED] or 0) + plants() == 1 end,
    },
    feed = {
        ready = standing,
        run = function(id) W.work(1, "FEED", id, GardenSetup.settings.foodOf[FOOD]) end,
        whole = function(bag) return plants() == 1 and (bag[FOOD] or 0) + fed() == 1 end,
    },
    harvest = {
        ready = grown,
        run = function(id) W.work(1, "HARVEST", id) end,
        whole = function(bag) return (bag[CROP] or 0) + plants() * 3 == 3 end,
    },
}

--@ Runs a way with something set at a step until the way has no such step any more
local function every(name, set, after)
    local way, step = WAYS[name], 0
    repeat
        step = step + 1
        start()
        local id = way.ready()
        W.steps = 0
        set(step)
        way.run(id)
        --@ Long enough for the look that closes it
        W.run(31000)
        local reached = W.steps >= step
        W.during = nil
        after(way, name .. " " .. step)
        eq(W.errors, {}, name .. " " .. step)
    until not reached
    assert(step > 6, name .. " has too few steps to mean anything")
end

local function settled(way, what)
    W.minutes(3)
    local live = W.players[1]
    eq({ way.whole(live.bag), GardenMoves.count(), live.meta.raven_garden }, { true, 0 }, what)
    for _, row in pairs(W.plants) do
        eq(row.op, 0, what .. " is closed")
    end
    eq(W.rows(), plants(), what .. " has no row too many")
end

for name in pairs(WAYS) do
    test("a_crash_at_every_step_of_" .. name, function()
        for _, saves in ipairs({ "never", "before", "often" }) do
            every(name, function(step)
                W.crashAt = step
                if saves == "often" then
                    W.during = { math.max(1, step - 1), W.saveAll }
                end
            end, function(way, what)
                if W.down and saves == "before" then
                    W.saveAll()
                end
                W.crash(owner)
                W.run(5000)
                W.enter(1, "ann")
                settled(way, what .. " saved " .. saves)
            end)
        end
    end)

    test("a_crash_of_" .. name .. "_and_nobody_comes_back", function()
        every(name, function(step)
            W.crashAt = step
        end, function(way, what)
            W.crash(owner)
            W.minutes(3)
            eq({ way.whole(W.users.ann.bag), GardenMoves.count() }, { true, 0 }, what)
        end)
    end)

    for _, how in ipairs({ "before", "after" }) do
        test("a_query_that_fails_" .. how .. "_it_is_written_in_" .. name, function()
            every(name, function(step)
                W.failAt, W.failHow = step, how
            end, function(way, what)
                W.failAt = nil
                settled(way, what)
            end)
        end)
    end

    test("leaving_at_every_step_of_" .. name, function()
        for _, lost in ipairs({ false, true }) do
            every(name, function(step)
                W.during = { step, function()
                    if W.players[1] then
                        W.slowQuit(1)
                    end
                end }
            end, function(way, what)
                if W.leaving.ann then
                    W.minutes(2)
                    W.landed("ann", lost)
                    W.run(5000)
                    W.enter(1, "ann")
                end
                settled(way, what .. (lost and " lost" or ""))
            end)
        end
    end)
end

test("a_save_that_never_works_keeps_the_step_open", function()
    start()
    W.noSave = true
    W.plant(1, 1, 0)
    W.minutes(10)
    eq({ GardenMoves.count(), W.plants[1].op, plants() }, { 1, 1, 1 }, "nobody knows yet, so nothing is closed")
    W.crash(owner)
    W.noSave = nil
    W.run(5000)
    W.enter(1, "ann")
    W.minutes(2)
    eq({ W.count(1, SEED), plants(), W.rows() }, { 1, 0, 0 }, "what was never saved never happened")
end)

test("a_kind_left_the_config_with_a_step_open", function()
    start()
    local id = grown()
    W.crashAt = W.steps + 5
    W.work(1, "HARVEST", id)
    W.saveAll()
    W.crash(function(c) c.Plants.cabbage = nil end)
    W.run(3000)
    W.enter(1, "ann")
    W.minutes(2)
    local bag = W.count(1, CROP)
    W.restart(owner)
    eq(bag + plants() * 3, 3, "it comes back when the kind does, unless it was harvested")
end)
