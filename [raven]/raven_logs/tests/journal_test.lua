local root = "/tmp/raven_logs_" .. math.random(1, 1e9)
eq(__mkdir(root .. "/journal"), true)

local function setup()
    local store = {}
    json = {
        encode = function(v)
            store[#store + 1] = v
            return "#" .. #store
        end,
        decode = function(s)
            local i = tonumber(s:match("^#(%d+)$"))
            if not i or not store[i] then
                error("bad json")
            end
            return store[i]
        end,
    }
    Config = { Categories = {} }
    GetCurrentResourceName = function() return "raven_logs" end
    GetResourcePath = function() return root end
    Logs = {
        route = function(c) return c == "hooked" and "https://x" or nil end,
        status = function(c) return c == "hooked" and 0 or 2 end,
    }
    local inserted = {}
    MySQL = {
        query = { await = function(sql, params)
            inserted[#inserted + 1] = { sql = sql, params = params }
            return { affectedRows = 1 }
        end },
        update = { await = function(sql, params)
            inserted[#inserted + 1] = { sql = sql, params = params }
            return 1
        end },
    }
    LogDb = { bounded = function(fn, ...) return pcall(fn, ...) end }
    load_module("raven_logs/config/config.database.lua")
    load_module("raven_logs/shared/domain/text.lua")
    load_module("raven_logs/server/lib/sql.lua")
    load_module("raven_logs/server/lib/batch.lua")
    load_module("raven_logs/server/journal.lua")
    return inserted, store
end

local function exists(p)
    local f = io.open(p, "r")
    if f then
        f:close()
        return true
    end
    return false
end

local function segPath(n)
    return root .. "/journal/seg_" .. n .. ".jsonl"
end

local function carry(store, fn)
    local saved = json
    local inserted = setup()
    local fresh = json
    json = {
        encode = fresh.encode,
        decode = function(s)
            local i = tonumber(s:match("^#(%d+)$"))
            if i and store[i] then
                return store[i]
            end
            error("bad json")
        end,
    }
    return inserted, fn()
end

test("segment_removed_once_every_entry_is_stored", function()
    setup()
    local a, b = { id = 1, category = "c", event = "e" }, { id = 2, category = "c", event = "e" }
    Journal.append(a)
    Journal.append(b)
    local seg = segPath(a.seg)
    eq(exists(seg), true)
    Journal.rotate()
    Journal.done(a)
    eq(exists(seg), true)
    Journal.done(b)
    eq(exists(seg), false)
end)

test("current_segment_kept_until_rotated", function()
    setup()
    local a = { id = 3, category = "c", event = "e" }
    Journal.append(a)
    local seg = segPath(a.seg)
    Journal.done(a)
    eq(exists(seg), true)
    Journal.rotate()
    eq(exists(seg), false)
end)

test("crash_leftovers_are_replayed_with_insert_ignore", function()
    local _, store = setup()
    local a, b = { id = 10, category = "hooked", event = "e" }, { id = 11, category = "other", event = "e" }
    Journal.append(a)
    Journal.append(b)
    local seg = segPath(a.seg)
    local inserted, count = carry(store, function() return Journal.recover() end)
    eq(count, 2)
    local last = inserted[#inserted]
    eq(last.sql:find("^INSERT IGNORE") ~= nil, true)
    local sent = {}
    for i = 1, #last.params, 15 do
        sent[last.params[i]] = last.params[i + 14]
    end
    eq(sent[10], 0)
    eq(sent[11], 2)
    eq(exists(seg), false)
    eq(Journal.recover(), 0)
end)

test("replay_writes_logs_then_items_then_delivery_marks", function()
    local _, store = setup()
    load_module("raven_logs/server/lib/items_sql.lua")
    local function itemKind()
        Journal.kind("item", {
            record = function(r) return { id = r.id, kind = r.kind, name = r.name, delta = r.delta, resource = r.resource } end,
            valid = function(r) return r.kind ~= nil and r.name ~= nil end,
            write = function(part)
                local sql, params = LogItemSql.insert(part, true)
                return pcall(MySQL.query.await, sql, params)
            end,
        })
    end
    itemKind()
    local mark = { id = 70, status = 1 }
    Journal.append({ id = 70, category = "hooked", event = "e" })
    Journal.append({ id = 71, kind = "item", name = "bread", delta = 2, resource = "shop" }, "item")
    Journal.append(mark, "mark")
    Journal.append({ id = 72, category = "hooked", event = "e", sent = 4 })
    local inserted, count = carry(store, function()
        itemKind()
        return Journal.recover()
    end)
    eq(count, 3)
    eq(#inserted, 3)
    eq(inserted[1].sql:find("^INSERT IGNORE INTO `raven_logs`") ~= nil, true)
    eq(inserted[1].params[15], 0)
    eq(inserted[1].params[30], 4)
    eq(inserted[2].sql:find("^INSERT IGNORE INTO `raven_logs_items`") ~= nil, true)
    eq(inserted[3].sql:find("^UPDATE `raven_logs` SET `sent`") ~= nil, true)
    eq(inserted[3].params[1], 1)
    eq(inserted[3].params[2], { 70 })
end)

test("logs_written_before_sql_is_ready_do_not_hide_old_segments", function()
    local _, store = setup()
    local old = { id = 50, category = "c", event = "e" }
    Journal.append(old)
    local oldSeg = segPath(old.seg)
    local inserted, count = carry(store, function()
        local early = { id = 51, category = "c", event = "e" }
        Journal.append(early)
        local earlySeg = segPath(early.seg)
        local n = Journal.recover()
        eq(exists(earlySeg), true)
        Journal.rotate()
        Journal.done(early)
        eq(exists(earlySeg), false)
        return n
    end)
    eq(count, 1)
    eq(exists(oldSeg), false)
end)

test("replay_failure_keeps_the_file", function()
    local _, store = setup()
    local a = { id = 40, category = "c", event = "e" }
    Journal.append(a)
    local seg = segPath(a.seg)
    carry(store, function()
        MySQL.query.await = function() error("db down") end
        return Journal.recover()
    end)
    eq(exists(seg), true)
    eq({ Journal.unread(), Journal.waiting() }, { true, true })
    local inserted, count, oldest = carry(store, function() return Journal.recover() end)
    eq({ count, oldest }, { 1, 40 })
    eq(exists(seg), false)
    eq({ Journal.unread(), Journal.waiting() }, { false, false })
end)

test("truncated_last_line_is_skipped", function()
    local _, store = setup()
    local a = { id = 20, category = "c", event = "e" }
    Journal.append(a)
    local f = io.open(segPath(a.seg), "a")
    f:write("#99")
    f:close()
    Journal.close()
    local _, count = carry(store, function() return Journal.recover() end)
    eq(count, 1)
end)

test("spilled_entries_are_written_once_sql_works", function()
    local inserted = setup()
    local a, b = { id = 30, category = "c", event = "e" }, { id = 31, category = "c", event = "e" }
    Journal.append(a)
    Journal.append(b)
    local seg = segPath(a.seg)
    Journal.rotate()
    eq(Journal.waiting(), false)
    eq(Journal.orphan(a), true)
    eq({ Journal.orphans(), Journal.waiting() }, { false, true })
    Journal.done(b)
    eq(exists(seg), true)
    eq(Journal.orphans(), true)
    Journal.retryOrphans()
    eq(Journal.orphans(), false)
    eq(exists(seg), false)
    eq(inserted[#inserted].sql:find("^INSERT IGNORE") ~= nil, true)
end)

test("a_log_kept_off_discord_stays_off_after_a_replay", function()
    local _, store = setup()
    Journal.append({ id = 90, category = "hooked", event = "e", quiet = true, sent = 2 })
    local inserted = carry(store, function() return Journal.recover() end)
    local last = inserted[#inserted]
    eq(last.params[15], 2)
end)

test("the_journal_keeps_how_a_log_is_shown", function()
    local _, store = setup()
    Journal.append({ id = 91, category = "hooked", event = "e", public = true, image = "https://x/a.png" })
    eq(store[#store].public, true)
    eq(store[#store].image, "https://x/a.png")
end)
