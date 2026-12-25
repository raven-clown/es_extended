local PED <const>, CAR <const> = 70, 500
local threads, reports, flags, warnings, admins, world, now, playerFlagged

local function hash(name)
    local value = 7
    for i = 1, #name do value = (value * 31 + name:byte(i)) & 0xFFFFFFFF end
    return value
end

local function boot(anticheat, realReport)
    threads, reports, flags, warnings, admins, now, playerFlagged = {}, {}, {}, {}, {}, 100000, {}
    world = { x = 0, z = 30, vehicle = CAR, driver = PED, kind = "automobile", model = "adder", towed = 0, focus = { x = 0, y = 0, z = 31 }, focusReads = 0 }
    anticheat.Actions = anticheat.Actions or {}
    Config = { Accounts = {}, RateLimits = {}, Functions = { Server = {}, Client = {} }, AntiCheat = anticheat }
    Core = {}
    ESX = { Players = { [7] = { source = 7, spawned = true, hasWeapon = function() return true end } }, GetWeaponFromHash = function() return { name = "x" } end }
    joaat, GetHashKey = hash, hash
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    GetConvar = function(_, default) return default end
    GetGameTimer = function() return now end
    SetConvar, SetTimeout, RegisterNetEvent, TriggerClientEvent = function() end, function() end, function() end, function() end
    CreateThread = function(fn) threads[#threads + 1] = coroutine.create(fn) end
    Wait = coroutine.yield
    AddEventHandler = function() end
    TriggerEvent = function(name, ...) if name == "esx:playerFlagged" then playerFlagged[#playerFlagged + 1] = { ... } end end
    GetPlayerName = function() return "x" end
    GetPlayerPed = function() return PED end
    GetEntityHealth = function() return 200 end
    GetPedArmour = function() return 0 end
    GetEntityCoords = function() return { x = world.x, y = 0.0, z = world.z } end
    GetPlayerRoutingBucket = function() return 0 end
    GetVehiclePedIsIn = function() return world.vehicle end
    GetPedInVehicleSeat = function() return world.driver end
    GetEntityAttachedTo = function(entity) return entity == CAR and world.towed or 0 end
    GetEntityModel = function() return hash(world.model) end
    GetVehicleType = function() return world.kind end
    NetworkGetEntityOwner = function() return world.owner or 7 end
    GetPlayerFocusPos = function() world.focusReads = world.focusReads + 1 return world.focus end
    IsEntityVisible = function() return true end
    GetPlayerInvincible = function() return false end
    IsPlayerUsingSuperJump = function() return false end
    GetEntityCollisionDisabled = function() return false end
    GetPlayerWeaponDamageModifier, GetPlayerMeleeWeaponDamageModifier, GetPlayerWeaponDefenseModifier = function() return 1.0 end, function() return 1.0 end, function() return 1.0 end
    GetSelectedPedWeapon = function() return 1 end
    exports = setmetatable({}, { __call = function() end })
    Console = {
        warning = function(_, text, ...) warnings[#warnings + 1] = text:format(...) end,
        cheat = function() end, each = function() end, error = function() end,
    }
    load_module("raven_core/server/modules/guard.lua")
    if not realReport then
        Core.Flag = function(...) flags[#flags + 1] = { ... } return true end
        Core.Report = function(...) reports[#reports + 1] = { ... } return true end
    end
    Core.IsPlayerAdmin = function(id) return admins[id] == true end
    Core.Leftovers = { forget = function() end, expect = function() end }
    load_module("raven_core/server/modules/guesses.lua")
    local text = __read("raven_core/server/modules/anticheat.lua"):gsub("`([^`]+)`", 'joaat("%1")')
    assert(load(text, "@anticheat.lua"))()
end

local function rounds(count, speed, climb)
    for _ = 1, count do
        world.x, world.z, now = world.x + (speed or 0) * 3, world.z + (climb or 0) * 3, now + 3000
        if not world.focusStays then world.focus = { x = world.x + (world.away or 0), y = 0.0, z = world.z + 1 } end
        for _, thread in ipairs(threads) do
            if coroutine.status(thread) ~= "dead" then assert(coroutine.resume(thread)) end
        end
    end
end

local function vehicles(settings)
    return { Movement = { Vehicles = settings } }
end

test("nothing_is_looked_at_until_it_is_turned_on", function()
    for _, value in ipairs({ false, "x", {}, { Enabled = false } }) do
        boot({ Movement = { Vehicles = value }, Camera = value })
        world.away = 5000
        rounds(12, 120)
        eq({ #reports, #flags, world.focusReads }, { 0, 0, 0 })
    end
end)

test("a_driver_faster_than_the_type_is_reported_after_several_rounds", function()
    boot(vehicles(true))
    rounds(3, 110)
    eq(#reports, 0)
    rounds(1, 110)
    eq(reports, { { 7, "vehicleSpeed", ("110 m/s with automobile %d, allowed 95"):format(hash("adder")) } })
    eq(#flags, 0)
end)

test("one_round_or_a_normal_speed_is_nothing", function()
    boot(vehicles({ Enabled = true, Strikes = 1 }))
    for _ = 1, 6 do
        rounds(1, 120)
        rounds(1, 60)
    end
    rounds(10, 94)
    eq(#reports, 0)
end)

test("who_does_not_drive_or_falls_is_left_out", function()
    for _, change in ipairs({ { driver = 71 }, { towed = 900 }, { vehicle = 0 }, { owner = 9 } }) do
        boot(vehicles(true))
        for k, v in pairs(change) do world[k] = v end
        rounds(8, 110)
        eq(#reports, 0)
    end
    boot(vehicles(true))
    rounds(8, 110, -20)
    eq(#reports, 0)
end)

test("types_and_models_have_their_own_speed", function()
    boot(vehicles({ Enabled = true, Max = { boat = 20, plane = false }, Models = { voltic2 = 130, vigilante = false, [hash("slow")] = 30 } }))
    world.kind = "plane"
    rounds(6, 125)
    world.kind, world.model = "automobile", "voltic2"
    rounds(6, 125)
    world.model = "vigilante"
    rounds(6, 125)
    world.kind = "trailer"
    world.model = "x"
    rounds(6, 125)
    eq(#reports, 0)
    world.model = "slow"
    rounds(4, 35)
    eq(#reports, 1)
    world.kind, world.model = "boat", "x"
    rounds(4, 25)
    eq(#reports, 2)
    boot(vehicles({ Enabled = true, Models = { [1.5] = 30, x = "fast" } }))
    eq(#warnings, 2)
end)

test("an_exempt_player_and_an_admin_drive_as_they_like", function()
    boot(vehicles(true))
    Core.SetAntiCheatExempt(7, -1, "movement")
    rounds(8, 110)
    eq(#reports, 0)
    boot(vehicles(true))
    admins[7] = true
    rounds(8, 110)
    eq(#reports, 0)
end)

test("rounds_that_measured_nothing_break_the_row", function()
    for _, check in ipairs({ "movement", "all" }) do
        boot({ Movement = { Vehicles = true }, Camera = { Enabled = true, Strikes = 3 } })
        world.away = 900
        rounds(3, 110)
        Core.SetAntiCheatExempt(7, -1, check ~= "all" and check or nil)
        rounds(3, 110)
        Core.SetAntiCheatExempt(7, 0, check ~= "all" and check or nil)
        reports = {}
        rounds(2, 110)
        eq(#reports, 0, check)
    end
end)

test("a_round_without_a_ped_breaks_the_row", function()
    boot({ Camera = true })
    world.away = 900
    rounds(4)
    GetPlayerPed = function() return 0 end
    rounds(1)
    GetPlayerPed = function() return PED end
    rounds(4)
    eq(#reports, 0)
end)

test("a_camera_that_stays_far_away_is_reported", function()
    boot({ Camera = true })
    world.away = 150
    rounds(12)
    eq(#reports, 0)
    world.away = 900
    rounds(4)
    world.away = 0
    rounds(1)
    world.away = 900
    rounds(4)
    eq(#reports, 0)
    rounds(1)
    eq(reports, { { 7, "cameraFar", "camera 900 m away" } })
end)

test("no_camera_yet_and_exempt_players_are_nothing", function()
    boot({ Camera = true })
    world.x, world.focus, world.focusStays = 5000, { x = 0.0, y = 0.0, z = 0.0 }, true
    rounds(12)
    eq(#reports, 0)
    for _, check in ipairs({ "camera", "movement" }) do
        boot({ Camera = true })
        world.away = 900
        Core.SetAntiCheatExempt(7, -1, check)
        rounds(12)
        eq(#reports, 0, check)
        Core.SetAntiCheatExempt(7, 0, check)
        rounds(6)
        eq(#reports, 1, check)
    end
end)

test("a_guess_is_never_more_than_a_log", function()
    boot({ Actions = { vehicleSpeed = "kick", cameraFar = "ban", godmodeHit = false, other = "kick" } }, true)
    eq(#warnings, 2)
    for _, reason in ipairs({ "vehicleSpeed", "cameraFar", "godmodeHit", "other" }) do Core.Report(7, reason, "x") end
    eq(playerFlagged, { { 7, "vehicleSpeed", "x", "log" }, { 7, "cameraFar", "x", "log" }, { 7, "other", "x", "kick" } })
end)
