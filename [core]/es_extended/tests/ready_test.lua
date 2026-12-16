local function boot()
    local w = { fired = {}, exported = {}, order = {} }

    Config = { Functions = {}, SaveInterval = 10 }
    ESX = {
        RefreshAccounts = function() end,
        RefreshItems = function() w.order[#w.order + 1] = "items" end,
        RefreshJobs = function() w.order[#w.order + 1] = "jobs" end,
        Trace = function() end,
    }
    Core = {
        DatabaseConnected = false,
        LoadFunctionFolder = function() end,
        RunMigrations = function() w.order[#w.order + 1] = "migrations" end,
    }
    MySQL = { ready = function(fn) w.ready = fn end }
    CreateThread = function() end
    GetResourceMetadata = function() return "test" end
    GetCurrentResourceName = function() return "es_extended" end
    TriggerEvent = function(name)
        w.fired[#w.fired + 1] = name
        w.order[#w.order + 1] = name
    end
    exports = setmetatable({}, { __call = function(_, name, fn) w.exported[name] = fn end })

    load_module("es_extended/server/main.lua")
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
