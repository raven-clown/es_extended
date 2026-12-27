local world = {}

local function reset()
    world = {
        peds = { [1] = 101, [2] = 102 },
        coords = { [101] = { x = 0, y = 0, z = 0 }, [102] = { x = 2, y = 0, z = 0 }, [500] = { x = 3, y = 0, z = 0 } },
        dead = { [2] = true },
        bucket = { [1] = 0, [2] = 0 },
        entities = { [55] = 500 },
        driver = {},
        inVehicle = {},
        jobOk = true,
        sent = {},
    }
end
reset()

Config = {
    Slack = 1.5,
    Drift = 2.5,
    Hooks = {
        IsDead = function(id) return world.dead[id] == true end,
        Revive = function(id) world.sent[#world.sent + 1] = { "revive", id } end,
        InArea = function(_, name) return name == "council" end,
    },
}

function GetPlayerPed(id) return world.peds[id] or 0 end
function GetEntityCoords(e) return world.coords[e] end
function GetPlayerRoutingBucket(id) return world.bucket[id] or 0 end
function GetEntityRoutingBucket() return 0 end
function GetVehiclePedIsIn(ped) return world.inVehicle[ped] or 0 end
function GetPlayerName(id) return world.peds[id] and "p" .. id or nil end
function GetPlayers() return { "1", "2" } end
function NetworkGetEntityFromNetworkId(id) return world.entities[id] or 0 end
function DoesEntityExist(e) return world.coords[e] ~= nil end
function GetEntityType() return 2 end
function GetPedInVehicleSeat(e) return world.driver[e] or 0 end
function NetworkGetEntityOwner() return 2 end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function SetPedArmour(ped, v) world.sent[#world.sent + 1] = { "armour", ped, v } end
function Config.FrameworkAllowed() return world.jobOk end

load_module("raven_useitems/server/session.lua")
local Effects = load_module("raven_useitems/server/effects.lua")

local function player(count, weapon)
    local p = { added = {}, removed = 0 }
    p.count = function() return count end
    p.canCarry = function(_, n) return n <= 20 end
    p.ammo = function() return weapon and weapon.ammo end
    p.addAmmo = function(_, n) p.added[#p.added + 1] = n return true end
    p.addItem = function(name, n)
        if p.refuse == name then
            return false, "limit"
        end
        p.added[#p.added + 1] = { name, n }
        return true
    end
    p.removeItem = function(name, n)
        p.removed = p.removed + 1
        for i = #p.added, 1, -1 do
            local a = p.added[i]
            if type(a) == "table" and a[1] == name and a[2] == n then
                table.remove(p.added, i)
                break
            end
        end
        return true
    end
    return p
end

test("no_item_is_refused_first", function()
    reset()
    eq(Effects.check(player(0), 1, "x", { effect = { type = "heal" } }), "no_item")
end)

test("dead_user_is_refused", function()
    reset()
    world.dead[1] = true
    eq(Effects.check(player(1), 1, "x", { effect = { type = "heal" } }), "dead")
end)

test("on_foot_items_refuse_inside_a_vehicle", function()
    reset()
    world.inVehicle[101] = 9
    eq(Effects.check(player(1), 1, "x", { onFoot = true, effect = { type = "heal" } }), "in_vehicle")
end)

test("job_requirement_is_checked_on_the_server", function()
    reset()
    world.jobOk = false
    eq(Effects.check(player(1), 1, "x", { require = { jobs = { police = true } }, effect = { type = "heal" } }), "job")
end)

test("area_is_checked", function()
    reset()
    eq(Effects.check(player(1), 1, "x", { area = "beach", effect = { type = "heal" } }), "area")
    eq(Effects.check(player(1), 1, "x", { area = "council", effect = { type = "heal" } }), nil)
end)

test("unknown_effect_fails", function()
    reset()
    eq(Effects.check(player(1), 1, "x", { effect = { type = "teleport" } }), "failed")
end)

test("vehicle_target_must_exist_be_close_and_free", function()
    reset()
    local def = { target = "vehicle", distance = 4.0, driverFree = true, effect = { type = "repair" } }
    eq(Effects.check(player(1), 1, "i_repair", def, 99), "no_target")
    eq(Effects.check(player(1), 1, "i_repair", def, -55), "no_target")
    eq(Effects.check(player(1), 1, "i_repair", def, { 55 }), "no_target")
    world.coords[500] = { x = 6, y = 0, z = 0 }
    eq(Effects.check(player(1), 1, "i_repair", def, 55), "too_far")
    world.coords[500] = { x = 3, y = 0, z = 0 }
    world.driver[500] = 777
    eq(Effects.check(player(1), 1, "i_repair", def, 55), "driver")
    world.driver[500] = nil
    local why, ctx = Effects.check(player(1), 1, "i_repair", def, 55)
    eq(why, nil)
    eq(ctx.entity, 500)
    eq(Effects.apply(ctx), true)
    eq(world.sent[1], { "raven_useitems:repair", 2, 55 })
end)

test("player_target_must_be_another_dead_player_nearby", function()
    reset()
    local def = { target = "dead_player", distance = 3.0, effect = { type = "revive" } }
    eq(Effects.check(player(1), 1, "x", def, 1), "no_target")
    eq(Effects.check(player(1), 1, "x", def, 8), "no_target")
    world.dead[2] = false
    eq(Effects.check(player(1), 1, "x", def, 2), "no_target")
    world.dead[2] = true
    local why, ctx = Effects.check(player(1), 1, "x", def, 2)
    eq(why, nil)
    eq(Effects.apply(ctx), true)
    eq(world.sent[1], { "revive", 2 })
end)

test("a_revive_that_did_not_work_is_a_failed_use", function()
    reset()
    local answers = {}
    local before = Config.Hooks.Revive
    Config.Hooks.Revive = function(id)
        if answers[id] == "error" then
            error("boom")
        end
        return answers[id]
    end
    local one = { target = "dead_player", distance = 3.0, effect = { type = "revive" } }
    for _, answer in ipairs({ { nil, true }, { true, true }, { false, false }, { "error", false } }) do
        answers[2] = answer[1]
        local _, ctx = Effects.check(player(1), 1, "x", one, 2)
        eq(Effects.apply(ctx), answer[2])
    end
    world.peds[3] = 103
    world.coords[103] = { x = 1, y = 0, z = 0 }
    world.dead[3] = true
    local all = { effect = { type = "revive_near", radius = 10.0 } }
    answers = { [2] = false, [3] = true }
    local _, ctx = Effects.check(player(1), 1, "x", all, { 2, 3 })
    eq({ Effects.apply(ctx), ctx.revive }, { true, { 3 } })
    answers = { [2] = false, [3] = false }
    _, ctx = Effects.check(player(1), 1, "x", all, { 2, 3 })
    eq(Effects.apply(ctx), false)
    Config.Hooks.Revive = before
end)

test("a_reskin_that_did_not_open_is_a_failed_use", function()
    reset()
    local answer
    Config.Hooks.Reskin = function(id)
        if answer == "error" then
            error("boom")
        end
        world.sent[#world.sent + 1] = { "reskin", id }
        return answer
    end
    for _, case in ipairs({ { nil, true }, { true, true }, { false, false }, { "error", false } }) do
        answer = case[1]
        local _, ctx = Effects.check(player(1), 1, "card_reskin", { effect = { type = "reskin" } })
        eq(Effects.apply(ctx), case[2])
    end
    eq(world.sent[1], { "reskin", 1 })
    --@ A config from before has no such hook, the console has to say so
    Config.Hooks.Reskin = nil
    local told, before = 0, Console
    Console = { error = function() told = told + 1 end }
    local _, ctx = Effects.check(player(1), 1, "card_reskin", { effect = { type = "reskin" } })
    eq({ Effects.apply(ctx), told }, { false, 1 })
    Console = before
end)

test("every_item_of_the_config_has_an_effect_that_exists", function()
    local before = Config
    Config = { Agency = {}, ClientEffects = {}, Locale = {} }
    load_module("raven_useitems/config/config.items.lua")
    load_module("raven_useitems/config/functions/config.functions.client.lua")
    local items, client = Config.Items, Config.ClientEffects
    Config = before
    for name, def in pairs(items) do
        assert(Effects.kinds[def.effect.type], name .. " has no effect")
        assert(def.effect.type ~= "client" or client[def.effect.name], name .. " has no effect on the client")
    end
    eq(items.card_reskin.effect.type, "reskin")
end)

test("moving_away_during_a_blocking_use_is_refused", function()
    reset()
    local def = { block = { move = true }, effect = { type = "heal" } }
    eq(Effects.check(player(1), 1, "x", def, nil, { x = 0, y = 2, z = 0 }), nil)
    eq(Effects.check(player(1), 1, "x", def, nil, { x = 0, y = 3, z = 0 }), "moved")
end)

test("ammo_checks_weapon_and_cap", function()
    reset()
    local def = { effect = { type = "ammo", weapon = "WEAPON_REVOLVER_RT", amount = 6, max = 48 } }
    eq(Effects.check(player(1, nil), 1, "x", def), "no_weapon")
    eq(Effects.check(player(1, { ammo = 48 }), 1, "x", def), "full")
    local p = player(1, { ammo = 45 })
    local _, ctx = Effects.check(p, 1, "x", def)
    eq(Effects.apply(ctx), true)
    eq(p.added, { 3 })
end)

test("give_checks_carry_weight", function()
    reset()
    eq(Effects.check(player(1), 1, "box", { effect = { type = "give", items = { i_aed = 50 } } }), "cant_carry")
    local p = player(1)
    local _, ctx = Effects.check(p, 1, "box", { effect = { type = "give", items = { i_aed = 20 } } })
    Effects.apply(ctx)
    eq(p.added, { { "i_aed", 20 } })
end)

test("give_takes_back_what_it_gave_when_the_core_refuses_one_item", function()
    reset()
    local p = player(1)
    p.refuse = "i_b"
    local _, ctx = Effects.check(p, 1, "box", { effect = { type = "give", items = { i_a = 2, i_b = 3, i_c = 1 } } })
    eq(Effects.apply(ctx), false)
    eq(ctx.why, "cant_carry")
    eq(p.added, {})
end)

test("revive_near_needs_someone_down", function()
    reset()
    local def = { effect = { type = "revive_near", radius = 10.0 } }
    local _, ctx = Effects.check(player(1), 1, "x", def, { 2 })
    eq(ctx.revive, { 2 })
    world.dead[2] = false
    eq(Effects.check(player(1), 1, "x", def, { 2 }), "no_target")
end)

test("revive_near_checks_only_the_named_players_and_never_scans_everyone", function()
    reset()
    local scanned = false
    GetPlayers = function()
        scanned = true
        return { "1", "2", "3" }
    end
    world.peds[3] = 103
    world.coords[103] = { x = 50, y = 0, z = 0 }
    world.dead[3] = true
    local def = { effect = { type = "revive_near", radius = 10.0 } }
    eq(Effects.check(player(1), 1, "x", def, nil), "no_target")
    eq(Effects.check(player(1), 1, "x", def, { 1, 3, 99, "x" }), "no_target")
    local _, ctx = Effects.check(player(1), 1, "x", def, { 3, 2, 2 })
    eq(ctx.revive, { 2 })
    eq(scanned, false)
end)

test("ammo_without_a_max_uses_the_core_cap", function()
    reset()
    Config.MaxAmmo = 250
    local def = { effect = { type = "ammo", weapon = "WEAPON_PUMPSHOTGUN", amount = 100 } }
    eq(Effects.check(player(1, { ammo = 250 }), 1, "x", def), "full")
    local p = player(1, { ammo = 200 })
    local _, ctx = Effects.check(p, 1, "x", def)
    Effects.apply(ctx)
    eq(p.added, { 50 })
    Config.MaxAmmo = nil
end)

test("armour_is_set_on_the_server_and_clamped", function()
    reset()
    local _, ctx = Effects.check(player(1), 1, "x", { effect = { type = "armour", amount = 250 } })
    Effects.apply(ctx)
    eq(world.sent[1], { "armour", 101, 100 })
end)
