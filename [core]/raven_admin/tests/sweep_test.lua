local Sweep = load_module("[core]/raven_admin/server/lib/sweep.lua")

local function veh(id, x, y, plate, occupied)
    return { id = id, x = x, y = y, z = 0, plate = plate, occupied = occupied == true }
end

test("empty_vehicles_in_range_are_split_into_owned_and_loose", function()
    local list = {
        veh(1, 10, 0, "OWN 1"),
        veh(2, 20, 0, "LOOSE"),
        veh(3, 30, 0, "OWN 2", true),
        veh(4, 500, 0, "FAR"),
        veh(5, 5, 5, " own 3 "),
    }
    local owned = { ["OWN 1"] = true, ["OWN 3"] = true }
    local plan = Sweep.plan(list, { x = 0, y = 0, z = 0 }, 50, function(plate) return owned[plate] == true end)
    eq(plan.store, { { id = 1, plate = "OWN 1" }, { id = 5, plate = "OWN 3" } })
    eq(plan.delete, { 2 })
    eq(plan.busy, 1)
end)

test("attached_vehicles_and_ones_hitched_to_an_occupied_vehicle_are_left_alone", function()
    local list = {
        veh(1, 0, 0, "TRUCK", true),
        veh(2, 8, 0, "TRAILER"),
        veh(3, 40, 0, "ONFLAT"),
        veh(4, 80, 0, "LOOSE"),
    }
    list[3].attached = true
    Sweep.guard(list, 12)
    local plan = Sweep.plan(list, { x = 0, y = 0, z = 0 }, 200, function() return false end)
    eq(plan.delete, { 4 })
    eq(plan.busy, 3)
end)

test("the_radius_is_capped_and_must_be_a_number", function()
    eq(Sweep.radius(30, 300), 30)
    eq(Sweep.radius(1000, 300), nil)
    eq(Sweep.radius(0, 300), nil)
    eq(Sweep.radius("x", 300), nil)
    eq(Sweep.radius(25.5, 300), 25.5)
end)

test("near_keeps_only_vehicles_inside_the_sphere", function()
    local list = { veh(1, 3, 4, "A"), veh(2, 6, 0, "B"), veh(3, 0, 0, "C") }
    local near = Sweep.near(list, { x = 0, y = 0, z = 0 }, 5)
    eq(#near, 2)
    eq(near[1].id, 1)
    eq(near[2].id, 3)
end)

test("a_plate_is_compared_without_spaces_at_the_ends", function()
    eq(Sweep.plate("  ab 12 "), "AB 12")
    eq(Sweep.plate(nil), nil)
end)
