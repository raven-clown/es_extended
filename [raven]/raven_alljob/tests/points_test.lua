local Points = load_module("[raven]/raven_alljob/shared/points.lua")

local job = { id = "mine", coords = { x = 100.0, y = -200.0, z = 40.0 }, radius = 25.0 }
local spots = { { level = 1, count = 8 }, { level = 10, count = 3, yield = 1 } }

test("same_job_gives_the_same_points_every_time", function()
    eq(Points.build(job, spots, 4.0), Points.build(job, spots, 4.0))
end)

test("different_jobs_get_different_layouts", function()
    local other = { id = "rice", coords = job.coords, radius = 25.0 }
    local a, b = Points.build(job, spots, 4.0), Points.build(other, spots, 4.0)
    eq(a[1].x == b[1].x and a[1].y == b[1].y, false)
end)

test("count_and_tiers_follow_the_spots", function()
    local list = Points.build(job, spots, 4.0)
    eq(#list, 11)
    eq(list[1].tier, 1)
    eq(list[1].level, 1)
    eq(list[1].yield, 0)
    eq(list[9].tier, 2)
    eq(list[9].level, 10)
    eq(list[11].yield, 1)
end)

test("points_stay_inside_the_area", function()
    for _, p in ipairs(Points.build(job, spots, 4.0)) do
        local dx, dy = p.x - job.coords.x, p.y - job.coords.y
        eq(dx * dx + dy * dy <= 22.05 * 22.05, true)
    end
end)

test("points_keep_their_margin_when_there_is_room", function()
    local list = Points.build(job, spots, 4.0)
    for i = 1, #list do
        for k = i + 1, #list do
            local dx, dy = list[i].x - list[k].x, list[i].y - list[k].y
            eq(math.sqrt(dx * dx + dy * dy) >= 1.99, true, ("points %d and %d"):format(i, k))
        end
    end
end)

test("job_spots_replace_the_defaults", function()
    local own = { id = "x", coords = job.coords, radius = 10.0, spots = { { level = 1, count = 2 } } }
    eq(#Points.build(own, spots, 2.0), 2)
    eq(#Points.build({ id = "y", coords = job.coords, radius = 10.0 }, nil, 2.0), 8)
end)
