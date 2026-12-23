function vector3(x, y, z)
    return { x = x, y = y, z = z }
end

local function boot(tables, extra)
    Config = { Tables = tables, Acts = { bench = { freeze = true } }, Effects = { shine = { sound = "a" }, smoke = { sound = "b" } }, Most = 100, Duration = 3000 }
    for key, value in pairs(extra or {}) do
        Config[key] = value
    end
    load_module("raven_lib/shared/domain/things.lua")
    load_module("raven_lib/shared/domain/limits.lua")
    load_module("raven_crafting/shared/domain/book.lua")
    return CraftBook.new(Config)
end

local function one(recipe)
    local book = boot({ { name = "t", recipes = { recipe } } })
    return book.tables[1].recipes[1], book.problems, book
end

local function wrong(recipe, text)
    local read, problems = one(recipe)
    eq(read, nil, text)
    eq(problems[1], text)
end

local IRON <const> = { item = "iron" }

test("the_shipped_tables_have_nothing_wrong", function()
    Config = nil
    GetConvar = function(_, value) return value end
    for _, path in ipairs({ "config/config.general.lua", "config/config.effects.lua", "config/config.locale.lua" }) do
        load_module("raven_crafting/" .. path)
    end
    for name in __list("raven_crafting/config/tables"):gmatch("[^\n]+") do
        load_module("raven_crafting/config/tables/" .. name)
    end
    load_module("raven_lib/shared/domain/things.lua")
    load_module("raven_lib/shared/domain/limits.lua")
    load_module("raven_crafting/shared/domain/book.lua")
    local book = CraftBook.new(Config)
    eq(book.problems, {})
    eq({ #book.tables, book.count }, { 2, 5 })
    eq(book.tables[1].name, "armory")
    eq(#book.vaults, 2)
end)

test("a_short_recipe_gets_every_default", function()
    local recipe, problems = one({ gives = { item = "bread", count = 2 }, uses = { item = "flour", count = 3 } })
    eq(problems, {})
    local method = recipe.methods[1]
    eq({ recipe.name, recipe.index, method.name, method.chance, method.duration, method.most }, { "bread", 1, "1", 100, 3000, 100 })
    eq(method.gives, { { kind = "item", name = "bread", count = 2 } })
    eq(method.uses, { { kind = "item", name = "flour", count = 3 } })
    eq({ method.needs, method.boost, method.protect, method.onFail, method.vaults }, { {}, {}, {}, {}, {} })
end)

test("a_method_uses_what_the_recipe_says_and_false_turns_it_off", function()
    local book = boot({ {
        name = "t", duration = 9000, act = "bench", effects = { success = "shine", failed = "smoke" },
        recipes = { {
            gives = IRON, uses = { item = "ore" }, chance = 50, duration = 5000, limit = { count = 1, hours = 1 },
            methods = { {}, { name = "b", chance = 80, limit = false, act = false, effects = { failed = false } } },
        }, { name = "slow", gives = IRON, uses = { item = "ore" } } },
    } })
    eq(book.problems, {})
    local a, b = book.tables[1].recipes[1].methods[1], book.tables[1].recipes[1].methods[2]
    eq({ a.chance, a.duration, a.limits[1].seconds, a.act.freeze }, { 50, 5000, 3600, true })
    eq({ b.chance, b.duration, #b.limits, b.act }, { 80, 5000, 0, nil })
    eq({ a.effects.guaranteed.sound, a.effects.protected.sound }, { "a", "b" })
    eq({ b.effects.success.sound, b.effects.failed, b.effects.protected }, { "a", false, false })
    eq(book.tables[1].recipes[2].methods[1].duration, 9000)
end)

test("false_turns_the_effects_and_the_chance_off_too", function()
    local book = boot({ { name = "t", effects = { success = "shine" }, recipes = { {
        gives = IRON, uses = { item = "ore" }, chance = 50, methods = { {}, { name = "b", chance = false, effects = false } },
    } } } })
    eq(book.problems, {})
    local a, b = book.tables[1].recipes[1].methods[1], book.tables[1].recipes[1].methods[2]
    eq({ a.chance, a.effects.success.sound }, { 50, "a" })
    eq({ b.chance, b.effects.success, b.effects.guaranteed }, { 100, false, false })
end)

test("a_name_that_does_not_fit_in_the_database_leaves_the_recipe_out", function()
    local long = ("x"):rep(101)
    wrong({ gives = IRON, uses = { item = "a" }, guarantee = { name = long, after = 1 } }, "t > iron: " .. long .. " is too long to be saved, 100 characters is the most")
    wrong({ gives = IRON, uses = { item = "a" }, limit = { count = 1, hours = 1, name = long } }, "t > iron: limit:" .. long .. " is too long to be saved, 100 characters is the most")
end)

test("money_of_the_cost_and_of_uses_in_one_account_is_one_sum", function()
    local recipe = one({ gives = IRON, cost = 500, uses = { { account = "money", count = 100 }, { item = "ore" } } })
    eq(recipe.methods[1].uses, { { kind = "account", name = "money", count = 600 }, { kind = "item", name = "ore", count = 1 } })
    recipe = one({ gives = IRON, cost = { account = "bank", count = 5 }, uses = { item = "ore" } })
    eq(recipe.methods[1].uses[1], { kind = "account", name = "bank", count = 5 })
    recipe = one({ gives = IRON, cost = 5 })
    eq(#recipe.methods[1].uses, 1)
end)

test("a_recipe_that_takes_nothing_needs_a_limit_or_has_to_say_it_is_free", function()
    local recipe, problems = one({ gives = IRON, free = true })
    eq(problems, {})
    eq(#recipe.methods[1].uses, 0)
    recipe, problems = one({ gives = IRON, limit = { count = 1, ever = true } })
    eq(problems, {})
    eq(#recipe.methods[1].limits, 1)
    recipe, problems = one({ gives = IRON, methods = { { free = true }, { uses = { item = "ore" } } } })
    eq({ #problems, #recipe.methods }, { 0, 2 })
end)

test("a_way_to_get_something_for_nothing_without_end_is_named", function()
    local endless = "t > iron: takes nothing and has no limit, anybody could make it without end. Give it one, or free = true when that is meant"
    local failing = "t > iron: a failure takes nothing and gives something, anybody could do that without end. Give the limit tries = true, or free = true when that is meant"
    wrong({ gives = IRON, needs = { item = "hammer" } }, endless)
    wrong({ gives = IRON, needs = { item = "hammer", onFail = "break" } }, endless)
    local once = { count = 1, ever = true }
    wrong({ gives = IRON, limit = once, chance = 50, onFail = { item = "ash" } }, failing)
    wrong({ gives = IRON, limit = once, game = "ring", send = { export = "a:b", on = "always" } }, failing)
    for _, fine in ipairs({
        { gives = IRON, needs = { item = "hammer", onSuccess = "break" } },
        { gives = IRON, limit = { count = 1, ever = true, tries = true }, chance = 50, onFail = { item = "ash" } },
        { gives = IRON, limit = once, chance = 50 },
        { gives = IRON, limit = once, onFail = { item = "ash" } },
        { gives = IRON, uses = { item = "ore" }, chance = 50, onFail = { item = "ash" } },
        { gives = IRON, limit = once, chance = 50, onFail = { item = "ash" }, free = true },
    }) do
        local _, problems = one(fine)
        eq(problems, {})
    end
end)

test("a_second_limit_never_shares_the_count_of_a_method", function()
    local _, problems, book = one({ gives = IRON, uses = { item = "ore" }, methods = {
        { limit = { { count = 1, ever = true }, { count = 5, ever = true } } }, { limit = { count = 2, ever = true } },
    } })
    eq(problems, {})
    local seen = {}
    for _, method in ipairs(book.tables[1].recipes[1].methods) do
        for _, limit in ipairs(method.limits) do
            eq(seen[limit.name], nil)
            seen[limit.name] = true
        end
    end
end)

test("an_effect_is_a_name_a_table_or_a_list", function()
    local recipe, problems = one({ gives = IRON, uses = { item = "a" }, effects = { work = { "shine", { object = { move = "spin" } } }, failed = "smoke" } })
    eq(problems, {})
    local effects = recipe.methods[1].effects
    eq({ effects.work[1].sound, effects.work[2].object.move, effects.failed.sound, effects.protected.sound }, { "a", "spin", "b", "b" })
    wrong({ gives = IRON, uses = { item = "a" }, effects = { work = { "shine", "nothing" } } }, "t > iron: effects work: there is no nothing in config.effects.lua")
    wrong({ gives = IRON, uses = { item = "a" }, effects = { work = { object = { move = "jump" } } } },
        "t > iron: effect work: object needs move = \"shake\", \"press\", \"lift\", \"spin\" or \"sway\", or dict and clip")
    local broken = boot({}, { Effects = { a = { object = true }, b = true } })
    table.sort(broken.problems)
    eq(broken.problems, { "config.effects.lua: effect a: object has to be a table", "config.effects.lua: effect b has to be a table" })
    local book = boot({}, { Effects = { bad = { ped = { dict = "a" } } } })
    eq(book.problems, { "config.effects.lua: effect bad: ped needs a scenario, or dict and clip" })
end)

test("a_table_for_a_few_people_closes_by_itself", function()
    local function read(def)
        def.name, def.recipes = "t", { { gives = IRON, uses = { item = "a" } } }
        local book = boot({ def })
        return { book.tables[1].people, book.tables[1].idle }, book.problems[1]
    end
    eq(read({}), {})
    eq(read({ people = 2 }), { 2, 60 })
    eq(read({ people = 2, idle = false }), { 2, false })
    eq(read({ idle = 30 }), { nil, 30 })
    eq(select(2, read({ people = 0 })), "t: people has to be a whole number from 1")
    eq(select(2, read({ idle = 2 })), "t: idle has to be a whole number of seconds from 5")
end)

test("a_table_has_its_own_line_time_and_window", function()
    local function read(def, config)
        def.name, def.recipes = "t", { { gives = IRON, uses = { item = "a" } } }
        local book = boot({ def }, config)
        return book.tables[1], book.problems[1]
    end
    local config = { Queue = { enable = true, turn = 20, open = true }, Window = { stay = true, search = 8, time = 300 } }
    local plain = read({}, config)
    eq({ plain.queue, plain.time.seconds, plain.window.search }, { { enable = true, turn = 20, open = true }, 300, 8 })
    local own = read({ queue = { turn = 5 }, time = { seconds = 60, waiting = true }, window = { stay = false } }, config)
    eq({ own.queue, own.time, own.window.stay, own.window.search }, { { enable = true, turn = 5, open = true }, { seconds = 60, waiting = true }, false, 8 })
    eq({ read({ queue = false }, config).queue.enable, read({ time = false }, config).time }, { false })
    eq(select(2, read({ window = { stya = false } }, config)), "t: window: there is no option stya")
    eq(select(2, read({ time = 1 }, config)), "t: time has to be a whole number of seconds from 5, or look like { seconds = 120, waiting = true }")
    eq({ read({}, { Window = false }).window.enable, read({ window = { enable = true } }, { Window = false }).window.enable }, { false, true })
end)

test("a_mistake_names_the_table_the_recipe_and_the_method", function()
    wrong({ gives = IRON, uses = { item = "a" }, send = { event = "x", must = true } }, "t > iron: send 1: must = true needs an export, an event can not answer")
    wrong({ gives = IRON }, "t > iron: takes nothing and has no limit, anybody could make it without end. Give it one, or free = true when that is meant")
    wrong({ gives = IRON, uses = { item = "a", count = 0 } }, "t > iron: uses 1 a: count has to be a whole number from 1")
    wrong({ gives = IRON, uses = { item = "a", count = 1.5 } }, "t > iron: uses 1 a: count has to be a whole number from 1")
    wrong({ gives = IRON, uses = { count = 1 } }, "t > iron: uses 1 names no item, weapon or account")
    wrong({ gives = IRON, uses = { item = "a" }, chance = 0 }, "t > iron: chance has to be above 0 and up to 100")
    wrong({ gives = IRON, uses = { item = "a" }, needs = { item = "a" } }, "t > iron: a is in uses and in needs, it can only be in one of them once")
    wrong({ gives = IRON, uses = { { item = "a" }, { item = "a" } } }, "t > iron: a is in uses and in uses, it can only be in one of them once")
    wrong({ gives = IRON, uses = { item = "a" }, boost = { item = "b" } }, "t > iron: boost 1: chance has to be above 0 and up to 100")
    wrong({ gives = IRON, uses = { item = "a" }, protect = { weapon = "WEAPON_BAT" } }, "t > iron: protect 1: a weapon can not be used for this")
    wrong({ gives = IRON, uses = { item = "a" }, act = "nothing" }, "t > iron: act: there is no nothing in config.effects.lua")
    wrong({ gives = IRON, uses = { item = "a" }, guarantee = { name = "x" } }, "t > iron: guarantee has to look like { name = \"rifles\", after = 10 }")
    wrong({ gives = IRON, uses = { item = "a" }, limit = { count = 2 } }, "t > iron: limit has to look like { count = 5, hours = 24 }")
    wrong({ gives = IRON, uses = { item = "a" }, methods = { {}, { name = "b", vaults = { vault = "x" } } } },
        "t > iron > method b: vaults has to look like { source = \"raven_vault\", vault = \"personal\" }")
    wrong({ uses = { item = "a" } }, "t > recipe 1: has no name")
    wrong({ name = "x", uses = { item = "a" } }, "t > x: gives nothing")
end)

test("a_recipe_with_a_mistake_is_left_out_and_the_others_stay", function()
    local book = boot({ { name = "t", recipes = {
        { gives = IRON }, { gives = { item = "ok" }, uses = { item = "a" } }, { gives = { item = "ok" }, uses = { item = "a" } },
    }, categories = { { name = "c", recipes = { "ok", "gone" } }, { name = "c" } } } })
    local entry = book.tables[1]
    eq({ #entry.recipes, entry.recipes[1].name, entry.recipes[1].index }, { 1, "ok", 1 })
    eq(entry.categories, { { name = "c", label = "c", recipes = { 1 } } })
    eq(#book.problems, 4)
end)

test("tables_get_the_same_number_whatever_file_loads_first", function()
    local a = { name = "b_table", recipes = { { gives = IRON, uses = { item = "a" }, guarantee = { name = "g2", after = 1 } } } }
    local b = { name = "a_table", recipes = { { gives = IRON, uses = { item = "a" }, guarantee = { name = "g1", after = 1 } } } }
    local first, second = boot({ a, b }), boot({ b, a })
    eq({ first.tables[1].name, first.counters }, { "a_table", { "g1", "g2" } })
    eq({ second.tables[1].name, second.counters }, { "a_table", { "g1", "g2" } })
    eq(first.table("b_table").index, 2)
    eq(#boot({ a, a, {} }).problems, 2)
end)

test("the_same_vault_in_two_recipes_is_one_vault", function()
    local _, problems, book = one({ gives = IRON, uses = { item = "a" }, vaults = { { source = "raven_vault", vault = "p", jobs = { police = 2 } } },
        methods = { {}, { name = "b", vaults = { { vault = "p", source = "raven_vault", jobs = { police = 2 } }, { source = "raven_vault", vault = "p", jobs = { police = 3 } } } } } })
    eq(problems, {})
    eq(#book.vaults, 2)
    eq(book.tables[1].recipes[1].methods[2].vaults, { 1, 2 })
    eq({ book.tables[1].vaults, book.tables[1].things }, { { 1, 2 }, { { kind = "item", name = "a" } } })
end)

test("what_a_needed_item_becomes_is_read", function()
    local recipe, problems = one({ gives = IRON, needs = { { item = "hammer", onFail = "break" }, { weapon = "weapon_bat", onSuccess = { weapon = "WEAPON_CROWBAR", ammo = 3 } }, { item = "book" } } })
    eq(problems, {})
    local needs = recipe.methods[1].needs
    eq({ needs[1].onFail, needs[1].onSuccess }, { {}, nil })
    eq({ needs[2].name, needs[2].onSuccess }, { "WEAPON_BAT", { { kind = "weapon", name = "WEAPON_CROWBAR", count = 1, ammo = 3 } } })
    eq({ needs[3].onFail, needs[3].onSuccess }, {})
end)

test("things_of_other_scripts_need_a_name_in_the_config", function()
    wrong({ gives = IRON, uses = { custom = "exp", count = 5 } }, "t > iron: uses 1 there is no exp in Config.Customs of config.general.lua")
    local book = boot({ { name = "t", recipes = { { gives = { custom = "exp", count = 50 }, uses = { item = "a" }, needs = { custom = "level", count = 3 } } } } },
        { Customs = { exp = { label = "Experience" }, level = {} } })
    eq(book.problems, {})
    eq(book.tables[1].recipes[1].name, "exp")
    eq(book.tables[1].recipes[1].methods[1].gives, { { kind = "custom", name = "exp", label = "Experience", count = 50 } })
    eq({ book.tables[1].customs, book.tables[1].things }, { { "level", "exp" }, { { kind = "item", name = "a" } } })
end)

test("a_recipe_can_send_something_instead_of_giving_it", function()
    local recipe, problems = one({ name = "parcel", label = "Parcel", image = "box.png", uses = { item = "a" }, send = { export = "my_exp:add", args = { 50 } } })
    eq(problems, {})
    eq(recipe.methods[1].gives, {})
    eq(recipe.methods[1].send, { { resource = "my_exp", export = "add", args = { 50 }, on = "success", must = false } })
    recipe = one({ gives = IRON, uses = { item = "a" }, send = { "a:b", { event = "x", on = "always" }, { clientEvent = "y" } } })
    eq({ recipe.methods[1].send[1].export, recipe.methods[1].send[2].on, recipe.methods[1].send[3].must }, { "b", "always", false })
    wrong({ name = "x", uses = { item = "a" }, send = "a:b" }, "t > x: gives nothing, so it needs a label")
    wrong({ gives = IRON, uses = { item = "a" }, send = "my_exp" }, "t > iron: send 1 has to look like { export = \"my_exp:add\", args = { 50 } } or { event = \"my_exp:add\" }")
    wrong({ gives = IRON, uses = { item = "a" }, send = { export = "a:b", on = "maybe" } }, "t > iron: send 1: on has to be \"success\", \"failed\" or \"always\"")
    wrong({ gives = IRON, uses = { item = "a" }, send = { { export = "a:b", must = true }, { export = "a:c", must = true } } },
        "t > iron: send 2: only one of them can have must = true, a yes of the first can not be taken back")
end)

test("limits_are_read_with_their_owner_and_time", function()
    local recipe, problems, book = one({ gives = IRON, uses = { item = "a" }, limit = {
        { count = 5, every = "day", at = "06:30" }, { count = 100, every = "week", on = "fri", per = "server" }, { ever = true, per = "job" },
    } })
    eq(problems, {})
    local limits = recipe.methods[1].limits
    eq({ limits[1].name, limits[1].per, limits[1].at, limits[1].seconds }, { "limit:t:iron", "player", 390, nil })
    eq({ limits[2].name, limits[2].per, limits[2].at, limits[2].on }, { "limit:t:iron#2", "server", 0, 6 })
    eq({ limits[3].ever, limits[3].count, limits[3].per }, { true, 1, "job" })
    eq(#book.tables[1].counters, 3)
    wrong({ gives = IRON, uses = { item = "a" }, limit = { every = "year" } }, "t > iron: limit: every has to be \"hour\", \"day\", \"week\" or \"month\"")
    wrong({ gives = IRON, uses = { item = "a" }, limit = { every = "day", at = "25:00" } }, "t > iron: limit: at has to look like \"06:00\"")
    wrong({ gives = IRON, uses = { item = "a" }, limit = { every = "month", on = 31 } }, "t > iron: limit: on has to be a day like \"mon\" for a week, 1 to 28 for a month")
    wrong({ gives = IRON, uses = { item = "a" }, limit = { hours = 1, per = "gang" } }, "t > iron: limit: per has to be \"player\", \"job\" or \"server\"")
    wrong({ gives = IRON, uses = { item = "a" }, limit = { { name = "x", hours = 1 }, { name = "x", hours = 1 } } }, "t > iron: limit:x is in this recipe twice")
end)

test("a_shared_limit_has_one_time", function()
    local a = { gives = IRON, uses = { item = "a" }, limit = { name = "x", count = 5, hours = 1 } }
    eq(#boot({ { name = "t", recipes = { a, { gives = { item = "b" }, uses = { item = "a" }, limit = { name = "x", count = 2, hours = 1 } } } } }).problems, 0)
    eq(boot({ { name = "t", recipes = { a, { gives = { item = "b" }, uses = { item = "a" }, limit = { name = "x", count = 2, hours = 24 } } } } }).problems[1],
        "t > b: limit:x is shared with another recipe that has another time, give both the same")
end)

test("opening_hours_are_read_and_mistakes_named", function()
    local recipe, problems = one({ gives = IRON, uses = { item = "a" }, open = { from = "20:00", to = "02:00", days = { "fri", "sat" }, after = "2026-12-24", before = "2027-01-01 12:30" } })
    eq(problems, {})
    eq(recipe.methods[1].open, { { from = 1200, to = 120, days = { [6] = true, [7] = true }, after = { year = 2026, month = 12, day = 24, hour = 0, min = 0 },
        before = { year = 2027, month = 1, day = 1, hour = 12, min = 30 } } })
    wrong({ gives = IRON, uses = { item = "a" }, open = { from = "8", to = "9" } }, "t > iron: open 1 has to look like { from = \"20:00\", to = \"23:00\" }")
    wrong({ gives = IRON, uses = { item = "a" }, open = { days = "monday" } }, "t > iron: open 1: monday is no day, write sun, mon, tue, wed, thu, fri or sat")
    wrong({ gives = IRON, uses = { item = "a" }, open = { after = "24/12/2026" } }, "t > iron: open 1: after has to look like \"2026-12-24\" or \"2026-12-24 18:00\"")
end)

test("a_table_that_moves_needs_more_points_than_it_shows", function()
    local function moving(roam, count, more)
        local points = {}
        for i = 1, count do
            points[i] = { coords = vector3(i, 0, 0) }
        end
        local def = { name = "t", points = points, roam = roam, recipes = { { gives = IRON, uses = { item = "a" } } } }
        for key, value in pairs(more or {}) do
            def[key] = value
        end
        local book = boot({ def })
        return book.tables[1], book.problems[1]
    end
    eq(moving({ minutes = 30 }, 3).roam, { show = 1, seconds = 1800, tell = false })
    eq(select(2, moving({ show = 2, minutes = 30 }, 2)), "t: roam shows 2 points, it needs more points than that to move between")
    eq(select(2, moving({ seconds = 5 }, 2)), "t: roam has to look like { show = 1, minutes = 30 }, a minute is the least")
    eq(select(2, moving(nil, 1, { layout = "round" })), "t: there is no layout round")
    eq({ moving(nil, 1, { layout = "side", position = "top-left" }).layout }, { "side" })
end)
