local now = 1000
local flags = {}
local handlers = {}
local cancelled = 0
local entities = {}
local admins = {}
local exempted = {}

local HASHES = { WEAPON_UNARMED = -1569615261, WEAPON_BAT = -1786099057, WEAPON_PISTOL = 453432689 }
local UNARMED <const> = -1569615261 & 0xFFFFFFFF
local BAT <const> = HASHES.WEAPON_BAT
local PISTOL <const> = HASHES.WEAPON_PISTOL

Core = {
    Flag = function(playerId, reason, detail)
        flags[#flags + 1] = { id = playerId, reason = reason, detail = detail }
    end,
    IsPlayerAdmin = function(playerId)
        return admins[playerId] == true
    end,
    IsAntiCheatExempt = function(playerId, check)
        return exempted[playerId] == check
    end,
}
GetGameTimer = function() return now end
GetHashKey = function(name) return HASHES[name] end
joaat = GetHashKey
AddEventHandler = function(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
CancelEvent = function() cancelled = cancelled + 1 end
GetPlayerPed = function(playerId) return playerId * 100 end
GetEntityCoords = function(entity) return entities[entity].coords end
GetEntityVelocity = function(entity) return (entities[entity] or {}).velocity or { x = 0.0, y = 0.0, z = 0.0 } end
DoesEntityExist = function(entity) return entities[entity] ~= nil end
GetEntityType = function(entity) return entities[entity] and (entities[entity].type or 1) or 0 end
IsPedAPlayer = function(entity) return entities[entity].player ~= nil end
NetworkGetEntityOwner = function(entity) return entities[entity].player or 99 end
NetworkGetEntityFromNetworkId = function(netId) return netId end
GetVehiclePedIsIn = function(entity) return entities[entity].vehicle or 0 end
GetEntityAttachedTo = function(entity) return entities[entity].attached or 0 end

local function boot(settings)
    handlers = {}
    Config = { AntiCheat = settings or { Melee = { Weapons = { "WEAPON_UNARMED", "WEAPON_BAT" } } } }
    load_module("raven_core/server/modules/meleeweapons.lua")
    load_module("raven_core/server/modules/combat.lua")
end

local function fire(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end

local function reset()
    flags = {}
    cancelled = 0
    now = now + 100000
    entities = {}
    admins = {}
    exempted = {}
end

local function player(playerId, x, extra)
    local entry = extra or {}
    entry.coords = { x = x, y = 0.0, z = 0.0 }
    entry.player = playerId
    entities[playerId * 100] = entry
end

local function npc(entity, x)
    entities[entity] = { coords = { x = x, y = 0.0, z = 0.0 } }
end

local function punch(sender, target, weapon)
    fire("weaponDamageEvent", tostring(sender), { weaponType = weapon or UNARMED, hitGlobalId = target, weaponDamage = 10 })
end

local function reasons()
    local list = {}
    for i = 1, #flags do
        list[i] = flags[i].reason
    end
    return list
end

boot()

test("normal_punch_pace_is_not_flagged", function()
    reset()
    player(1, 0.0)
    player(2, 1.2)
    for _ = 1, 20 do
        punch(1, 200)
        now = now + 450
    end
    eq(#flags, 0)
    eq(cancelled, 0)
end)

test("melee_faster_than_a_person_flags_fast_melee_and_only_logs", function()
    reset()
    player(1, 0.0)
    player(2, 1.2)
    for _ = 1, 5 do
        punch(1, 200)
        now = now + 100
    end
    eq(#flags, 0, "five hits in two seconds is the limit")
    punch(1, 200)
    eq(reasons(), { "fastMelee" })
    eq(flags[1].id, 1)
    eq(flags[1].detail, "6 melee hits within 2000 ms")
    eq(cancelled, 0)
end)

test("signed_weapon_hashes_and_melee_weapons_count_guns_do_not", function()
    reset()
    player(1, 0.0)
    player(2, 1.2)
    for _ = 1, 30 do
        punch(1, 200, PISTOL)
        now = now + 50
    end
    eq(#flags, 0, "gunfire is not melee")
    for _ = 1, 6 do
        punch(1, 200, BAT)
        now = now + 50
    end
    eq(reasons(), { "fastMelee" })
end)

test("hits_spread_past_the_window_do_not_add_up", function()
    reset()
    player(1, 0.0)
    player(2, 1.2)
    for _ = 1, 40 do
        punch(1, 200)
        now = now + 401
    end
    eq(#flags, 0)
end)

test("melee_from_too_far_flags_reach_after_strikes", function()
    reset()
    player(1, 0.0)
    player(2, 9.0)
    punch(1, 200)
    now = now + 1000
    punch(1, 200)
    eq(#flags, 0, "two far hits are not enough")
    now = now + 1000
    punch(1, 200)
    eq(reasons(), { "meleeReach" })
    eq(flags[1].detail, "9.0 m, allowed 6.0 m, on player 2")
    eq(cancelled, 0)
end)

test("far_hits_outside_the_strike_window_are_forgotten", function()
    reset()
    player(1, 0.0)
    player(2, 9.0)
    for _ = 1, 5 do
        punch(1, 200)
        now = now + 16000
    end
    eq(#flags, 0)
end)

test("close_hits_and_hits_on_moving_targets_are_allowed", function()
    reset()
    player(1, 0.0)
    player(2, 1.8)
    for _ = 1, 4 do
        punch(1, 200)
        now = now + 700
    end
    player(2, 9.0, { velocity = { x = 20.0, y = 0.0, z = 0.0 } })
    for _ = 1, 4 do
        punch(1, 200)
        now = now + 700
    end
    eq(#flags, 0, "9 m is inside 6 + 20 * 0.25")
end)

test("reach_on_a_vehicle_gets_extra_room_and_the_vehicle_speed", function()
    reset()
    player(1, 0.0, { vehicle = 77 })
    entities[77] = { coords = { x = 0.0, y = 0.0, z = 0.0 }, velocity = { x = 8.0, y = 0.0, z = 0.0 }, type = 2 }
    player(2, 10.5)
    for _ = 1, 4 do
        punch(1, 200)
        now = now + 700
    end
    eq(#flags, 0, "10.5 m is inside 6 + 3 + 8 * 0.25")
    player(2, 14.0)
    for _ = 1, 3 do
        punch(1, 200)
        now = now + 700
    end
    eq(reasons(), { "meleeReach" })
    eq(flags[1].detail, "14.0 m, allowed 11.0 m, on player 2")
end)

test("reach_while_attached_is_checked_too", function()
    reset()
    player(1, 0.0, { attached = 88 })
    entities[88] = { coords = { x = 0.0, y = 0.0, z = 0.0 }, type = 3 }
    player(2, 20.0)
    for _ = 1, 3 do
        punch(1, 200)
        now = now + 700
    end
    eq(flags[1].detail, "20.0 m, allowed 9.0 m, on player 2")
end)

test("hits_on_vehicles_and_objects_are_not_measured", function()
    reset()
    player(1, 0.0)
    entities[600] = { coords = { x = 30.0, y = 0.0, z = 0.0 }, type = 2 }
    entities[601] = { coords = { x = 30.0, y = 0.0, z = 0.0 }, type = 3 }
    for _ = 1, 3 do
        punch(1, 600)
        punch(1, 601)
        now = now + 1000
    end
    eq(#flags, 0)
end)

test("melee_exempt_players_are_not_checked", function()
    reset()
    exempted[1] = "melee"
    player(1, 0.0)
    player(2, 9.0)
    for _ = 1, 10 do
        punch(1, 200)
        now = now + 50
    end
    eq(#flags, 0)
    exempted[1] = "movement"
    player(2, 1.0)
    now = now + 3000
    for _ = 1, 6 do
        punch(1, 200)
        now = now + 50
    end
    eq(reasons()[1], "fastMelee", "another exemption does not cover melee")
end)

test("a_group_change_refreshes_the_admin_answer", function()
    reset()
    player(1, 0.0)
    player(2, 1.0)
    punch(1, 200)
    admins[1] = true
    fire("esx:setGroup", 1, "admin", "user")
    for _ = 1, 10 do
        punch(1, 200)
        now = now + 50
    end
    eq(#flags, 0)
end)

test("admins_soft_clearing_a_player_are_not_logged_but_immediate_clears_still_are", function()
    reset()
    admins[1] = true
    player(1, 0.0)
    player(2, 3.0)
    fire("clearPedTasksEvent", "1", { pedId = 200, immediately = false })
    eq(#flags, 0)
    fire("clearPedTasksEvent", "1", { pedId = 200, immediately = true })
    eq(reasons(), { "clearTasks" })
    eq(cancelled, 1)
end)

test("reach_names_a_ped_when_the_target_is_an_npc", function()
    reset()
    player(1, 0.0)
    npc(500, 12.0)
    for _ = 1, 3 do
        fire("weaponDamageEvent", "1", { weaponType = UNARMED, hitGlobalIds = { 500 } })
        now = now + 700
    end
    eq(reasons(), { "meleeReach" })
    eq(flags[1].detail, "12.0 m, allowed 6.0 m, on a ped")
end)

test("admins_are_not_checked", function()
    reset()
    admins[1] = true
    player(1, 0.0)
    player(2, 9.0)
    for _ = 1, 10 do
        punch(1, 200)
        now = now + 50
    end
    eq(#flags, 0)
end)

test("a_dropped_player_starts_fresh", function()
    reset()
    player(1, 0.0)
    player(2, 1.2)
    for _ = 1, 5 do
        punch(1, 200)
        now = now + 100
    end
    source = 1
    fire("playerDropped")
    punch(1, 200)
    eq(#flags, 0)
end)

test("bad_payloads_are_ignored", function()
    reset()
    player(1, 0.0)
    fire("weaponDamageEvent", "1", nil)
    fire("weaponDamageEvent", "1", { weaponType = "x" })
    fire("weaponDamageEvent", "1", { weaponType = 1.5 })
    fire("weaponDamageEvent", "1", { weaponType = UNARMED, hitGlobalId = 0 })
    fire("weaponDamageEvent", nil, { weaponType = UNARMED, hitGlobalId = 200 })
    eq(#flags, 0)
end)

test("clear_tasks_on_another_player_is_logged_not_blocked", function()
    reset()
    player(1, 0.0)
    player(2, 3.0)
    fire("clearPedTasksEvent", "1", { pedId = 200, immediately = false })
    eq(reasons(), { "clearTasksPlayer" })
    eq(flags[1].detail, "on player 2")
    eq(cancelled, 0)
end)

test("clear_tasks_immediately_keeps_its_old_check_and_names_the_player_when_aimed_at_one", function()
    reset()
    player(1, 0.0)
    player(2, 3.0)
    npc(500, 5.0)
    fire("clearPedTasksEvent", "1", { pedId = 200, immediately = true })
    eq(cancelled, 1)
    eq(flags[1].reason, "clearTasks")
    eq(flags[1].detail, "on player 2")
    fire("clearPedTasksEvent", "1", { pedId = 500, immediately = true })
    eq(cancelled, 2)
    eq(flags[2].reason, "clearTasks")
    eq(flags[2].detail, nil)
    fire("clearPedTasksEvent", "1", { pedId = 500, immediately = false })
    eq(#flags, 2, "a soft clear on an npc is normal")
    eq(cancelled, 2)
end)

test("block_switches_cancel_the_flagged_events", function()
    reset()
    boot({
        Melee = { Weapons = { "WEAPON_UNARMED" }, Rate = { Block = true }, Reach = { Block = true, Strikes = 1 } },
        Events = { ClearTasks = { Block = true } },
    })
    player(1, 0.0)
    player(2, 9.0)
    punch(1, 200)
    eq(cancelled, 1, "far hit cancelled")
    now = now + 3000
    player(2, 1.0)
    for _ = 1, 6 do
        punch(1, 200)
        now = now + 50
    end
    eq(cancelled, 2, "only the hit over the rate is cancelled")
    fire("clearPedTasksEvent", "1", { pedId = 200, immediately = false })
    eq(cancelled, 3)
end)

test("switched_off_checks_register_nothing", function()
    reset()
    boot({ Melee = { Enabled = false }, Events = { BlockClearTasks = false, ClearTasks = { Enabled = false } } })
    eq(handlers.weaponDamageEvent, nil)
    eq(handlers.clearPedTasksEvent, nil)
    boot({ Enabled = false })
    eq(handlers.playerDropped, nil)
end)
