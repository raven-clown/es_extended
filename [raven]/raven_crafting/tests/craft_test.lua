load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/shared/domain/limits.lua")
load_module("raven_crafting/shared/domain/book.lua")
load_module("raven_crafting/shared/domain/craft.lua")
local R = CraftRules

local function method(recipe)
    recipe.gives = recipe.gives or { item = "sword" }
    local book = CraftBook.new({ Tables = { { name = "t", recipes = { recipe } } } })
    eq(book.problems, {})
    return book.tables[1].recipes[1].methods[1]
end

local function bag(list)
    return function(kind, name)
        return list[name] or 0
    end
end

local NONE <const> = { boost = {} }

local function names(list)
    local out = {}
    for i = 1, #list do
        out[i] = list[i].name .. "x" .. list[i].count
    end
    return table.concat(out, " ")
end

test("jobs_take_a_lowest_grade_a_list_or_everyone", function()
    eq(R.jobOk(nil, "police", 0), true)
    eq({ R.jobOk({ police = 2 }, "police", 1), R.jobOk({ police = 2 }, "police", 3) }, { false, true })
    eq({ R.jobOk({ police = { 1, 3 } }, "police", 2), R.jobOk({ police = { 1, 3 } }, "police", 3) }, { false, true })
    eq({ R.jobOk({ police = true }, "police", 0), R.jobOk({ police = true }, "taxi", 0), R.jobOk({ police = true }, nil, nil) }, { true, false, false })
end)

test("boosters_stop_at_a_hundred_and_at_their_own_limit", function()
    local m = method({ uses = { item = "iron" }, chance = 70, boost = { { item = "gem", chance = 20 }, { item = "dust", chance = 1, most = 3 } } })
    eq({ R.boostMost(m, 1), R.boostMost(m, 2), R.boostMost(m, 3) }, { 2, 3, 0 })
    eq(R.chance(m, { boost = { [1] = 2, [2] = 3 } }), 100)
    eq(R.chance(m, { boost = { [2] = 3 } }), 73)
    eq(R.boostMost(method({ uses = { item = "iron" }, boost = { item = "gem", chance = 20 } }), 1), 0)
end)

test("what_a_player_sends_is_read_or_refused", function()
    local m = method({ uses = { item = "iron" }, chance = 70, boost = { item = "gem", chance = 10, most = 2 }, protect = { item = "charm" } })
    eq(R.picks(m, nil, nil), { boost = {} })
    eq(R.picks(m, { 2 }, 1), { boost = { 2 }, protect = 1 })
    eq(R.picks(m, { 0 }, 0), { boost = {} })
    for _, bad in ipairs({ { 3 }, { -1 }, { 1.5 }, { "a" }, { [2] = 1 }, { x = 1 } }) do
        eq(R.picks(m, bad), nil)
    end
    eq({ R.picks(m, "a"), R.picks(m, nil, 2), R.picks(m, nil, "x"), R.picks(m, nil, 0.5) }, {})
end)

test("the_guarantee_comes_after_enough_failures", function()
    local m = method({ uses = { item = "iron" }, chance = 10, guarantee = { name = "g", after = 3 } })
    eq(R.outcome(m, NONE, 10, 0, 50), "failed")
    eq(R.outcome(m, NONE, 10, 2, 9.9), "success")
    eq(R.outcome(m, NONE, 10, 3, 99), "guaranteed")
    eq(R.outcome(m, NONE, 10, 3, 99, true), "guaranteed")
    eq({ R.points(m, 0, "failed"), R.points(m, 1, "protected"), R.points(m, 2, "success"), R.points(m, 5, "guaranteed") }, { 1, 2, 2, 2 })
    m = method({ uses = { item = "iron" }, chance = 10, guarantee = { name = "g", after = 3, reset = true } })
    eq({ R.points(m, 2, "success"), R.points(m, 5, "guaranteed") }, { 0, 0 })
end)

test("a_lost_game_fails_whatever_the_chance", function()
    local m = method({ uses = { item = "iron" }, game = "ring" })
    eq(R.outcome(m, NONE, 100, 0, 0, true), "failed")
    eq(R.outcomes(m, NONE, 100, 0), { "success", "failed" })
    eq(R.outcomes(method({ uses = { item = "iron" }, game = { name = "ring", lost = "stop" } }), NONE, 100, 0), { "success" })
    eq(R.outcome(m, { boost = {}, protect = 1 }, 100, 0, 0, true), "protected")
end)

