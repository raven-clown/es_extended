load_module("raven_gangsystem/shared/domain/goods.lua")
load_module("raven_gangsystem/shared/domain/welfare.lua")
load_module("raven_gangsystem/shared/domain/ranking.lua")

local Goods, Ranking = GangGoods, GangRanking

local function told()
    local said = {}
    return said, function(text, ...)
        said[#said + 1] = text:format(...)
    end
end

test("the groups keep their order, a wrong one is told", function()
    local said, say = told()
    local rules = Ranking.read({ groups = { { name = "zone", label = "Zones" }, { name = "zone" }, { label = "None" }, { name = "event" } }, reset = "month" }, say)
    eq(rules.groups, { { name = "zone", label = "Zones" }, { name = "event", label = "event" } })
    eq(rules.of, { zone = 1, event = 2 })
    eq(#said, 2)
end)

test("without a group there is one for everything", function()
    local said, say = told()
    eq(Ranking.read(nil, say).groups, { { name = "points", label = "Points" } })
    eq(said, {})
end)

test("the board of a month ends with it, the other one never", function()
    local at = os.time({ year = 2026, month = 12, day = 31, hour = 23, min = 59, sec = 59 })
    local month, till = Ranking.month(at)
    eq(month, 202612)
    eq(till, at + 1)
    eq(Ranking.month(till), 202701)
    eq(Ranking.span({ reset = "month" }, at), 202612)
    eq(Ranking.span({ reset = "never" }, at), 0)
end)

test("nothing goes below zero", function()
    eq(Ranking.by(30, -50), -30)
    eq(Ranking.by(30, -10), -10)
    eq(Ranking.by(0, -10), 0)
    eq(Ranking.by(0, 10), 10)
end)

test("the same points go to who had them first, none is no place", function()
    local rows = Ranking.order({ { id = 1, points = 5, at = 20 }, { id = 2, points = 5, at = 10 }, { id = 3, points = 0, at = 1 }, { id = 4, points = 9, at = 30 }, { id = 5, points = 5, at = 20 } })
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = { row.id, row.place or false }
    end
    eq(out, { { 4, 1 }, { 2, 2 }, { 1, 3 }, { 5, 4 }, { 3, false } })
end)

test("prizes are read by place, wrong ones are told and win nothing", function()
    local said, say = told()
    local prizes = Ranking.prizes({
        { place = { 3, 5 }, goods = { { item = "bread", count = 2 } } },
        { place = 1, goods = { { vehicle = "Sultan" }, { weapon = "weapon_bat" } } },
        { place = 4, goods = { { item = "bread" } } },
        { place = 0, goods = { { item = "bread" } } },
        { place = { 7, 6 }, goods = { { item = "bread" } } },
        { place = 8, goods = { { weapon = "WEAPON_BAT", count = 2 } } },
        { place = 9, goods = { { vehicle = "dinghy", type = "boat" } } },
    }, say, "prizes", "main")
    eq(#prizes, 2)
    eq(prizes[1], { from = 1, to = 1, goods = { { kind = 4, name = "sultan", count = 1, type = "car", garage = "main" }, { kind = 3, name = "WEAPON_BAT", count = 1, ammo = 0 } } })
    eq({ prizes[2].from, prizes[2].to }, { 3, 5 })
    eq(#said, 5)
    eq(Ranking.wins(prizes, 4)[1].name, "bread")
    eq(Ranking.wins(prizes, 2), {})
end)

test("what was saved is read the same again", function()
    local said, say = told()
    local before = Ranking.prizes({ { place = { 1, 2 }, goods = { { vehicle = "dinghy", type = "boat", garage = "harbour" }, { weapon = "WEAPON_PISTOL", ammo = 20 } } } }, say, "prizes")
    eq(Ranking.prizes(Ranking.unwrap(before), say, "prizes"), before)
    eq(said, {})
    eq(#Ranking.prizes(Ranking.unwrap({ "x", { from = 1, to = 1, goods = { 5, { kind = 9 } } } }), say, "prizes"), 0)
end)

test("one place wins so many things at most", function()
    local _, say = told()
    local goods = {}
    for i = 1, 30 do
        goods[i] = { item = "bread" }
    end
    eq(#Ranking.prizes({ { place = 1, goods = goods } }, say, "prizes")[1].goods, Ranking.THINGS)
end)

test("the council stays below its numbers, a mistake allows nothing", function()
    local said, say = told()
    eq(Ranking.limits(false, say), nil)
    eq(Ranking.limits(true, say), nil)
    eq(#said, 1)
    local limits = Ranking.limits({ account = 1000, item = "5" }, say)
    eq(limits, { account = 1000, item = 0, weapon = 0, vehicle = 0 })
    eq(#said, 2)
    local money = { kind = Goods.MONEY, name = "money", count = 600 }
    eq(Ranking.within({ money }, limits), true)
    eq(Ranking.within({ money, money }, limits), false)
    eq(Ranking.within({ money }, limits, { account = 600 }), false)
    eq(Ranking.within({ { kind = Goods.VEHICLE, name = "sultan", count = 1 } }, limits), false)
end)
