function vector3(x, y, z)
    return { x = x, y = y, z = z }
end

local function boot(tables, extra)
    Config = { Tables = tables, Acts = { bench = { freeze = true } }, Effects = { shine = { sound = "a" }, smoke = { sound = "b" } }, Most = 100, Duration = 3000 }
    for key, value in pairs(extra or {}) do
        Config[key] = value
    end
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
    load_module("raven_crafting/shared/domain/book.lua")
    local book = CraftBook.new(Config)
    eq(book.problems, {})
    eq({ #book.tables, book.count }, { 2, 4 })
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
    eq({ a.chance, a.duration, a.limit.seconds, a.act.freeze }, { 50, 5000, 3600, true })
    eq({ b.chance, b.duration, b.limit, b.act }, { 80, 5000, nil, nil })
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

test("a_mistake_names_the_table_the_recipe_and_the_method", function()
    wrong({ gives = IRON }, "t > iron: takes nothing, it needs at least one entry in uses, needs or cost")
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
