load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/shared/domain/limits.lua")
load_module("raven_itemset/shared/domain/book.lua")

local RARITIES = { { name = "common" }, { name = "rare" }, { name = "legendary" } }

local function boot(config)
    config.Rarities = config.Rarities or RARITIES
    return ItemsetBook.new(config)
end

local function one(set, config)
    config = config or {}
    set.name, config.Sets = set.name or "box", { set }
    local book = boot(config)
    return book.sets[1], book.problems[1], book
end

local function vector(x)
    return { x = x, y = 0.0, z = 0.0 }
end

test("the_configs_that_come_with_it_have_no_mistakes", function()
    Config = {}
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    GetConvar = function(_, default) return default end
    for _, path in ipairs({ "config/config.general.lua", "config/config.effects.lua", "config/config.lists.lua", "config/config.machines.lua",
        "config/sets/boxes.lua", "config/sets/draws.lua", "config/sets/machines.lua" }) do
        load_module("raven_itemset/" .. path)
    end
    local book = ItemsetBook.new(Config)
    eq(book.problems, {})
    eq({ #book.sets, #book.machines, #book.lists }, { 15, 3, 1 })
    local styles = {}
    for _, set in ipairs(book.sets) do
        styles[set.style] = true
    end
    for _, style in ipairs({ "box", "cards", "choose", "reel", "scratch", "capsule", "slot", "wheel", "sticks", "board", "lootbox", "gate", "coin" }) do
        eq(styles[style], true, style)
    end
    --@ A machine that gives back more than it takes makes money out of nothing
    for _, set in ipairs(book.sets) do
        local cost = set.cost[1]
        if cost and cost.kind == "account" then
            local back, all = 0, 0
            for _, prize in ipairs(set.prizes) do
                local weight = set.pool and prize.stock or prize.weight or 1
                all = all + weight
                back = back + (prize.kind == "account" and weight * (prize.count + (prize.most or prize.count)) / 2 or 0)
            end
            if set.pool and set.pool.last and set.pool.last.kind == "account" then
                back = back + set.pool.last.count
            end
            eq({ set.name, back / all * (set.rolls or 1) < cost.count }, { set.name, true })
        end
    end
end)

test("the_item_that_opens_a_set_is_what_it_costs", function()
    local set, problem, book = one({ kind = "all", prizes = { { item = "a" } } })
    eq({ set.item, set.cost, problem, book.usable.box == set }, { "box", { { kind = "item", name = "box", count = 1 } }, nil, true })
    set = one({ kind = "all", item = "card", cost = { account = "money", count = 5 }, prizes = { { item = "a" } } })
    eq({ set.item, set.cost[1].name }, { "card", "money" })
    set = one({ kind = "all", item = false, cost = 500, prizes = { { item = "a" } } })
    eq({ set.item, set.cost[1].count }, { nil, 500 })
end)

test("what_happens_with_a_full_bag_goes_from_the_set_to_the_machine_to_the_config", function()
    local machine = { name = "m", sets = { "a", "b" }, points = { vector(1.0) }, full = "check" }
    local book = boot({ WhenFull = "wait", Machines = { machine }, Sets = {
        { name = "a", kind = "all", full = "over", prizes = { { item = "x" } } },
        { name = "b", kind = "all", prizes = { { item = "x" } } },
    } })
    local a, b = book.set("a"), book.set("b")
    eq({ book.full(a, book.machines[1]), book.full(b, book.machines[1]), book.full(b) }, { "over", "check", "wait" })
    eq(boot({ Sets = { { name = "a", kind = "all", prizes = { { item = "x" } } } } }).full({}), "over")
    local _, problem = one({ kind = "all", full = "maybe", prizes = { { item = "x" } } })
    eq(problem, "set box: full has to be \"over\", \"wait\" or \"check\"")
end)

test("something_for_nothing_has_to_be_wanted", function()
    local free = "costs nothing and has no limit. Give it a cost or a limit, or write free = true when that is what you want"
    local set, problem, book = one({ kind = "all", item = "card", cost = {}, prizes = { { item = "a" } } })
    eq({ problem, book.pays(set) }, { "set box: " .. free, false })
    set, problem, book = one({ kind = "all", item = "card", free = true, prizes = { { item = "a" } } })
    eq({ problem, book.pays(set) }, { nil, true })
    set, problem, book = one({ kind = "all", item = "card", cost = {}, limit = { count = 1, ever = true }, prizes = { { item = "a" } } })
    eq({ problem, book.pays(set) }, { nil, true })
    local machine = { name = "m", sets = "box", points = { vector(1.0) } }
    set, problem = one({ kind = "all", item = false, prizes = { { item = "a" } } }, { Machines = { machine } })
    eq(problem, "machine m: box " .. free)
    machine.cost = 100
    set, problem, book = one({ kind = "all", item = false, prizes = { { item = "a" } } }, { Machines = { machine } })
    eq({ problem, book.pays(set, book.machines[1]), book.cost(set, book.machines[1])[1].count }, { nil, true, 100 })
end)

test("mistakes_are_named", function()
    local cases = {
        { { kind = "some", prizes = { { item = "a" } } }, "set box: kind has to be \"all\", \"pick\" or \"random\"" },
        { { kind = "all", prizes = {} }, "set box: has no prizes" },
        { { kind = "all", style = "reel", prizes = { { item = "a" } } }, "set box: style reel does not go with the kind all, use box, lootbox, gate, cards, scratch" },
        { { kind = "random", style = "board", prizes = { { item = "a" } } }, "set box: the style board needs pool = true, it shows what is left" },
        { { kind = "random", prizes = { { item = "a", weight = 0 } } }, "set box: no prize has a weight, so nothing can come out" },
        { { kind = "random", prizes = { { item = "a", weight = -1 }, { item = "b" } } }, "set box: prizes 1 a: weight has to be a number from 0" },
        { { kind = "random", prizes = { { item = "a", chance = 5 } } }, "set box: prizes 1 a: chance is for sets of the kind all, a prize that is drawn has a weight" },
        { { kind = "random", prizes = { { item = "a", count = { 5, 2 } } , { item = "b" } } }, "set box: prizes 1 a: count has to be a whole number from 1, or two of them like { 1, 5 }" },
        { { kind = "random", prizes = { { item = "a", rarity = "pink" } } }, "set box: prizes 1 there is no rarity pink in Config.Rarities" },
        { { kind = "random", prizes = { { item = "a", stock = 1 }, { item = "a", stock = 1 } } }, "set box: prizes 2 item:a is there twice with a stock, give both a key of their own" },
        { { kind = "random", pool = true, prizes = { { item = "a" } } }, "set box: pool: a needs a stock, how many of it are in there" },
        { { kind = "random", guarantee = { after = 5, prizes = "x" }, prizes = { { item = "a" } } }, "set box: guarantee: none of the prizes is one of these" },
        { { kind = "random", prizes = { { list = "x" }, { item = "a" } } }, "set box: there is no list x" },
        { { kind = "random", style = "slot", slot = { reels = 9 }, prizes = { { item = "a" } } }, "set box: slot has to look like { reels = 3, rows = 1 }, with 3 to 5 reels and 1 or 3 rows" },
        { { kind = "all", window = { fast = true }, prizes = { { item = "a" } } }, "set box: window: there is no option fast" },
        { { kind = "all", prizes = { { item = "a", instead = { item = "b" } } } }, "set box: prizes 1 a: instead is for weapons, a player can only carry one of each" },
    }
    for i, case in ipairs(cases) do
        local _, problem = one(case[1])
        eq(problem, case[2], "case " .. i)
    end
end)

test("a_guarantee_can_start_over_or_count_on", function()
    local function read(guarantee)
        return one({ kind = "random", guarantee = guarantee, prizes = { { item = "a" }, { item = "z", rarity = "legendary" }, { nothing = true, rarity = "legendary" } } }).guarantee
    end
    local plain = read({ after = 5, rarity = "legendary" })
    eq({ plain.reset, plain.hide, #plain.targets, plain.name, plain.lock }, { true, false, 1, "guarantee:box", "lock:box" })
    eq({ read({ after = 5, rarity = "rare", reset = false }).reset, read({ after = 5, prizes = "z", name = "all", hide = true }).name }, { false, "guarantee:all" })
end)

test("lists_do_not_run_in_circles", function()
    local book = boot({ Lists = { { name = "a", prizes = { { list = "b" }, { item = "x" } } }, { name = "b", prizes = { { list = "a" }, { item = "y" } } } } })
    eq(#book.problems > 0, true)
    eq(book.problems[1], "list a: the list a leads back to itself or is too deep")
end)

test("sets_have_the_same_numbers_in_any_order_of_files", function()
    local a, b = { name = "a", kind = "all", prizes = { { item = "x" } } }, { name = "b", kind = "all", prizes = { { item = "y" } } }
    local one, two = boot({ Sets = { a, b } }), boot({ Sets = { b, a } })
    eq({ one.set("b").index, one.set("b").prizes[1].id }, { two.set("b").index, two.set("b").prizes[1].id })
end)

test("a_set_of_another_script_comes_and_goes", function()
    local book = boot({ Sets = { { name = "a", kind = "all", prizes = { { item = "x" } } } } })
    local raw = { name = "b", kind = "random", prizes = { { item = "y", stock = 1 } } }
    local set = book.add(raw, "my_script")
    eq({ set.index, set.owner, book.usable.b == set }, { 2, "my_script", true })
    book.remove(set)
    eq({ book.set("b"), book.usable.b }, {})
    eq({ book.add(raw, "my_script").index, #book.problems }, { 3, 0 })
end)

test("a_machine_has_a_line_a_time_and_a_window_of_its_own", function()
    local config = {
        Queue = { enable = true, turn = 15 }, Window = { enable = true, idle = 30, speed = 1.0 },
        Machines = { { name = "m", sets = "box", points = { vector(1.0), { coords = vector(2.0), radius = 3 } }, people = 1, time = 90, queue = false, window = { speed = 2.0, each = true } } },
    }
    local set, problem, book = one({ kind = "all", window = { each = false }, prizes = { { item = "a" } } }, config)
    local machine = book.machines[1]
    eq(problem, nil)
    eq({ machine.people, machine.idle, machine.time.seconds, machine.queue.enable, machine.points[2].radius }, { 1, 60, 90, false, 3 })
    eq({ book.window(set, machine).speed, book.window(set, machine).each, book.window(set).speed }, { 2.0, false, 1.0 })
end)

test("a_name_keeps_its_number", function()
    eq({ ItemsetBook.hash("item:bread"), ItemsetBook.hash("item:bread") == ItemsetBook.hash("item:water") }, { ItemsetBook.hash("item:bread"), false })
end)

test("a_mistake_that_would_make_a_set_free_or_endless_turns_it_off", function()
    local prizes = { { item = "a" } }
    local cases = {
        { kind = "random", prizes = { { item = "a", stock = "one" }, { item = "b" } } },
        { kind = "random", prizes = { { item = "a", stock = -1 }, { item = "b" } } },
        { kind = "all", prizes = { { item = "a", chance = 0 } } },
        { kind = "random", pool = true, prizes = { { item = "a", stock = 5 }, { item = "b" } } },
        { kind = "all", cost = { acount = "money", count = 500 }, limit = { count = 5, hours = 1 }, prizes = prizes },
        { kind = "all", limit = { count = 1, hour = 24 }, prizes = prizes },
        { kind = "all", limit = { { count = 1, hours = 24 }, { count = 1, every = "yesterday" } }, prizes = prizes },
        { kind = "all", open = { after = "2099-12-24 8pm" }, prizes = prizes },
    }
    for i, case in ipairs(cases) do
        local set, _, book = one(case)
        eq({ set, book.problems[#book.problems] }, { nil, "set box: is off until this is right" }, "case " .. i)
    end
    local set, problem = one({ kind = "random", prizes = { { item = "a", stock = 0 }, { item = "b" } } })
    eq({ set.prizes[1].stock, problem }, { 0, nil })
end)

test("a_machine_with_a_cost_nobody_can_read_is_off", function()
    local function machine(more)
        local out = { name = "m", sets = { "box" }, points = { vector(1.0) } }
        for key, value in pairs(more) do
            out[key] = value
        end
        local _, _, book = one({ kind = "all", prizes = { { item = "a" } } }, { Machines = { out } })
        return #book.machines, book.problems[#book.problems]
    end
    eq({ machine({}) }, { 1, nil })
    eq({ machine({ cost = { item = "coin", count = "x" } }) }, { 0, "machine m: is off until this is right" })
    eq({ machine({ open = { from = "25:00" } }) }, { 0, "machine m: is off until this is right" })
end)
