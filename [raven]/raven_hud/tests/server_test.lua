local world

function GetGameTimer() return world.time end
function GetCurrentResourceName() return "raven_hud" end
function GetResourceState(name) return world.running[name] and "started" or "missing" end
function CreateThread(fn)
    local thread = coroutine.create(fn)
    assert(coroutine.resume(thread))
end
function Wait() end
function SetTimeout(ms, fn) world.late[#world.late + 1] = { world.time + ms, fn } end
function AddEventHandler(name, fn)
    world.handlers[name] = world.handlers[name] or {}
    table.insert(world.handlers[name], fn)
end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function GetPlayers()
    local out = {}
    for id in pairs(world.players) do
        out[#out + 1] = tostring(id)
    end
    table.sort(out)
    return out
end
function GetPlayerName(id) return "Account" .. id end
function GetPlayerPed(id) return world.players[id] and id + 100 or 0 end
function GetEntityHealth(ped) return world.players[ped - 100].health or 200 end
function GetVehiclePedIsIn(ped) return world.players[ped - 100].vehicle or 0 end
function GetPedInVehicleSeat(vehicle, seat)
    for id, player in pairs(world.players) do
        if player.vehicle == vehicle and player.seat == seat then
            return id + 100
        end
    end
    return 0
end
function GetEntitySpeed() return world.speed / 3.6 end
function NetworkGetEntityOwner() return world.owner end
function NetworkGetNetworkIdFromEntity(entity) return entity + 1000 end
function Entity(entity)
    world.bags[entity] = world.bags[entity] or {}
    local bag = world.bags[entity]
    return { state = setmetatable({ set = function(_, key, value) world.write(entity, key, value) end }, { __index = bag }) }
end
function AddStateBagChangeHandler(key, _, fn) world.guards[key] = fn end
function GetEntityFromStateBagName(bag) return tonumber(bag:match("%d+$")) - 1000 end
function DoesEntityExist(entity) return world.bags[entity] ~= nil end
function GetEntityType() return 2 end
function Player(id) return { state = world.players[id].state or {} } end

local function boot(tweak, players)
    world = { time = 100000, running = { raven_core = true }, late = {}, handlers = {}, sent = {}, events = {}, api = {}, flags = {}, warnings = {}, bags = {}, speed = 0, owner = 0, published = 0 }
    world.guards, world.options, world.writes = {}, {}, 0
    --@ Who writes does not matter, the handlers run for each
    function world.write(entity, key, value)
        world.writes = world.writes + 1
        world.bags[entity] = world.bags[entity] or {}
        world.bags[entity][key] = value
        if world.guards[key] then
            world.guards[key](("entity:%d"):format(entity + 1000), key, value)
        end
    end
    world.players = players or { [1] = { vehicle = 7, seat = -1 }, [2] = { vehicle = 7, seat = 0 }, [3] = {} }
    GlobalState = setmetatable({}, { __newindex = function(self, key, value)
        world.published = world.published + 1
        rawset(self, key, nil)
        world.duty = value
    end })
    exports = setmetatable({
        raven_core = {
            secureEvent = function(_, name, options, fn)
                world.events[name] = fn
                world.options[name] = options
                return true
            end,
            report = function(_, id, reason, detail)
                world.flags[#world.flags + 1] = { id, reason, detail }
                return true
            end,
            getFields = function(_, id)
                return { job = world.players[id].job }
            end,
        },
        raven_police = { isCuffed = function(_, id) return world.players[id].cuffed == true end },
        raven_ambulance = { isDown = function(_, id) return world.players[id].down == true end },
    }, { __call = function(_, name, fn) world.api[name] = fn end })
    Console = setmetatable({ loaded = function(count) world.loaded = count end }, { __index = function(_, kind)
        return function(part, text, ...)
            world.warnings[#world.warnings + 1] = ("%s %s %s"):format(kind, part, text:format(...))
        end
    end })
    Config, RavenHooks = nil, nil
    local manifest = __read("raven_hud/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "server_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path ~= "@raven_core/console.lua" then
                if path == "server/setup.lua" and tweak then
                    tweak(Config)
                end
                load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_hud/" .. path)
            end
        end
    end
end

local function pass(ms)
    world.time = world.time + ms
    local due = world.late
    world.late = {}
    for _, entry in ipairs(due) do
        if entry[1] <= world.time then
            entry[2]()
        else
            world.late[#world.late + 1] = entry
        end
    end
end

local function fire(name, ...)
    for _, fn in ipairs(world.handlers[name] or {}) do
        fn(...)
    end
end

local A <const> = { door = 1, window = 2, hood = 3, trunk = 4, seat = 5, engine = 6, hazard = 7 }
local function use(id, action, index) world.events["raven_hud:use"](id, action, index) end
local function last() return world.sent[#world.sent] end

--@ The key of the message a player got last
local function told()
    local entry = last()
    if not entry or entry[1] ~= "raven_hud:notify" then
        return nil
    end
    local _, _, key = RavenNotice.new(Config.Locale).read(entry[3])
    return key
end

test("the delivered config starts without a warning", function()
    boot()
    eq(world.warnings, {})
    eq(world.loaded, 11)
end)

test("a door goes to the game that has the vehicle", function()
    boot()
    world.owner = 9
    use(1, A.door, 2)
    eq(last(), { "raven_hud:do", 9, 1007, A.door, 2 })
    world.owner = 0
    use(1, A.trunk, 0)
    eq(last(), { "raven_hud:do", 1, 1007, A.trunk, 0 })
end)

test("the seat and the engine go to who asked", function()
    boot()
    world.owner = 9
    use(1, A.engine, 0)
    eq(last(), { "raven_hud:do", 1, 1007, A.engine, 0 })
    use(2, A.seat, 1)
    eq(last(), { "raven_hud:do", 2, 1007, A.seat, 1 })
end)

test("windows and hazard lights are kept for everybody", function()
    boot()
    use(1, A.window, 0)
    use(1, A.window, 3)
    eq(world.bags[7].hudWindows, 9)
    use(1, A.window, 0)
    eq(world.bags[7].hudWindows, 8)
    use(1, A.hazard, 0)
    eq(world.bags[7].hudHazard, true)
    use(1, A.hazard, 0)
    eq(world.bags[7].hudHazard, false)
end)

test("a broken state of a vehicle is not carried on", function()
    boot()
    world.bags[7] = { hudWindows = "x" }
    use(1, A.window, 1)
    eq(world.bags[7].hudWindows, 2)
end)

test("only the server changes windows and hazard lights", function()
    boot()
    world.write(7, "hudWindows", 15)
    world.write(7, "hudHazard", true)
    pass(0)
    eq(world.bags[7], {})
    use(1, A.window, 1)
    use(1, A.hazard, 0)
    world.write(7, "hudWindows", 13)
    world.write(7, "hudHazard", nil)
    for _ = 1, 50 do
        world.write(7, "hudWindows", "x")
    end
    local before = world.writes
    pass(0)
    eq(world.bags[7], { hudWindows = 2, hudHazard = true })
    eq(world.writes, before + 2)
    use(1, A.window, 1)
    eq(world.bags[7].hudWindows, 0)
end)

test("a new vehicle does not get the windows of one that is gone", function()
    boot()
    use(1, A.window, 0)
    fire("entityRemoved", 7)
    world.bags[7] = nil
    use(1, A.window, 1)
    eq(world.bags[7].hudWindows, 2)
end)

test("a seat change that came twice is not told", function()
    boot()
    use(1, A.seat, -1)
    eq(#world.sent, 0)
end)

test("the server refuses what the rules refuse, whatever the client says", function()
    boot()
    use(2, A.engine, 0)
    eq(told(), "driver")
    use(2, A.door, 0)
    eq(told(), "side")
    use(3, A.door, 0)
    eq(told(), "no_vehicle")
    use(2, A.seat, -1)
    eq(told(), "taken")
    world.speed = 80
    use(2, A.seat, 1)
    eq(told(), "speed")
    use(1, A.seat, 1)
    eq(told(), "moving")
end)

test("cuffed or down nobody works anything", function()
    boot()
    world.running.raven_police, world.running.raven_ambulance = true, true
    world.players[1].cuffed = true
    use(1, A.door, 0)
    eq(told(), "cuffed")
    world.players[1].cuffed, world.players[1].down = nil, true
    use(1, A.door, 0)
    eq(told(), "down")
end)

test("a seat two players want goes to the first", function()
    boot(nil, { [1] = { vehicle = 7, seat = 0 }, [2] = { vehicle = 7, seat = 1 } })
    use(1, A.seat, 2)
    eq(last()[1], "raven_hud:do")
    use(2, A.seat, 2)
    eq(told(), "taken")
end)

test("what the panel can not send is written down", function()
    boot()
    use(1, 99, 0)
    use(1, A.door, { 1 })
    use(1, "door", 0)
    eq(#world.flags, 3)
    eq(world.flags[1][2], "hud")
    eq(#world.sent, 0)
end)

test("a part that is turned off is refused, without the panel there is no event", function()
    boot(function(config)
        config.Features.panel = { seats = false }
    end)
    use(2, A.seat, 1)
    eq(told(), "off")
    boot(function(config)
        config.Features.panel = false
        config.Features.belt = false
    end)
    eq({ world.events["raven_hud:use"], world.events["raven_hud:belt"] }, {})
end)

test("a hook can refuse with its own reason", function()
    boot()
    Config.Hooks.WillUse = function(_, _, action)
        return action ~= "trunk", "locked by the race"
    end
    use(1, A.trunk, 0)
    eq(last()[3], "locked by the race")
    use(1, A.hood, 0)
    eq(last()[1], "raven_hud:do")
end)

test("the belt is kept for scripts, only of who sits in a vehicle", function()
    boot()
    local belt = world.events["raven_hud:belt"]
    belt(1, true)
    belt(3, true)
    eq({ world.api.isBelted(1), world.api.isBelted("1"), world.api.isBelted(3), world.api.isBelted(nil) }, { true, true, false, false })
    world.players[1].vehicle = nil
    eq(world.api.isBelted(1), false)
    world.players[1].vehicle = 7
    source = 1
    fire("playerDropped")
    eq(world.api.isBelted(1), false)
end)

test("opening the belt also arrives from who is dead, frozen or logged out", function()
    boot()
    local options = world.options["raven_hud:belt"]
    eq({ options.alive, options.notFrozen, options.loaded }, { false, false, false })
    options = world.options["raven_hud:use"]
    eq({ options.alive, options.notFrozen, options.loaded }, { true, true, true })
    local belt = world.events["raven_hud:belt"]
    world.running.raven_ambulance = true
    belt(1, true)
    world.players[1].down = true
    belt(1, false)
    eq(world.api.isBelted(1), false)
    belt(1, true)
    eq(world.api.isBelted(1), false)
end)

test("a belt does not follow into another vehicle or to another character", function()
    boot()
    local belt = world.events["raven_hud:belt"]
    belt(1, true)
    world.players[1].vehicle = 8
    eq(world.api.isBelted(1), false)
    belt(1, true)
    eq(world.api.isBelted(1), true)
    fire("esx:playerLogout", 1)
    eq(world.api.isBelted(1), false)
end)

test("without the part nobody is counted", function()
    boot(function(config) config.Features.duty = false end, { [1] = { job = { name = "police" } } })
    pass(5000)
    fire("esx:setJob", 1, { name = "police", onDuty = true })
    eq({ world.published, world.api.getOnDuty() }, { 0, 0, 0 })
    eq(world.handlers["esx:setJob"], nil)
end)

test("the two numbers count who is there at the start", function()
    boot(nil, { [1] = { job = { name = "police" } }, [2] = { job = { name = "ambulance", onDuty = true } }, [3] = { job = { name = "police", onDuty = false } }, [4] = {} })
    pass(0)
    eq(world.duty, { 1, 1 })
    eq({ world.api.getOnDuty() }, { 1, 1 })
end)

test("many changes at once are one message, and the same numbers none", function()
    boot(nil, { [1] = { job = { name = "police" } } })
    pass(0)
    eq(world.published, 1)
    for id = 10, 60 do
        fire("esx:setJob", id, { name = "police", onDuty = true })
    end
    pass(1000)
    eq(world.published, 1)
    pass(1000)
    eq({ world.published, world.duty }, { 2, { 52, 0 } })
    fire("esx:setDuty", 10, false, { name = "police", onDuty = false })
    fire("esx:setDuty", 10, true, { name = "police", onDuty = true })
    pass(5000)
    eq(world.published, 2)
end)

test("who leaves or changes the character does not count any more", function()
    boot(nil, { [1] = { job = { name = "police" } }, [2] = { job = { name = "police" } } })
    pass(0)
    source = 1
    fire("playerDropped")
    fire("esx:playerLogout", 2)
    pass(3000)
    eq(world.duty, { 0, 0 })
    fire("esx:playerLoaded", 2, { job = { name = "ambulance" } })
    pass(3000)
    eq(world.duty, { 0, 1 })
end)
