Config = { Levels = { max = 30 } }
Wait = function() end
CreateThread = function(fn) fn() end
promise = { new = function() return { resolve = function() end } end }
Citizen = { Await = function() return nil end }

local writes, failing, empty, awaited, held = {}, false, false, 0, nil

local function write(q, p)
    if empty then
        return nil
    end
    if q:find("^%s*INSERT") then
        if failing then
            error("lock wait timeout")
        end
        writes[#writes + 1] = p
    end
    return {}
end

MySQL = {
    query = setmetatable({
        await = function(q, p)
            awaited = awaited + 1
            return write(q, p)
        end,
    }, {
        __call = function(_, q, p, cb)
            local ok, r = pcall(write, q, p)
            if not cb then
                return
            end
            local answer = ok and r or nil
            if held then
                held[#held + 1] = function() cb(answer) end
            else
                cb(answer)
            end
        end,
    }),
}

load_module("raven_alljob/config/config.database.lua")
local Store = load_module("raven_alljob/server/store.lua")
Store.init()

local function reset()
    writes, failing, empty, held = {}, false, false, nil
end

test("a_failed_write_keeps_the_changes_for_the_next_flush", function()
    reset()
    Store.get("a")
    Store.row("a", "rice").xp = 10
    Store.touch("a", "rice")
    failing = true
    Store.flush()
    eq(#writes, 0)
    failing = false
    Store.flush()
    eq(#writes, 1)
    eq(writes[1], { "a", "rice", 10, 0 })
    Store.flush()
    eq(#writes, 1, "nothing left after a good write")
end)

test("forget_keeps_rows_until_their_write_succeeds", function()
    reset()
    Store.get("b")
    Store.row("b", "rice").xp = 25
    Store.touch("b", "rice")
    failing = true
    Store.forget("b")
    eq(Store.peek("b") ~= nil, true, "rows kept after a failed write")
    failing = false
    Store.flush()
    eq(writes[1], { "b", "rice", 25, 0 })
    eq(Store.peek("b"), nil, "rows dropped once written")
end)

test("forget_without_changes_drops_rows_at_once", function()
    reset()
    Store.get("c")
    Store.forget("c")
    eq(Store.peek("c"), nil)
    eq(#writes, 0)
end)

test("coming_back_before_the_write_keeps_the_cached_rows", function()
    reset()
    Store.get("d")
    Store.row("d", "rice").xp = 7
    Store.touch("d", "rice")
    failing = true
    Store.forget("d")
    failing = false
    local data = Store.get("d")
    eq(data.rice.xp, 7)
    Store.flush()
    eq(Store.peek("d") == data, true, "a returning player keeps the rows")
end)

test("rows_kept_after_eviction_are_written_then_dropped", function()
    reset()
    local data = Store.get("f")
    Store.forget("f")
    eq(Store.peek("f"), nil)
    eq(Store.keep("f", data), data)
    data.rice = { xp = 9, gathered = 1 }
    Store.touch("f", "rice")
    eq(Store.peek("f"), data)
    Store.flush()
    eq(writes[1], { "f", "rice", 9, 1 })
    eq(Store.peek("f"), nil)
end)

test("keep_prefers_rows_already_loaded_again", function()
    reset()
    local old = Store.get("g")
    Store.forget("g")
    local fresh = Store.get("g")
    eq(Store.keep("g", old), fresh)
    Store.flush()
    eq(Store.peek("g"), fresh)
end)

test("a_sync_flush_writes_before_it_returns", function()
    reset()
    local queued = {}
    CreateThread = function(fn) queued[#queued + 1] = fn end
    Store.get("e")
    Store.row("e", "mine").xp = 3
    Store.touch("e", "mine")
    Store.flush(nil, true)
    eq(#writes, 1)
    eq(#queued, 0)
    CreateThread = function(fn) fn() end
end)

test("the_stop_flush_sends_every_batch_without_waiting", function()
    reset()
    for i = 1, 450 do
        local id = "s" .. i
        Store.get(id)
        Store.row(id, "rice").xp = i
        Store.touch(id, "rice")
    end
    local before = awaited
    held = {}
    eq(Store.flush(nil, true), 450)
    eq(awaited, before, "nothing awaited on stop")
    eq(#writes, 2, "both batches sent at once")
    eq(#held, 2)
    for i = 1, #held do
        held[i]()
    end
    held = nil
    eq(Store.flush(), 0, "nothing left once both batches answered")
end)

test("a_stop_batch_that_fails_keeps_its_rows", function()
    reset()
    Store.get("j")
    Store.row("j", "rice").xp = 4
    Store.touch("j", "rice")
    failing = true
    Store.flush(nil, true)
    failing = false
    eq(Store.flush(), 1)
    eq(writes[1], { "j", "rice", 4, 0 })
end)

test("a_nil_result_counts_as_a_failed_write", function()
    reset()
    Store.get("h")
    Store.row("h", "rice").xp = 12
    Store.touch("h", "rice")
    empty = true
    Store.flush()
    empty = false
    eq(Store.flush(), 1, "rows kept after a nil result")
    eq(writes[1], { "h", "rice", 12, 0 })
end)

test("a_nil_result_on_load_is_not_cached_as_empty", function()
    reset()
    empty = true
    eq(Store.get("k"), nil)
    empty = false
    eq(type(Store.get("k")), "table")
end)

test("a_row_with_a_write_in_flight_waits_for_the_next_flush", function()
    reset()
    local queued = {}
    CreateThread = function(fn) queued[#queued + 1] = fn end
    Store.get("m")
    Store.row("m", "rice").xp = 1
    Store.touch("m", "rice")
    Store.flush()
    Store.row("m", "rice").xp = 2
    Store.touch("m", "rice")
    eq(Store.flush(), 0, "held while the first write runs")
    CreateThread = function(fn) fn() end
    queued[1]()
    eq(Store.flush(), 1)
    eq(writes, { { "m", "rice", 1, 0 }, { "m", "rice", 2, 0 } })
end)

test("the_stop_flush_sends_rows_with_a_write_in_flight", function()
    reset()
    local queued = {}
    CreateThread = function(fn) queued[#queued + 1] = fn end
    Store.get("n")
    Store.row("n", "rice").xp = 1
    Store.touch("n", "rice")
    Store.flush()
    Store.row("n", "rice").xp = 2
    Store.touch("n", "rice")
    eq(Store.flush(nil, true), 1)
    CreateThread = function(fn) fn() end
    queued[1]()
end)
