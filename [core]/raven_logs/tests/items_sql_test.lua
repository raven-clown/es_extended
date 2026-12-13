local Id = load_module("[core]/raven_logs/server/lib/id.lua")
local Sql = load_module("[core]/raven_logs/server/lib/items_sql.lua")

test("insert_has_no_nil_params", function()
    local sql, params, n = Sql.insert({
        { id = 1, kind = "item", name = "bread", delta = 5, after = 5, resource = "shop" },
        { id = 2, identifier = "char1:a", license = "license:a", char = "A", kind = "account", name = "money", delta = -10, after = 90, resource = "es_extended", event = "esx:giveInventoryItem", by = 7, where = "server/modules/inventory.lua:133", reason = "Gift", place = "trunk:ABC", move = "1.1", peer = "char1:b", peerChar = "B" },
    })
    eq(n, 34)
    for i = 1, n do
        eq(params[i] ~= nil, true, "param " .. i)
    end
    eq(sql:find("^INSERT INTO `raven_logs_items`") ~= nil, true)
    eq(params[11], 0)
    eq(params[17 + 11], 7)
    eq(params[17 + 15], "1.1")
    eq((Sql.insert({ { id = 1, kind = "item", name = "x", resource = "r" } }, true)):find("^INSERT IGNORE") ~= nil, true)
end)

test("search_player_matches_both_sides_of_a_move", function()
    local sql, params = Sql.search({ player = "x", identifiers = { "char1:a" }, licenses = { "license:a" }, item = "bread" }, 1000, Id.floor)
    eq(params[1], "bread")
    eq(params[2], { "char1:a" })
    eq(params[4], { "char1:a" })
    eq(sql:find("`peer` IN (?)", 1, true) ~= nil, true)
end)

test("search_rejects_unknown_kind", function()
    local _, params = Sql.search({ kind = "nope" }, 1, Id.floor)
    eq(#params, 0)
end)

test("trace_back_from_gain_with_move_finds_the_giver", function()
    local sql, params = Sql.step({ id = 50, name = "bread", delta = 5, move = "9.1", identifier = "b" }, "back")
    eq(sql:find("`move` = ?", 1, true) ~= nil, true)
    eq(params, { "9.1", 50 })
end)

test("trace_back_from_stash_take_finds_who_put_it_in", function()
    local sql, params = Sql.step({ id = 50, name = "bread", delta = 5, place = "trunk:ABC", identifier = "b" }, "back")
    eq(sql:find("`place` = ? AND `name` = ? AND `delta` < 0 AND `id` < ?", 1, true) ~= nil, true)
    eq(params, { "trunk:ABC", "bread", 50 })
end)

test("trace_back_from_removal_finds_the_previous_gain", function()
    local sql, params = Sql.step({ id = 40, name = "bread", delta = -5, identifier = "a" }, "back")
    eq(sql:find("`identifier` = ? AND `name` = ? AND `delta` > 0 AND `id` < ?", 1, true) ~= nil, true)
    eq(params, { "a", "bread", 40 })
end)

test("trace_back_stops_at_the_origin", function()
    eq(Sql.step({ id = 10, name = "bread", delta = 5, identifier = "a" }, "back"), nil)
end)

test("trace_forward_from_gain_finds_the_next_removal", function()
    local sql, params = Sql.step({ id = 10, name = "bread", delta = 5, identifier = "a" }, "forward")
    eq(sql:find("`delta` < 0 AND `id` > ? ORDER BY `id` ASC", 1, true) ~= nil, true)
    eq(params, { "a", "bread", 10 })
end)

test("trace_forward_stops_when_consumed", function()
    eq(Sql.step({ id = 10, name = "bread", delta = -1, identifier = "a" }, "forward"), nil)
end)

test("graph_queries_use_the_holder_and_place_indexes", function()
    local sql, params = Sql.byHolder("char1:a", { "money", "bank" }, 100, 200, 99999)
    eq(sql:find("WHERE `identifier` = ? AND `name` IN (?) AND `id` >= ? AND `id` < ? ORDER BY `id` DESC LIMIT ?", 1, true) ~= nil, true)
    eq(params, { "char1:a", { "money", "bank" }, 100, 200, 5000 })
    sql, params = Sql.byPlace("raven_trunk:ABC", { "x" }, nil, nil, nil)
    eq(sql:find("WHERE `place` = ? AND `name` IN (?) ORDER BY", 1, true) ~= nil, true)
    eq(params, { "raven_trunk:ABC", { "x" }, 2000 })
    sql, params = Sql.byMoves({ "1.1", "1.2" })
    eq(params, { { "1.1", "1.2" } })
    eq(sql:find("`move` IN (?)", 1, true) ~= nil, true)
end)

test("entry_maps_columns", function()
    local e = Sql.entry({ id = 3, char_name = "A", by_src = 0, location = "x:1", peer_char = "B", delta = "5", after = "6" })
    eq(e.char, "A")
    eq(e.by, nil)
    eq(e.where, "x:1")
    eq(e.peerChar, "B")
    eq(e.delta, 5)
end)
