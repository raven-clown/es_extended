load_module("raven_logs/shared/domain/text.lua")
load_module("raven_logs/server/lib/id.lua")
local Economy = load_module("raven_logs/shared/domain/economy.lua")
local Sql = load_module("raven_logs/server/lib/economy_sql.lua")

local DAY <const> = 86400
local MOST <const> = { scripts = 2, names = 2, pairs = 2 }

local function row(resource, name, flow, got, gave)
    return { resource = resource, name = name, flow = flow, got = got, gave = gave, n = 1 }
end

test("days_and_hours_follow_the_clock_of_the_server", function()
    eq(Economy.offset(0, 7), 25200)
    eq(Economy.offset(0, 5.5), 19800)
    eq(Economy.offset(0, -3), -10800)
    eq({ Economy.day(DAY - 1, 0), Economy.day(DAY - 1, 25200) }, { 0, 1 })
    eq(Economy.hour(3600 * 23, 25200), 30)
end)

test("a_range_never_leaves_today_and_the_longest_time", function()
    eq({ Economy.range({}, 100, 7, 30) }, { 94, 100 })
    eq({ Economy.range({ from = "90", to = "95" }, 100, 7, 30) }, { 90, 95 })
    eq({ Economy.range({ from = "1", to = "900" }, 100, 7, 30) }, { 71, 100 })
    eq({ Economy.range({ from = "99", to = "95" }, 100, 7, 30) }, { 95, 95 })
    eq({ Economy.range({ from = "x", to = "y" }, 100, 7, 30) }, { 94, 100 })
    eq({ Economy.range({ from = "nan", to = "inf" }, 100, 7, 30) }, { 94, 100 })
end)

test("only_scripts_make_or_use_up_something", function()
    local s = Economy.sum({ row("a", "x", 0, 10, 4), row("a", "x", 1, 7, 7), row("a", "x", 2, 99, 99), row("a", "x", 3, 2, 3), row("a", "x", 9, 5, 5) })
    eq(s, { made = 10, used = 4, got = 7, gave = 7, took = 2, put = 3, n = 3 })
end)

