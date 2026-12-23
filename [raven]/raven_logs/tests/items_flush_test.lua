local root = "/tmp/raven_logs_items_" .. math.random(1, 1e9)
eq(__mkdir(root .. "/journal"), true)

local world

local function setup()
    world = { rows = {}, count = 0 }
    Config = { Items = {} }
    json = { encode = function() return "{}" end, decode = function() error("bad json") end }
    GetCurrentResourceName = function() return "raven_logs" end
    exports = setmetatable({}, { __call = function() end })
    AddEventHandler = function() end
    LogDb = { bounded = function(fn, ...) return pcall(fn, ...) end }
    CreateThread = function() end
    Wait = function() end
    GetResourcePath = function() return root end
    MySQL = {
        query = {
            await = function(sql, params)
                if sql:find("WHERE `id` IN", 1, true) then
                    local out = {}
                    for _, id in ipairs(params[1]) do
                        out[#out + 1] = world.rows[id]
                    end
                    return out
                end
                local columns = #LogItemSql.COLUMNS
                local rows = {}
                for i = 0, #params // columns - 1 do
                    local p = i * columns
                    rows[#rows + 1] = { id = params[p + 1], identifier = params[p + 2], name = params[p + 6], delta = params[p + 7] }
                end
                for _, r in ipairs(rows) do
                    if world.reject == r.name then
                        error("Data too long for column 'name'")
                    end
                    if world.rows[r.id] then
                        error("Duplicate entry '" .. r.id .. "' for key 'PRIMARY'")
                    end
                end
                for _, r in ipairs(rows) do
                    r.identifier = r.identifier ~= "" and r.identifier or nil
                    world.rows[r.id] = r
                    world.count = world.count + 1
                end
                if world.loseReply then
                    world.loseReply = false
                    error("Connection lost")
                end
                return {}
            end,
        },
        scalar = { await = function() return 0 end },
    }
    load_module("raven_logs/config/config.database.lua")
    load_module("raven_logs/server/lib/id.lua")
    load_module("raven_logs/shared/domain/text.lua")
    load_module("raven_logs/server/lib/batch.lua")
    load_module("raven_logs/server/lib/items_sql.lua")
    load_module("raven_logs/server/journal.lua")
    load_module("raven_logs/server/items.lua")
end

local function item(name)
    return { identifier = "char1:a", kind = "item", name = name, delta = 1, after = 1, resource = "shop" }
end

test("item_records_are_not_doubled_when_the_reply_is_lost", function()
    setup()
    Items.add({ item("bread"), item("water") })
    world.loseReply = true
    for _ = 1, 3 do
        Items.flush()
    end
    eq(world.count, 2)
    eq(Items.backlog(), 0)
end)

test("one_refused_item_record_does_not_block_the_rest", function()
    setup()
    world.reject = "bad"
    Items.add({ item("a"), item("bad"), item("b"), item("c") })
    for _ = 1, 10 do
        Items.flush()
    end
    eq(world.count, 3)
    eq(Items.backlog(), 0)
    os.remove(root .. "/deadletter.jsonl")
end)

test("a_record_that_still_waits_is_not_called_written", function()
    setup()
    Items.add({ item("bread"), item("water") })
    local waiting = Items.written()
    Items.flush()
    eq({ world.count, Items.written() - waiting }, { 2, 2 })
    eq(Items.written(), LogId.last() + 1)
end)

test("thai_names_are_cut_between_characters", function()
    setup()
    local row = LogItemSql.row(item(string.rep("ก", 100)))
    eq(utf8.len(row[6]), 64)
end)

test("a_stop_without_the_journal_still_sends_item_records", function()
    setup()
    local sent = {}
    setmetatable(MySQL.query, { __call = function(_, sql, params) sent[#sent + 1] = { sql, params } end })
    Items.add({ item("bread"), item("water") })
    Items.lastWrite()
    eq(#sent, 0)
    Journal.enabled = function() return false end
    Items.lastWrite()
    eq(#sent, 1)
    eq(sent[1][1]:find("INSERT IGNORE", 1, true), 1)
    eq(#sent[1][2], 2 * #LogItemSql.COLUMNS)
end)
