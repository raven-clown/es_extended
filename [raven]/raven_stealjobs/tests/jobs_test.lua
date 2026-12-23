load_module("raven_lib/shared/domain/things.lua")
load_module("raven_stealjobs/shared/domain/jobs.lua")

local AT <const> = { x = 1.0, y = 2.0, z = 3.0 }

local function book(jobs, more)
    local config = { Jobs = jobs, Acts = { search = { scenario = "S" } }, Effects = {}, Duration = 5000, Police = { jobs = { "police" } } }
    for key, value in pairs(more or {}) do
        config[key] = value
    end
    return StealBook.new(config)
end

local function one(fields)
    local def = { name = "cable", points = { AT }, cooldown = 60 }
    for key, value in pairs(fields) do
        def[key] = value
    end
    local out = book({ def })
    return out.jobs[1], out.problems
end

test("a_small_job_gets_everything_it_left_out", function()
    local job, problems = one({})
    eq(problems, {})
    eq({ job.index, job.label, job.duration, job.show, job.chance, job.cancel, job.holding, job.radius, job.height }, { 1, "cable", { 5000, 5000 }, "bar", 100, true, false, 1.5, 0.0 })
    eq(job.points[1], { index = 1, coords = AT, radius = 1.5 })
end)

test("a_cooldown_alone_is_the_one_of_the_place", function()
    eq(one({ cooldown = 300 }).cooldown.point, { 300, 300 })
    eq(one({ cooldown = { minutes = 10 } }).cooldown.point, { 600, 600 })
    eq(one({ cooldown = { 60, 90 } }).cooldown.point, { 60, 90 })
end)

test("the_three_cooldowns_go_together", function()
    local rule = one({ cooldown = { server = 10, point = { 20, 30 }, player = { hours = 1 }, group = "all", onFail = false, onCancel = true } }).cooldown
    eq(rule, { server = { 10, 10 }, point = { 20, 30 }, player = { 3600, 3600 }, group = "all", onFail = false, onCancel = true })
end)

test("a_wrong_cooldown_is_told", function()
    local job, problems = one({ cooldown = { player = "soon", server = 5 } })
    eq(job.cooldown.player, nil)
    eq(problems, { "job cable: cooldown.player has to be seconds, { 300, 900 } or { minutes = 10 }" })
end)

test("a_job_without_any_cooldown_is_told", function()
    local _, problems = one({ cooldown = false, gives = { item = "copper" } })
    eq(problems, { "job cable: has no cooldown, so it can be done without end" })
end)

test("models_need_a_cooldown_of_the_player_too", function()
    local def = { name = "bins", models = "prop_bin_01a", cooldown = 60, gone = true }
    local out = book({ def })
    eq(out.problems, {
        "job bins: gone only works with points",
        "job bins: the server does not see the props of the map, so a job with models needs cooldown.player. 60 seconds are used",
    })
    eq(out.jobs[1].cooldown.player, { 60, 60 })
    eq({ out.jobs[1].models, out.jobs[1].gone, out.jobs[1].radius, out.jobs[1].height }, { { "prop_bin_01a" }, false, 2.0, 0.8 })
end)

test("a_job_has_points_or_models", function()
    eq(#book({ { name = "a" } }).jobs, 0)
    eq(#book({ { name = "a", models = { "x" }, points = { AT } } }).jobs, 0)
end)

test("counts_from_to_carry_the_most", function()
    local job, problems = one({ gives = { { item = "copper", count = { 2, 5 } }, { account = "money", count = 10 } }, bonus = { { item = "ring", chance = 5 } } })
    eq(problems, {})
    eq({ job.gives[1].least, job.gives[1].count, job.gives[2].least, job.bonus[1].chance }, { 2, 5, 10, 5 })
    local _, wrong = one({ gives = { item = "copper", count = { 5, 2 } } })
    eq(wrong, { "job cable: gives 1 copper: count has to look like { 1, 3 }" })
end)

test("holding_and_a_game_do_not_go_together", function()
    local job, problems = one({ holding = true, game = { name = "ring", at = "end", difficulty = "hard" } })
    eq({ job.holding, job.game.last, job.game.options }, { false, true, { difficulty = "hard" } })
    eq(#problems, 1)
end)

test("police_and_alert_use_the_jobs_of_the_config", function()
    local job = one({ police = 2, alert = true })
    eq(job.police, { count = 2, jobs = { "police" } })
    eq({ job.alert.on, job.alert.chance, job.alert.jobs }, { { start = true }, 100, { "police" } })
    eq(one({ police = { count = 1, jobs = "sheriff" } }).police.jobs, { "sheriff" })
    eq(one({ police = 0 }).police, nil)
end)

test("a_name_that_is_not_there_and_a_field_nobody_reads_are_told", function()
    local job, problems = one({ act = { "search", "dance" }, colldown = 5 })
    eq(#job.act, 1)
    eq(problems, { "job cable: act: there is no dance in config.effects.lua", "job cable: does not know colldown" })
end)

test("areas_and_blocks_take_one_or_a_list", function()
    local function bins(fields)
        fields.name, fields.models, fields.cooldown = "bins", "x", { player = 5 }
        return book({ fields }).jobs[1]
    end
    eq(bins({ area = AT }).area, { { coords = AT, radius = 100.0 } })
    eq(bins({ blocks = { { coords = AT, radius = 5 }, AT } }).blocks, { { coords = AT, radius = 5.0 }, { coords = AT, radius = 50.0 } })
end)

test("options_that_would_do_nothing_are_told", function()
    local job, problems = one({ area = AT, blocks = AT, gone = true, cooldown = { player = 5, group = "a|b" } })
    eq({ job.area, job.blocks, job.gone, job.cooldown.group }, { nil, nil, false, "cable" })
    eq(problems, { "job cable: area only works with models", "job cable: blocks only works with models",
        "job cable: cooldown.group has to be letters, numbers, _ and -, 40 at most", "job cable: gone needs a cooldown.point, the prop is away as long as that" })
end)

test("the_numbers_follow_the_names_and_not_the_files", function()
    local a, b = { name = "b", points = { AT }, cooldown = 5 }, { name = "a", points = { AT }, cooldown = 5 }
    eq(book({ a, b }).job("a").index, 1)
    eq(book({ b, a }).job("a").index, 1)
    eq(#book({ a, a }).jobs, 1)
    eq(#book({ { name = "off", enable = false, points = { AT } } }).jobs, 0)
end)

test("the_examples_have_no_problem", function()
    function vector3(x, y, z) return { x = x, y = y, z = z } end
    Config = nil
    load_module("raven_stealjobs/config/config.general.lua")
    load_module("raven_stealjobs/config/config.effects.lua")
    for _, name in ipairs({ "bins", "cables", "vending" }) do
        load_module("raven_stealjobs/config/jobs/" .. name .. ".lua")
    end
    local out = StealBook.new(Config)
    eq(out.problems, {})
    eq({ #out.jobs, out.places }, { 3, 4 })
end)
