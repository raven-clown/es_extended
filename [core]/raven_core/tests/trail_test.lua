local handlers, exported, logs, states, now
local world = {}

local function boot(trail)
    handlers, exported, logs, states, now = {}, {}, {}, {}, 10000
    world = { x = 0, health = 200, armour = 0, weapon = 5, vehicle = 0, bucket = 0, ped = 70 }
    Config = { AntiCheat = { Trail = trail } }
    Core = {}
    ESX = {
        GetWeaponFromHash = function(hash) return hash == 5 and { name = "WEAPON_PISTOL" } or nil end,
        DiscordLogFields = function(_, title, _, fields, actor, extra) logs[#logs + 1] = { title = title, fields = fields, actor = actor, extra = extra } end,
    }
    GetGameTimer = function() return now end
    GetPlayerPed = function() return world.ped end
    GetEntityCoords = function() return { x = world.x + 0.04, y = -1.26, z = 30 } end
    GetEntityHealth = function() return world.health end
    GetPedArmour = function() return world.armour end
    GetSelectedPedWeapon = function() return world.weapon end
    GetVehiclePedIsIn = function() return world.vehicle end
    GetEntityModel = function(entity) return entity * 10 end
    GetPlayerRoutingBucket = function() return world.bucket end
    GetResourceState = function(name) return states[name] or "missing" end
    GetPlayerName = function() return "x" end
    AddEventHandler = function(name, fn)
        local before = handlers[name]
        handlers[name] = before and function(...) before(...) fn(...) end or fn
    end
    Console = { cheat = function() end }
    exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
    load_module("raven_core/server/modules/trail.lua")
    load_module("raven_core/server/modules/punish.lua")
end

local function rounds(count)
    for i = 1, count do
        world.x = i
        Core.Trail.note(7, 70, now)
        now = now + 3000
    end
end

test("nothing_is_kept_until_it_is_turned_on", function()
    for _, value in ipairs({ false, "x", {}, { Enabled = false } }) do
        boot(value)
        eq({ Core.Trail, exported.getAntiCheatTrail }, {})
    end
    boot(nil)
    handlers["esx:playerFlagged"](7, "speed", "fast")
    eq(logs, { { title = "Flag: speed", fields = { { name = "Detail", value = "fast" } }, actor = 7 } })
end)

test("the_last_rounds_come_oldest_first_and_end_with_now", function()
    boot({ Enabled = true, Rounds = 3 })
    rounds(2)
    local rows = exported.getAntiCheatTrail(7)
    eq({ #rows, rows[1].x, rows[2].x, rows[1].ago, rows[2].ago, rows[3].ago }, { 3, 1, 2, 6, 3, 0 })
    rounds(5)
    rows = exported.getAntiCheatTrail("7")
    eq({ #rows, rows[1].x, rows[2].x, rows[3].x, rows[4].x }, { 4, 3, 4, 5, 5 })
    eq(rows[4], { ago = 0, x = 5, y = -1.3, z = 30, health = 200, armour = 0, weapon = "WEAPON_PISTOL" })
end)

test("a_vehicle_a_dimension_and_an_unknown_weapon_are_shown", function()
    boot(true)
    world.vehicle, world.bucket, world.weapon = 4, 12, 99
    local row = Core.Trail.get(7)[1]
    eq({ row.vehicle, row.bucket, row.weapon }, { 40, 12, 99 })
    eq(Core.Trail.text({ row }), "0.0 s ago: 0.0 -1.3 30.0, health 200, armour 0, 99, vehicle 40")
end)

test("a_flag_takes_the_trail_along", function()
    boot({ Enabled = true, Rounds = 10 })
    rounds(8)
    states.raven_logs = "started"
    handlers["esx:playerFlagged"](7, "speed", "fast")
    eq({ #logs[1].fields, #logs[1].extra.data.trail }, { 1, 9 })
    states.raven_logs = nil
    handlers["esx:playerFlagged"](7, "speed", "fast")
    eq(logs[2].fields[2].name, "Before")
    local _, breaks = logs[2].fields[2].value:gsub("\n", "")
    eq(breaks, 4, "the newest five")
    eq(#logs[2].fields[2].value < 1024, true, "a Discord field holds no more")
end)

test("a_player_who_left_leaves_nothing_behind", function()
    boot({ Enabled = true })
    rounds(3)
    source = 7
    handlers.playerDropped()
    world.ped = 0
    eq({ #exported.getAntiCheatTrail(7), #exported.getAntiCheatTrail("x") }, { 0, 0 })
    handlers["esx:playerFlagged"](7, "speed")
    eq(#logs[1].fields, 1)
end)

test("the_rounds_stay_between_one_and_thirty", function()
    boot({ Enabled = true, Rounds = 500 })
    rounds(40)
    eq(#Core.Trail.get(7), 31)
    boot({ Enabled = true, Rounds = 0 })
    rounds(5)
    eq(#Core.Trail.get(7), 2)
end)
