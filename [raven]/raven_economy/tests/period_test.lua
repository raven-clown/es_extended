load_module("[raven]/raven_economy/shared/catalog.lua")
local Period = load_module("[raven]/raven_economy/server/period.lua")

local DAY = 86400
local MONDAY = 4 * DAY

test("daily_key_changes_at_the_reset_time", function()
    eq(Period.key("daily", 0, 0, 0), "d0")
    eq(Period.key("daily", DAY - 1, 0, 0), "d0")
    eq(Period.key("daily", DAY, 0, 0), "d1")
    eq(Period.key("daily", 5 * 3600, 360, 0), "d-1")
    eq(Period.key("daily", 6 * 3600, 360, 0), "d0")
end)

test("utc_offset_moves_the_day_line", function()
    eq(Period.key("daily", DAY - 7 * 3600 - 1, 0, 7 * 3600), "d0")
    eq(Period.key("daily", DAY - 7 * 3600, 0, 7 * 3600), "d1")
end)

test("weekly_key_changes_on_monday", function()
    eq(Period.key("weekly", MONDAY - 1, 0, 0), "w0")
    eq(Period.key("weekly", MONDAY, 0, 0), "w1")
    eq(Period.key("weekly", MONDAY + 7 * DAY - 1, 0, 0), "w1")
    eq(Period.key("weekly", MONDAY + 7 * DAY, 0, 0), "w2")
end)

test("never_has_one_key_and_no_reset", function()
    eq(Period.key("never", 123456, 0, 0), "n")
    eq(Period.nextReset("never", 123456, 0, 0), nil)
end)

test("next_reset_is_the_start_of_the_next_key", function()
    eq(Period.nextReset("daily", 100, 0, 0), DAY)
    eq(Period.nextReset("daily", 3 * 3600, 360, 0), 6 * 3600)
    eq(Period.nextReset("daily", 7 * 3600, 360, 0), DAY + 6 * 3600)
    eq(Period.nextReset("daily", 0, 0, 7 * 3600), DAY - 7 * 3600)
    eq(Period.nextReset("weekly", 0, 0, 0), MONDAY)
    eq(Period.nextReset("weekly", MONDAY, 0, 0), MONDAY + 7 * DAY)
    for _, now in ipairs({ 0, 5000, DAY * 9 + 77, MONDAY + 3 }) do
        local at = Period.nextReset("daily", now, 90, 3600)
        eq(Period.key("daily", at - 1, 90, 3600) ~= Period.key("daily", at, 90, 3600), true, "daily at " .. now)
        local wat = Period.nextReset("weekly", now, 90, 3600)
        eq(Period.key("weekly", wat - 1, 90, 3600) ~= Period.key("weekly", wat, 90, 3600), true, "weekly at " .. now)
    end
end)

test("pick_is_stable_for_a_seed_and_varies_between_seeds", function()
    local list = { "a", "b", "c", "d", "e" }
    eq(Period.pick(list, 2, "shop|d10"), Period.pick(list, 2, "shop|d10"))
    eq(#Period.pick(list, 2, "shop|d10"), 2)
    eq(#Period.pick(list, 9, "x"), 5)
    eq(list, { "a", "b", "c", "d", "e" })
    local seen = {}
    for d = 1, 20 do
        seen[table.concat(Period.pick(list, 2, "shop|d" .. d), ",")] = true
    end
    local n = 0
    for _ in pairs(seen) do
        n = n + 1
    end
    eq(n > 3, true, "different days give different picks")
end)

test("rotation_keeps_fixed_offers_and_picks_from_the_pool", function()
    local shop = {
        id = "s",
        rotation = { pick = 1, reset = "daily", resetAt = 0 },
        offers = { { id = "fixed" }, { id = "r1", rotate = true }, { id = "r2", rotate = true }, { id = "r3", rotate = true } },
    }
    local list, reset = Period.active(shop, 10, 0)
    eq(#list, 2)
    eq(list[1].id, "fixed")
    eq(list[2].rotate, true)
    eq(reset, DAY)
    local again = Period.active(shop, DAY - 1, 0)
    eq(again[2].id, list[2].id)
end)

test("shop_without_rotation_shows_every_offer", function()
    local shop = { id = "s", offers = { { id = "a" }, { id = "b", rotate = true } } }
    eq(#Period.active(shop, 0, 0), 2)
end)

test("local_offset_matches_the_clock", function()
    local now = 1700000000
    local off = Period.localOffset(now)
    eq(off % 900, 0, "offset is whole quarter hours")
end)
