--@ Watching a player, on the screen of the staff member and on the server, until they leave the character

local world

local function nothing() end

local function client()
    world = { threads = {}, asked = {}, page = {}, ped = {} }
    for _, name in ipairs({ "AddStateBagChangeHandler", "RegisterNetEvent", "DisableAllControlActions" }) do
        _G[name] = nothing
    end
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    Wait = function() coroutine.yield() end
    LocalPlayer = { state = {} }
    vector4 = function(x, y, z, w) return { x = x, y = y, z = z, w = w } end
    PlayerPedId = function() return 1 end
    GetPlayerFromServerId, GetPlayerPed = function(id) return id end, function(id) return id end
    DoesEntityExist, IsControlJustPressed = function() return true end, function() return false end
    GetEntityCoords = function(ped) return ped == 1 and { x = 5.0, y = 5.0, z = 30.0 } or { x = 90.0, y = 90.0, z = 40.0 } end
    GetEntityHeading = function() return 180.0 end
    SetEntityHeading = nothing
    SetEntityCoordsNoOffset = function(_, x, _, z) world.ped.at = { x, z } end
    SetEntityVisible = function(_, on) world.ped.visible = on end
    SetEntityCollision = function(_, on) world.ped.solid = on end
    SetEntityInvincible = nothing
    FreezeEntityPosition = function(_, on) world.ped.frozen = on end
    NetworkSetInSpectatorMode = function(on) world.ped.watching = on end
    SendNUIMessage = function(message) world.page[#world.page + 1] = { message.action, message.id } end
    Config = {}
    AdminTools = { active = function() return false end }
    AdminClient = { call = function(name) world.asked[#world.asked + 1] = name end, isOpen = function() return false end }
    load_module("raven_admin/client/control.lua")
end

local function step()
    for _, thread in ipairs(world.threads) do
        if coroutine.status(thread) == "suspended" then
            assert(coroutine.resume(thread))
        end
    end
end

local BACK <const> = { at = { 5.0, 30.0 }, visible = true, solid = true, frozen = false, watching = false }

test("admin watching: leaving the character gives the ped back at once and never again", function()
    client()
    AdminControl.spectate(9, { x = 90.0, y = 90.0, z = 40.0 })
    eq(world.ped, { at = { 90.0, 25.0 }, visible = false, solid = false, frozen = true, watching = true })
    AdminControl.leave()
    eq({ world.ped, AdminControl.spectating(), world.asked, world.page[2] }, { BACK, false, { "spectateEnd" }, { "spectate" } })
    --@ The selection of the characters has the ped now
    world.ped = { at = "selection", visible = false, frozen = true }
    step()
    step()
    eq({ world.ped, world.asked }, { { at = "selection", visible = false, frozen = true }, { "spectateEnd" } })
    AdminControl.leave()
    eq(world.asked, { "spectateEnd" }, "nobody is watched any more")
end)

test("admin watching: a stop just before leaving does not come late either", function()
    client()
    AdminControl.spectate(9, { x = 90.0, y = 90.0, z = 40.0 })
    AdminControl.stop()
    AdminControl.leave()
    eq(world.ped, BACK)
    world.ped = { at = "selection" }
    step()
    eq(world.ped, { at = "selection" })
end)

test("admin watching: leaving in the same moment it starts hides nobody", function()
    client()
    --@ The game runs a new thread a moment after it was made
    CreateThread = function(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
    AdminControl.spectate(9, { x = 90.0, y = 90.0, z = 40.0 })
    AdminControl.leave()
    world.ped = { at = "selection" }
    step()
    step()
    eq(world.ped, { at = "selection" })
end)

test("admin watching: stopping still gives the ped back a moment later", function()
    client()
    AdminControl.spectate(9, { x = 90.0, y = 90.0, z = 40.0 })
    AdminControl.stop()
    step()
    eq({ world.ped, world.asked }, { BACK, { "spectateEnd" } })
    AdminControl.spectate(9, { x = 90.0, y = 90.0, z = 40.0 })
    eq(AdminControl.spectating(), true)
end)

local function server(route)
    world = { handlers = {}, bucket = { [1] = 0, [9] = 4 }, watch = {} }
    AddEventHandler = function(name, fn) world.handlers[name] = fn end
    GetPlayerPed = function(id) return tonumber(id) end
    GetEntityCoords = function() return { x = 1.0, y = 2.0, z = 3.0 } end
    GetEntityHeading = function() return 0.0 end
    vector4 = function(x, y, z, w) return { x = x, y = y, z = z, w = w } end
    Config = { Limits = {}, EventRoute = route }
    AdminActions, AdminInput, AdminGroup, AdminCart = {}, {}, {}, {}
    AdminStaff = {}
    AdminSelf = { watch = function(src, on) world.watch[src] = on end }
    AdminCore = {
        fail = function(why) return { ok = false, error = why } end,
        reach = function() return "license:aa", 9 end,
        bucketOf = function(src) return world.bucket[src] end,
        setBucket = function(src, bucket) world.bucket[src] = bucket end,
        log = nothing,
    }
    load_module("raven_admin/server/actions/control.lua")
end

test("admin watching: the server puts the player back before the character is saved", function()
    for _, route in ipairs({ { playerDropped = "esx:playerDropped" }, {} }) do
        server(route)
        eq(AdminActions.spectate.run({ src = 1 }, { id = 9 }).ok, true)
        eq({ world.bucket[1], world.watch[1] }, { 4, true })
        world.handlers["esx:playerDropped"](1, "esx_player_logout")
        eq({ world.bucket[1], world.watch[1] }, { 0, false })
        --@ The selection has a dimension of its own, the late word of the client changes nothing
        world.bucket[1] = 77
        AdminActions.spectateEnd.run({ src = 1 })
        eq(world.bucket[1], 77)
    end
end)
