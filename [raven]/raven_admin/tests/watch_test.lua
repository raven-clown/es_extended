--@ Watching a player, on the screen of the staff member and on the server, until they leave the character

local world

local function nothing() end

local function client()
    world = { threads = {}, asked = {}, page = {}, ped = {}, net = {} }
    for _, name in ipairs({ "AddStateBagChangeHandler", "DisableAllControlActions" }) do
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
    SetEntityCoords = SetEntityCoordsNoOffset
    RegisterNetEvent = function(name, fn) world.net[name] = fn end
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
    --@ Still under the first one, which is no place to come back to
    AdminControl.spectate(8, { x = 70.0, y = 70.0, z = 40.0 })
    eq(AdminControl.spectating(), true)
    step()
    eq({ world.ped, world.asked, AdminControl.spectating() }, { BACK, { "spectateEnd" }, false })
    AdminControl.spectate(9, { x = 90.0, y = 90.0, z = 40.0 })
    eq(AdminControl.spectating(), true)
end)

test("admin watching: who is moved meanwhile stops watching and stays at the new place", function()
    client()
    AdminControl.spectate(9, { x = 90.0, y = 90.0, z = 40.0 })
    eq(AdminControl.home().x, 5.0)
    world.net["raven_admin:landed"](200.0, 210.0, 50.0, 90.0)
    eq({ world.ped, AdminControl.spectating(), AdminControl.home() }, {
        { at = { 200.0, 50.0 }, visible = true, solid = true, frozen = false, watching = false }, false,
    })
    step()
    step()
    eq({ world.ped.at, world.page[2] }, { { 200.0, 50.0 }, { "spectate" } }, "nothing pulls them back")
    world.ped = {}
    world.net["raven_admin:landed"](1.0, 1.0, 1.0)
    eq(world.ped, {}, "nobody is watched any more")
end)

local HOME <const> = { x = 5.0, y = 6.0, z = 30.0, w = 180.0 }
--@ A game that hangs is dropped after about a minute, and the ped needs a moment to be back
local KEEP <const>, AFTER <const>, HEARD <const> = 120000, 5000, 20000

