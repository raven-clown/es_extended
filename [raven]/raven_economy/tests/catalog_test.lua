function vector3(x, y, z)
    return { x = x, y = y, z = z }
end

local Catalog = load_module("raven_economy/shared/catalog.lua")

local function shop(offers, extra)
    local s = { id = "s", points = { { coords = { x = 0, y = 0, z = 0 } } }, offers = offers }
    for k, v in pairs(extra or {}) do
        s[k] = v
    end
    return s
end

test("sell_and_buy_shorthand_use_the_shop_account", function()
    local c, problems = Catalog.build({ shop({ { sell = "fish", price = 25 }, { buy = "bread", price = 10, count = 5 } }, { account = "black_money" }) })
    eq(problems, {})
    local sell, buy = c.list[1].offers[1], c.list[1].offers[2]
    eq(sell.kind, "sell")
    eq(sell.give, { { t = "item", name = "fish", count = 1 } })
    eq(sell.get, { { t = "account", name = "black_money", count = 25 } })
    eq(buy.kind, "buy")
    eq(buy.give, { { t = "account", name = "black_money", count = 10 } })
    eq(buy.get, { { t = "item", name = "bread", count = 5 } })
end)

test("offer_account_overrides_the_shop", function()
    local c = Catalog.build({ shop({ { sell = "fish", price = 25, account = "bank" } }) })
    eq(c.list[1].offers[1].get[1].name, "bank")
end)

test("give_and_get_lists_make_exchanges", function()
    local c = Catalog.build({ shop({ {
        id = "x",
        give = { { item = "a", count = 3 }, { item = "b", count = 2 }, { account = "money", count = 50 } },
        get = { { item = "c" } },
    } }) })
    local o = c.list[1].offers[1]
    eq(o.kind, "trade")
    eq(o.get, { { t = "item", name = "c", count = 1 } })
    eq(c.list[1].byId.x, o)
end)

test("missions_default_to_once_per_reset", function()
    local c = Catalog.build({ shop({ { id = "m", mission = true, give = { { item = "a", count = 5 } }, get = { { account = "money", count = 100 } } } }) })
    local o = c.list[1].offers[1]
    eq({ o.kind, o.trade, o.limit, o.max, o.reset }, { "mission", "sell", 1, 1, "daily" })
end)

test("max_never_exceeds_the_limit", function()
    local c = Catalog.build({ shop({ { id = "a", sell = "x", price = 1, limit = 5, max = 50 } }) }, { max = 100 })
    eq(c.list[1].offers[1].max, 5)
    local d = Catalog.build({ shop({ { sell = "x", price = 1 } }) }, { max = 30 })
    eq(d.list[1].offers[1].max, 30)
end)