test("lines_are_cut_but_the_total_and_the_count_are_not", function()
    local out = Economy.shape({ row("a", "x", 0, 5, 0), row("b", "x", 0, 9, 0), row("c", "y", 0, 0, 20), row("c", "z", 0, "1", "0") }, MOST)
    eq({ out.total.made, out.total.used }, { 15, 20 })
    eq(out.count, { scripts = 3, names = 3, pairs = 4 })
    eq({ out.scripts[1].resource, out.scripts[2].resource, #out.scripts }, { "c", "b", 2 })
    eq({ out.names[1].name, out.names[2].name }, { "y", "x" })
    eq({ out.pairs[1].resource, out.pairs[1].name }, { "c", "y" })
end)

test("a_slot_has_one_line_with_every_way", function()
    local out = Economy.series({ { slot = 9, flow = 0, got = 5, gave = 1 }, { slot = "7", flow = "1", got = "2", gave = "2" }, { slot = 9, flow = 3, got = 0, gave = 4 }, { slot = 8, flow = 2, got = 1, gave = 1 } })
    eq(out, { { 7, 0, 0, 2, 2, 0, 0 }, { 9, 5, 1, 0, 0, 0, 4 } })
end)

test("an_hour_of_the_week_is_an_average", function()
    --@ Day 4 since 1970 was a Monday
    local monday = 4 * 24
    local out = Economy.week({ { monday, 10, 2 }, { monday + 168, 30, 4 }, { monday + 169, 8, 0 } }, monday, monday + 169)
    eq(out, { { 0, 0, 20, 3 }, { 0, 1, 4, 0 } })
end)

test("a_wallet_keeps_its_amount_until_the_next_record", function()
    local out = Economy.balance({
        { slot = 2, identifier = "a", name = "bank", after = 150, delta = 50 },
        { slot = 4, identifier = "b", name = "bank", after = 10, delta = -5 },
        { slot = 4, identifier = "a", name = "cash", after = 3, delta = 3 },
    }, 1, 4)
    eq(out, { names = { "bank", "cash" }, rows = { { 1, 115, 0 }, { 2, 165, 0 }, { 3, 165, 0 }, { 4, 160, 3 } } })
    eq(Economy.balance({}, 1, 4), { names = {}, rows = {} })
end)

test("what_was_counted_becomes_one_line_per_time", function()
    eq(Economy.lines({ { slot = 2, name = "b", amount = 5 }, { slot = 1, name = "a", amount = 1 }, { slot = 2, name = "a", amount = "2" } }),
        { names = { "a", "b" }, rows = { { 1, 1, 0 }, { 2, 2, 5 } } })
end)

test("what_is_gone_is_zero_and_not_the_last_amount", function()
    local out = Economy.lines({ { slot = 1, name = "iron", amount = 7 } }, { { slot = 1 }, { slot = 2 } })
    eq(out.rows, { { 1, 7 }, { 2, 0 } })
    eq(Economy.lines({}, { { slot = 1 } }), { names = {}, rows = {} })
    local list = Sql.saveHeld({ { "item", "iron", 5, 1 }, { "item", "wood", 2, 1 }, { "item", "gold", 1, 1 } }, 48, 2)
    eq(#list, 6)
    for i = 1, #list do
        local _, marks = list[i].query:gsub("%?", "")
        eq(marks, #list[i].values)
    end
    local zero = 0
    for i = 1, #list do
        if list[i].query:find("^UPDATE") then
            zero = zero + 1
            eq(list[i].values[2], list[i].values[1] == 0 and 48 or 2)
        end
    end
    eq(zero, 2)
end)

test("a_running_hour_counts_for_its_part", function()
    local s = Economy.sum({ row("a", "x", 0, 100, 0) }, { row("a", "x", 0, 60, 30) }, 0.25)
    eq({ s.made, s.used }, { 115, 8 })
end)

test("players_and_storages_are_counted_together", function()
    local held = Economy.held(2, { "money", "bank" })
    held:add("players", "p1", { items = { iron = 5, bread = 0 }, accounts = { money = 10, bank = 90, chips = 500 }, weapons = { WEAPON_BAT = { ammo = 0 } } })
    held:add("players", "p2", { items = { iron = 2 }, accounts = { bank = 300 } })
    held:add("vaults", "v1", { items = { iron = 9 }, accounts = { money = 40 }, weapons = { WEAPON_BAT = { {}, {} } } })
    held:add("trunks", "t1", {})
    local iron = held:now("item", { "iron" })
    eq({ iron.amount, iron.holders }, { 16, 3 })
    eq(iron.top, { { key = "v1", place = "vaults", amount = 9 }, { key = "p1", place = "players", amount = 5 } })
    eq(iron.places[1], { place = "vaults", amount = 9, holders = 1 })
    eq(held:now("weapon", nil).amount, 3)
    local rich = held:now("account", { "money", "bank" })
    eq({ rich.amount, rich.top[1].key, rich.top[2].key }, { 440, "p2", "p1" })
    eq(held:now("item", { "gold" }).amount, 0)
    eq(#held:rows(), 5)
end)

test("one_hour_is_added_in_one_transaction_behind_the_mark", function()
    local list = Sql.roll({ upto = 5, from = 10, to = 20, hour = 49 }, { "" })
    eq(#list, 6)
    eq(list[1].query:find("FOR UPDATE", 1, true) ~= nil, true)
    eq(list[2].values, { 0, 49, { "" }, { "" }, 5, 10, 20 })
    eq(list[3].values, { 1, 2, { "" }, { "" }, 5, 10, 20 })
    eq(list[4].values, { 2, { "" }, { "" }, 5, 10, 20 })
    eq(list[5].values, { 2, { "" }, { "" }, 5, 10, 20 })
    eq(list[6].values, { 20, 5 })
    for i = 1, 6 do
        local _, marks = list[i].query:gsub("%?", "")
        eq(marks, #list[i].values)
    end
end)

test("every_question_has_as_many_marks_as_values", function()
    local city = { kind = "item", names = { "iron" }, resource = "raven_alljob", from = 1, to = 9 }
    local person = { kind = "account", identifiers = { "char1:a" }, from = 1, to = 9, fromTime = 0, toTime = 10 }
    for _, q in ipairs({
        { Sql.combos(city) }, { Sql.total(city) }, { Sql.series(city) }, { Sql.combos(person) }, { Sql.series(person) },
        { Sql.people(city, "made", 5) }, { Sql.playerHours(person, 0, { "" }) }, { Sql.balance(person, 0, 3600) },
        { Sql.held({ kind = "item", names = { "iron" }, from = 1, to = 2 }) }, { Sql.heldSlots({ from = 1, to = 2 }) },
    }) do
        local _, marks = q[1]:gsub("%?", "")
        eq(marks, #q[2])
        eq(q[1]:find("@slot", 1, true), nil)
    end
end)

test("the_short_list_of_players_is_used_when_it_knows_the_answer", function()
    local function short(kind, names, resource)
        local sql = Sql.people({ kind = kind, names = names, resource = resource, from = 1, to = 2 }, "made", 5)
        return sql:find("raven_logs_totals_players", 1, true) ~= nil
    end
    eq({ short("item"), short("account", { "bank" }), short("item", { "iron" }), short("account", { "bank" }, "shop") }, { true, true, false, false })
end)

test("players_can_only_be_sorted_by_a_known_measure", function()
    local good = Sql.people({ kind = "item", from = 1, to = 2 }, "gave", 5)
    local bad = Sql.people({ kind = "item", from = 1, to = 2 }, "1; DROP TABLE users", 5)
    eq(good:find("ORDER BY `gave` DESC LIMIT 5", 1, true) ~= nil, true)
    eq({ bad:find("ORDER BY `made`", 1, true) ~= nil, bad:find("DROP", 1, true) }, { true })
end)
