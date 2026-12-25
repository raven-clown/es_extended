local GUN <const> = 111
local handlers, reports, world, now

local function boot(onHit, godMode, anticheat)
    handlers, reports, now = {}, {}, 100000
    world = { health = 200, armour = 50, player = true, x = 0, silent = 0 }
    local settings = godMode or {}
    settings.OnHit = onHit
    Config = { AntiCheat = anticheat or {} }
    Config.AntiCheat.GodMode = settings
    Config.AntiCheat.Melee = { Enabled = false }
    ESX = { Players = { [1] = {}, [2] = {}, [3] = {}, [7] = {} } }
    Core = {
        IsPlayerAdmin = function(id) return world.admin == id end,
        IsAntiCheatExempt = function(id, check) return world.exempt == check and id == 7 end,
        Report = function(...) reports[#reports + 1] = { ... } return true end,
    }
    joaat = function(name) return #name end
    GetHashKey = joaat
    GetGameTimer = function() return now end
    AddEventHandler = function(name, fn) handlers[name] = fn end
    NetworkGetEntityFromNetworkId = function(id) return id end
    NetworkGetEntityOwner = function() return 7 end
    DoesEntityExist = function() return true end
    IsPedAPlayer = function() return world.player end
    GetEntityHealth = function() return world.health end
    GetPedArmour = function() return world.armour end
    GetPlayerInvincible = function() return world.invincible == true end
    GetPlayerLastMsg = function() return world.silent end
    GetEntityCoords = function() return setmetatable({ x = world.x }, { __sub = function(a, b) return setmetatable({}, { __len = function() return math.abs(a.x - b.x) end }) end }) end
    load_module("raven_core/server/modules/combat.lua")
    handlers = {}
    load_module("raven_core/server/modules/godhits.lua")
end

local function hit(sender, change)
    local data = { damageType = 3, weaponType = GUN, hitGlobalId = 70 }
    for k, v in pairs(change or {}) do data[k] = v end
    handlers.weaponDamageEvent(tostring(sender), data)
    now = now + 600
    return data
end

local function fight(count, change)
    for i = 1, count do hit(i % 2 + 1, change) end
end

test("no_handler_until_it_is_turned_on", function()
    for _, value in ipairs({ false, "x", {}, { Enabled = false } }) do
        boot(value)
        eq(next(handlers), nil)
    end
    boot(true, { Enabled = false })
    eq(next(handlers), nil)
    boot(true, nil, { Enabled = false })
    eq(next(handlers), nil)
end)

test("hits_of_several_players_without_any_change_are_reported", function()
    boot(true)
    fight(9)
    eq(#reports, 0)
    fight(1)
    eq(reports, { { 7, "godmodeHit", "7 hits of 2 players in 5 s, health 200 and armour 50 never changed" } })
    fight(9)
    eq(#reports, 1, "it starts over")
end)

test("the_victim_is_also_found_in_the_list_of_the_event", function()
    boot(true)
    fight(10, { hitGlobalId = 0, hitGlobalIds = { 70 } })
    eq(#reports, 1)
end)

test("one_player_alone_reports_nobody", function()
    for _, shooters in ipairs({ 1, 2 }) do
        boot({ Enabled = true, Shooters = shooters })
        for _ = 1, 60 do hit(1) end
        eq(#reports, 0)
    end
end)

test("a_stray_hit_of_somebody_else_does_not_help_one_player", function()
    boot(true)
    for _ = 1, 30 do hit(1) end
    hit(2)
    eq(#reports, 0)
    world.health = 180
    hit(1)
    eq(#reports, 0)
end)

test("any_change_starts_over", function()
    boot(true)
    for _ = 1, 8 do
        fight(9)
        world.armour = world.armour - 1
    end
    world.armour = 0
    for _ = 1, 8 do
        fight(9)
        world.health = world.health - 10
    end
    eq(#reports, 0)
end)

test("a_burst_or_a_long_pause_is_not_enough", function()
    boot(true)
    for i = 1, 60 do
        hit(i % 2 + 1)
        now = now - 600 + 40
    end
    eq(#reports, 0)
    boot(true)
    for _ = 1, 5 do
        fight(9)
        now = now + 16000
    end
    eq(#reports, 0)
end)

test("some_hits_do_not_count", function()
    boot(true)
    fight(20, { damageType = 1 })
    fight(20, { overrideDefaultDamage = true, weaponDamage = 0 })
    fight(20, { weaponType = #"WEAPON_STUNGUN" })
    fight(20, { weaponType = "x" })
    fight(20, { weaponType = 1.5 })
    fight(20, { hitGlobalId = 0 })
    world.player = false
    fight(20)
    world.player, world.health = true, 0
    fight(20)
    for _ = 1, 20 do hit(7) end
    eq(#reports, 0)
end)

test("canceled_hits_do_not_count_whoever_comes_first", function()
    boot(true)
    fight(20, { canceled = true })
    for i = 1, 20 do hit(i % 2 + 1).canceled = true end
    eq(#reports, 0)
end)

test("who_may_not_be_hurt_is_left_out_and_starts_at_zero_afterwards", function()
    for _, change in ipairs({ { exempt = "godmode" }, { invincible = true }, { x = 1000 }, { silent = 4000 } }) do
        boot({ Enabled = true, Zones = { { coords = { x = 1000 }, radius = 60.0 } } })
        local before = {}
        for k, v in pairs(change) do before[k], world[k] = world[k], v end
        fight(30)
        for k in pairs(change) do world[k] = before[k] end
        fight(9)
        eq(#reports, 0)
        fight(1)
        eq(#reports, 1)
    end
    boot(true)
    world.admin = 7
    fight(30)
    ESX.Players[7].dropping, world.admin = true, nil
    fight(30)
    eq(#reports, 0)
end)

test("the_shipped_config_is_off_for_all_guesses", function()
    vector3 = function() end
    joaat = function() return 1 end
    Config = {}
    local text = __read("raven_core/config/server/anticheat.lua"):gsub("`([^`]+)`", 'joaat("%1")')
    assert(load(text))()
    local shipped = Config.AntiCheat
    eq({ shipped.GodMode.OnHit.Enabled, shipped.Movement.Vehicles.Enabled, shipped.Camera.Enabled }, { false, false, false })
end)
