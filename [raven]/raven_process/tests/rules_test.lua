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
    eq({ Rules.yield(mine, dice(0, 0, 25, 0, 99), 10) }, { { item("flour", 1) }, {}, false })
    eq({ Rules.yield(mine, dice(0, 99.9, 24.9, 0, 9.9), 10) }, { { item("flour", 3), item("bran", 1) }, { item("flour", 1) }, true }, "one more is a bonus")
    eq({ Rules.yield(recipe({ gives = { { kind = "item", name = "x", least = 1, most = 1, chance = 1 } } }), dice(50, 0, 0), 50) }, { {}, {}, false })
end)

local function part(name, weight, least, most)
    return { kind = "item", name = name, least = least or 1, most = most or least or 1, weight = weight, chance = 100 }
end

test("one of several falls by its weight", function()
    local mine = recipe({ gives = { { oneOf = { part("iron", 60), part("gold", 30, 1, 2), { nothing = true, weight = 10 } }, total = 100, chance = 100 } } })
    local out = {}
    for _, mark in ipairs({ 0, 59.9, 60, 89.9, 90, 99.99 }) do
        local got = Rules.yield(mine, dice(0, mark, 99, 99), 0)
        out[#out + 1] = got[1] and got[1].name .. got[1].count or "nothing"
    end
    eq(out, { "iron1", "iron1", "gold2", "gold2", "nothing", "nothing" })
    mine.gives[1].chance = 20
    eq({ Rules.yield(mine, dice(20, 0, 0, 99), 0) }, { {}, {}, false }, "the whole group can have a chance")
end)

test("every kind together: always, a range, a chance, by weight and on top", function()
    local mine = recipe({
        gives = { part("a"), part("b", nil, 2, 4), { kind = "item", name = "c", least = 1, most = 1, chance = 40 }, { oneOf = { part("d", 1), part("e", 3) }, total = 4, chance = 100 } },
        bonus = { { kind = "item", name = "f", least = 1, most = 1, chance = 10 }, { kind = "item", name = "a", least = 1, most = 1, chance = 10 } },
    })
    eq({ Rules.yield(mine, dice(0, 0, 0, 50, 39, 0, 0, 25, 0, 9, 0, 10, 0, 99), 0) }, { { item("a", 1), item("b", 3), item("c", 1), item("e", 1) }, { item("f", 1) }, false })
end)

test("the weights come out as they were written", function()
    math.randomseed(11)
    local mine = recipe({ gives = { { oneOf = { part("iron", 60), part("gold", 30), { nothing = true, weight = 10 } }, total = 100, chance = 100 } } })
    local sum = {}
    for _ = 1, 20000 do
        local got = Rules.yield(mine, function()
            return math.random() * 100
        end, 0)
        local name = got[1] and got[1].name or "nothing"
        sum[name] = (sum[name] or 0) + 1
    end
    assert(math.abs(sum.iron - 12000) < 400 and math.abs(sum.gold - 6000) < 400 and math.abs(sum.nothing - 2000) < 300, sum.iron .. " " .. sum.gold)
end)

local function room(max, limits)
    return { weight = 0, max = max, item = function(name)
        return { weight = 1, limit = limits and limits[name] or -1 }
    end }
end

test("the room is asked for the worst that can come out", function()
    local mine = recipe({ takes = {}, gives = { part("flour", nil, 1, 3) }, bonus = { part("bran", nil, 2) } })
    local none = bag({})
    eq({ Rules.safe(mine, 1, none, room(0)) }, { "full", "flour" })
    eq(Rules.safe(mine, 1, none, room(3)), nil, "a bonus that may be left out does not count")
    mine.bonusFull = "stop"
    eq((Rules.safe(mine, 1, none, room(4))), "full")
    eq(Rules.safe(mine, 1, none, room(5)), nil)
    local group = recipe({ gives = { { oneOf = { part("iron", 99), part("gold", 1, 5) }, total = 100, chance = 1 } } })
    eq({ Rules.safe(group, 1, none, room(100, { gold = 4 })) }, { "full", "gold" }, "a rare one with a limit counts as well")
    eq({ Rules.room(recipe({ gives = { part("flour", nil, 1, 2) }, takes = {} }), 10, none, room(7)) }, { 3, "full", "flour" })
    eq({ Rules.room(mine, 0, none, room(0)) }, { 0 })
end)

test("a thing that goes in can come out as well", function()
    local mine = recipe({ takes = { item("rice", 3) }, gives = { part("rice", nil, 1, 2) } })
    local held = room(10)
    held.weight = 10
    eq(Rules.safe(mine, 2, bag({ rice = 10 }), held), nil, "what goes in makes room")
    mine.gives[1].most = 4
    eq((Rules.safe(mine, 2, bag({ rice = 10 }), held)), "full")
end)

test("a bonus comes as far as it fits", function()
    eq({ Rules.top({}, { item("flour", 2) }, { item("bran", 5), item("gold", 1) }, bag({}), room(5)) }, { { item("flour", 2), item("bran", 3) }, "bran" })
    eq({ Rules.top({}, { item("flour", 2) }, { item("bran", 5) }, bag({}), room(50)) }, { { item("flour", 2), item("bran", 5) } })
end)

test("a batch that was worked does not ask for its tools again", function()
    local mine = recipe({ tools = { { name = "hammer" } } })
    eq({ Rules.afford(mine, bag({ rice = 9 }), 10), Rules.afford(mine, bag({ rice = 9 }), 10, true) }, { 0, 4 })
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
    eq({ Rules.largest(yields, bag({}), room(3)) }, { 2, { item("flour", 3) }, "full", "flour" })
end)
