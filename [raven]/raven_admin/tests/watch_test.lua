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
    --@ Still under the first one, which is no place to come back to
    AdminControl.spectate(8, { x = 70.0, y = 70.0, z = 40.0 })
    eq(AdminControl.spectating(), true)
    step()
    eq({ world.ped, world.asked, AdminControl.spectating() }, { BACK, { "spectateEnd" }, false })
    AdminControl.spectate(9, { x = 90.0, y = 90.0, z = 40.0 })
    eq(AdminControl.spectating(), true)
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
    Config.FrameworkKeepPlace = function(src, place, ms) world.kept[#world.kept + 1] = { src, place or false, ms } end
    Config.FrameworkPlayer = function(src)
        return { setCoords = function(coords) world.moved[src] = coords end }
    end
    world.moved = {}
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

test("admin watching: a bring ends in the dimension of before, a new dimension stays", function()
    for _, dimension in ipairs({ 0, 4 }) do
        moving(dimension)
        act("bring", 2, { license = 1 })
        eq(world.bucket[1], 7)
        AdminActions.spectateEnd.run({ src = 1 })
        eq(world.bucket[1], 0, "the client goes back to the place of before")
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

test("admin watching: a way back from before the watch does not change where the watch ends", function()
    for _, dimension in ipairs({ 0, 4 }) do
        server()
        world.bucket[1], world.bucket[2], world.bucket[9] = 3, 7, dimension
        act("bucket", 2, { license = 1, bucket = 0 })
        GetEntityCoords = function() return { x = 7.0, y = 7.0, z = 7.0 } end
        watch()
        act("back", 2, { license = 1 })
        eq({ world.moved[1], world.bucket[1] }, { HOME, 3 })
        AdminActions.spectateEnd.run({ src = 1 })
        eq(world.bucket[1], 0, "the client goes back to 7, 7, 7")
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
