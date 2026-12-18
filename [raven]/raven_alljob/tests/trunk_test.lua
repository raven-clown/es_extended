Config = { Trunk = { enabled = true, radius = 40.0, candidates = 4 }, Slack = 1.5, Hooks = {}, VehicleRules = {} }
local Logic = load_module("raven_alljob/shared/logic.lua")
json = { decode = function() return {} end, encode = function() return "{}" end }
GetResourceKvpString = function() return nil end
CreateThread = function() end

local catalog = {
    work_stone = { label = "Stone", weight = 1, limit = 40 },
    coin_exp = { label = "Coin", weight = 0, limit = -1 },
}
AllJobItems = { info = function(name) return catalog[name] end }
GetGameTimer = function() return 0 end
GetResourceState = function() return "started" end

local stored, trunkRoom
exports = {
    raven_trunk = {
        store = function(_, src, name, count)
            local put = math.min(count, trunkRoom)
            trunkRoom = trunkRoom - put
            stored[#stored + 1] = { src, name, put }
            return put, 0
        end,
    },
}

local Trunk = load_module("raven_alljob/server/trunk.lua")

local function player(weight, maxWeight, owned)
    local p = { inv = {}, w = weight }
    for k, v in pairs(owned or {}) do
        p.inv[k] = v
    end
    p.getWeight = function() return p.w end
    p.getMaxWeight = function() return maxWeight end
    p.getInventoryItem = function(name) return { name = name, count = p.inv[name] or 0 } end
    p.addInventoryItem = function(name, n, _, force)
        local limit = catalog[name].limit
        if p.refuse or (not force and limit >= 0 and (p.inv[name] or 0) + n > limit) then
            return false, "limit"
        end
        p.inv[name] = (p.inv[name] or 0) + n
        p.w = p.w + (catalog[name].weight or 0) * n
        return true
    end
    return p
end

local perks = Logic.perks(nil, 1)

test("items_go_to_the_trunk_when_it_has_room", function()
    stored, trunkRoom = {}, 50
    local xp = player(0, 24)
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 2 } }, { used = 0, capacity = 50, mode = "count" }, perks)
    local given = Trunk.apply(7, xp, plans)
    eq(given.work_stone, { trunk = 2, player = 0, lost = 0 })
    eq(stored, { { 7, "work_stone", 2 } })
    eq(xp.inv.work_stone, nil)
end)

test("a_full_trunk_falls_back_to_the_player_inventory", function()
    stored, trunkRoom = {}, 0
    local xp = player(0, 24)
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 3 } }, { used = 50, capacity = 50, mode = "count" }, perks)
    local given = Trunk.apply(7, xp, plans)
    eq(given.work_stone, { trunk = 0, player = 3, lost = 0 })
    eq(stored, {})
    eq(xp.inv.work_stone, 3)
end)

test("a_nearly_full_trunk_splits_with_the_player", function()
    stored, trunkRoom = {}, 1
    local xp = player(0, 24)
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 3 } }, { used = 49, capacity = 50, mode = "count" }, perks)
    local given = Trunk.apply(7, xp, plans)
    eq(given.work_stone, { trunk = 1, player = 2, lost = 0 })
    eq(xp.inv.work_stone, 2)
end)

test("without_a_trunk_everything_goes_to_the_player", function()
    stored, trunkRoom = {}, 99
    local xp = player(0, 24)
    local given = Trunk.apply(7, xp, Trunk.plan(xp, { { item = "work_stone", count = 2 }, { item = "coin_exp", count = 1 } }, nil, perks))
    eq(given.work_stone, { trunk = 0, player = 2, lost = 0 })
    eq(given.coin_exp, { trunk = 0, player = 1, lost = 0 })
    eq(stored, {})
end)

test("trunk_and_inventory_full_gives_nothing_for_the_main_item", function()
    stored, trunkRoom = {}, 0
    local xp = player(24, 24)
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 2 } }, { used = 50, capacity = 50, mode = "count" }, perks)
    eq(plans[1].trunk + plans[1].player, 0)
    eq(plans[1].lost, 2)
end)

test("the_limit_perk_lets_the_player_carry_more", function()
    stored, trunkRoom = {}, 0
    local xp = player(0, 100, { work_stone = 40 })
    eq(Trunk.plan(xp, { { item = "work_stone", count = 3 } }, nil, perks)[1].player, 0)
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 3 } }, nil, Logic.perks({ { level = 1, limit = 5 } }, 1))
    eq(plans[1].player, 3)
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 3, lost = 0 })
    eq(xp.inv.work_stone, 43)
