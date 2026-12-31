--@ Commands around a staff member whose body is somewhere else for a while, under a player they watch

local world, commands

local HOME <const> = { x = 5.0, y = 6.0, z = 30.0, w = 180.0 }

local function player(id, at, bucket)
    world.body[id], world.bucket[id] = at, bucket
    local xPlayer = { source = id, name = "P" .. id, triggerEvent = function(name) world.told[#world.told + 1] = name end }
    xPlayer.showNotification = function(text) world.text = text end
    for _, name in ipairs({ "getCoords", "setCoords" }) do
        local fn = load_module(("raven_core/server/classes/player/functions/%s.lua"):format(name))
        xPlayer[name] = function(...) return fn(xPlayer, ...) end
    end
    ESX.Players[id] = xPlayer
    return xPlayer
end

--@ 1 watches 9 in dimension 4 and stood in dimension 2 before, 3 is somebody else in dimension 7
local function setup()
    world = { body = {}, bucket = {}, told = {}, moved = {}, cars = {}, now = 1000 }
    commands = {}
    Config = { Database = { QuickSave = { Enabled = false } } }
    Core = {
        MovePlayerToBucket = function(id, bucket) world.bucket[id] = bucket end,
        SetAntiCheatExempt = function() end,
    }
    ESX = {
        Players = {}, OneSync = {},
        RegisterCommand = function(name, _, fn)
            for _, one in ipairs(type(name) == "table" and name or { name }) do commands[one] = fn end
        end,
    }
    ESX.OneSync.SpawnVehicle = function(_, coords, heading, _, done)
        world.cars[#world.cars + 1] = { coords.x, coords.y, coords.z, heading }
        done(50)
    end
    Console = setmetatable({}, { __index = function() return function() end end })
    TranslateCap = function(key) return key end
    json = { encode = function() return "" end }
    MySQL = { prepare = {} }
    exports, AddEventHandler, CreateThread, SetTimeout, Wait = function() end, function() end, function() end, function() end, function() end
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    GetConvarInt = function() return 1 end
    GetGameTimer = function() return world.now end
    GetPlayerPed = function(id) return tonumber(id) end
    GetEntityCoords = function(ped) return world.body[ped] end
    GetEntityHeading = function(ped) return world.body[ped].w or 0.0 end
    SetEntityCoords = function(ped, x, y, z) world.body[ped] = { x = x, y = y, z = z } end
    SetEntityHeading = function(ped, heading) world.body[ped].w = heading end
    GetPlayerRoutingBucket = function(id) return world.bucket[tonumber(id)] end
    SetEntityRoutingBucket = function(_, bucket) world.carBucket = bucket end
    NetworkGetEntityFromNetworkId = function(id) return id end
    GetVehiclePedIsIn = function() return world.seat or 0 end
    SetPedIntoVehicle = function(_, vehicle) world.seat = vehicle end
    DeleteEntity = function() end
    TriggerEvent = function(name, id, coords, bucket)
        if name == "esx:playerMoved" then
            world.moved[#world.moved + 1] = { id, coords.x, coords.y, coords.z, bucket or false }
        end
    end
    load_module("raven_core/server/modules/save.lua")
    load_module("raven_core/server/modules/commands.lua")
    player(1, { x = 90.0, y = 90.0, z = 25.0, w = 0.0 }, 4)
    player(9, { x = 90.0, y = 90.0, z = 40.0, w = 0.0 }, 4)
    player(3, { x = 200.0, y = 200.0, z = 50.0, w = 90.0 }, 7)
    eq(Core.KeepPosition(1, HOME, 20000, 2), true)
end

local function at(id)
    local body = world.body[id]
    return { body.x, body.y, body.z, world.bucket[id] }
end

test("goto_leads_to_where_a_watching_staff_member_stood_before", function()
    setup()
    commands["goto"](ESX.Players[3], { playerId = ESX.Players[1] })
    eq(at(3), { 5.0, 6.0, 30.0, 2 })
end)

test("bring_by_a_watching_staff_member_leads_to_their_own_place", function()
    for _, id in ipairs({ 3, 9 }) do
        setup()
        commands.bring(ESX.Players[1], { playerId = ESX.Players[id] })
        eq(at(id), { 5.0, 6.0, 30.0, 2 })
        eq(at(1), { 90.0, 90.0, 25.0, 4 }, "they go on watching")
    end
end)

test("a_watching_staff_member_who_is_moved_is_told_to_others_with_the_dimension", function()
    setup()
    commands["goto"](ESX.Players[1], { playerId = ESX.Players[3] })
    eq({ at(1), world.moved }, { { 200.0, 200.0, 50.0, 7 }, { { 1, 200.0, 200.0, 50.0, 7 } } })
    setup()
    commands["goto"](ESX.Players[1], { playerId = ESX.Players[9] })
    eq({ at(1), world.moved[1][5] }, { { 90.0, 90.0, 40.0, 4 }, 4 }, "the dimension that is watched")
    setup()
    commands.bring(ESX.Players[3], { playerId = ESX.Players[1] })
    eq({ at(1), world.moved[1] }, { { 200.0, 200.0, 50.0, 7 }, { 1, 200.0, 200.0, 50.0, 7 } })
    setup()
    commands.tp(ESX.Players[1], { x = 1.0, y = 2.0, z = 3.0 })
    eq({ at(1), world.moved[1] }, { { 1.0, 2.0, 3.0, 2 }, { 1, 1.0, 2.0, 3.0, 2 } }, "in the dimension they came from")
end)

test("a_new_dimension_for_a_watching_staff_member_is_taken_to_their_own_place", function()
    setup()
    commands.setdim(ESX.Players[3], { playerId = ESX.Players[1], dimension = 12 })
    eq({ at(1), world.moved }, { { 5.0, 6.0, 30.0, 12 }, { { 1, 5.0, 6.0, 30.0, 12 } } })
    setup()
    commands.setdim(ESX.Players[1], { playerId = ESX.Players[3], dimension = 12 })
    eq({ at(3), world.moved }, { { 200.0, 200.0, 50.0, 12 }, {} }, "everybody else stays where they are")
end)

test("car_and_tpm_start_from_the_place_of_before", function()
    setup()
    commands.car(ESX.Players[1], { car = "adder" }, function(text) world.error = text end)
    eq({ world.cars, world.carBucket, world.seat, world.error }, { { { 5.0, 6.0, 30.0, 180.0 } }, 2, 50 })
    eq({ at(1), #world.moved }, { { 5.0, 6.0, 30.0, 2 }, 1 })
    setup()
    commands.tpm(ESX.Players[1])
    eq({ at(1), world.told }, { { 5.0, 6.0, 30.0, 2 }, { "esx:tpm" } })
    setup()
    commands.car(ESX.Players[3], { car = "adder" })
    commands.tpm(ESX.Players[3])
    eq({ world.cars, world.moved }, { { { 200.0, 200.0, 50.0, 90.0 } }, {} }, "nobody else is moved")
end)

test("coords_tells_the_place_of_before", function()
    setup()
    commands.coords(ESX.Players[1])
    eq(world.text, "vector4(5.00, 6.00, 30.00, 180.00)")
    commands.coords(ESX.Players[3])
    eq(world.text, "vector4(200.00, 200.00, 50.00, 90.00)")
end)

test("a_place_without_a_dimension_only_counts_for_the_save", function()
    setup()
    Core.KeepPosition(1, HOME, 5000)
    commands["goto"](ESX.Players[3], { playerId = ESX.Players[1] })
    eq(at(3), { 90.0, 90.0, 25.0, 4 })
end)

test("commands_forget_a_place_nobody_renews_long_before_the_save_does", function()
    setup()
    Core.KeepPosition(1, HOME, 120000, 2)
    world.now = 20999
    commands["goto"](ESX.Players[3], { playerId = ESX.Players[1] })
    eq(at(3), { 5.0, 6.0, 30.0, 2 })
    world.now = 21000
    commands["goto"](ESX.Players[3], { playerId = ESX.Players[1] })
    eq(at(3), { 90.0, 90.0, 25.0, 4 })
end)

test("a_heading_next_to_the_place_is_no_dimension", function()
    setup()
    ESX.Players[3].setCoords({ x = 1.0, y = 2.0, z = 3.0 }, 90.0)
    eq(world.moved, { { 3, 1.0, 2.0, 3.0, false } })
end)

test("a_dimension_with_a_place_is_told_and_the_command_for_dimensions_uses_the_place_of_before", function()
    setup()
    Config.Dimensions = { Commands = { set = "dimension" }, List = { arena = { bucket = 30 } } }
    Config.Functions = { Server = {} }
    local state = { set = function() end }
    Player = function() return { state = state } end
    SetPlayerRoutingBucket = function(id, bucket) world.bucket[id] = bucket end
    TriggerClientEvent, RegisterNetEvent = function() end, function() end
    exports = setmetatable({}, { __call = function() end })
    Core.RegisterPlayerMethod = function() end
    load_module("raven_core/server/modules/dimensions.lua")
    eq(Core.SetDimension(3, "arena", { force = true, coords = { x = 1.0, y = 2.0, z = 3.0 } }), true)
    eq({ at(3), world.moved }, { { 1.0, 2.0, 3.0, 30 }, { { 3, 1.0, 2.0, 3.0, 30 } } })
    commands.dimension(ESX.Players[3], { playerId = ESX.Players[1], dimension = "arena" }, function() end)
    eq({ at(1), world.moved[2] }, { { 5.0, 6.0, 30.0, 30 }, { 1, 5.0, 6.0, 30.0, 30 } })
    commands.dimension(ESX.Players[3], { playerId = ESX.Players[9], dimension = "arena" }, function() end)
    eq({ at(9), #world.moved }, { { 90.0, 90.0, 40.0, 30 }, 2 }, "who is not away stays where they are")
end)

test("a_place_that_ran_out_does_not_count_any_more", function()
    setup()
    world.now = 21000
    commands["goto"](ESX.Players[3], { playerId = ESX.Players[1] })
    eq(at(3), { 90.0, 90.0, 25.0, 4 })
end)
