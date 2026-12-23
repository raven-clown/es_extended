load_module("raven_optimize/shared/domain/clean.lua")
local Clean = OptimizeClean

local DEFAULTS <const> = { batch = 500, pause = 200, most = 1000, never = { "users" } }
local COLUMNS <const> = {
    { name = "id", type = "int", primary = true }, { name = "time", type = "timestamp" },
    { name = "made", type = "bigint" }, { name = "text", type = "varchar" }, { name = "day", type = "date" },
}

local function raw(change)
    local entry = { table = "messages", column = "time", days = 7 }
    for key, value in pairs(change or {}) do
        entry[key] = value
    end
    return entry
end

test("an entry only counts until it says otherwise", function()
    local rule = Clean.read("a", raw(), DEFAULTS)
    eq({ rule.try, rule.age, rule.batch, rule.pause, rule.most }, { true, 604800, 500, 200, 1000 })
    eq(Clean.read("a", raw({ try = false }), DEFAULTS).try, false)
    eq(Clean.read("a", raw({ try = "no" }), DEFAULTS).try, true)
    eq(Clean.read("a", raw({ hours = 12, batch = 50, pause = 0, most = 9 }), DEFAULTS).age, 648000)
end)

test("an entry that could delete too much is refused", function()
    local wrong = {
        raw({ days = 0 }), raw({ days = -1 }), raw({ days = "7" }), raw({ days = 0, hours = 0.5 }), raw({ days = 0 / 0 }), raw({ days = math.huge }),
        raw({ days = -1, hours = 48 }), raw({ table = "Users" }), raw({ table = "a`b" }), raw({ column = "" }), raw({ where = "" }), raw({ where = true }),
        raw({ where = "a = ?" }), raw({ unit = "minutes" }), "messages",
    }
    for i, entry in ipairs(wrong) do
        local rule, why = Clean.read("a", entry, DEFAULTS)
        eq({ i, rule, type(why) }, { i, nil, "string" })
    end
    local entry = raw()
    entry.days = nil
    eq(Clean.read("a", entry, DEFAULTS), nil)
end)

test("the table decides the key and the kind of time", function()
    local function fit(change, columns)
        local rule = Clean.read("a", raw(change), DEFAULTS)
        local why = Clean.fit(rule, columns or COLUMNS)
        return why or rule.kind .. " " .. rule.key
    end
    eq(fit(), "date id")
    eq(fit({ column = "day" }), "day id")
    eq(fit({ column = "made" }), "seconds id")
    eq(fit({ column = "made", unit = "ms" }), "ms id")
    eq(fit({ unit = "ms" }), "time is a date, leave unit out")
    eq(fit({ column = "text" }), "text is neither a date nor a whole number")
    eq(fit({ column = "nope" }), "messages has no column nope")
    eq(fit({}, {}), "there is no table messages")
    eq(fit({}, { COLUMNS[2] }), "messages needs a primary key of one column with a number or a text")
    eq(fit({}, { COLUMNS[1], { name = "b", type = "int", primary = true }, COLUMNS[2] }), "messages needs a primary key of one column with a number or a text")
end)

