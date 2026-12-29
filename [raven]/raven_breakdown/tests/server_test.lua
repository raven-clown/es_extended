local world

function GetCurrentResourceName() return "raven_breakdown" end
function GetInvokingResource() return world.invoking end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function DoesEntityExist(entity) return world.entities[entity] ~= nil end
function GetEntityType(entity) return world.entities[entity].kind or 2 end
function GetVehicleEngineHealth(entity) return world.entities[entity].engine end
function joaat(name) return #name end
function Entity(entity)
    return { state = { set = function(_, key, value, replicated)
        assert(key == "raven_breakdown_off" and replicated == true)
        world.entities[entity].off = value
        world.sent = world.sent + 1
    end } }
end
exports = setmetatable({}, { __call = function(_, name, fn) world.exported[name] = fn end })

local function boot(change)
    world = { handlers = {}, exported = {}, sent = 0, told = {}, entities = { [5] = { engine = 1000.0 }, [6] = { engine = 100.4 }, [7] = { engine = 0.0, kind = 1 } } }
    Console.warning = function(part, text, ...) world.told[#world.told + 1] = part .. " " .. text:format(...) end
    Console.loaded = function(count, what) world.loaded = { count, what } end
    for _, file in ipairs({ "general", "features", "classes", "speeds" }) do
        load_module(("raven_breakdown/config/config.%s.lua"):format(file))
    end
    if change then
        change(Config)
    end
    for _, file in ipairs({ "settings", "damage", "holds", "speed" }) do
        load_module(("raven_breakdown/shared/domain/%s.lua"):format(file))
    end
    load_module("raven_breakdown/server/main.lua")
    return world.exported
end

test("the shipped config loads without a word and says how many classes it covers", function()
    boot()
    eq({ world.told, world.loaded }, { {}, { 19, "vehicle classes" } })
end)

test("mistakes in the config are told in the console", function()
    boot(function(config)
        config.Features.crash = "yes"
        config.TopSpeed.models.elegy = "fast"
    end)
    eq(#world.told, 2)
end)

test("the engine says whether a vehicle is broken", function()
    local api = boot()
    eq({ api.isBroken(5), api.isBroken(6), api.isBroken(7), api.isBroken(99), api.isBroken("x") }, { false, true, false, false, false })
    api = boot(function(config) config.Features.stall = false end)
    eq(api.isBroken(6), false)
end)

test("a pause is told to everyone and is over when the last resource lets go", function()
    local api = boot()
    world.invoking = "race"
    eq({ api.pause(6, true), api.pause(99, true), api.pause(7, true) }, { true, false, false })
    eq({ world.entities[6].off, api.isPaused(6), api.isPaused(5), api.isBroken(6) }, { true, true, false, false })
    world.invoking = "event"
    api.pause(6, true)
    api.pause(6, false)
    eq(world.entities[6].off, true)
    world.invoking = "race"
    api.pause(6, false)
    eq({ world.entities[6].off, api.isPaused(6) }, { nil, false })
end)

test("a pause that changes nothing is not sent again", function()
    local api = boot()
    world.invoking = "race"
    api.pause(5, false)
    eq(world.sent, 0)
    api.pause(5, true)
    api.pause(5, true)
    world.invoking = "event"
    api.pause(5, true)
    api.pause(5, false)
    eq(world.sent, 1)
end)

test("a pause ends when the resource that asked stops, and with this one", function()
    local api = boot()
    world.invoking = "race"
    api.pause(5, true)
    api.pause(6, true)
    world.handlers.onResourceStop("another")
    eq({ world.entities[5].off, world.entities[6].off }, { true, true })
    world.handlers.onResourceStop("race")
    eq({ world.entities[5].off, world.entities[6].off, api.isPaused(5) }, { nil, nil, false })
    api.pause(5, true)
    world.handlers.onResourceStop("raven_breakdown")
    eq(world.entities[5].off, nil)
end)

test("a vehicle that takes the number of a removed one is not paused", function()
    local api = boot()
    world.invoking = "race"
    api.pause(5, true)
    world.handlers.entityRemoved(5)
    world.entities[5] = { engine = 1000.0 }
    local sent = world.sent
    world.handlers.onResourceStop("race")
    eq({ api.isPaused(5), world.sent }, { false, sent })
end)
