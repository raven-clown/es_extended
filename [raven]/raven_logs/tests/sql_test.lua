local Id = load_module("raven_logs/server/lib/id.lua")
local Sql = load_module("raven_logs/server/lib/sql.lua")

local function encode(t)
    return "J"
end

test("insert_builds_one_statement_with_null_for_missing", function()
    local sql, params, n = Sql.insert({
        { id = 1, category = "a", event = "e", title = "t", sent = 0 },
        { id = 2, category = "b", event = "f", actor = { license = "license:x", identifier = "char1:x" }, shot = "s.webp", sent = 2 },
    }, encode)
    eq(n, 30)
    local _, rows = sql:gsub("NULLIF", "")
    eq(rows, 20)
    eq(sql:find("^INSERT INTO `raven_logs`") ~= nil, true)
    eq(params[1], 1)
    eq(params[5], "")
    eq(params[6], "")
    eq(params[15], 0)
    eq(params[16], 2)
    eq(params[21], "license:x")
    eq(params[22], "char1:x")
    eq(params[25], "J")
    eq(params[28], "s.webp")
    eq(params[30], 2)
    for i = 1, n do
        eq(params[i] ~= nil, true, "param " .. i)
    end
end)

test("insert_ignore_for_journal_replay", function()
    local sql = Sql.insert({ { id = 1, category = "a", event = "e" } }, encode, true)
    eq(sql:find("^INSERT IGNORE INTO `raven_logs`") ~= nil, true)
end)

test("entry_round_trip_from_row", function()
    local decoded = { ["A"] = { license = "license:x" }, ["D"] = { f = { { name = "n", value = "v" } }, d = { k = 1 }, c = "red" } }
    local e = Sql.entry({ id = 5, category = "c", event = "e", title = "t", actor = "A", data = "D", shot = "s", clip = "v", sent = 1 }, function(s) return decoded[s] end)
    eq(e.actor.license, "license:x")
    eq(e.fields[1].value, "v")
    eq(e.data.k, 1)
    eq(e.color, "red")
    eq(e.clip, "v")
end)

test("search_defaults_newest_first_with_limit", function()
    local sql, params, limit = Sql.search({}, 1000, Id.floor)
    eq(sql, Sql.SELECT .. " ORDER BY `id` DESC LIMIT 50")
    eq(#params, 0)
    eq(limit, 50)
end)

test("search_text_is_bounded_to_a_week_and_escaped", function()
    local sql, params = Sql.search({ q = "50%_off" }, 1000000, Id.floor)
    eq(params[1], (1000000 - 7 * 86400) * 100000)
    eq(params[2], "%50\\%\\_off%")
    eq(sql:find("`id` >= ? AND (`title` LIKE ?", 1, true) ~= nil, true)
end)

test("search_player_matches_all_four_columns", function()
    local sql, params = Sql.search({ player = "x", licenses = { "license:a" }, identifiers = { "x", "char1:a" }, category = "AntiCheat", limit = 999 }, 1, Id.floor)
    eq(params[1], "anticheat")
    eq(params[2], { "license:a" })
    eq(params[5], { "x", "char1:a" })
    eq(sql:find("LIMIT 200", 1, true) ~= nil, true)
end)

test("search_after_polls_oldest_first", function()
    local sql, params = Sql.search({ after = "123" }, 1, Id.floor)
    eq(params[1], 123)
    eq(sql:find("ORDER BY `id` ASC", 1, true) ~= nil, true)
end)

test("search_by_discord_status", function()
    local sql, params = Sql.search({ sent = "0" }, 1, Id.floor)
    eq(params[1], 0)
    eq(sql:find("`sent` = ?", 1, true) ~= nil, true)
    local _, none = Sql.search({ sent = "9" }, 1, Id.floor)
    eq(#none, 0)
end)

test("search_ignores_non_numeric_cursors", function()
    local _, params = Sql.search({ before = "1 OR 1=1" }, 1, Id.floor)
    eq(#params, 0)
end)

test("how_a_log_is_shown_survives_the_database", function()
    local kept
    local params = select(2, Sql.insert({ { id = 1, category = "a", event = "e", public = true, image = "https://x/a.png", sent = 0 } }, function(t)
        kept = t
        return "J"
    end))
    eq(params[12], "J")
    local entry = Sql.entry({ id = 1, category = "a", event = "e", data = "J" }, function()
        return kept
    end)
    eq(entry.public, true)
    eq(entry.image, "https://x/a.png")
end)