end)

test("without_a_limit_perk_the_core_limit_holds", function()
    stored, trunkRoom = {}, 0
    local xp = player(0, 100, { work_stone = 39 })
    local plans = { { item = "work_stone", trunk = 0, player = 3, lost = 0 } }
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 1, lost = 2 })
    eq(xp.inv.work_stone, 40)
end)

test("a_refused_add_counts_as_lost_not_given", function()
    stored, trunkRoom = {}, 0
    local xp = player(0, 100)
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 2 } }, nil, perks)
    xp.refuse = true
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 0, lost = 2 })
    eq(xp.inv.work_stone, nil)
end)

test("a_broken_trunk_gives_to_the_player_only_what_the_core_accepts", function()
    stored, trunkRoom = {}, 99
    local store = exports.raven_trunk.store
    exports.raven_trunk.store = function() error("down") end
    local xp = player(0, 100, { work_stone = 38 })
    local plans = { { item = "work_stone", trunk = 4, player = 0, lost = 0 } }
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 2, lost = 2 })
    eq(xp.inv.work_stone, 40)
    exports.raven_trunk.store = store
end)

test("a_broken_trunk_fallback_stops_at_the_weight_the_player_has_left", function()
    stored, trunkRoom = {}, 99
    local store = exports.raven_trunk.store
    exports.raven_trunk.store = function() error("down") end
    local xp = player(97, 100)
    local plans = { { item = "work_stone", trunk = 5, player = 0, lost = 0 } }
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 3, lost = 2 })
    eq(xp.inv.work_stone, 3)
    exports.raven_trunk.store = store
end)

test("a_broken_trunk_fallback_keeps_the_limit_perk", function()
    stored, trunkRoom = {}, 99
    local store = exports.raven_trunk.store
    exports.raven_trunk.store = function() error("down") end
    local xp = player(0, 100, { work_stone = 40 })
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 5 } }, { used = 0, capacity = 50, mode = "count" }, Logic.perks({ { level = 1, limit = 3 } }, 1))
    eq(plans[1].trunk, 5)
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 3, lost = 2 })
    eq(xp.inv.work_stone, 43)
    exports.raven_trunk.store = store
end)

test("a_fallback_before_a_forced_bonus_never_passes_the_limit_plus_the_perk", function()
    stored, trunkRoom = {}, 99
    local store = exports.raven_trunk.store
    exports.raven_trunk.store = function() error("down") end
    local xp = player(0, 100, { work_stone = 30 })
    local list = { { item = "work_stone", count = 15 }, { item = "work_stone", count = 15 } }
    local plans = Trunk.plan(xp, list, { used = 0, capacity = 15, mode = "count" }, Logic.perks({ { level = 1, limit = 5 } }, 1))
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 15, lost = 15 })
    eq(xp.inv.work_stone, 45)
    exports.raven_trunk.store = store
end)

test("a_player_share_is_fitted_to_the_live_inventory", function()
    stored, trunkRoom = {}, 0
    local xp = player(0, 100, { work_stone = 30 })
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 8 } }, nil, perks)
    eq(plans[1].player, 8)
    xp.inv.work_stone = 35
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 5, lost = 3 })
    eq(xp.inv.work_stone, 40)
end)

test("a_bonus_of_the_main_item_never_plans_past_the_limit", function()
    stored, trunkRoom = {}, 0
    local xp = player(0, 100, { work_stone = 38 })
    local list = { { item = "work_stone", count = 3 }, { item = "work_stone", count = 3 } }
    local plans = Trunk.plan(xp, list, nil, perks)
    eq(plans[1].player, 2)
    eq(plans[2].player, 0)
    eq(plans[2].lost, 3)
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 2, lost = 4 })
    eq(xp.inv.work_stone, 40)
end)

test("a_bonus_of_the_main_item_stops_at_the_limit_plus_the_perk", function()
    stored, trunkRoom = {}, 0
    local xp = player(0, 100, { work_stone = 38 })
    local list = { { item = "work_stone", count = 3 }, { item = "work_stone", count = 3 } }
    local plans = Trunk.plan(xp, list, nil, Logic.perks({ { level = 1, limit = 2 } }, 1))
    eq(plans[1].player, 3)
    eq(plans[2].player, 1)
    eq(plans[2].lost, 2)
    eq(Trunk.apply(7, xp, plans).work_stone, { trunk = 0, player = 4, lost = 2 })
    eq(xp.inv.work_stone, 42)
end)

