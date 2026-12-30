for _, name in ipairs({ "duty", "changes", "map", "vehicles", "seats", "places" }) do
    load_module(("raven_hud/shared/domain/%s.lua"):format(name))
end

local JOBS <const> = { police = { "police", "sheriff" }, medics = { "ambulance" } }

test("only who is on duty in one of the jobs counts", function()
    local duty = HudDuty.new(JOBS)
    eq(duty.set(1, "police", true), true)
    eq(duty.set(2, "sheriff", true), true)
    eq(duty.set(3, "ambulance", false), false)
    eq(duty.set(4, "baker", true), false)
    eq({ duty.counts() }, { 2, 0 })
end)

test("a change of job, duty or leaving moves the count once", function()
    local duty = HudDuty.new(JOBS)
    duty.set(1, "police", true)
    eq(duty.set(1, "police", true), false)
    eq(duty.set(1, "ambulance", true), true)
    eq({ duty.counts() }, { 0, 1 })
    eq(duty.set(1, "ambulance", false), true)
    eq(duty.drop(1), false)
    duty.set(1, "police", true)
    eq(duty.drop(1), true)
    eq({ duty.counts() }, { 0, 0 })
end)

test("the page gets a value once and again only when it changed", function()
    local changes = HudChanges.new()
    eq(changes.of("me", { hp = 90, food = 50 }), { hp = 90, food = 50 })
    eq(changes.of("me", { hp = 90, food = 50 }), nil)
    eq(changes.of("me", { hp = 80, food = 50 }), { hp = 80 })
    eq(changes.of("car", { hp = 80 }), { hp = 80 })
end)

test("a list counts as one value", function()
    local changes = HudChanges.new()
    changes.of("car", { tyres = { 100, 100 } })
    eq(changes.of("car", { tyres = { 100, 100 } }), nil)
    eq(changes.of("car", { tyres = { 100, 0 } }), { tyres = { 100, 0 } })
    eq(changes.of("car", { tyres = { 100 } }), { tyres = { 100 } })
end)

test("a page that loads again gets everything", function()
    local changes = HudChanges.new()
    changes.of("me", { hp = 90 })
    changes.forget()
    eq(changes.of("me", { hp = 90 }), { hp = 90 })
    changes.forget("me")
    eq(changes.of("me", { hp = 90 }), { hp = 90 })
end)

local function near(a, b)
    return math.abs(a - b) < 0.0006
end

test("the map of the game keeps its own place when that is what is asked for", function()
    local parts = HudMap.components({ left = 48, bottom = 27, width = 270, height = 190.34 }, { width = 1920, height = 1080 }, { x = 0.025, y = 0.975 })
    eq(parts[1].name, "minimap")
    eq({ near(parts[1].x, -0.0045), near(parts[1].y, 0.002), near(parts[1].w, 0.150), near(parts[1].h, 0.188888) }, { true, true, true, true })
    eq({ parts[2].name, parts[3].name }, { "minimap_mask", "minimap_blur" })
end)

test("a lower map moves up with the plate below it", function()
    local at = HudMap.components({ left = 30, bottom = 102, width = 270, height = 160 }, { width = 1920, height = 1080 }, { x = 0.025, y = 0.975 })[1]
    eq({ near(at.h, 0.188888 * 160 / 190.34), near(at.w, 0.150) }, { true, true })
    eq(near(at.y, 0.002 * 160 / 190.34 - 75 / 1080), true)
    eq(near(at.x, -0.0045 - 18 / 1920), true)
end)

test("on a wide screen the map keeps its size", function()
    local flat = HudMap.components({ left = 30, bottom = 102, width = 270, height = 160 }, { width = 2560, height = 1080 }, { x = 0.0, y = 1.0 })[1]
    eq(near(flat.w, 0.150), true)
end)

test("the kind of a vehicle comes from its class, a model can say otherwise", function()
    local own = { [55] = { kind = "boat", belt = true, top = 90 } }
    eq(HudVehicles.of({ class = 1, model = 1 }, own), { kind = "car", belt = true })
    eq(HudVehicles.of({ class = 8, model = 1 }, own), { kind = "bike", belt = false })
    eq(HudVehicles.of({ class = 13, model = 1 }, own), { kind = "slow", belt = false })
    eq(HudVehicles.of({ class = 14, model = 1 }, own), { kind = "boat", belt = false })
    eq(HudVehicles.of({ class = 15, model = 1 }, own), { kind = "plane", belt = false })
    eq(HudVehicles.of({ class = 16, model = 1 }, own), { kind = "plane", belt = false })
    eq(HudVehicles.of({ class = 21, model = 1 }, own), { kind = "slow", belt = false })
    eq(HudVehicles.of({ class = 9, model = 1, quad = true }, own), { kind = "car", belt = false })
    eq(HudVehicles.of({ class = 1, model = 55 }, own), { kind = "boat", belt = true, top = 90 })
end)

test("two players who want the same seat at once: the first gets it", function()
    local seats = HudSeats.new(1500)
    eq(seats.take(10, 1, 1, 0), true)
    eq(seats.take(10, 1, 2, 100), false)
    eq(seats.take(10, 1, 1, 200), true)
    eq(seats.take(10, 2, 2, 200), true)
    eq(seats.take(10, 1, 2, 1800), true)
end)

test("old seats do not pile up", function()
    local seats = HudSeats.new(1500)
    for i = 1, 500 do
        seats.take(i, 0, 1, i * 10)
    end
    eq(seats.size() <= 260, true)
end)

local PLACES <const> = {
    foot = { ["bottom-right"] = { 30, 70 } },
    corner = { ["bottom-right"] = { 30, 302 } },
    middle = { ["bottom-right"] = { 30, 70 }, ["bottom-center"] = { 0, 210 } },
    map = { ["bottom-left"] = { 30, 280 } },
}

test("the notices move only as far as something stands there", function()
    eq(HudPlaces.of({ shown = true }, PLACES), { ["bottom-right"] = { 30, 70 } })
    eq(HudPlaces.of({ shown = true, mode = "corner" }, PLACES), { ["bottom-right"] = { 30, 302 } })
    eq(HudPlaces.of({ shown = true, mode = "middle", map = true }, PLACES), { ["bottom-right"] = { 30, 70 }, ["bottom-center"] = { 0, 210 }, ["bottom-left"] = { 30, 280 } })
    eq(HudPlaces.of({ shown = false, mode = "middle", map = true }, PLACES), {})
end)

test("only what changed is moved, and what is free goes back", function()
    local before = HudPlaces.of({ shown = true, mode = "middle" }, PLACES)
    local after = HudPlaces.of({ shown = true, mode = "corner" }, PLACES)
    eq(HudPlaces.steps(before, after), { ["bottom-right"] = { 30, 302 }, ["bottom-center"] = false })
    eq(HudPlaces.steps(after, after), {})
    eq(HudPlaces.steps(after, {}), { ["bottom-right"] = false })
end)
