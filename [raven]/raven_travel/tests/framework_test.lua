--@ What config.framework.server.lua makes of a player of the core, and how it moves them

local xPlayer, meta, world

function GetPlayerPed(id) return world.peds[id] or 0 end
function GetEntityCoords() return { x = 1, y = 2, z = 3 } end
function GetEntityHealth() return 180 end
function GetPedArmour() return 15 end
function GetVehiclePedIsIn(ped) return world.seats and ped ~= 13 and 500 or 0 end
function GetPedInVehicleSeat(_, seat) return world.seats[seat] or 0 end
function IsPedAPlayer(ped) return ped < 100 end
function NetworkGetEntityOwner(ped) return ped - 10 end
function NetworkGetEntityFromNetworkId(id) return id end
function DoesEntityExist(entity) return entity ~= 0 and not world.gone end
function SetEntityCoords(entity, x) world.did[#world.did + 1] = { "coords", entity, x } end
function SetEntityHeading(entity, w) world.did[#world.did + 1] = { "heading", entity, w } end
function GetPlayerRoutingBucket() return world.bucket end
function GetResourceState() return "missing" end
function AddEventHandler(_, fn) world.hit = fn end

local function boot(change)
    meta = { other = 1 }
    world = { peds = { [1] = 11, [2] = 12, [3] = 13 }, did = {}, bucket = 0, money = { money = 100.7 }, items = { ticket = 2 } }
    xPlayer = {
        source = 1, identifier = "char1:anna",
        getName = function() return "Anna" end,
        getJob = function() return { name = "police", grade = 3, onDuty = false } end,
        getAccount = function(name) return world.money[name] and { money = world.money[name] } or nil end,
        removeAccountMoney = function(name, count) if not world.stuck then world.money[name] = world.money[name] - count end end,
        addAccountMoney = function(name, count) world.money[name] = world.money[name] + count end,
        getInventoryItem = function(name) return world.items[name] and { count = world.items[name] } or nil end,
        removeInventoryItem = function(name, count) if not world.stuck then world.items[name] = world.items[name] - count end end,
        addInventoryItem = function(name, count) world.items[name] = world.items[name] + count end,
        getMeta = function() return meta end, setMeta = function(key, value) meta[key] = value end, clearMeta = function(key) meta[key] = nil end,
    }
    Config = { Locale = {}, RateLimit = {} }
    RavenNotice = { new = function() return {} end }
    exports = { raven_core = {
        getSharedObject = function()
            return {
                GetPlayerFromId = function(id) return id == 1 and xPlayer or nil end, GetItems = function() return { ticket = {} } end,
                GetConfig = function() return { { name = "money" }, { name = "bank" } } end,
            }
        end,
        getDimensions = function() return { { name = "club" }, { name = 5 } } end,
        setDimension = function(_, id, name, options)
            world.did[#world.did + 1] = { "dimension", id, name, options.vehicles, options.key, options.force }
            if world.dimension then
                return false, world.dimension
            end
            return true
        end,
        setAntiCheatExempt = function(_, id, ms, part) world.did[#world.did + 1] = { "exempt", id, ms, part } end,
    } }
    if change then
        change()
    end
    load_module("raven_travel/config/functions/config.framework.server.lua")
    return Config.FrameworkPlayer(1)
end

test("a player is read from the core, and not while they leave", function()
    local player = boot()
    eq({ player.name(), player.job() }, { "Anna", "police", 3, false })
    eq({ player.money("money"), player.money("gold"), player.item("ticket"), player.item("gold") }, { 100, 0, 2, 0 })
    xPlayer.dropping = true
    eq(Config.FrameworkPlayer(1), nil)
end)

test("something is only taken when it is gone afterwards", function()
    local player = boot()
    eq({ player.take("account", "money", 200, "x"), player.take("account", "money", 40, "x"), world.money.money // 1 }, { false, true, 60.0 })
    eq({ player.take("item", "ticket", 2, "x"), player.take("item", "ticket", 1, "x") }, { true, false })
    player.give("item", "ticket", 2, "x")
    player.give("account", "money", 40, "x")
    world.stuck = true
    eq({ player.take("item", "ticket", 1, "x"), player.take("account", "money", 1, "x") }, { false, false })
end)

test("what was paid is kept next to what else is there, and leaves nothing behind", function()
    local player = boot()
    eq(player.marked(), nil)
    player.mark({ { kind = "item", name = "ticket", count = 1 } })
    eq({ #player.marked(), meta.other }, { 1, 1 })
    player.mark(nil)
    eq(meta, { other = 1 })
    player.mark({})
    eq(meta, { other = 1 })
end)

test("the anti-cheat is told before anybody is moved, for everybody in the vehicle", function()
    boot()
    eq(Config.FrameworkMove(1, { x = 5.0, y = 0.0, z = 0.0, w = 90.0 }, {}), true)
    eq(world.did, { { "exempt", 1, 10000, "movement" }, { "coords", 11, 5.0 }, { "heading", 11, 90.0 } })
    boot()
    world.seats = { [-1] = 11, [0] = 12, [1] = 105 }
    local seat = Config.FrameworkSeat(1)
    eq({ seat.vehicle, seat.driver, seat.riders }, { 500, true, { 2 } })
    eq(Config.FrameworkSeat(2).driver, false)
    eq(Config.FrameworkSeat(3), nil)
    eq(Config.FrameworkMove(1, { x = 5.0, y = 0.0, z = 0.0, w = 90.0 }, {}, seat), true)
    eq(world.did, { { "exempt", 1, 10000, "movement" }, { "exempt", 2, 10000, "movement" }, { "coords", 500, 5.0 }, { "heading", 500, 90.0 } })
end)

test("a dimension comes first, and without room nobody is moved", function()
    boot()
    eq(Config.FrameworkMove(1, { x = 5.0, w = 0.0 }, { dimension = "club", room = "player" }), true)
    eq(world.did[1], { "dimension", 1, "club", "leave", "player", nil })
    for why, says in pairs({ full = "full", passenger = "passenger", vehicle = "not_driver", unknown = "refused" }) do
        boot()
        world.dimension = why
        eq({ Config.FrameworkMove(1, { x = 5.0, w = 0.0 }, { dimension = "club" }) }, { false, says })
        eq(#world.did, 1)
    end
end)

test("whoever did not arrive goes back to their dimension and is watched again", function()
    boot()
    world.bucket = 7
    Config.FrameworkBack(1, 0, { riders = { 2 } })
    eq(world.did, { { "dimension", 1, 0, "follow", nil, true }, { "exempt", 1, 0, "movement" }, { "exempt", 2, 0, "movement" } })
    boot()
    Config.FrameworkBack(1, 0)
    eq(world.did, { { "exempt", 1, 0, "movement" } })
end)

test("hits between two players are told, whatever the event says", function()
    boot()
    local seen = {}
    Config.FrameworkHits(function(a, b) seen[#seen + 1] = { a, b } end)
    world.hit("1", { hitGlobalIds = { 12, 105, 0 } })
    world.hit("1", { hitGlobalId = 12 })
    world.hit("1", { hitGlobalId = 11 })
    world.hit("1", "x")
    world.hit(nil, {})
    eq(seen, { { 1, 2 }, { 1, 2 } })
end)

test("things the server does not have are found", function()
    boot()
    local list = { { kind = "item", name = "ticket" }, { kind = "item", name = "gold" }, { kind = "account", name = "coins" }, { kind = "dimension", name = "club" }, { kind = "dimension", name = "moon" }, { kind = "dimension", name = 77 } }
    local unknown = Config.FrameworkUnknown(list)
    eq({ unknown[list[1]], unknown[list[2]], unknown[list[3]], unknown[list[4]], unknown[list[5]], unknown[list[6]] }, { nil, true, true, nil, true, nil })
end)
