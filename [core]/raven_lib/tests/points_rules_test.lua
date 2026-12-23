load_module("raven_lib/shared/domain/points.lua")

local R = RavenPointsRules

local function point(extra)
    local p = R.prepare({ marker = { sprite = 27 } })
    for k, v in pairs(extra or {}) do p[k] = v end
    return p
end

local function scan(points, dist, dead, inVehicle)
    local streamed = {}
    local near, best = R.scan(points, function(p) return dist[p.id] end, dead, inVehicle, function(p, what) streamed[#streamed + 1] = p.id .. ":" .. what end)
    local ids = {}
    for i = 1, #near do ids[i] = near[i].id end
    return ids, best and best.id, streamed
end

test("a_new_point_gets_its_defaults", function()
    local p = R.prepare({})
    eq({ p.alive, p.radius, p.drawDistance }, { true, 1.5, 15.0 })
    p = R.prepare({ radius = 3.0, marker = { distance = 30.0 } })
    eq({ p.radius, p.drawDistance }, { 3.0, 30.0 })
end)

test("the_nearest_point_in_its_radius_is_active", function()
    local a, b, c = point({ id = "a" }), point({ id = "b" }), point({ id = "c" })
    local near, best = scan({ a, b, c }, { a = 1.2, b = 0.5, c = 9.0 }, false, false)
    eq(near, { "a", "b", "c" })
    eq(best, "b")
end)

test("points_out_of_draw_distance_are_neither_drawn_nor_active", function()
    local near, best = scan({ point({ id = "a" }) }, { a = 20.0 }, false, false)
    eq({ #near, best }, { 0, nil })
end)

test("a_dead_player_gets_no_points", function()
    local near, best = scan({ point({ id = "a" }) }, { a = 0.2 }, true, false)
    eq({ #near, best }, { 0, nil })
end)

test("vehicle_points_follow_whether_the_player_drives", function()
    local car, foot = point({ id = "car", vehicle = true }), point({ id = "foot", vehicle = false })
    eq(scan({ car, foot }, { car = 0.1, foot = 0.2 }, false, true), { "car" })
    eq(scan({ car, foot }, { car = 0.1, foot = 0.2 }, false, false), { "foot" })
end)

test("can_see_hides_a_point_and_a_disabled_marker_is_not_drawn", function()
    local hidden = point({ id = "h", canSee = function() return false end })
    local plain = point({ id = "p", marker = { enable = false } })
    local near, best = scan({ hidden, plain }, { h = 0.1, p = 0.5 }, false, false)
    eq(near, {})
    eq(best, "p")
end)

test("a_hidden_point_goes_away_with_its_prop_and_comes_back", function()
    local p = point({ id = "o", object = { model = "prop" }, entity = 5, hidden = true })
    local near, best, streamed = scan({ p }, { o = 0.5 }, false, false)
    eq({ #near, best, streamed }, { 0, nil, { "o:despawn" } })
    p.entity = nil
    eq(select(3, scan({ p }, { o = 0.5 }, false, false)), {})
    p.hidden = false
    near, best, streamed = scan({ p }, { o = 0.5 }, false, false)
    eq({ #near, best, streamed }, { 1, "o", { "o:spawn" } })
end)

test("props_stream_in_close_and_out_far", function()
    local p = point({ id = "o", object = { model = "prop" } })
    local _, _, streamed = scan({ p }, { o = 50.0 }, false, false)
    eq(streamed, { "o:spawn" })
    p.entity = 1
    _, _, streamed = scan({ p }, { o = 65.0 }, false, false)
    eq(streamed, {})
    _, _, streamed = scan({ p }, { o = 71.0 }, false, false)
    eq(streamed, { "o:despawn" })
    p.entity, p.spawning = nil, true
    _, _, streamed = scan({ p }, { o = 1.0 }, false, false)
    eq(streamed, {})
end)

test("markers_use_the_active_or_idle_colour", function()
    local p = point()
    eq(R.markerColor(p, p), { 62, 199, 88, 150 })
    eq(R.markerColor(p, nil), { 103, 177, 186, 150 })
    p.marker.active = { 1, 2, 3, 4 }
    eq(R.markerColor(p, p), { 1, 2, 3, 4 })
    eq(R.markerSize(p), 3.0)
end)

test("the_loop_waits_less_near_points", function()
    eq(R.nextWait(0, nil), 750)
    eq(R.nextWait(1, nil), 250)
    eq(R.nextWait(0, {}), 250)
end)

test("a_ped_streams_like_a_prop_and_a_missing_model_is_not_retried", function()
    local p = point({ id = "o", ped = { model = "someone" } })
    local _, _, streamed = scan({ p }, { o = 50.0 }, false, false)
    eq(streamed, { "o:spawn" })
    p.failed = true
    _, _, streamed = scan({ p }, { o = 50.0 }, false, false)
    eq(streamed, {})
end)

test("a_point_with_only_a_floating_text_is_drawn", function()
    local p = R.prepare({ id = "t", title = { text = "Garage", distance = 8.0, idle = { 1, 2, 3 }, active = { 4, 5, 6 } } })
    eq(p.drawDistance, 8.0)
    eq(scan({ p }, { t = 7.0 }, false, false), { "t" })
    eq({ R.titleColor(p, nil), R.titleColor(p, p) }, { { 1, 2, 3 }, { 4, 5, 6 } })
    eq(R.prepare({ title = { enable = false, text = "x" } }).title, nil)
end)
