load_module("raven_economy/server/period.lua")
local Usage = load_module("raven_economy/server/usage.lua")

local DAY = 86400
local daily = { reset = "daily", resetAt = 0, limit = 5 }
local shared = { reset = "daily", resetAt = 0, stock = 100 }
local both = { reset = "weekly", resetAt = 0, limit = 3, stock = 10 }

test("scope_is_short_enough_for_the_key", function()
    eq(Usage.scope("shop", "offer"), "shop/offer")
    local long = Usage.scope(string.rep("s", 60), string.rep("o", 80))
    eq(#long <= 96, true)
    eq(long == Usage.scope(string.rep("s", 60), string.rep("o", 80)), true)
    eq(long ~= Usage.scope(string.rep("s", 60), string.rep("o", 79) .. "x"), true)
end)

test("per_player_limit_counts_down_and_resets_next_day", function()
    local rows = {}
    local s = Usage.status(daily, "a/b", rows, {}, 100, 0)
    eq(s.left, 5)
    eq(s.stock, nil)
    eq(s.reset, DAY)
    Usage.add(rows, "a/b", s.period, 3)
    eq(Usage.status(daily, "a/b", rows, {}, 200, 0).left, 2)
    eq({ Usage.allowed(Usage.status(daily, "a/b", rows, {}, 200, 0), 3) }, { false, "limit" })
    Usage.add(rows, "a/b", s.period, 2)
    eq({ Usage.allowed(Usage.status(daily, "a/b", rows, {}, 200, 0), 1) }, { false, "done" })
    local tomorrow = Usage.status(daily, "a/b", rows, {}, DAY + 5, 0)
    eq(tomorrow.left, 5)
    eq(Usage.allowed(tomorrow, 5), true)
    Usage.add(rows, "a/b", tomorrow.period, 1)
    eq(rows["a/b"], { p = tomorrow.period, n = 1 })
end)

test("shared_stock_is_one_counter_for_everyone", function()
    local global = {}
    local s = Usage.status(shared, "x/y", {}, global, 0, 0)
    eq(s.stock, 100)
    Usage.add(global, "x/y", s.period, 60)
    eq(Usage.status(shared, "x/y", { ["x/y"] = { p = s.period, n = 99 } }, global, 0, 0).stock, 40)
    eq({ Usage.allowed(Usage.status(shared, "x/y", {}, global, 0, 0), 41) }, { false, "stock" })
    Usage.add(global, "x/y", s.period, 40)
    eq({ Usage.allowed(Usage.status(shared, "x/y", {}, global, 0, 0), 1) }, { false, "sold_out" })
end)

test("player_limit_is_checked_before_stock", function()
    local rows, global = {}, {}
    local s = Usage.status(both, "w/z", rows, global, 0, 0)
    eq({ s.left, s.stock }, { 3, 10 })
    eq({ Usage.allowed(s, 4) }, { false, "limit" })
    Usage.add(global, "w/z", s.period, 9)
    eq({ Usage.allowed(Usage.status(both, "w/z", rows, global, 0, 0), 2) }, { false, "stock" })
end)

test("no_limits_means_no_reset_shown", function()
    local s = Usage.status({ reset = "daily", resetAt = 0 }, "q", {}, {}, 0, 0)
    eq(s.reset, nil)
    eq(Usage.allowed(s, 999), true)
end)

test("current_is_the_total_to_store_or_nil_after_a_reset", function()
    local rows = {}
    eq(Usage.current(rows, "a/b", "d3"), nil)
    eq(Usage.add(rows, "a/b", "d3", 2), 2)
    eq(Usage.add(rows, "a/b", "d3", 3), 5)
    eq(Usage.current(rows, "a/b", "d3"), 5)
    eq(Usage.current(rows, "a/b", "d4"), nil)
    rows["a/b"] = nil
    eq(Usage.current(rows, "a/b", "d3"), nil)
end)

test("rows_from_sql_keep_their_period", function()
    local rows = Usage.fromRows({ { scope = "a/b", period = "d3", used = "4" }, { scope = 5 } })
    eq(rows, { ["a/b"] = { p = "d3", n = 4 } })
    eq(Usage.used(rows, "a/b", "d3"), 4)
    eq(Usage.used(rows, "a/b", "d4"), 0)
end)

test("what_is_held_counts_until_it_is_let_go", function()
    local rows = {}
    local s = Usage.status(daily, "a/b", rows, {}, 100, 0)
    Usage.hold(rows, "a/b", s.period, 2)
    eq(Usage.status(daily, "a/b", rows, {}, 100, 0).left, 3)
    eq(Usage.current(rows, "a/b", s.period), 0, "only what is done is saved")
    Usage.letGo(rows, "a/b", s.period, 2)
    eq(Usage.status(daily, "a/b", rows, {}, 100, 0).left, 5)
    Usage.hold(rows, "a/b", s.period, 2)
    Usage.letGo(rows, "a/b", s.period, 2, true)
    eq(Usage.current(rows, "a/b", s.period), 2)
    eq(Usage.status(daily, "a/b", rows, {}, 100, 0).left, 3)
end)

test("a_trade_of_yesterday_does_not_touch_the_count_of_today", function()
    local rows = {}
    local old = Usage.status(daily, "a/b", rows, {}, 100, 0).period
    Usage.hold(rows, "a/b", old, 2)
    local today = Usage.status(daily, "a/b", rows, {}, DAY + 5, 0).period
    Usage.add(rows, "a/b", today, 1)
    Usage.letGo(rows, "a/b", old, 2, true)
    eq(rows["a/b"], { p = today, n = 1 })
end)

test("a_count_that_was_cleared_meanwhile_starts_with_the_trade", function()
    local rows = {}
    local period = Usage.status(daily, "a/b", rows, {}, 100, 0).period
    Usage.hold(rows, "a/b", period, 2)
    rows["a/b"] = nil
    Usage.letGo(rows, "a/b", period, 2, true)
    eq(Usage.current(rows, "a/b", period), 2)
end)