test("every_outcome_takes_and_gives_its_own_things", function()
    local m = method({
        uses = { item = "iron", count = 2 }, cost = 100, chance = 50,
        needs = { { item = "hammer", onFail = "break" }, { item = "plan", onSuccess = { item = "ash" }, onFail = { item = "scrap" } }, { item = "book" } },
        boost = { item = "gem", count = 2, chance = 10 }, protect = { { item = "charm" }, { item = "seal", savesUses = true } }, onFail = { item = "dust" },
    })
    local picks = { boost = { [1] = 3 }, protect = 1 }
    local function look(outcome, with)
        return { names(R.takes(m, with or picks, outcome)), names(R.gives(m, with or picks, outcome)) }
    end
    eq(look("success"), { "moneyx100 ironx2 gemx6 charmx1 planx1", "swordx1 ashx1" })
    eq(look("guaranteed"), { "moneyx100 ironx2 planx1", "swordx1 ashx1" })
    eq(look("failed", NONE), { "moneyx100 ironx2 hammerx1 planx1", "dustx1 scrapx1" })
    eq(look("protected"), { "moneyx100 ironx2 gemx6 charmx1", "dustx1" })
    eq(look("protected", { boost = {}, protect = 2 }), { "sealx1", "" }, "nothing was lost, so nothing comes back")
end)

test("extras_have_a_chance_of_their_own", function()
    local m = method({ uses = { item = "iron" }, gives = { { item = "sword" }, { item = "gem", chance = 20 } } })
    eq(names(R.gives(m, NONE, "success", function() return 19.9 end)), "swordx1 gemx1")
    eq(names(R.gives(m, NONE, "success", function() return 20 end)), "swordx1")
    eq(names(R.gives(m, NONE, "success")), "swordx1 gemx1")
end)

test("missing_things_are_named_and_only_uses_may_come_from_a_vault", function()
    local m = method({ uses = { { item = "iron", count = 5 }, { weapon = "WEAPON_BAT" } }, cost = 100, needs = { item = "hammer" }, chance = 50,
        boost = { item = "gem", chance = 10 }, protect = { item = "charm" } })
    local picks = { boost = { [1] = 2 }, protect = 1 }
    local full = { money = 100, iron = 5, WEAPON_BAT = 1, hammer = 1, gem = 2, charm = 1 }
    local function miss(name, count, stored)
        local held = {}
        for key, value in pairs(full) do
            held[key] = key == name and count or value
        end
        return { R.missing(m, picks, bag(held), bag(stored or {})) }
    end
    eq(miss(), {})
    eq(miss("money", 40), { "missing_money", "money", 60 })
    eq(miss("money", 40, { money = 60 }), {})
    eq(miss("iron", 1, { iron = 3 }), { "missing_item", "iron", 1 })
    eq(miss("iron", 1, { iron = 4 }), {})
    eq(miss("WEAPON_BAT", 0, { WEAPON_BAT = 1 }), { "missing_item", "WEAPON_BAT", 1 })
    eq(miss("hammer", 0, { hammer = 1 }), { "missing_need", "hammer", 1 })
    eq(miss("gem", 1, { gem = 9 }), { "missing_boost", "gem", 1 })
    eq(miss("charm", 0, { charm = 9 }), { "missing_protect", "charm", 1 })
end)

test("the_player_pays_first_and_the_vault_the_rest", function()
    local m = method({ uses = { { item = "iron", count = 5 }, { item = "wood", count = 2 }, { item = "oil" } }, needs = { item = "hammer", onSuccess = "break" } })
    local own, vault = R.split(R.takes(m, NONE, "success"), bag({ iron = 3, oil = 4, hammer = 1 }))
    eq({ names(own), names(vault) }, { "ironx3 oilx1 hammerx1", "ironx2 woodx2" })
end)

test("room_is_counted_after_the_ingredients_are_gone", function()
    local items = { iron = { weight = 5 }, sword = { weight = 9 }, one = { weight = 0, limit = 1 } }
    local function room(weight, max)
        return { weight = weight, max = max, item = function(name) return items[name] end }
    end
    local iron, sword, one = { kind = "item", name = "iron", count = 2 }, { kind = "item", name = "sword", count = 1 }, { kind = "item", name = "one", count = 1 }
    eq(R.fits({ iron }, { sword }, bag({ iron = 2 }), room(10, 10)), nil)
    eq({ R.fits({}, { sword }, bag({}), room(10, 10)) }, { "full", "sword" })
    eq({ R.fits({}, { one }, bag({ one = 1 }), room(0, 10)) }, { "full", "one" })
    eq(R.fits({ one }, { one }, bag({ one = 1 }), room(0, 10)), nil)
    eq({ R.fits({}, { { kind = "item", name = "gone", count = 1 } }, bag({}), room(0, 10)) }, { "unavailable", "gone" })
    eq(R.fits({ iron }, { sword }, bag({ iron = 2 }), room(50, 10)), nil)
    eq(R.fits({}, { one }, bag({}), room(50, 10)), nil)
end)

test("a_weapon_can_be_made_again_once_the_old_one_is_used", function()
    local bat = { kind = "weapon", name = "WEAPON_BAT", count = 1 }
    local room = { weight = 0, max = 1, item = function() end }
    eq({ R.fits({}, { bat }, bag({ WEAPON_BAT = 1 }), room) }, { "have_weapon", "WEAPON_BAT" })
    eq(R.fits({ bat }, { bat }, bag({ WEAPON_BAT = 1 }), room), nil)
    eq({ R.fits({}, { bat, bat }, bag({}), room) }, { "have_weapon", "WEAPON_BAT" })
end)

