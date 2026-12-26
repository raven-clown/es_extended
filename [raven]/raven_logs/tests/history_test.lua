load_module("raven_logs/shared/domain/text.lua")
local Links = load_module("raven_logs/shared/domain/links.lua")
local Watch = load_module("raven_logs/shared/domain/watch.lua")

test("a_name_is_a_kind_and_what_it_is_called", function()
    eq(Links.one("raven_vault:personal:char1:abc"), "raven_vault:personal:char1:abc")
    eq(Links.one(" Job: police "), "job:police")
    eq({ Links.one("police"), Links.one("job:"), Links.one(5), Links.one(":x") }, {})
    eq(#Links.one("plate:" .. ("x"):rep(200)), 64)
end)

test("a_log_keeps_twenty_names_and_each_once", function()
    eq(Links.clean("plate:A 1"), { "plate:A 1" })
    eq(Links.clean({ "job:a", "job:a", 4, "job:b" }), { "job:a", "job:b" })
    eq({ Links.clean({}), Links.clean(nil), Links.clean({ "nothing" }) }, {})
    local many = {}
    for i = 1, 40 do
        many[i] = "job:" .. i
    end
    eq(#Links.clean(many), 20)
end)

test("a_plate_and_its_trunk_are_looked_up_together", function()
    local refs, plate = Links.related("raven_trunk:abc 123")
    eq({ refs, plate }, { { "raven_trunk:ABC 123", "plate:ABC 123" }, "ABC 123" })
    eq(Links.related("job:police"), { "job:police" })
    eq(Links.related("nothing"), {})
end)

local RULES <const> = { AntiCheat = true, MoneyPerHour = 1000, MoneyFromOne = 500, SameAs = true }

test("only_what_passes_a_rule_is_pointed_out", function()
    local o = {
        counts = { { category = "job", n = 9, last = 1 }, { category = "anticheat", n = 2, last = 50 } },
        hours = { { got = 5000, time = 3600 }, { got = 999, time = 7200 } },
        peers = { { kind = "account", got = 500, peer = "char1:b", char = "B" }, { kind = "item", got = 9000, peer = "char1:c" } },
        same = { {}, {} },
        events = { { event = "garage_copy", title = "Garage copy", n = 3, last = 9 } },
    }
    eq(Watch.look(o, { Events = { "garage_copy" } }), { { code = "event", n = 3, at = 9, what = "garage_copy", title = "Garage copy" } })
    eq(Watch.look(o, RULES), {
        { code = "anticheat", n = 2, at = 50 },
        { code = "hour", n = 5000, at = 3600 },
        { code = "from", n = 500, who = "char1:b", char = "B" },
        { code = "same", n = 2 },
    })
    eq(Watch.look(o, false), {})
    eq(Watch.look(o, {}), {})
end)

local asked, answers

local function history(options)
    asked, answers = {}, {}
    os.time = function() return 1700000000 end
    json = { encode = function() return "{}" end, decode = function() return {} end }
    exports = setmetatable({}, { __call = function() end })
    Config = {
        History = options or { PageSize = 20, Days = 7, MaxDays = 90, Covered = { "useitem" }, Watch = RULES },
        Items = { MoneyNames = { "money" } },
        DatabaseQuery = function(sql, params)
            asked[#asked + 1] = { sql, params }
            for _, a in ipairs(answers) do
                if sql:find(a[1], 1, true) then
                    return type(a[2]) == "function" and a[2](sql, params) or a[2]
                end
            end
            return {}
        end,
    }
    Store = { ready = function() return true end, linking = function() return true end }
    People = { license = function() end, online = function() return 4 end }
    Cars = { names = function() return {} end }
    for _, file in ipairs({ "server/lib/id", "server/lib/sql", "server/lib/items_sql", "server/lib/cars_sql", "server/lib/history_sql", "server/history" }) do
        load_module("raven_logs/" .. file .. ".lua")
    end
end

local function log(second)
    return { id = second * 100000, category = "vault", event = "vault:open", title = "Open", sent = 1 }
end

local function item(second)
    return { id = second * 100000 + 1, identifier = "char1:a", kind = "item", name = "bread", delta = 1, after = 1, resource = "shop", by_src = 0 }
end

test("logs_and_items_stand_in_one_list_the_newest_first", function()
    history()
    answers = {
        { "FROM `raven_logs_chars` WHERE `license`", { { identifier = "char1:a" }, { identifier = "char2:a" } } },
        { "FROM `raven_logs` ", { log(30), log(10) } },
        { "FROM `raven_logs_items`", { item(20) } },
    }
    local out = History.timeline({ player = "license:a" })
    eq(#out.rows, 3)
    eq({ out.rows[1].type, out.rows[1].time, out.rows[2].type, out.rows[2].time, out.rows[3].time }, { "log", 30, "item", 20, 10 })
    eq(out.more, false)
end)

test("a_full_page_says_there_is_more_and_the_next_starts_after_it", function()
    history()
    local list = {}
    for i = 1, 20 do
        list[i] = log(100 - i)
    end
    answers = { { "FROM `raven_logs` ", list } }
    local out = History.timeline({ player = "license:a", kind = "logs" })
    eq({ #out.rows, out.more }, { 20, true })
    asked = {}
    History.timeline({ player = "license:a", kind = "logs", before = tostring(out.rows[20].id) })
    local found = false
    for _, value in ipairs(asked[#asked][2]) do
        found = found or value == out.rows[20].id
    end
    eq(found, true)
end)

test("one_character_leaves_the_others_out", function()
    history()
    answers = { { "FROM `raven_logs_chars` WHERE `license`", { { identifier = "char1:a" }, { identifier = "char2:a" } } } }
    History.timeline({ player = "license:a", char = "char2:a", kind = "logs" })
    local sql, params = asked[#asked][1], asked[#asked][2]
    eq(sql:find("actor_license", 1, true), nil)
    eq({ params[1], params[2] }, { "char2:a", "char2:a" })
end)

test("an_identifier_finds_the_whole_player_and_an_unknown_one_stands_alone", function()
    history()
    answers = {
        { "WHERE `identifier` = ?", { { license = "license:a" } } },
        { "FROM `raven_logs_chars` WHERE `license`", { { identifier = "char1:a" } } },
    }
    eq(History.person({ player = "char1:a" }).license, "license:a")
    history()
    local out = History.person({ player = "char9:z" })
    eq({ out.key, out.license }, { "char9:z" })
    eq({ History.person({}), History.timeline({ player = "" }), History.link({ ref = "x" }) }, {})
end)

test("the_days_of_the_overview_stop_at_the_most", function()
    history()
    eq(History.person({ player = "char9:z", days = "5000" }).days, 90)
    eq(History.person({ player = "char9:z", days = "x" }).days, 7)
end)

test("much money out of an own account is not money from one other player", function()
    local o = { peers = { { kind = "account", peer = "account:1000001", got = 5000000 }, { kind = "account", peer = "raven_vault:gang:7", got = 5000000 }, { kind = "account", peer = "char1:a", got = 5000000, char = "A" } } }
    eq(Watch.look(o, { MoneyFromOne = 1000000 }), { { code = "from", n = 5000000, who = "char1:a", char = "A" } })
end)

test("nobody_walks_the_list_of_everyone_to_find_the_same_person", function()
    local sql = LogHistorySql.sameAs({ license = "license:a", steam = "steam:1" })
    eq(sql:find("ORDER BY `last_seen` + 0 DESC", 1, true) ~= nil, true)
end)
