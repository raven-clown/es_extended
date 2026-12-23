local world

local function boot()
    world = { shown = {}, held = {}, commands = {}, threads = {}, now = 0, events = {}, gone = {} }
    local place = { __sub = function(a, b) return setmetatable({ a[1] - b[1] }, getmetatable(a)) end, __len = function(a) return math.abs(a[1]) end }
    world.at = function(x) return setmetatable({ x }, place) end
    world.pos = world.at(0)
    PlayerPedId = function() return 1 end
    GetEntityCoords = function() return world.pos end
    IsEntityDead = function() return false end
    IsPedInAnyVehicle = function() return false end
    IsPauseMenuActive = function() return world.paused or false end
    GetGameTimer = function() return world.now end
    GetCurrentResourceName = function() return "bins" end
    DoesEntityExist = function() return true end
    DeleteEntity = function(entity) world.gone[#world.gone + 1] = entity end
    AddEventHandler = function(name, fn) world.events[name] = fn end
    Wait = function() coroutine.yield() end
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    load_module("raven_lib/shared/domain/points.lua")
    RavenPointsAdapter = {
        showText = function(value, p) world.shown[#world.shown + 1] = value end,
        hideText = function() world.shown[#world.shown + 1] = "-" end,
        holding = function(on) world.held[#world.held + 1] = on end,
        registerHold = function(_, _, _, down, up) world.down, world.up = down, up end,
    }
    load_module("raven_lib/points.lua")
end

local function pass(ms)
    world.now = world.now + ms
    for _, thread in ipairs(world.threads) do
        if coroutine.status(thread) == "suspended" then
            assert(coroutine.resume(thread))
        end
    end
end

local function bin(hold)
    local did = {}
    local p = RavenPoints.add({ coords = world.at(0), text = "[E] Search", hold = hold })
    RavenPoints.holdInput("bin", "Search", "E", function() did[#did + 1] = "press" end, function() did[#did + 1] = "release" end)
    pass(0)
    return p, did
end

test("a_held_key_counts_once_its_time_is_over", function()
    boot()
    local _, did = bin(1000)
    world.down()
    pass(500)
    eq(did, {})
    pass(500)
    pass(0)
    eq({ did, world.held }, { { "press" }, { true, false } })
    world.up()
    eq(did, { "press", "release" })
end)

test("a_key_let_go_too_early_does_nothing_and_starts_over", function()
    boot()
    local _, did = bin(1000)
    world.down()
    pass(900)
    world.up()
    pass(900)
    eq({ did, world.held }, { {}, { true, false } })
    world.down()
    pass(900)
    eq(did, {})
    pass(100)
    pass(0)
    eq(did, { "press" })
end)

test("without_a_time_the_key_counts_at_once", function()
    boot()
    local _, did = bin(nil)
    world.down()
    eq({ did, world.held }, { { "press" }, {} })
    world.up()
    eq(did, { "press", "release" })
end)

test("who_walks_away_while_holding_gets_nothing", function()
    boot()
    local _, did = bin(1000)
    world.down()
    pass(500)
    world.pos = world.at(50)
    pass(0)
    pass(600)
    world.pos = world.at(0)
    pass(0)
    pass(2000)
    world.up()
    eq({ did, world.held }, { {}, { true, false } })
end)

test("the_text_of_a_point_changes_while_the_player_stands_there", function()
    boot()
    local p = bin(nil)
    RavenPoints.retext(p, "In 5 minutes")
    RavenPoints.retext(p, nil)
    RavenPoints.retext(p, nil)
    RavenPoints.retext(p, "[E] Search")
    eq(world.shown, { "[E] Search", "In 5 minutes", "-", "[E] Search" })
end)

test("a_removed_point_is_gone_with_its_prop", function()
    boot()
    local p, did = bin(nil)
    p.object_entity = 7
    RavenPoints.remove(p)
    pass(0)
    world.down()
    eq({ did, world.gone, world.shown, RavenPoints.active() }, { {}, { 7 }, { "[E] Search", "-" } })
end)
