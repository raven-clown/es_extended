load_module("raven_lib/shared/domain/things.lua")
load_module("raven_process/shared/domain/rules.lua")

local Rules = ProcessRules

local function item(name, count)
    return { kind = "item", name = name, count = count }
end

local function recipe(over)
    local out = { takes = { item("rice", 2) }, gives = { { kind = "item", name = "flour", least = 1, most = 1, chance = 100 } }, tools = {}, boosts = {} }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local function bag(items)
    return function(_, name)
        return items[name] or 0
    end
end

--@ Dice that fall as written
local function dice(...)
    local list, i = { ... }, 0
    return function()
        i = i + 1
        return list[i] or 0
    end
end

test("only whole numbers in range come through", function()
    local bad = {}
    for _, value in ipairs({ 0, 11, -1, 1.5, 0 / 0, 1 / 0, -1 / 0, "3", true, {} }) do
        bad[#bad + 1] = tostring(Rules.number(value, 1, 10))
    end
    eq(table.concat(bad, " "), ("nil "):rep(9) .. "nil")
    eq({ Rules.number(1, 1, 10), Rules.number(10.0, 1, 10), math.type(Rules.number(3.0, 1, 10)) }, { 1, 10, "integer" })
    eq(Rules.number(nil, 1, 10), nil)
end)

test("the same item as goods and as fuel is counted together", function()
    local mine = recipe({ takes = { item("wood", 3) }, fuel = { kind = "item", name = "wood", count = 1, every = 5 } })
    eq(Rules.takes(mine, 6), { item("wood", 20) })
    eq({ Rules.missing(mine, 6, bag({ wood = 19 })) }, { "missing", "wood", 1 })
    eq(Rules.afford(mine, bag({ wood = 19 }), 50), 5)
end)

test("fuel is burnt for every started bundle of rounds", function()
    local fuel = { kind = "item", name = "wood", count = 2, every = 5 }
    local out = {}
    for _, rounds in ipairs({ 1, 5, 6, 10, 11 }) do
        out[#out + 1] = Rules.fuel(fuel, rounds)[1].count
    end
    eq(out, { 2, 2, 4, 4, 6 })
    eq(Rules.fuel(fuel, 0), {})
end)

test("a tool that is also used up has to be there once more", function()
    local mine = recipe({ takes = { item("hammer", 1) }, tools = { { name = "hammer" } } })
    eq({ Rules.missing(mine, 1, bag({ hammer = 1 })) }, { "missing_tool", "hammer", 1 })
    eq(Rules.missing(mine, 1, bag({ hammer = 2 })), nil)
    eq(Rules.afford(mine, bag({ hammer = 4 }), 50), 3)
end)

test("everything that makes it faster has an end", function()
    eq({ Rules.duration(1000, 30, 60), Rules.duration(1000, 500, 60), Rules.duration(600, 60, 60), Rules.duration(1000, -20, 60) }, { 700, 400 + 100, 500, 1000 })
    eq({ Rules.helpers({ faster = 10, most = 30 }, 0), Rules.helpers({ faster = 10, most = 30 }, 2), Rules.helpers({ faster = 10, most = 30 }, 99), Rules.helpers(nil, 5) }, { 0, 20, 30, 0 })
    local mine = recipe({ boosts = { { name = "a", faster = 10 }, { name = "b", faster = 30 }, { name = "c", faster = 20 } } })
    eq({ Rules.boost(mine, bag({ a = 1, c = 1 })), Rules.boost(mine, bag({ a = 1, b = 1, c = 1 })), Rules.boost(mine, bag({})) }, { 3, 2 })
end)

test("the chance for one more never gets past its end", function()
    eq({ Rules.extra(10, 5), Rules.extra(100, 100), Rules.extra(-5) }, { 15, 50, 0 })
end)

test("a round gives what the dice say", function()
    local mine = recipe({ gives = { { kind = "item", name = "flour", least = 1, most = 3, chance = 100 }, { kind = "item", name = "bran", least = 1, most = 1, chance = 25 } } })
    eq({ Rules.yield(mine, dice(0, 0, 25, 0, 99), 10) }, { { item("flour", 1) }, false })
    eq({ Rules.yield(mine, dice(0, 99.9, 24.9, 0, 9.9), 10) }, { { item("flour", 4), item("bran", 1) }, true })
    eq({ Rules.yield(recipe({ gives = { { kind = "item", name = "x", least = 1, most = 1, chance = 1 } } }), dice(50, 0, 0), 50) }, { {}, false })
end)

test("the dice of a furnace always fall the same way and are fair", function()
    local a, b, c = Rules.dice(7, 3), Rules.dice(7, 3), Rules.dice(7, 4)
    local first = { a(), a(), a() }
    eq({ b(), b(), b() }, first)
    eq(c() ~= first[1], true)
    local low, sum = 0, 0
    for round = 1, 4000 do
        local value = Rules.dice(12, round)()
        assert(value >= 0 and value < 100)
        low, sum = low + (value < 25 and 1 or 0), sum + value
    end
    assert(low > 880 and low < 1120, low)
    assert(sum / 4000 > 48 and sum / 4000 < 52, sum / 4000)
end)

test("a won game is three stars, lost is one, without a game it is how soon they came", function()
    eq({ Rules.stars(true, 99999, 8), Rules.stars(false, 0, 8), Rules.stars(nil, 8, 8), Rules.stars(nil, 16, 8), Rules.stars(nil, 17, 8) }, { 3, 1, 3, 2, 1 })
    eq({ Rules.starred({ 3, 3, 3 }, 20), Rules.starred({ 1, 1, 1 }, 20), Rules.starred({ 3, 2, 1 }, 20), Rules.starred({}, 20) }, { 20, 0, 10, 0 })
end)

test("as many rounds as fit in the bag are found together", function()
    local yields = { { item("flour", 1) }, { item("flour", 2) }, { item("flour", 1) } }
    local room = { weight = 0, most = 3, weights = { flour = 1 }, limits = {} }
    local seen = RavenThings.fits
    RavenThings.fits = function(_, sum)
        return sum[1].count > room.most and "full" or nil, "flour"
    end
    Rules.fits = RavenThings.fits
    eq({ Rules.largest({}, yields, bag({}), room) }, { 2, { item("flour", 3) }, "full", "flour" })
    RavenThings.fits, Rules.fits = seen, seen
end)
