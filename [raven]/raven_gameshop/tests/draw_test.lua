load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/shared/domain/limits.lua")
load_module("raven_gameshop/shared/domain/book.lua")
load_module("raven_gameshop/shared/domain/draw.lua")

local Rules = GameshopRules
local RARITIES = { { name = "common" }, { name = "rare" }, { name = "legendary" } }

local function make(set, lists)
    set.name = set.name or "box"
    local book = GameshopBook.new({ Sets = { set }, Lists = lists, Rarities = RARITIES, Customs = { points = { label = "Points" } } })
    return book.sets[1], book
end

local function fresh(set)
    local left = {}
    for _, prize in ipairs(set.stocked) do
        left[prize.id] = prize.stock
    end
    return { left = left, owned = {}, points = 0 }
end

--@ Gives these numbers one after the other, then the last one again and again
local function rolls(...)
    local list, at = { ... }, 0
    return function()
        at = math.min(at + 1, #list)
        return list[at]
    end
end

local function names(results)
    local out = {}
    for i, row in ipairs(results) do
        out[i] = row.prize.name .. "x" .. row.count
    end
    return table.concat(out, " ")
end

test("a_weight_of_0_only_comes_with_the_guarantee", function()
    local set = make({ kind = "random", guarantee = { after = 2, prizes = { "y", "z" } }, prizes = { { item = "a" }, { item = "y", weight = 0 }, { item = "z", weight = 0 } } })
    local state = { left = {}, owned = {}, points = 0 }
    eq({ Rules.chances(set, state)[set.prizes[3].id], Rules.open(set, state, 2, function() return 0.99 end)[2].prize.name }, { nil, "z" })
end)

test("a_prize_comes_as_often_as_its_weight_says", function()
    local set = make({ kind = "random", prizes = { { item = "a", weight = 75 }, { item = "b", weight = 25 }, { item = "c", weight = 0 } } })
    local chances = Rules.chances(set, fresh(set))
    eq({ chances[1], chances[2], chances[3] }, { 75.0, 25.0 })
    eq(names(Rules.open(set, fresh(set), 3, rolls(0.0, 0.749, 0.75))), "ax1 ax1 bx1")
    eq(names(Rules.open(set, fresh(set), 1, rolls(0.9999999999999999))), "bx1")
end)

test("a_count_can_be_a_range", function()
    local set = make({ kind = "random", prizes = { { item = "a", count = { 2, 5 } } } })
    eq(names(Rules.open(set, fresh(set), 2, rolls(0.5, 0.0, 0.5, 0.9999))), "ax2 ax5")
end)

test("a_set_of_the_kind_all_gives_everything_and_bonus_things_by_chance", function()
    local set = make({ kind = "all", prizes = { { item = "a", count = 2 }, { item = "b", chance = 10 } } })
    local results, opened = Rules.open(set, fresh(set), 2, rolls(0.5, 0.05))
    eq({ names(results), opened }, { "ax2 ax2 bx1", 2 })
end)

test("a_pick_gives_what_was_picked_and_nothing_else_is_accepted", function()
    local set = make({ kind = "pick", pick = 2, prizes = { { item = "a" }, { item = "b" }, { item = "c" } } })
    eq(names(Rules.open(set, fresh(set), 1, rolls(0), { 1, 3 })), "ax1 cx1")
    eq(Rules.picks(set, { 1, 3 }), { 1, 3 })
    for _, wrong in ipairs({ { 1 }, { 1, 1 }, { 1, 4 }, { 1, 2, 3 }, { 1, 2.5 }, { 1, "2" }, "x" }) do
        eq(Rules.picks(set, wrong), nil)
    end
end)

test("the_guarantee_comes_at_the_latest_and_starts_over", function()
    local set = make({ kind = "random", guarantee = { after = 3, rarity = "legendary" }, prizes = { { item = "a", weight = 99 }, { item = "z", weight = 1, rarity = "legendary" } } })
    local state = fresh(set)
    local results = Rules.open(set, state, 4, rolls(0))
    eq(names(results), "ax1 ax1 zx1 ax1")
    eq({ results[3].guaranteed, state.points }, { true, 1 })
    state.points = 2
    Rules.open(set, state, 1, rolls(0.999))
    eq(state.points, 0)
end)

test("a_guarantee_without_reset_counts_on_after_luck", function()
    local set = make({ kind = "random", guarantee = { after = 5, prizes = "z", reset = false }, prizes = { { item = "a", weight = 50 }, { item = "z", weight = 50 } } })
    local state = fresh(set)
    eq(names(Rules.open(set, state, 4, rolls(0.9))), "zx1 zx1 zx1 zx1")
    eq(state.points, 4)
    local results = Rules.open(set, state, 2, rolls(0))
    eq({ names(results), results[1].guaranteed, state.points }, { "zx1 ax1", true, 1 })
end)

test("luck_before_the_guarantee_starts_it_over_too", function()
    local set = make({ kind = "random", guarantee = { after = 10, prizes = "z" }, prizes = { { item = "a", weight = 50 }, { item = "z", weight = 50 } } })
    local state = fresh(set)
    state.points = 5
    eq(names(Rules.open(set, state, 1, rolls(0.9))), "zx1")
    eq(state.points, 0)
end)

test("the_locked_prize_is_the_one_the_guarantee_gives", function()
    local set = make({ kind = "random", guarantee = { after = 2, rarity = "legendary", choose = true }, prizes = { { item = "a", weight = 98 }, { item = "y", weight = 1, rarity = "legendary" }, { item = "z", weight = 1, rarity = "legendary" } } })
    local state = fresh(set)
    state.lock, state.points = 3, 1
    eq(names(Rules.open(set, state, 1, rolls(0))), "zx1")
    state.points = 0
    eq(names(Rules.open(set, state, 1, rolls(0.985))), "yx1")
    eq(state.points, 1)
end)

test("the_guarantee_takes_another_one_when_the_locked_prize_is_gone", function()
    local set = make({ kind = "random", guarantee = { after = 1, rarity = "legendary", choose = true }, prizes = { { item = "a" }, { item = "y", rarity = "legendary" }, { item = "z", rarity = "legendary", stock = 1 } } })
    local state = fresh(set)
    state.lock = 3
    eq(names(Rules.open(set, state, 2, rolls(0))), "zx1 yx1")
end)

test("the_chance_rises_towards_the_guarantee", function()
    local set = make({ kind = "random", guarantee = { after = 10, rarity = "legendary", soft = { from = 5, add = 20 } }, prizes = { { item = "a", weight = 90 }, { item = "z", weight = 10, rarity = "legendary" } } })
    local state = fresh(set)
    for points, chance in pairs({ [0] = 10, [3] = 10, [4] = 30, [5] = 50, [8] = 100 }) do
        state.points = points
        eq(math.floor(Rules.chances(set, state)[2] + 0.5), chance, "after " .. points)
    end
end)

test("one_in_the_whole_server_comes_out_once", function()
    local set = make({ kind = "random", prizes = { { item = "a", weight = 1 }, { item = "crown", weight = 99, stock = 1 } } })
    local state = fresh(set)
    eq(names(Rules.open(set, state, 3, rolls(0.99))), "crownx1 ax1 ax1")
    eq(Rules.chances(set, state), { [1] = 100.0 })
end)

test("a_set_that_ran_out_opens_fewer", function()
    local set = make({ kind = "random", prizes = { { item = "crown", stock = 2 } } })
    local results, opened = Rules.open(set, fresh(set), 5, rolls(0.5))
    eq({ #results, opened }, { 2, 2 })
end)

test("a_pool_draws_from_what_is_left_and_the_last_one_gets_more", function()
    local set = make({ kind = "random", pool = { last = { item = "trophy" } }, prizes = { { item = "a", stock = 3 }, { item = "b", stock = 1 } } })
    local state = fresh(set)
    eq(Rules.chances(set, state), { 75.0, 25.0 })
    local results, opened = Rules.open(set, state, 9, rolls(0))
    eq({ names(results), opened }, { "ax1 ax1 ax1 bx1 trophyx1", 4 })
    eq(results[5].last, true)
    eq({ Rules.open(set, state, 1, rolls(0)) }, { {}, 0 })
end)

test("a_pool_with_refill_goes_on", function()
    local set = make({ kind = "random", pool = { refill = true }, prizes = { { item = "a", stock = 1 }, { item = "b", stock = 1 } } })
    local state = fresh(set)
    local results, opened = Rules.open(set, state, 5, rolls(0))
    eq({ names(results), opened, state.refilled }, { "ax1 bx1 ax1 bx1 ax1", 5, true })
end)

test("a_weapon_the_player_has_is_left_out_or_becomes_something_else", function()
    local plain = make({ kind = "random", prizes = { { item = "a", weight = 1 }, { weapon = "WEAPON_BAT", weight = 99 } } })
    local state = fresh(plain)
    eq(names(Rules.open(plain, state, 2, rolls(0.9))), "WEAPON_BATx1 ax1")
    local swap = make({ kind = "random", prizes = { { weapon = "WEAPON_BAT", instead = { account = "money", count = 500 } } } })
    state = fresh(swap)
    eq(names(Rules.open(swap, state, 2, rolls(0.9))), "WEAPON_BATx1 moneyx500")
end)

test("a_list_in_a_list_ends_in_something_real", function()
    local set = make({ kind = "random", prizes = { { item = "a", weight = 1 }, { list = "inner", weight = 1 } } }, {
        { name = "inner", prizes = { { list = "deep" } } }, { name = "deep", prizes = { { item = "gem", count = 3 } } },
    })
    local results = Rules.open(set, fresh(set), 1, rolls(0.6))
    eq({ results[1].top.kind, results[1].prize.name, results[1].count }, { "list", "gem", 3 })
end)

test("a_list_with_nothing_left_is_left_out", function()
    local set = make({ kind = "random", prizes = { { item = "a", weight = 1 }, { list = "inner", weight = 99 } } }, {
        { name = "inner", prizes = { { item = "crown", stock = 1 } } },
    })
    eq(#set.stocked, 1)
    eq(names(Rules.open(set, fresh(set), 2, rolls(0.9))), "crownx1 ax1")
end)

test("several_draws_of_one_box_can_all_be_different", function()
    local set = make({ kind = "random", rolls = 3, unique = true, prizes = { { item = "a", weight = 98 }, { item = "b", weight = 1 }, { item = "c", weight = 1 } } })
    local results, opened = Rules.open(set, fresh(set), 1, rolls(0))
    eq({ names(results), opened }, { "ax1 bx1 cx1", 1 })
end)

test("always_comes_on_top_of_a_draw", function()
    local set = make({ kind = "random", prizes = { { nothing = true } }, always = { { item = "ticket" } } })
    local results = Rules.open(set, fresh(set), 2, rolls(0))
    eq(names(results), "nothingx0 ticketx1 nothingx0 ticketx1")
    eq(Rules.merge(results), { { kind = "item", name = "ticket", count = 2 } })
end)

test("the_worst_case_has_the_most_of_everything_that_could_come", function()
    local set = make({ kind = "random", rolls = 2, always = { { item = "ticket" } }, prizes = {
        { item = "a", count = { 1, 5 } }, { item = "b", stock = 3 }, { account = "money", count = 9 }, { nothing = true },
    } })
    eq(Rules.worst(set, fresh(set), 4, {}), {
        { { kind = "item", name = "a", count = 40 }, { kind = "item", name = "ticket", count = 4 } },
        { { kind = "item", name = "b", count = 3 }, { kind = "item", name = "ticket", count = 4 } },
    })
    set = make({ kind = "pick", prizes = { { item = "a", count = 2 }, { item = "b" } } })
    eq(Rules.worst(set, fresh(set), 3, { 1 }), { { { kind = "item", name = "a", count = 6 } } })
end)

test("results_travel_as_numbers", function()
    local set, book = make({ kind = "random", guarantee = { after = 1, prizes = "a" }, prizes = { { item = "a", count = 4 } } })
    local flat = Rules.pack((Rules.open(set, fresh(set), 1, rolls(0))))
    eq(flat, { 1, 1, 4, 1 })
    local row = Rules.unpack(book, flat)[1]
    eq({ row.prize.name, row.count, row.guaranteed, row.last }, { "a", 4, true, false })
end)

test("the_price_grows_with_the_count_and_tells_how_many_are_possible", function()
    local cost = { { kind = "item", name = "coin", count = 2 }, { kind = "account", name = "money", count = 100 } }
    eq(Rules.price(cost, 3)[1].count, 6)
    local held = { coin = 9, money = 250 }
    eq(Rules.afford(cost, function(_, name) return held[name] end, 10), 2)
    eq(Rules.afford({}, nil, 10), 10)
end)

test("the_draw_is_fair_over_many_openings", function()
    math.randomseed(7)
    local set = make({ kind = "random", prizes = { { item = "a", weight = 90 }, { item = "b", weight = 9.5 }, { item = "c", weight = 0.5 } } })
    local count = { a = 0, b = 0, c = 0 }
    local state = fresh(set)
    for _ = 1, 400 do
        for _, row in ipairs((Rules.open(set, state, 100, math.random))) do
            count[row.prize.name] = count[row.prize.name] + 1
        end
    end
    eq({ math.abs(count.a / 400 - 90) < 1, math.abs(count.b / 400 - 9.5) < 1, math.abs(count.c / 400 - 0.5) < 0.2 }, { true, true, true })
end)

test("a_pick_that_can_not_be_done_whole_takes_nothing", function()
    local set = make({ kind = "pick", pick = 2, prizes = { { item = "a", stock = 5 }, { item = "b", stock = 1 } } })
    local state = fresh(set)
    local results, opened = Rules.open(set, state, 2, rolls(0), { 1, 2 })
    eq({ names(results), opened, state.left }, { "ax1 bx1", 1, { [1] = 4, [2] = 0 } })
end)

test("nothing_comes_when_every_chance_misses", function()
    local set = make({ kind = "all", prizes = { { item = "a", chance = 10 } } })
    local results, opened = Rules.open(set, fresh(set), 1, rolls(0.9))
    eq({ #results, opened }, { 0, 1 })
end)

test("a_second_one_is_points_and_leaves_the_stock_alone", function()
    local set, book = make({ kind = "random", prizes = { { item = "ring", stock = 5, once = 40 } } })
    local state = fresh(set)
    local results = Rules.open(set, state, 3, rolls(0.5))
    eq({ results[1].points, results[2].points, results[3].count, state.left[set.prizes[1].id], state.won }, { nil, true, 40, 4, { "once:item:ring" } })
    eq({ #Rules.merge(results), Rules.merge(results)[2].name, Rules.merge(results)[2].count }, { 2, "points", 80 })
    local back = Rules.unpack(book, Rules.pack(results))
    eq({ back[1].points, back[2].points, back[2].count }, { false, true, 40 })
end)

test("what_a_player_has_already_leaves_a_draw_with_0_and_is_never_sold_twice", function()
    local set = make({ kind = "random", prizes = { { item = "ring", once = 0 }, { item = "bread" } } })
    local state = fresh(set)
    state.had = { ["once:item:ring"] = true }
    eq({ Rules.chances(set, state)[set.prizes[1].id], names(Rules.open(set, state, 1, rolls(0.0))) }, { nil, "breadx1" })
    set = make({ kind = "pick", prizes = { { item = "ring", once = 40, cost = 5 } } })
    state = fresh(set)
    eq({ select(2, Rules.open(set, state, 3, rolls(0.0), { 1 })), state.had["once:item:ring"] }, { 1, true })
end)

test("a_prize_with_a_limit_stops_coming", function()
    local set = make({ kind = "random", prizes = { { item = "ring", limit = { count = 2, every = "day" } }, { item = "bread", weight = 0.001 } } })
    local state = fresh(set)
    state.uses = { [set.prizes[1].id] = 2 }
    eq({ names(Rules.open(set, state, 3, rolls(0.0))), state.spent[set.prizes[1].id] }, { "ringx1 ringx1 breadx1", 2 })
end)