test("weight_counts_across_items_of_one_gather", function()
    stored, trunkRoom = {}, 0
    local xp = player(20, 24)
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 3 }, { item = "work_stone", count = 3 } }, nil, perks)
    eq(plans[1].player, 3)
    eq(plans[2].player, 1)
end)

test("trunk_room_by_weight_is_tracked_across_items", function()
    stored, trunkRoom = {}, 99
    local xp = player(0, 0)
    local plans = Trunk.plan(xp, { { item = "work_stone", count = 3 }, { item = "work_stone", count = 3 } }, { used = 45, capacity = 50, mode = "weight" }, perks)
    eq(plans[1].trunk, 3)
    eq(plans[2].trunk, 2)
    eq(plans[2].lost, 1)
end)

test("the_trunk_condition_is_off_when_raven_trunk_is_stopped", function()
    GetResourceState = function() return "stopped" end
    eq(Trunk.available({ id = "mine" }), false)
    GetResourceState = function() return "started" end
    eq(Trunk.available({ id = "mine" }), true)
    eq(Trunk.available({ id = "cocaine", trunk = false }), false)
    Config.Trunk.enabled = false
    eq(Trunk.available({ id = "mine" }), false)
    Config.Trunk.enabled = true
end)

local kvp = {}
SetResourceKvp = function(k, v) kvp[k] = v end
DeleteResourceKvp = function(k) kvp[k] = nil end
local garage = {
    BOAT1 = { garage = "pier", stored = true, kind = "boat", model = 11 },
    BOAT2 = { garage = "pier", stored = false, kind = "boat", model = 11 },
    CAR1 = { garage = "legion", stored = true, kind = "car", model = 22 },
}
Config.Hooks.OwnerOf = function(plate) return garage[plate] and "char1:me" or nil end
Config.Hooks.GarageOf = function(plate) return garage[plate] end
Config.VehicleRules.boat = function(v) return v.type == "boat" end
local me = { identifier = "char1:me" }

test("garage_mode_needs_a_picked_vehicle_still_in_the_garage", function()
    local job = { id = "fish_g", trunk = { mode = "garage" } }
    eq(select(2, Trunk.stored(me, job, {})), "pick")
    Trunk.setPick(me.identifier, job.id, "BOAT1")
    local v = Trunk.stored(me, job, {})
    eq(v.where, "garage")
    eq(v.type, "boat")
    eq(v.garage, "pier")
    Trunk.setPick(me.identifier, job.id, "BOAT2")
    eq(select(2, Trunk.stored(me, job, {})), "out")
    Trunk.setPick(me.identifier, job.id, "NOPE")
    eq(select(2, Trunk.stored(me, job, {})), "pick")
end)

test("garage_vehicle_must_pass_the_rules", function()
    local job = { id = "fish_r", trunk = { mode = "garage", rules = { boat = true } } }
    Trunk.setPick(me.identifier, job.id, "CAR1")
    eq(select(2, Trunk.stored(me, job, {})), "boat")
    local cars = Trunk.garageCars(job, {
        { plate = "BOAT1", stored = true, kind = "boat", model = 11, garage = "pier" },
        { plate = "BOAT2", stored = false, kind = "boat", model = 11, garage = "pier" },
        { plate = "CAR1", stored = true, kind = "car", model = 22, garage = "legion" },
    }, {})
    eq(#cars, 1)
    eq(cars[1].plate, "BOAT1")
end)

test("current_falls_back_from_nearby_to_garage", function()
    local both = { id = "fish_b", trunk = { mode = "both" } }
    eq(select(2, Trunk.current(1, me, both, {}, {})), "park_or_pick")
    Trunk.setPick(me.identifier, both.id, "BOAT1")
    eq(Trunk.current(1, me, both, {}, {}).plate, "BOAT1")
    local nearbyOnly = { id = "fish_n", trunk = { mode = "nearby" } }
    Trunk.setPick(me.identifier, nearbyOnly.id, "BOAT1")
    eq(Trunk.current(1, me, nearbyOnly, { vehicleWhy = "boat" }, {}), nil)
    eq(select(2, Trunk.current(1, me, nearbyOnly, { vehicleWhy = "boat" }, {})), "boat")
end)

test("picks_are_saved_and_cleared", function()
    Trunk.setPick("char9:x", "mine", "AAA1")
    eq(kvp["pick:char9:x"] ~= nil, true)
    Trunk.setPick("char9:x", "mine", nil)
    eq(kvp["pick:char9:x"], nil)
end)
