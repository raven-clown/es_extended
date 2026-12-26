local HOUR <const> = 3600
local sent, mark, records, orphans, limit, answer

local function boot(economy)
    load_module("raven_logs/shared/domain/text.lua")
    load_module("raven_logs/server/lib/id.lua")
    load_module("raven_logs/shared/domain/economy.lua")
    load_module("raven_logs/server/lib/economy_sql.lua")
    sent, mark, records, orphans, limit, answer = {}, 0, {}, false, 1 << 60, true
    economy = economy or {}
    economy.UtcOffset = 0
    Config = {
        Economy = economy,
        DatabaseEconomyMark = function() return mark end,
        DatabaseEconomyNext = function(id)
            for i = 1, #records do
                if records[i] >= id then return records[i] end
            end
            return nil
        end,
        DatabaseTransaction = function(queries)
            if not answer then return false end
            local v = queries[2].values
            sent[#sent + 1] = { v[2], v[6], v[7] }
            mark = v[7]
            return true
        end,
    }
    Journal = { waiting = function() return orphans end }
    Items = { written = function() return limit end }
    LogDb = { bounded = function(fn, ...) return pcall(fn, ...) end }
    Wait = function() end
    CreateThread = function() end
    AddEventHandler = function() end
    exports = function() end
    load_module("raven_logs/server/economy.lua")
end

local function id(hour, seconds)
    return LogId.floor(hour * HOUR + (seconds or 0))
end

test("every_hour_is_added_once_and_empty_ones_are_skipped", function()
    boot()
    records = { id(5, 10), id(5, 900), id(9, 1) }
    Economy.roll()
    eq(sent, { { 5, id(5, 10), id(6) }, { 9, id(9, 1), id(10) } })
    Economy.roll()
    eq(#sent, 2)
end)

test("records_that_are_not_written_yet_wait", function()
    boot()
    records = { id(5, 10), id(5, 900) }
    limit = id(5, 100)
    Economy.roll()
    eq(sent, { { 5, id(5, 10), id(5, 100) } })
    limit = id(5, 901)
    Economy.roll()
    eq(sent[2], { 5, id(5, 900), id(5, 901) })
end)

test("nothing_is_added_before_the_records_of_a_crash_are_back", function()
    boot()
    records = { id(5) }
    orphans = true
    Economy.roll()
    eq(#sent, 0)
end)

test("a_refused_hour_is_an_error_and_is_tried_again", function()
    boot()
    records = { id(5) }
    answer = false
    eq(pcall(Economy.roll), false)
    answer = true
    Economy.roll()
    eq(#sent, 1)
end)

test("an_hour_that_did_not_move_the_mark_is_an_error", function()
    boot()
    records = { id(5) }
    Config.DatabaseTransaction = function() return true end
    eq(pcall(Economy.roll), false)
end)

--@ Answers of the page, from a database that has 100 in every row it is asked for
local function view(economy, items, f)
    local today = os.time() // 86400
    boot(economy)
    Config.Items = items
    GetGameTimer = function() return 0 end
    LogHistorySql = { characterOwner = function() return "OWNER" end }
    Config.DatabaseCharNames = function() return {} end
    local asked = {}
    Config.DatabaseQuery = function(sql, params)
        asked[#asked + 1] = sql
        if sql == "OWNER" then return { {} } end
        if sql:find("MIN(`slot`)", 1, true) then return { { slot = today - 400 } } end
        if sql:find("raven_logs_totals_held", 1, true) or sql:find("`after`", 1, true) then return {} end
        local slot = sql:find("`span` = ?", 1, true) and params[4] or sql:find("DIV", 1, true) and today * 24 or params[3]
        return { { slot = slot, name = "x", resource = "a", flow = 0, got = 100, gave = 0, n = 1 } }
    end
    load_module("raven_logs/server/economy.lua")
    f.from, f.to = today - f.from, today - f.to
    return Economy.view(f), today, asked
end

test("a_day_without_hours_has_one_bar_for_the_day", function()
    local out, today = view({ HourDays = 90 }, {}, { from = 100, to = 100 })
    eq({ out.step, #out.series, out.series[1][1] }, { "day", 1, today - 100 })
    eq((view({ HourDays = 90 }, {}, { from = 5, to = 5 })).step, "hour")
    eq((view({}, { KeepDays = 30 }, { from = 40, to = 40, player = "char1:a" })).step, "day")
end)

test("a_player_is_shown_for_as_long_as_it_is_kept", function()
    local out, today = view({ PeopleDays = 50, MaxDays = 366 }, {}, { from = 300, to = 0, player = "char1:a" })
    eq({ out.from, out.kept, out.before }, { today - 50, today - 50 })
    out = view({ PeopleDays = 50 }, {}, { from = 30, to = 1, player = "char1:a" })
    eq({ out.kept, out.before }, {})
    out = view({ PeopleDays = 90 }, {}, { from = 30, to = 1, player = "char1:a" })
    eq({ out.before.made, out.before.whole }, { 100, true })
end)

test("odd_settings_do_not_stop_it", function()
    boot({ Days = 900, MaxDays = 30, HoursUpTo = -4, Moves = {}, Held = false, Every = "x" })
    eq({ Economy.days, Economy.maxDays, Economy.hoursUpTo }, { 30, 30, 1 })
end)

test("money in a plain column counts as the account it is called, under the name the history has for it", function()
    boot({ Held = { Enabled = true, Top = 5 } })
    local asked, saved = {}, nil
    json = json or { decode = function() return nil end }
    Config.EconomyPlaces = {
        { name = "accounts", table = "bank", key = "id", money = "balance", as = "bank", ref = { "account", "number" }, where = "`kind` <> 'main'" },
        { name = "gone", table = "nothing", key = "id" },
    }
    Config.DatabaseEconomyHeld = function(place, after)
        asked[#asked + 1] = place.name .. after
        return place.name == "accounts" and { { key = 7, money = "250", ref = 1000001.0 }, { key = 9, money = 50, ref = 1000002 }, { key = 11, money = 0, ref = 1000003 } } or nil
    end
    Config.DatabaseTransaction = function(queries) saved = queries return true end
    Economy.count()
    eq(asked, { "accounts", "gone" })
    local row
    for _, q in ipairs(saved) do
        if q.query:find("INSERT", 1, true) then row = q.values end
    end
    eq({ row[3], row[4], row[5], row[6] }, { "account", "bank", 300, 2 })
end)

test("a full page is counted in parts and every row once", function()
    boot({ Held = { Enabled = true, Top = 5, PageRows = 120 } })
    local steps, inStep, most, saved = 0, 0, 0, nil
    json = { decode = function() inStep = inStep + 1 most = math.max(most, inStep) return { bank = 1 } end }
    Wait = function() steps, inStep = steps + 1, 0 end
    Config.EconomyPlaces = { { name = "players", table = "users", key = "identifier" } }
    Config.DatabaseEconomyHeld = function(_, after)
        local rows, from = {}, tonumber(after) or 0
        for i = from + 1, math.min(from + 120, 170) do
            rows[#rows + 1] = { key = i, accounts = "x" }
        end
        return rows
    end
    Config.DatabaseTransaction = function(queries) saved = queries return true end
    Economy.count()
    eq(most <= 50, true)
    for _, q in ipairs(saved) do
        if q.query:find("INSERT", 1, true) then
            eq({ q.values[4], q.values[5], q.values[6] }, { "bank", 170, 170 })
        end
    end
end)

test("the query of a place names its columns and only the rows it wants", function()
    Config = {}
    local sql, params
    MySQL = { query = { await = function(q, p) sql, params = q, p return {} end } }
    load_module("raven_logs/config/config.database.lua")
    local places = {}
    for _, place in ipairs(Config.EconomyPlaces) do places[place.name] = place end
    Config.DatabaseEconomyHeld(places.accounts, "", 200)
    assert(sql:find("`balance` AS `money`, `number` AS `ref` FROM `raven_banking_accounts` WHERE `id` > ? AND `kind` <> 'main' ORDER BY `id`", 1, true), sql)
    eq(params, { "", 200 })
    Config.DatabaseEconomyHeld(places.players, "x", 5)
    assert(sql:find("NULL AS `money`, NULL AS `ref` FROM `users` WHERE `identifier` > ? ORDER BY `identifier`", 1, true), sql)
end)