test("seconds are not taken for milliseconds", function()
    local seconds, ms = 1766534400, 1766534400000
    eq(Clean.unit({ kind = "ms", column = "made" }, seconds), "made is in seconds, not in milliseconds")
    eq(Clean.unit({ kind = "seconds", column = "made" }, ms), "made is in milliseconds, set unit = \"ms\"")
    eq(Clean.unit({ kind = "ms" }, ms), nil)
    eq(Clean.unit({ kind = "seconds" }, seconds), nil)
    eq(Clean.unit({ kind = "ms" }, nil), nil)
    local other = "made does not look like a time since 1970"
    eq(Clean.unit({ kind = "seconds", column = "made" }, seconds // 60), other)
    for _, unit in ipairs({ "seconds", "ms" }) do
        eq(Clean.unit({ kind = unit, column = "made" }, 202512240530), other)
    end
    eq(Clean.unit({ kind = "seconds", column = "made" }, 4200), other)
end)

test("the next time on the clock", function()
    local now = { hour = 5, min = 30, sec = 0 }
    eq(Clean.untilNext({ "05:30" }, now), 86400)
    eq(Clean.untilNext({ "05:30", "5:31", "25:00", 7 }, now), 60)
    eq(Clean.untilNext({ "05:00" }, now), 84600)
    eq(Clean.untilNext({}, now), nil)
    eq({ Clean.age(604800), Clean.age(3600), Clean.age(90000) }, { "7 days", "1 hour", "1 day and 1 hour" })
end)

local world

local function boot(clean, change)
    world = { lines = {}, timers = {}, waits = {}, deleted = {}, commands = {}, now = 0, cleaned = {} }
    local function line(kind)
        return function(part, text, ...)
            world.lines[#world.lines + 1] = kind .. ": " .. (select("#", ...) > 0 and text:format(...) or text)
        end
    end
    local console = Console
    Console = {
        save = line("save"), error = line("error"), warning = line("warning"), time = function(ms) return ms .. " ms" end,
        reply = function(...) line("reply")(nil, ...) end, loaded = function(count) world.loaded = count end,
    }
    GetGameTimer = function() return world.now end
    SetTimeout = function(ms, fn) world.timers[#world.timers + 1] = { ms = ms, fn = fn } end
    CreateThread = function(fn) fn() end
    Wait = function(ms) world.waits[#world.waits + 1] = ms end
    RegisterCommand = function(name, fn, restricted) world.commands[name] = restricted and fn end
    Config = nil
    load_module("raven_lib/adapters/hooks.lua")
    load_module("raven_optimize/config/config.clean.lua")
    Config.Clean = clean
    Config.Hooks = { OnCleaned = function(name, rows) world.cleaned[#world.cleaned + 1] = name .. " " .. rows end }
    world.rows = {}
    for i = 1, 1200 do
        world.rows[i] = i
    end
    Config.DatabaseReady = function(fn) fn() end
    Config.DatabaseColumns = function() return COLUMNS end
    Config.DatabaseNewest = function() return 1766534400 end
    Config.DatabaseCount = function() return #world.rows end
    Config.DatabaseOld = function(_, after, limit)
        local ids = {}
        for _, id in ipairs(world.rows) do
            if #ids < limit and (not after or id > after) then
                ids[#ids + 1] = id
            end
        end
        return ids
    end
    Config.DatabaseDelete = function(_, ids)
        world.now = world.now + (world.slow or 10)
        world.deleted[#world.deleted + 1] = #ids
        return #ids
    end
    if change then change() end
    load_module("raven_optimize/server/clean.lua")
    Console = setmetatable(Console, { __index = console })
end

local function command(...)
    world.lines = {}
    world.commands.optimize(0, { ... })
    return world.lines
end

test("old rows go in steps with a rest in between", function()
    boot({ messages = raw({ try = false }), off = raw({ enabled = false }) })
    eq({ world.loaded, #world.timers }, { 1, 2 })
    eq(world.timers[2].ms, 600000)
    world.timers[2].fn()
    eq(world.deleted, { 500, 500, 200 })
    eq(world.waits[1], 200)
    eq(world.lines, { "save: messages: 1200 rows older than 7 days deleted in 30 ms" })
    eq(world.cleaned, { "messages 1200" })
end)

test("a slow step gives the database as long to rest", function()
    boot({ messages = raw({ try = false }) }, function() world.slow = 900 end)
    world.timers[2].fn()
    eq(world.waits[1], 900)
end)

test("a run stops at the most rows of the entry", function()
    boot({ messages = raw({ try = false, most = 700 }) })
    world.timers[2].fn()
    eq(world.deleted, { 500, 200 })
    eq(world.lines, { "save: messages: 700 rows older than 7 days deleted in 20 ms, there may be more for the next run" })
end)

test("trying never deletes", function()
    boot({ messages = raw(), calls = raw({ try = false }) })
    eq(command("run", "messages"), { "reply: messages: 1200 rows are older than 7 days, nothing was deleted (0 ms)" })
    eq(command("try", "calls"), { "reply: calls: 1200 rows are older than 7 days, nothing was deleted (0 ms)" })
    eq({ world.deleted, world.cleaned }, { {}, {} })
    command("run", "calls")
    eq(world.deleted, { 500, 500, 200 })
end)

test("the command is only for the console and names what it does not know", function()
    boot({ messages = raw({ try = false }) })
    world.commands.optimize(3, { "run" })
    eq(world.deleted, {})
    eq(command("run", "nope"), { "reply: there is no nope in Config.Clean, or it is turned off" })
    eq(command("delete"), { "reply: optimize, optimize try [name] or optimize run [name]" })
    eq(command(), { "reply: messages: messages, older than 7 days, deletes. has not run yet" })
    boot({})
    eq(command("run"), { "reply: Config.Clean has no table that is turned on" })
end)

test("a wrong entry or a problem of the database is told and the others go on", function()
    boot({ bad = raw({ days = 0 }), calls = raw({ try = false }), messages = raw({ try = false }) }, function()
        local delete = Config.DatabaseDelete
        Config.DatabaseDelete = function(rule, ids)
            if rule.name == "calls" and #world.deleted == 1 then
                world.deleted = {}
                error("gone away", 0)
            end
            return delete(rule, ids)
        end
    end)
    eq(world.lines, { "error: Config.Clean.bad needs days or hours, at least one hour, it is left out" })
    eq(command("run"), {
        "error: calls: gone away, 500 rows were deleted before",
        "reply: messages: 1200 rows older than 7 days deleted in 30 ms",
    })
    eq(world.cleaned, { "calls 500", "messages 1200" })
end)

test("milliseconds that are seconds delete nothing", function()
    boot({ messages = raw({ column = "made", unit = "ms", try = false }) })
    eq(command("run"), { "error: messages: made is in seconds, not in milliseconds" })
    eq(world.deleted, {})
end)

test("the hook can hold back a planned run", function()
    boot({ messages = raw({ try = false }) }, function() Config.Hooks.WillClean = function() return false end end)
    world.timers[2].fn()
    eq(world.deleted, {})
    command("run")
    eq(#world.deleted, 3)
end)

test("one run at a time, and the clock goes on", function()
    boot({ messages = raw({ try = false }) })
    CreateThread = function() end
    world.timers[1].fn()
    eq(command("run"), { "reply: a run is still going on" })
    eq(world.timers[3].ms, 30000)
    world.timers[3].fn()
    eq(#world.timers, 4)
end)