test("bad_offers_are_skipped_and_listed", function()
    local c, problems = Catalog.build({ shop({
        { sell = "fish", price = 0 },
        { sell = "fish", price = 2.5 },
        { buy = "", price = 4 },
        { give = { { item = "a", count = -1 } }, get = { { account = "money" } } },
        { give = { { item = "a", account = "money" } }, get = { { account = "money" } } },
        { give = {}, get = { { account = "money" } } },
        "nope",
        { sell = "ok", price = 1 },
    }) })
    eq(#c.list[1].offers, 1)
    eq(#problems, 7)
end)

test("same_id_twice_keeps_the_first", function()
    local c, problems = Catalog.build({ shop({ { sell = "fish", price = 1 }, { sell = "fish", price = 2 } }) })
    eq(#c.list[1].offers, 1)
    eq(c.list[1].offers[1].get[1].count, 1)
    eq(#problems, 1)
end)

test("default_id_is_stable_for_the_same_content", function()
    local a = Catalog.build({ shop({ { sell = "fish", price = 1 } }) })
    local b = Catalog.build({ shop({ { buy = "x", price = 9 }, { sell = "fish", price = 5 } }) })
    eq(a.list[1].offers[1].id, "sell:fish:>:money")
    eq(b.list[1].byId["sell:fish:>:money"].get[1].count, 5)
end)

test("reset_settings_are_checked", function()
    local c, problems = Catalog.build({ shop({
        { id = "a", sell = "x", price = 1, reset = "hourly" },
        { id = "b", sell = "y", price = 1, resetAt = "25:00" },
        { id = "c", sell = "z", price = 1, reset = "weekly", resetAt = "06:30" },
    }) }, { resetAt = 0 })
    eq(#problems, 2)
    local o = c.list[1].byId
    eq(o.a.reset, "daily")
    eq(o.b.resetAt, 0)
    eq({ o.c.reset, o.c.resetAt }, { "weekly", 390 })
end)

test("parse_at_reads_hours_and_minutes", function()
    eq(Catalog.parseAt("00:00"), 0)
    eq(Catalog.parseAt("6:05"), 365)
    eq(Catalog.parseAt("23:59"), 1439)
    eq(Catalog.parseAt("24:00"), nil)
    eq(Catalog.parseAt("12:60"), nil)
    eq(Catalog.parseAt("noon"), nil)
end)

test("shops_need_an_id_points_and_a_unique_id", function()
    local c, problems = Catalog.build({
        { points = { {} } },
        { id = "a", offers = {} },
        shop({}),
        shop({}),
        { id = "off", enabled = false },
    })
    eq(#c.list, 1)
    eq(#problems, 3)
    eq(c.byId.off, nil)
    local _, more = Catalog.build({ { id = "b", points = { {} } } })
    eq(more, { "shop b point 1: needs coords", "shop b: no point has coords, skipped" })
end)

test("points_without_coords_are_dropped", function()
    local c, problems = Catalog.build({
        { id = "a", points = { vector3(1, 2, 3), { coords = vector3(4, 5, 6), radius = 3.0 }, { radius = 2.0 } } },
        { id = "b", points = { vector3(1, 2, 3) } },
    })
    eq(#c.list, 1)
    eq(c.byId.b, nil)
    eq(c.list[1].points, { { coords = vector3(4, 5, 6), radius = 3.0 } })
    eq(problems, {
        "shop a point 1: needs coords",
        "shop a point 3: needs coords",
        "shop b point 1: needs coords",
        "shop b: no point has coords, skipped",
    })
end)

test("vector4_and_xyz_coords_become_vector3", function()
    local realType = type
    local tagged = {}
    type = function(v)
        return tagged[v] or realType(v)
    end
    local function vector4(x, y, z, w)
        local v = { x = x, y = y, z = z, w = w }
        tagged[v] = "vector4"
        return v
    end
    local ok, err = pcall(function()
        local c, problems = Catalog.build({
            { id = "a", points = { { coords = vector4(1, 2, 3, 90.0) }, { coords = vector4(4, 5, 6, 10.0), heading = 45.0 }, { coords = { x = 7, y = 8, z = 9, w = 1 } } } },
        })
        eq(problems, {})
        eq(c.list[1].points, {
            { coords = vector3(1, 2, 3), heading = 90.0 },
            { coords = vector3(4, 5, 6), heading = 45.0 },
            { coords = vector3(7, 8, 9), heading = 1 },
        })
        local _, bad = Catalog.build({ { id = "b", points = { { coords = 5 }, { coords = { x = 1, y = 2 } }, { coords = "x" } } } })
        eq(#bad, 4)
    end)
    type = realType
    if not ok then
        error(err, 0)
    end
end)

test("guide_lists_plain_prices_and_counts_the_rest", function()
    local c = Catalog.build({ shop({
        { sell = "fish", price = 25 },
        { id = "pack", buy = "water", price = 45, count = 5, label = "Water x5" },
        { id = "set", give = { { item = "a" }, { item = "b" } }, get = { { account = "money", count = 625 } } },
        { id = "rot", sell = "gem", price = 9, rotate = true },
        { id = "vip", sell = "card", price = 9, require = { items = { vip = 1 } } },
        { id = "m", mission = true, sell = "box", price = 50 },
        { id = "x", give = { { item = "a" } }, get = { { item = "b" } } },
        { id = "secret", sell = "gold", price = 9, require = { jobs = { police = 0 } }, hideLocked = true },
        { id = "lvl", sell = "ore", price = 9, level = 5, hideLocked = true },
    }) })
    local prices, more = Catalog.guide(c.list[1].offers)
    eq(prices, {
        { id = "sell:fish:>:money", trade = "sell", item = "fish", count = 1, account = "money", price = 25 },
        { id = "pack", trade = "buy", item = "water", count = 5, account = "money", price = 45, label = "Water x5" },
    })
    eq(more, 5)
end)

test("rotation_settings_are_read", function()
    local c = Catalog.build({ shop({}, { rotation = { pick = 2, reset = "weekly", resetAt = "06:00" } }) }, { resetAt = 0 })
    eq(c.list[1].rotation, { pick = 2, reset = "weekly", resetAt = 360 })
end)

test("names_lists_every_item_and_account", function()
    local c = Catalog.build({ shop({ { sell = "fish", price = 1 }, { give = { { item = "a" } }, get = { { item = "b" }, { account = "black_money", count = 3 } } } }) })
    local items, accounts = Catalog.names(c.list[1].offers)
    eq(items, { fish = true, a = true, b = true })
    eq(accounts, { money = true, black_money = true })
end)

test("to_count_takes_whole_numbers_in_range", function()
    eq(Catalog.toCount(3), 3)
    eq(Catalog.toCount("7"), 7)
    eq(Catalog.toCount(0), nil)
    eq(Catalog.toCount(1.5), nil)
    eq(Catalog.toCount(0 / 0), nil)
    eq(Catalog.toCount(2000000000), nil)
    eq(math.type(Catalog.toCount(4.0)), "integer")
end)

local ON <const> = { tickets = true }

test("an_exchange_can_give_tickets_next_to_items_and_accounts", function()
    local c, problems = Catalog.build({ shop({ {
        give = { { item = "scrap", count = 50 } },
        get = { { tickets = 3 }, { item = "water" }, { account = "money", count = 10 }, { tickets = 2 } },
    }, { sell = "fish", price = 1 } }) }, ON)
    eq(problems, {})
    local o = c.list[1].offers[1]
    eq({ o.kind, o.trade, o.tickets, o.id }, { "trade", "trade", 5, "trade:scrap:>:tickets:water:money" })
    eq({ #o.get, o.get[1] }, { 3, { t = "tickets", name = "tickets", count = 5 } })
    eq(c.list[1].offers[2].tickets, nil)
    eq(c.tickets, 1)
    eq({ c.list[1].tickets, Catalog.build({ shop({ { sell = "fish", price = 1 } }) }, ON).list[1].tickets }, { true, nil })
end)

test("wrong_tickets_are_told_and_give_nothing", function()
    local give = { { item = "scrap" } }
    local c, problems = Catalog.build({ shop({
        { give = give, get = { { tickets = 0 } } },
        { give = give, get = { { tickets = -3 } } },
        { give = give, get = { { tickets = 1.5 } } },
        { give = give, get = { { tickets = true } } },
        { give = give, get = { { tickets = 3, count = 2 } } },
        { give = give, get = { { tickets = 3, item = "water" } } },
        { give = { { tickets = 3 } }, get = give },
        { give = give, get = { { item = "water" } }, tickets = 3 },
        { sell = "scrap", price = 5, tickets = 3 },
    }) }, ON)
    eq(#c.list[1].offers, 0)
    eq(#problems, 9)
    for _, line in ipairs(problems) do
        eq(line:find("tickets", 1, true) ~= nil, true, line)
    end
end)

test("ticket_offers_are_left_out_when_they_are_off", function()
    local offers = { { id = "t", give = { { item = "scrap" } }, get = { { tickets = 3 } } }, { sell = "fish", price = 1 } }
    for _, defaults in ipairs({ { tickets = false }, {} }) do
        local c, problems = Catalog.build({ shop(offers) }, defaults)
        eq(problems, {})
        eq({ #c.list[1].offers, c.list[1].byId.t, c.tickets, c.list[1].tickets }, { 1, nil, 1, nil })
    end
end)

test("tickets_are_no_account_and_not_in_the_price_guide", function()
    local c = Catalog.build({ shop({ { give = { { item = "scrap" } }, get = { { tickets = 3 } } } }) }, ON)
    local items, accounts = Catalog.names(c.list[1].offers)
    eq({ items, accounts }, { { scrap = true }, {} })
    eq({ Catalog.guide(c.list[1].offers) }, { {}, 0 })
end)
