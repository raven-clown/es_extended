local function boot()
    local w = { fired = {}, exported = {}, order = {}, loaded = {} }

    Config = { Functions = {}, SaveInterval = 10, Weapons = { {}, {} } }
    ESX = {
        RefreshAccounts = function() end,
        RefreshItems = function() w.order[#w.order + 1] = "items" return 40 end,
        RefreshJobs = function() w.order[#w.order + 1] = "jobs" ESX.Jobs = { police = {}, taxi = {}, unemployed = {} } end,
        Trace = function() end,
        Table = { SizeOf = function(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end },
    }
    Console.loaded = function(count, what) w.loaded[#w.loaded + 1] = { count, what } end
    Core = {
        DatabaseConnected = false,
        LoadFunctionFolder = function() end,
        RunMigrations = function() w.order[#w.order + 1] = "migrations" return w.updates or 0 end,
    }
    MySQL = { ready = function(fn) w.ready = fn end }
    CreateThread = function() end
    GetResourceMetadata = function() return "test" end
    GetCurrentResourceName = function() return "raven_core" end
    TriggerEvent = function(name)
        w.fired[#w.fired + 1] = name
        w.order[#w.order + 1] = name
    end
    exports = setmetatable({}, { __call = function(_, name, fn) w.exported[name] = fn end })

    load_module("raven_core/server/main.lua")
    return w
end

test("is_ready_stays_false_until_the_database_work_is_done", function()
    local w = boot()
    eq(type(w.exported.isReady), "function")
    eq(w.exported.isReady(), false)
    eq(#w.fired, 0)
    w.ready()
    eq(w.exported.isReady(), true)
end)

test("esx_ready_fires_once_after_migrations_items_and_jobs", function()
    local w = boot()
    w.ready()
    eq(w.fired, { "esx:ready" })
    eq(w.order, { "migrations", "items", "jobs", "esx:ready" })
end)

test("the_start_table_is_told_what_was_loaded", function()
    local w = boot()
    w.ready()
    eq(w.loaded, { { 40, "items" }, { 3, "jobs" }, { 2, "weapons" } })
    w = boot()
    w.updates = 2
    w.ready()
    eq(w.loaded[1], { 2, "database updates" })
end)