test("a_limit_starts_over_when_its_time_is_over", function()
    local limit = { count = 2, seconds = 60 }
    eq({ R.limit(limit, 0, 0, 1000) }, { 0, 1000, 0 })
    eq({ R.limit(limit, 1, 1000, 1030) }, { 1, 1000, 0 })
    eq({ R.limit(limit, 2, 1000, 1030) }, { 2, 1000, 30 })
    eq({ R.limit(limit, 2, 1000, 1060) }, { 0, 1060, 0 })
end)

local function at(text)
    local y, m, d, h, i = text:match("(%d+)-(%d+)-(%d+) (%d+):(%d+)")
    return os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = tonumber(h), min = tonumber(i), sec = 0 })
end

test("a_limit_by_day_week_or_month_starts_over_at_its_time", function()
    local day = { count = 2, every = "day", at = 360 }
    --@ 2026-12-23 is a Wednesday
    local now = at("2026-12-23 05:00")
    eq({ CraftRules.limit(day, 2, at("2026-12-22 07:00"), now) }, { 2, at("2026-12-22 07:00"), 3600 })
    eq({ CraftRules.limit(day, 2, at("2026-12-22 07:00"), at("2026-12-23 06:00")) }, { 0, at("2026-12-23 06:00"), 0 })
    eq(select(3, CraftRules.limit(day, 1, at("2026-12-22 07:00"), now)), 0)
    local week = { count = 1, every = "week", at = 0, on = 2 }
    eq({ CraftRules.period(week, now) }, { at("2026-12-21 00:00"), at("2026-12-28 00:00") })
    eq({ CraftRules.period(week, at("2026-12-21 00:00")) }, { at("2026-12-21 00:00"), at("2026-12-28 00:00") })
    eq({ CraftRules.period({ every = "week", at = 360, on = 4 }, now) }, { at("2026-12-16 06:00"), at("2026-12-23 06:00") })
    eq({ CraftRules.period({ every = "month", at = 0, on = 24 }, now) }, { at("2026-11-24 00:00"), at("2026-12-24 00:00") })
    eq({ CraftRules.period({ every = "month", at = 0, on = 1 }, now) }, { at("2026-12-01 00:00"), at("2027-01-01 00:00") })
    eq({ CraftRules.period({ every = "hour" }, at("2026-12-23 05:20")) }, { at("2026-12-23 05:00"), at("2026-12-23 06:00") })
end)

test("a_limit_for_ever_never_starts_over", function()
    eq({ CraftRules.limit({ count = 1, ever = true }, 0, 0, 500) }, { 0, 500, 0 })
    eq({ CraftRules.limit({ count = 1, ever = true }, 1, 100, 500000000) }, { 1, 100, -1 })
end)

test("opening_hours_know_when_they_change", function()
    local evening = { { from = 1200, to = 1380 } }
    eq({ CraftRules.open(nil, 5) }, { true })
    eq({ CraftRules.open(evening, at("2026-12-23 19:00")) }, { false, 3600 })
    eq({ CraftRules.open(evening, at("2026-12-23 20:00")) }, { true, 10800 })
    eq({ CraftRules.open(evening, at("2026-12-23 23:00")) }, { false, 75600 })
    local night = { { from = 1200, to = 120, days = { [6] = true } } }
    eq({ CraftRules.open(night, at("2026-12-26 01:00")) }, { true, 3600 })
    eq({ CraftRules.open(night, at("2026-12-25 01:00")) }, { false, 19 * 3600 })
    eq({ CraftRules.open({ { from = 0, to = 1440 } }, at("2026-12-23 12:00")) }, { true })
end)

test("opening_dates_begin_and_end", function()
    local xmas = { { from = 0, to = 1440, after = { year = 2026, month = 12, day = 24, hour = 18, min = 0 }, before = { year = 2026, month = 12, day = 26, hour = 0, min = 0 } } }
    eq({ CraftRules.open(xmas, at("2026-12-24 17:00")) }, { false, 3600 })
    eq({ CraftRules.open(xmas, at("2026-12-25 12:00")) }, { true, 12 * 3600 })
    eq({ CraftRules.open(xmas, at("2026-12-26 00:00")) }, { false })
    eq({ CraftRules.open(xmas, at("2026-11-24 18:00")) }, { false, 30 * 86400 })
end)

test("what_another_script_keeps_is_never_looked_for_in_a_vault", function()
    local method = { uses = { { kind = "custom", name = "exp", count = 5 }, { kind = "item", name = "a", count = 1 } }, needs = {}, boost = {}, protect = {}, gives = {}, onFail = {}, chance = 100 }
    local function none() return 0 end
    local function plenty() return 99 end
    local code, name = CraftRules.missing(method, CraftRules.picks(method), none, plenty)
    eq({ code, name }, { "missing_item", "exp" })
end)