local function server(route)
    world = { handlers = {}, bucket = { [1] = 0, [9] = 4 }, kept = {}, role = "admin" }
    AddEventHandler = function(name, fn)
        world.handlers[name] = world.handlers[name] or {}
        table.insert(world.handlers[name], fn)
    end
    GetCurrentResourceName = function() return "raven_admin" end
    GetPlayerName = function() return "Staff" end
    GetGameTimer = function() return 1000 end
    GetPlayerPed = function(id) return tonumber(id) end
    GetEntityCoords = function(ped) return ped == 1 and { x = 5.0, y = 6.0, z = 30.0 } or { x = 90.0, y = 90.0, z = 40.0 } end
    GetEntityHeading = function() return 180.0 end
    vector4 = function(x, y, z, w) return { x = x, y = y, z = z, w = w } end
    Config = { Limits = {}, EventRoute = route or {} }
    Config.FrameworkKeepPlace = function(src, place, ms, bucket)
        world.kept[#world.kept + 1] = { src, place or false, ms }
        world.stands = bucket or false
    end
    TriggerClientEvent = function(name, src, ...) world.told[#world.told + 1] = { name, src, ... } end
    GetEntityRoutingBucket = nil
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    promise = { new = function() return { resolve = function(self, value) self.value = value end } end }
    Citizen = { Await = function(p) return p.value end }
    SetTimeout = nothing
    NetworkGetEntityFromNetworkId = function(id) return id end
    DoesEntityExist = function() return true end
    SetEntityRoutingBucket = function(vehicle, bucket) world.car[vehicle] = bucket end
    Config.FrameworkPlate = function() return "STAFF 1" end
    Config.GiveVehicleKey = nothing
    Config.FrameworkSpawnVehicle = function(_, coords, heading, _, done)
        world.car = { at = { coords.x, coords.y, coords.z, heading } }
        done(50)
    end
    Config.FrameworkPlayer = function(src)
        return { setCoords = function(coords) world.moved[src] = coords end }
    end
    world.moved, world.told = {}, {}
    AdminActions, AdminInput, AdminGroup = {}, { license = function(v) return v end }, {}
    AdminCart = { targets = function(p) return { mode = "list", ids = p.ids } end }
    AdminStaff = {
        roleOf = function() return world.role end,
        can = function(role) return role == "admin" end,
        outranks = function() return true end,
    }
    AdminCore = {
        exempt = nothing,
        fail = function(why) return { ok = false, error = why } end,
        reach = function(_, license) return "license:aa", license or 9 end,
        online = function(license) return license end,
        targets = function(_, t) return t.ids end,
        bucketOf = function(src) return world.bucket[src] end,
        setBucket = function(src, bucket, coords)
            world.bucket[src] = bucket
            world.moved[src] = coords or world.moved[src]
            return true
        end,
        log = nothing,
    }
    load_module("raven_admin/server/lib/group.lua")
    load_module("raven_admin/server/lib/tools.lua")
    load_module("raven_admin/server/self.lua")
    load_module("raven_admin/server/actions/control.lua")
end

local function game(name, ...)
    for _, fn in ipairs(world.handlers[name]) do
        fn(...)
    end
end

local function watch()
    eq(AdminActions.spectate.run({ src = 1 }, { id = 9 }).ok, true)
end

local function watched()
    return AdminActions.spectatePing.run({ src = 1 }).ok
end

test("admin watching: the server puts the player back before the character is saved", function()
    for _, route in ipairs({ { playerDropped = "esx:playerDropped" }, {} }) do
        server(route)
        watch()
        eq({ world.bucket[1], watched() }, { 4, true })
        world.kept = {}
        game("esx:playerDropped", 1, "esx_player_logout")
        eq({ world.bucket[1], watched(), world.kept }, { 0, false, {} }, "the place of before is still needed for the save")
        --@ The selection has a dimension of its own, the late word of the client changes nothing
        world.bucket[1] = 77
        AdminActions.spectateEnd.run({ src = 1 })
        eq(world.bucket[1], 77)
    end
end)

test("admin watching: the place of before is the one that is saved until it ends", function()
    server()
    watch()
    eq(world.kept, { { 1, HOME, KEEP } })
    --@ Under the one who is watched by now
    GetEntityCoords = function() return { x = 90.0, y = 90.0, z = 25.0 } end
    eq(watched(), true)
    eq(world.kept[2], { 1, HOME, KEEP })
    AdminActions.spectateEnd.run({ src = 1 })
    eq({ world.kept[3], watched(), #world.kept }, { { 1, HOME, AFTER }, false, 3 })
    AdminActions.spectateEnd.run({ src = 1 })
    eq(#world.kept, 3, "it ended already")
end)

test("admin watching: the next watch right after the last one still knows the place of before", function()
    server()
    local now = 1000
    GetGameTimer = function() return now end
    watch()
    GetEntityCoords = function() return { x = 90.0, y = 90.0, z = 25.0 } end
    AdminActions.spectateEnd.run({ src = 1 })
    now = now + 300
    watch()
    eq({ world.kept[3], watched() }, { { 1, HOME, KEEP }, true })
    AdminActions.spectateEnd.run({ src = 1 })
    now = now + AFTER
    GetEntityCoords = function() return { x = 7.0, y = 7.0, z = 7.0 } end
    watch()
    eq(world.kept[#world.kept], { 1, { x = 7.0, y = 7.0, z = 7.0, w = 180.0 }, KEEP })
end)

test("admin watching: asking again while watching does not move the place of before", function()
    server()
    local now = 1000
    GetGameTimer = function() return now end
    watch()
    GetEntityCoords = function() return { x = 90.0, y = 90.0, z = 25.0 } end
    now = now + HEARD - 1
    watch()
    eq(world.kept[2], { 1, HOME, KEEP })
    --@ Nothing was heard for so long that the end got lost
    now = now + HEARD
    watch()
    eq(world.kept[3], { 1, { x = 90.0, y = 90.0, z = 25.0, w = 180.0 }, KEEP })
end)

test("admin watching: a stop of the resource gives the dimension back", function()
    server()
    watch()
    game("onResourceStop", "raven_hud")
    eq(world.bucket[1], 4)
    game("onResourceStop", "raven_admin")
    eq({ world.bucket[1], world.kept[#world.kept], #world.kept }, { 0, { 1, HOME, AFTER }, 2 })
    --@ In the same dimension
    server()
    world.bucket[9] = 0
    watch()
    game("onResourceStop", "raven_admin")
    eq(world.kept[2], { 1, HOME, AFTER })
end)

local BOSS <const> = { x = 200.0, y = 200.0, z = 50.0 }

--@ 1 watches 9 from dimension 0, 2 is another staff member in dimension 7
local function moving(dimension)
    server()
    world.bucket[2], world.bucket[9] = 7, dimension
    watch()
    GetEntityCoords = function(ped) return ped == 1 and { x = 90.0, y = 90.0, z = 25.0 } or BOSS end
end

local function act(name, src, p)
    local res = AdminActions[name].run({ src = src, role = "admin" }, p)
    eq({ name, res.ok, res.error }, { name, true })
end

test("admin watching: send back leads to the place of before, whoever moved the staff member", function()
    local ways = {
        { "bring", 2, { license = 1 } },
        { "goto", 1, { license = 2 } },
        { "bucket", 2, { license = 1, bucket = 12 } },
        { "group", 2, { op = "bring", ids = { 1 }, confirm = true } },
        { "group", 2, { op = "bucket", ids = { 1 }, bucket = 12, confirm = true } },
    }
    for _, dimension in ipairs({ 0, 4 }) do
        for _, way in ipairs(ways) do
            for _, still in ipairs({ true, false }) do
                moving(dimension)
                act(table.unpack(way))
                if not still then
                    AdminActions.spectateEnd.run({ src = 1 })
                end
                act("back", 2, { license = 1 })
                eq({ way[1], world.moved[1], world.bucket[1] }, { way[1], HOME, 0 })
                AdminActions.spectateEnd.run({ src = 1 })
                eq({ way[1], world.bucket[1] }, { way[1], 0 })
            end
        end
    end
end)

local THERE <const> = { x = 201.0, y = 200.0, z = 50.0, w = 180.0 }

test("admin watching: who is moved stops watching and stays there, a new dimension stays too", function()
    for _, dimension in ipairs({ 0, 4, 7 }) do
        for _, way in ipairs({ { "bring", 2, { license = 1 } }, { "goto", 1, { license = 2 } } }) do
            moving(dimension)
            act(table.unpack(way))
            eq({ world.moved[1], world.bucket[1], watched() }, { THERE, 7, false })
            eq(world.told, { { "raven_admin:landed", 1, 201.0, 200.0, 50.0, 180.0 } })
            eq({ world.kept[#world.kept], world.stands }, { { 1, THERE, AFTER }, false }, "saved there until the ped is back")
            AdminActions.spectateEnd.run({ src = 1 })
            eq({ world.bucket[1], #world.kept }, { 7, 2 }, "the late word of the client changes nothing")
        end
    end
    for _, dimension in ipairs({ 0, 4 }) do
        for _, p in ipairs({ { "bucket", { license = 1, bucket = 12 } }, { "group", { op = "bucket", ids = { 1 }, bucket = 12, confirm = true } } }) do
            moving(dimension)
            act(p[1], 2, p[2])
            AdminActions.spectateEnd.run({ src = 1 })
            eq(world.bucket[1], 12)
        end
    end
end)

test("admin watching: a move to the dimension that is watched stays too", function()
    for _, p in ipairs({ { "bucket", { license = 1, bucket = 4 } }, { "group", { op = "bucket", ids = { 1 }, bucket = 4, confirm = true } } }) do
        moving(4)
        act(p[1], 2, p[2])
        AdminActions.spectateEnd.run({ src = 1 })
        eq(world.bucket[1], 4)
        act("back", 2, { license = 1 })
        eq({ world.moved[1], world.bucket[1] }, { HOME, 0 })
        --@ Nothing to do is no way back
        act(p[1], 2, { license = 1, op = "bucket", ids = { 1 }, bucket = 0, confirm = true })
        eq(AdminActions.back.run({ src = 2 }, { license = 1 }).error, "no_back")
    end
end)

test("admin watching: the dimension of a watch whose end got lost is not used later", function()
    moving(0)
    act("bring", 2, { license = 1 })
    GetGameTimer = function() return 1000 + HEARD end
    world.bucket[1], world.bucket[9] = 5, 5
    watch()
    AdminActions.spectateEnd.run({ src = 1 })
    eq(world.bucket[1], 5)
end)

test("admin watching: going somewhere right after a watch counts for the next one", function()
    moving(0)
    AdminActions.spectateEnd.run({ src = 1 })
    act("goto", 1, { license = 2 })
    GetEntityCoords = function() return BOSS end
    world.bucket[9] = 7
    watch()
    eq(world.kept[#world.kept], { 1, { x = 200.0, y = 200.0, z = 50.0, w = 180.0 }, KEEP })
end)

test("admin watching: a way back from before the watch ends the watch there", function()
    for _, dimension in ipairs({ 0, 4 }) do
        server()
        world.bucket[1], world.bucket[2], world.bucket[9] = 3, 7, dimension
        act("bucket", 2, { license = 1, bucket = 0 })
        GetEntityCoords = function() return { x = 7.0, y = 7.0, z = 7.0 } end
        watch()
        act("back", 2, { license = 1 })
        eq({ world.moved[1], world.bucket[1] }, { HOME, 3 })
        AdminActions.spectateEnd.run({ src = 1 })
        eq({ world.bucket[1], world.told[1][3] }, { 3, 5.0 })
    end
end)

test("admin watching: nobody is brought to the place under the map", function()
    moving(4)
    act("bring", 1, { license = 2 })
    eq({ world.moved[2], world.bucket[2] }, { { x = 6.0, y = 6.0, z = 30.0, w = 180.0 }, 0 })
    moving(4)
    act("goto", 2, { license = 1 })
    eq({ world.moved[2], world.bucket[2] }, { { x = 6.0, y = 6.0, z = 30.0, w = 180.0 }, 0 })
    moving(4)
    act("group", 1, { op = "bring", ids = { 2 }, confirm = true })
    eq({ world.moved[2].z, world.bucket[2] }, { 30.0, 0 })
    eq(AdminCore.coordsOf(1), HOME, "an offline character is put there too")
end)

local function framework(src, coords, bucket)
    game("esx:playerMoved", src, coords, bucket)
end

test("admin watching: other scripts and commands that move a staff member end the watch too", function()
    for _, dimension in ipairs({ 0, 4 }) do
        moving(dimension)
        framework(1, THERE)
        eq({ watched(), world.bucket[1], world.told[1][1], world.kept[#world.kept] }, { false, 0, "raven_admin:landed", { 1, THERE, AFTER } })
        moving(dimension)
        world.bucket[1] = dimension
        framework(1, { x = 1.0, y = 2.0, z = 3.0, heading = 90.0 }, dimension)
        eq({ world.bucket[1], world.told[1] }, { dimension, { "raven_admin:landed", 1, 1.0, 2.0, 3.0, 90.0 } }, "the dimension that was asked for")
    end
    moving(4)
    framework(2, THERE, 7)
    eq({ watched(), world.told, world.bucket[2] }, { true, {}, 7 }, "somebody else")
end)

test("admin watching: a dimension another script chose meanwhile is kept when it moves them", function()
    for _, dimension in ipairs({ 0, 4 }) do
        moving(dimension)
        world.bucket[1] = 8
        framework(1, THERE)
        eq({ watched(), world.bucket[1] }, { false, 8 })
    end
end)

test("admin watching: nobody else changes the dimension because they are moved", function()
    moving(4)
    framework(2, THERE, 90)
    eq(world.bucket[2], 7)
    AdminActions.spectateEnd.run({ src = 1 })
    framework(1, THERE, 90)
    eq(world.bucket[1], 0)
end)

test("admin watching: the framework tells about the moves of the panel too", function()
    moving(4)
    local set = AdminCore.setBucket
    AdminCore.setBucket = function(src, bucket, coords)
        set(src, bucket, coords)
        if coords then framework(src, { x = coords.x, y = coords.y, z = coords.z, heading = coords.w }, bucket) end
        return true
    end
    Config.FrameworkPlayer = function(src)
        return { setCoords = function(coords) world.moved[src] = coords framework(src, { x = coords.x, y = coords.y, z = coords.z, heading = coords.w }) end }
    end
    act("goto", 1, { license = 2 })
    eq({ world.bucket[1], world.moved[1], #world.told, watched() }, { 7, THERE, 1, false })
    moving(0)
    act("vehicle", 1, { op = "spawn", model = "adder" })
    eq({ world.bucket[1], world.car.at }, { 0, { 5.0, 6.0, 30.0, 180.0 } })
end)

test("admin watching: after the marker the next watch starts from there", function()
    for _, dimension in ipairs({ 0, 4 }) do
        moving(dimension)
        act("waypoint", 1, {})
        eq({ watched(), world.bucket[1], world.kept[#world.kept], world.stands }, { false, 0, { 1, HOME, AFTER }, false })
        AdminActions.spectateEnd.run({ src = 1 })
        GetEntityCoords = function() return BOSS end
        watch()
        eq(world.kept[#world.kept], { 1, { x = 200.0, y = 200.0, z = 50.0, w = 180.0 }, KEEP })
    end
end)

test("admin watching: a vehicle that is gone again breaks nothing", function()
    moving(4)
    DoesEntityExist = function() return false end
    SetEntityRoutingBucket = function() error("no such entity") end
    act("vehicle", 1, { op = "spawn", model = "adder" })
    eq(world.told[2][1], "raven_admin:intoVehicle")
end)

test("admin watching: the sweep of vehicles is around the one who is watched", function()
    moving(4)
    Config.Limits.SweepRadius = 300
    Config.Garage = { running = function() return false end }
    Config.DatabaseVehiclesByPlate = function() return "", {} end
    AdminStore = { run = function() return {} end }
    AdminCore.viewOf = function(src) return ({ [1] = { x = 90.0, y = 90.0, z = 40.0 } })[src] end
    GetPlayers = function() return {} end
    local at = { [70] = 48.0, [71] = 20.0 }
    GetAllVehicles = function() return { 70, 71 } end
    GetEntityRoutingBucket = function() return 4 end
    GetEntityCoords = function(vehicle) return { x = 90.0, y = 90.0, z = at[vehicle] or 25.0 } end
    GetVehicleNumberPlateText = function(vehicle) return "CAR " .. vehicle end
    GetEntityAttachedTo = function() return 0 end
    Entity = function() return { state = {} } end
    load_module("raven_admin/server/lib/sweep.lua")
    load_module("raven_admin/server/actions/garage.lua")
    local res = AdminActions.sweep.run({ src = 1, role = "admin" }, { radius = 10 })
    eq({ res.ok, res.delete }, { true, 1 }, "20 m below is too far")
end)

test("admin watching: a move right after the watch is the place that is saved", function()
    moving(4)
    AdminActions.spectateEnd.run({ src = 1 })
    framework(1, THERE, 0)
    eq(world.kept[#world.kept], { 1, THERE, AFTER })
end)

test("admin watching: the framework hears the dimension of before while it lasts", function()
    for _, dimension in ipairs({ 0, 4 }) do
        moving(dimension)
        eq(world.stands, 0)
        eq({ watched(), world.stands }, { true, 0 })
        act("bucket", 2, { license = 1, bucket = 12 })
        eq(world.stands, 12)
        AdminActions.spectateEnd.run({ src = 1 })
        eq(world.stands, false)
    end
end)

test("admin watching: a vehicle comes to the place of before and the watch is over", function()
    moving(4)
    act("vehicle", 1, { op = "spawn", model = "adder" })
    eq({ world.car, watched(), world.bucket[1], world.moved[1] }, { { at = { 5.0, 6.0, 30.0, 180.0 }, [50] = 0 }, false, 0, HOME })
    eq({ world.told[1][1], world.told[2] }, { "raven_admin:landed", { "raven_admin:intoVehicle", 1, 50 } })
    moving(4)
    act("vehicle", 2, { op = "spawn", model = "adder" })
    eq({ world.car, #world.told, world.moved }, { { at = { 200.0, 200.0, 50.0, 180.0 }, [50] = 7 }, 1, {} }, "in the dimension of the one who asks")
end)

test("admin watching: nearby is measured from the one who is watched, watching staff count at their own place", function()
    moving(4)
    world.bucket[3], world.bucket[5] = 4, 0
    local at = { [1] = { 90.0, 90.0, 25.0 }, [9] = { 90.0, 90.0, 40.0 }, [3] = { 90.0, 90.0, 52.0 }, [5] = { 5.0, 6.0, 33.0 }, [2] = { 90.0, 90.0, 41.0 } }
    GetEntityCoords = function(ped) return { x = at[ped][1], y = at[ped][2], z = at[ped][3] } end
    AdminPlayers = { each = function() return pairs(at) end }
    GetPlayers = function() return {} end
    local kept = AdminCore
    load_module("raven_admin/server/core.lua")
    local core = AdminCore
    AdminCore = kept
    core.bucketOf = kept.bucketOf
    eq(core.near(1, 13), { { id = 9, dist = 0.0 }, { id = 3, dist = 12.0 } })
    eq(core.near(5, 13), { { id = 1, dist = 3.0 } })
    eq(core.near(9, 13), { { id = 3, dist = 12.0 } }, "the one who watches is not there")
end)

test("admin watching: once it is over the real place counts again", function()
    moving(4)
    AdminActions.spectateEnd.run({ src = 1 })
    act("bring", 1, { license = 2 })
    eq(world.moved[2].x, 91.0)
    moving(4)
    GetGameTimer = function() return 1000 + HEARD end
    act("bring", 1, { license = 2 })
    eq(world.moved[2].x, 91.0, "nothing was heard for so long")
end)

test("admin watching: works with functions of the framework from before this version", function()
    server()
    Config.FrameworkKeepPlace = nil
    watch()
    eq(watched(), true)
    AdminActions.spectateEnd.run({ src = 1 })
    eq(watched(), false)
end)

test("admin watching: who may not watch any more is put back", function()
    server()
    watch()
    game("raven_admin:roleChanged", 1)
    eq({ watched(), world.bucket[1] }, { true, 4 }, "still allowed")
    world.role = nil
    game("raven_admin:roleChanged", 1)
    eq({ watched(), world.bucket[1], world.kept[#world.kept] }, { false, 0, { 1, HOME, AFTER } })
end)
