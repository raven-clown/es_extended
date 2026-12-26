local world

local function boot()
    world = { now = 0, waits = 0 }
    ESX = { Trace = function(kind) world.said = kind end }
    joaat = function(name) return #name end
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    GetGameTimer = function() return world.now end
    Wait = function()
        world.now = world.now + 100
        world.waits = world.waits + 1
        if world.waits > 5000 then
            error("it waits for ever", 0)
        end
    end
    local function never() return false end
    IsModelInCdimage = function() return true end
    DoesAnimDictExist = function(name) return name ~= "nobody@knows" end
    RequestModel, RequestStreamedTextureDict, RequestNamedPtfxAsset = function() end, function() end, function() end
    RequestAnimSet, RequestAnimDict, RequestWeaponAsset = function() end, function() end, function() end
    HasModelLoaded, HasStreamedTextureDictLoaded, HasNamedPtfxAssetLoaded = never, never, never
    HasAnimSetLoaded, HasAnimDictLoaded, HasWeaponAssetLoaded = never, never, never
    load_module("raven_core/client/modules/streaming.lua")
end

local ALL <const> = { "RequestModel", "RequestStreamedTextureDict", "RequestNamedPtfxAsset", "RequestAnimSet", "RequestAnimDict", "RequestWeaponAsset" }

test("something_that_never_loads_ends_the_wait_without_the_callback", function()
    for _, name in ipairs(ALL) do
        boot()
        local called = false
        eq({ name, ESX.Streaming[name]("missing", function() called = true end) }, { name })
        eq({ called, world.said }, { false, "warning" })
    end
end)

test("an_animation_nobody_has_is_not_waited_for", function()
    boot()
    eq(ESX.Streaming.RequestAnimDict("nobody@knows"), nil)
    eq(world.waits, 0)
end)

test("what_loads_late_is_handed_over", function()
    boot()
    HasAnimDictLoaded = function() return world.waits > 50 end
    eq(ESX.Streaming.RequestAnimDict("slow@one"), "slow@one")
    HasModelLoaded = function() return true end
    eq(ESX.Streaming.RequestModel("car", function(hash) return hash + 1 end), 4)
end)

local function game()
    boot()
    world.gone, world.dropped, world.moved = {}, nil, nil
    ESX.Game, ESX.UI, ESX.PlayerData = { Utils = {} }, { Menu = {}, HUD = {} }, { ped = 1 }
    GetEntityCoords = function() return setmetatable({ x = 0, y = 0, z = 0 }, { __sub = function(a) return a end, __len = function() return 0 end }) end
    DoesEntityExist = function(entity) return not world.gone[entity] end
    HasCollisionLoadedAroundEntity = function() return world.collision == true end
    RegisterPedheadshot = function() return 5 end
    IsPedheadshotReady = function() return world.ready == true end
    GetPedheadshotTxdString = function(id) return "shot" .. id end
    UnregisterPedheadshot = function(id) world.dropped = id end
    SetEntityCoords = function(entity) world.moved = entity end
    for _, name in ipairs({ "RegisterNetEvent", "AddEventHandler", "exports", "RequestCollisionAtCoord", "SetEntityHeading", "CreateThread" }) do
        _G[name] = function() end
    end
    GetResourceState = function() return "started" end
    Core = {}
    load_module("raven_core/client/functions.lua")
end

test("a_picture_of_a_head_that_never_comes_is_given_back", function()
    game()
    eq({ ESX.Game.GetPedMugshot(1) }, {})
    eq(world.dropped, 5)
    world.ready, world.dropped = true, nil
    eq({ ESX.Game.GetPedMugshot(1) }, { 5, "shot5" })
    eq(world.dropped, nil)
end)

test("a_teleport_goes_on_without_the_ground_and_after_the_entity_is_gone", function()
    game()
    local done = 0
    ESX.Game.Teleport(7, { x = 1, y = 2, z = 3 }, function() done = done + 1 end)
    eq({ done, world.moved }, { 1, 7 })
    local before = world.waits
    HasCollisionLoadedAroundEntity = function() world.gone[8] = true return false end
    ESX.Game.Teleport(8, { x = 1, y = 2, z = 3 }, function() done = done + 1 end)
    eq({ done, world.waits - before <= 1 }, { 2, true })
end)
