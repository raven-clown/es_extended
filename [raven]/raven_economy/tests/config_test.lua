function vector3(x, y, z)
    return { x = x, y = y, z = z }
end
function GetConvar(_, default)
    return default
end

Config = nil
load_module("raven_economy/config/config.general.lua")
load_module("raven_economy/config/config.locale.lua")
load_module("raven_economy/config/shops/economy.lua")
load_module("raven_economy/config/shops/fish.lua")
load_module("raven_economy/config/shops/examples.lua")
local Catalog = load_module("raven_economy/shared/catalog.lua")

local catalog, problems = Catalog.build(Config.Shops, { max = Config.MaxTimes, resetAt = Catalog.parseAt(Config.Reset.at) })

test("shipped_config_has_no_problems", function()
    eq(problems, {})
end)

test("examples_start_disabled", function()
    eq(#Config.Shops, 6)
    eq(#catalog.list, 2)
end)

test("examples_build_when_enabled", function()
    local list = {}
    for i, s in ipairs(Config.Shops) do
        local copy = {}
        for k, v in pairs(s) do
            copy[k] = v
        end
        copy.enabled = nil
        list[i] = copy
    end
    local all, p = Catalog.build(list, { max = 100 })
    eq(p, {})
    eq(#all.list, 6)
    local missions = all.byId.daily_harbor
    eq(missions.rotation.pick, 2)
    eq(missions.byId.deliver_vip.kind, "mission")
    eq(all.byId.buyer_fence.byId.fence_phone.get[1].name, "black_money")
    eq(all.byId.buyer_fence.byId.fence_phone.reset, "weekly")
    eq(all.byId.swap_workshop.byId.make_parts.max, 10)
end)

test("seafood_set_pays_the_old_400_percent_bonus", function()
    local set = catalog.byId.buyer_seafood.byId.set_seafood
    local single = 0
    for _, o in ipairs(catalog.byId.buyer_seafood.offers) do
        if o.kind == "sell" and #o.give == 1 then
            single = single + o.get[1].count
        end
    end
    eq(#set.give, 5)
    eq(set.get[1].count, single + single * 4)
end)

test("fish_prices_match_the_old_resource", function()
    local o = catalog.byId.buyer_fish.byId
    eq(o["sell:sea_mackerel:>:money"].get[1].count, 200)
    eq(o["sell:sea_sardine:>:money"].get[1].count, 50)
    eq(o["sell:sea_bass:>:money"].get[1].count, 240)
    eq(o["sell:mat_wood:>:money"].get[1].count, 3000)
end)

test("every_ui_string_used_by_refusals_exists", function()
    for _, key in ipairs({ "failed", "slow", "busy", "far", "closed", "missing", "full", "done", "limit", "sold_out", "stock", "unavailable", "job", "grade", "rank", "item", "level", "dead", "inventory_locked", "no_gang", "gang_right", "tickets_full" }) do
        eq(type(Config.Locale[key]), "string", key)
    end
end)
