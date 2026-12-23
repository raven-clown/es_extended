load_module("raven_lib/shared/domain/things.lua")
load_module("raven_stealjobs/shared/domain/theft.lua")

local R = StealRules
local function at(x, y, z) return { x = x, y = y or 0.0, z = z or 0.0 } end
local function rolls(...)
    local list, i = { ... }, 0
    return function()
        i = i + 1
        return list[math.min(i, #list)]
    end
end

test("a_place_is_found_again_a_little_off", function()
    local atlas = R.atlas(0.7)
    atlas.add("bin", at(4.0, -8.0))
    eq({ atlas.find(at(3.6, -8.3)), atlas.find(at(5.0, -8.0)) }, { "bin", nil })
    atlas.add("next", at(4.9, -8.0))
    eq({ atlas.find(at(4.6, -8.0)), atlas.find(at(4.1, -8.0)) }, { "next", "bin" })
    atlas.drop("bin", at(4.0, -8.0))
    eq(atlas.find(at(4.0, -8.0)), nil)
end)

test("the_name_of_a_place_gives_its_coords_back", function()
    eq(R.nameOf(at(-10.04, 20.06, 30.0)), "-100:201:300")
    eq(R.coordsOf("-100:201:300"), at(-10.0, 20.1, 30.0))
    eq(R.coordsOf("x"), nil)
end)

test("coords_have_to_be_numbers_of_the_map", function()
    eq({ R.finite(at(1.0)), R.finite(at(0 / 0)), R.finite(at(math.huge)), R.finite({ x = "1", y = 1.0, z = 1.0 }), R.finite({}) }, { true, false, false, false, false })
end)

test("areas_and_blocks", function()
    local job = { area = { { coords = at(0.0), radius = 100.0 } }, blocks = { { coords = at(50.0), radius = 10.0 } } }
    eq({ R.inside(job, at(10.0)), R.inside(job, at(45.0)), R.inside(job, at(150.0)), R.inside({}, at(9999.0)) }, { true, false, false, true })
end)

test("jobs_that_may_and_jobs_that_may_not", function()
    eq({ R.mayJob({}, "x", 0), R.mayJob({ jobs = { x = 2 } }, "x", 1), R.mayJob({ notJobs = { police = true } }, "police", 0), R.mayJob({ notJobs = { police = true } }, "x", 0) },
        { true, false, false, true })
end)

test("cooldowns_by_how_it_ended", function()
    local job = { cooldown = { server = { 10, 10 }, player = { 1, 3 }, onFail = false, onCancel = true } }
    eq(R.cools(job, "success", rolls(0.99)), { server = 10, player = 3 })
    eq(R.cools(job, "failed", rolls(0)), {})
    eq(R.cools(job, "stop", rolls(0)), { server = 10, player = 1 })
end)

test("loot_counts_and_bonus", function()
    local job = {
        gives = { { kind = "item", name = "copper", least = 2, count = 5 } }, onFail = {},
        bonus = { { kind = "item", name = "a", least = 1, count = 1, chance = 50 }, { kind = "item", name = "b", least = 1, count = 1, chance = 50 } }, bonusMost = 1,
    }
    local main, bonus = R.loot(job, "success", rolls(0.0))
    eq({ main[1].count, #bonus, bonus[1].name }, { 2, 1, "a" })
    main, bonus = R.loot(job, "success", rolls(0.999))
    eq({ main[1].count, #bonus }, { 5, 0 })
    main, bonus = R.loot(job, "failed", rolls(0.0))
    eq({ #main, #bonus }, { 0, 0 })
end)

test("pick_takes_each_one_once_and_by_weight", function()
    local job = { pick = 2, bonus = {}, gives = { { name = "a", least = 1, count = 1, chance = 90 }, { name = "b", least = 1, count = 1, chance = 10 } } }
    local main = R.loot(job, "success", rolls(0.95, 0.5))
    eq({ main[1].name, main[2].name, #main }, { "b", "a", 2 })
end)

test("what_leaves_the_bag_and_when", function()
    local job = { needs = {
        { name = "pliers", keep = true, breaks = 50, take = "always" }, { name = "gas", take = "start" }, { name = "bag", take = "always" }, { name = "pick", take = "failed" },
    } }
    local function names(moment, roll)
        local out = {}
        for i, need in ipairs(R.takes(job, moment, rolls(roll))) do
            out[i] = need.name
        end
        return out
    end
    eq(names("start", 0), { "gas" })
    eq(names("success", 0.9), { "bag" })
    eq(names("failed", 0.1), { "pliers", "bag", "pick" })
    eq(names("stop", 0), {})
end)

test("what_is_missing_counts_together", function()
    local job = { needs = { { kind = "item", name = "gas", count = 2, take = "start" }, { kind = "item", name = "gas", count = 1, take = "always" } } }
    local function held() return 2 end
    local need, count = R.missing(job, held)
    eq({ need.name, count }, { "gas", 1 })
    eq(R.missing(job, held, true), nil)
end)

test("with_pick_every_one_needs_room_alone", function()
    local job = { needs = {}, pick = 1, gives = { { kind = "item", name = "a", count = 1 }, { kind = "item", name = "b", count = 1 } } }
    local room = { weight = 0, max = 10, item = function() return { weight = 10 } end }
    local function held() return 0 end
    eq(R.room(job, held, room), nil)
    job.pick = nil
    eq(R.room(job, held, room), "full")
end)

test("with_pick_the_worst_that_can_come_has_room", function()
    local function thing(name, count) return { kind = "item", name = name, count = count } end
    local job = { needs = {}, pick = 2, gives = { thing("a", 1), thing("b", 2), thing("c", 1) } }
    local room = { weight = 0, max = 15, item = function(name) return { weight = 5, limit = name == "c" and 2 or -1 } end }
    local function held() return 0 end
    eq(R.room(job, held, room), nil)
    room.max = 14
    eq(R.room(job, held, room), "full")
    room.max = 100
    job.gives[4] = thing("c", 2)
    eq({ R.room(job, held, room) }, { "full", "c" })
end)

test("the_clock", function()
    eq({ R.clock(0), R.clock(65), R.clock(3725) }, { "0:00", "1:05", "1:02:05" })
end)
