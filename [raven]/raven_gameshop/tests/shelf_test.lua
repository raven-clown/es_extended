load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/shared/domain/limits.lua")
load_module("raven_gameshop/shared/domain/book.lua")
load_module("raven_gameshop/shared/domain/shelf.lua")
load_module("raven_gameshop/shared/domain/draw.lua")

local Shelf, Rules = GameshopShelf, GameshopRules
local NOW <const> = os.time({ year = 2026, month = 12, day = 23, hour = 12, min = 0, sec = 0 })
local DAY <const> = 86400

local function shop(rotate, extra)
    local prizes = {}
    for i = 1, 8 do
        prizes[i] = { item = "a" .. i, cost = { points = 100 } }
    end
    for _, prize in ipairs(extra or {}) do
        prizes[#prizes + 1] = prize
    end
    local book = GameshopBook.new({ Customs = { points = { label = "Points" } }, Sets = { { name = "shop", item = false, kind = "pick", rotate = rotate, prizes = prizes } } })
    eq(book.problems, {})
    return book.sets[1]
end

local function offered(set, identifier, now)
    local out, shelf = {}, Shelf.now(set, identifier, now)
    for _, prize in ipairs(set.prizes) do
        out[#out + 1] = not shelf.closed[prize.id] and prize.name or nil
    end
    return table.concat(out, " "), shelf
end

local function state(set, shelf)
    shelf.left, shelf.owned, shelf.had, shelf.uses = {}, {}, {}, {}
    return shelf
end

test("the_offer_stays_until_the_time_is_over", function()
    local set = shop({ show = 3, every = "week", on = "mon", at = "06:00" }, { { item = "always", fixed = true, cost = 5 } })
    local first, shelf = offered(set, "x", NOW)
    eq({ select(2, first:gsub("%S+", "")), first:find("always") ~= nil }, { 4, true })
    eq({ offered(set, "somebody", NOW + DAY), os.date("%a %H", shelf.term), os.date("%a %H", NOW + shelf.over) }, { first, "Mon 06", "Mon 06" })
    local other = 0
    for week = 1, 10 do
        other = other + (offered(set, "x", NOW + week * 7 * DAY) ~= first and 1 or 0)
    end
    eq(other >= 7, true)
end)

test("everybody_has_their_own_offer_when_the_config_says_so", function()
    local set = shop({ show = 3, days = 2, personal = true, off = { 10, 50 } })
    local seen, count = {}, 0
    for i = 1, 40 do
        local text, shelf = offered(set, "char:" .. i, NOW)
        eq(offered(set, "char:" .. i, NOW), text)
        count = count + (seen[text] and 0 or 1)
        seen[text] = true
        for _, off in pairs(shelf.off) do
            eq(off >= 10 and off <= 50 and math.type(off) == "integer", true)
        end
    end
    eq(count > 20, true)
end)

test("what_has_a_higher_weight_is_there_more_often", function()
    local set = shop({ show = 2, hours = 1, personal = true }, { { item = "often", weight = 20, cost = 5 } })
    local often = 0
    for i = 1, 500 do
        often = often + (offered(set, "char:" .. i, NOW):find("often") and 1 or 0)
    end
    eq(often > 400, true)
end)

test("an_event_prize_comes_and_goes", function()
    local set = shop({ show = 2, every = "day" }, { { item = "tree", cost = 5, open = { after = "2026-12-24", before = "2026-12-27" } } })
    local before, during, over = offered(set, "x", NOW), nil, offered(set, "x", NOW + 6 * DAY)
    local text, shelf = offered(set, "x", NOW + DAY)
    during = text
    eq({ before:find("tree"), during:find("tree") ~= nil, over:find("tree"), shelf.ends[set.prizes[9].id] }, { nil, true, nil, 2 * DAY + DAY // 2 })
end)

test("what_is_not_offered_can_not_be_bought", function()
    local set = shop({ show = 2, every = "day" })
    local _, shelf = offered(set, "x", NOW)
    local open, shut
    for place, prize in ipairs(set.prizes) do
        open, shut = shelf.closed[prize.id] and open or place, shelf.closed[prize.id] and place or shut
    end
    eq({ select(2, Rules.open(set, state(set, shelf), 1, math.random, { open })), select(2, Rules.open(set, state(set, shelf), 1, math.random, { shut })) }, { 1, 0 })
end)

test("bought_once_until_the_next_offer", function()
    local set = shop({ show = 7, every = "day", buy = 1 })
    local prize = set.prizes[1]
    local cap = prize.caps[1]
    local function left(points, since, now)
        return Shelf.left(set, prize, function() return points, since end, now)
    end
    eq({ cap.name, left(0, nil, NOW), left(1, NOW, NOW + 60), left(1, NOW, NOW + DAY) }, { "buy:shop:item:a1", 1, 0, 1 })
end)

test("the_price_is_the_one_of_the_offer", function()
    local cost = { { kind = "custom", name = "points", count = 100 } }
    local bill = Rules.bill({ { cost = { { kind = "account", name = "money", count = 10 } } }, { cost = cost, off = 25 }, { cost = cost, off = 33 } })
    eq({ #bill, bill[1].count, bill[2].name, bill[2].count }, { 2, 10, "points", 75 + 67 })
    eq({ Rules.bill({ { cost = cost, off = 95 } })[1].count, Rules.bill({ { cost = { { kind = "custom", name = "points", count = 1 } }, off = 95 } })[1].count }, { 5, 1 })
end)
