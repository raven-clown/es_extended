local handlers, reports, flags, warnings, cancelled, tracked = {}, {}, {}, {}, 0, {}
local population, convar, admins, now = {}, "true", {}, 1000

local function hash(name)
    local value = 7
    for i = 1, #name do value = (value * 31 + name:byte(i)) & 0xFFFFFFFF end
    return value
end

local function boot(entities, extra)
    handlers, reports, flags, warnings, cancelled, tracked = {}, {}, {}, {}, 0, {}
    population, admins, now = {}, {}, 1000
    Config = {
        Accounts = {}, RateLimits = {}, Functions = { Server = {}, Client = {} }, AntiCheat = { Entities = entities },
        ModelSets = { planes = { "jet", hash("titan") }, tracks = { "loop" }, odd = { {} } },
    }
    for k, v in pairs(extra or {}) do Config[k] = v end
    Core, ESX = {}, { Players = {} }
    joaat = hash
    GetHashKey = hash
    GetConvar = function(_, default) return convar or default end
    GetGameTimer = function() return now end
    CreateThread, SetConvar, SetTimeout, RegisterNetEvent = function() end, function() end, function() end, function() end
    AddEventHandler = function(name, fn)
        handlers[name] = handlers[name] or {}
        table.insert(handlers[name], fn)
    end
    CancelEvent = function() cancelled = cancelled + 1 end
    GetPlayerName = function() return "x" end
    IsPedAPlayer = function(entity) return population[entity].player == true end
    GetEntityModel = function(entity) return population[entity].model end
    GetEntityType = function(entity) return population[entity].kind end
    GetEntityPopulationType = function(entity) return population[entity].pop end
    GetVehicleType = function() return "plane" end
    NetworkGetEntityOwner = function(entity) return population[entity].owner end
    exports = setmetatable({}, { __call = function() end })
    Console = {
        warning = function(_, text, ...) warnings[#warnings + 1] = text:format(...) end,
        cheat = function() end, each = function() end, error = function() end,
    }
    load_module("raven_core/server/modules/guard.lua")
    Core.Flag = function(...) flags[#flags + 1] = { ... } return true end
    Core.Report = function(...) reports[#reports + 1] = { ... } return true end
    Core.IsPlayerAdmin = function(id) return admins[id] == true end
    Core.Leftovers = { forget = function() end, expect = function(entity) tracked[#tracked + 1] = entity end }
    load_module("raven_core/server/modules/ambient.lua")
    load_module("raven_core/server/modules/modelsets.lua")
    local text = __read("raven_core/server/modules/anticheat.lua"):gsub("`([^`]+)`", 'joaat("%1")')
    assert(load(text, "@anticheat.lua"))()
end

local function create(entity, kind, model, pop, owner, player)
    population[entity] = { kind = kind, model = type(model) == "string" and hash(model) or model, pop = pop or 7, owner = owner or 7, player = player }
    for _, fn in ipairs(handlers.entityCreating) do fn(entity) end
end

test("model_sets_do_nothing_until_turned_on", function()
    boot({ BlockedSets = { planes = false } })
    eq(Core.BlockedSetModels, nil)
    create(1, 2, "jet")
    eq({ cancelled, #reports }, { 0, 0 })
    boot({}, { ModelSets = false })
    eq(Core.BlockedSetModels, nil)
end)

test("a_model_of_a_set_can_not_be_created", function()
    boot({ BlockedSets = { planes = true } })
    create(1, 2, "jet")
    create(2, 2, "titan")
    create(3, 3, "loop")
    local signed = hash("jet")
    create(4, 2, signed > 0x7FFFFFFF and signed - 0x100000000 or signed)
    eq({ cancelled, #reports, #flags }, { 3, 3, 0 })
    eq({ reports[1][1], reports[1][2] }, { 7, "entityModel" })
    create(5, 2, "jet", 5)
    eq({ cancelled, #reports }, { 4, 3 }, "traffic of the game is refused but nobody is reported")
end)

test("what_the_server_allowed_gets_through_a_set", function()
    boot({ BlockedSets = { planes = true } })
    Core.AuthorizeEntity(7, "jet")
    create(1, 2, "jet")
    Core.AllowServerEntity("jet")
    create(2, 2, "jet")
    create(3, 2, "jet", 7, 0)
    eq({ cancelled, #reports }, { 0, 0 })
    create(4, 2, "jet")
    eq(cancelled, 1)
end)

test("mistakes_in_the_sets_are_told", function()
    boot({ BlockedSets = { plains = true, odd = true } })
    eq({ #warnings, Core.BlockedSetModels }, { 2 })
end)

test("the_ambient_check_needs_a_server_without_random_peds_and_traffic", function()
    convar = "true"
    boot({ Ambient = true })
    eq({ Core.Ambient, #warnings }, { nil, 2 })
    boot({ Ambient = { Enabled = false } })
    eq({ Core.Ambient, #warnings }, { nil, 0 })
    boot({ Ambient = true }, { Multipliers = { Usables = true, pedDensity = 0.0, scenarioPedDensityInterior = 0.0, scenarioPedDensityExterior = 0, parkedVehicleDensity = 0.0, randomVehicleDensity = 1.0, vehicleDensity = 0.0 } })
    eq({ Core.Ambient.watches(1), Core.Ambient.watches(2), #warnings }, { true, false, 1 })
    boot({ Ambient = true }, { Multipliers = { Usables = false, pedDensity = 0.0, scenarioPedDensityInterior = 0.0, scenarioPedDensityExterior = 0.0 } })
    eq(Core.Ambient, nil)
    boot({ Ambient = { Enabled = true, TurnedOff = true, Peds = false } })
    eq({ Core.Ambient.watches(1), Core.Ambient.watches(2), #warnings }, { false, true, 0 })
    convar = "false"
    boot({ Ambient = true })
    eq({ Core.Ambient.watches(1), Core.Ambient.watches(2), #warnings }, { true, true, 0 })
end)

test("only_more_than_the_quota_is_reported", function()
    convar = "false"
    boot({ Ambient = { Enabled = true, Burst = 3 } })
    for i = 1, 3 do create(i, 2, "car", 5) end
    eq({ #reports, #tracked }, { 0, 3 })
    create(4, 1, "ped", 4)
    eq({ reports[1][1], reports[1][2], cancelled }, { 7, "entityAmbient", 0 })
    boot({ Ambient = { Enabled = true, Burst = 1, Block = true } })
    create(1, 2, "car", 5)
    create(2, 2, "car", 5)
    eq({ #reports, cancelled, #tracked }, { 1, 1, 1 })
    now = now + 10000
    create(3, 2, "car", 5)
    eq(cancelled, 1, "one more after a while")
end)

test("the_ambient_check_leaves_others_alone", function()
    convar = "false"
    boot({ Ambient = { Enabled = true, Burst = 1, Block = true } })
    admins[8] = true
    for i = 1, 5 do create(i, 2, "car", 5, 8) end
    for i = 6, 9 do create(i, 1, "ped", 6, 7, true) end
    for i = 10, 13 do create(i, 2, "car", 5, 0) end
    Core.AuthorizeEntity(7, "car", 4)
    for i = 14, 17 do create(i, 2, "car", 5) end
    for i = 18, 21 do create(i, 2, "car", 7) end
    eq({ #reports, cancelled }, { 0, 0 })
end)

test("traffic_of_a_kind_that_is_not_watched_is_not_touched", function()
    convar = "true"
    boot({ Ambient = { Enabled = true, TurnedOff = true, Vehicles = false, Burst = 1, Block = true } })
    Core.AllowServerEntity("car")
    for i = 1, 4 do create(i, 2, "car", 5) end
    eq({ #tracked, cancelled }, { 0, 0 })
    create(5, 2, "car")
    eq(#tracked, 0, "the permit is still there for the server")
end)
