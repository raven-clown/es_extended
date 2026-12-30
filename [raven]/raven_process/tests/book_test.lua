vector3 = function(x, y, z)
    return { x = x, y = y, z = z }
end

GetConvar = function(_, value)
    return value
end

load_module("raven_lib/shared/domain/things.lua")
load_module("raven_process/shared/domain/book.lua")
load_module("raven_process/shared/domain/rules.lua")

local function config(places, over)
    local out = { Places = places, Radius = 2.0, Defaults = { duration = 4000, most = 50, extra = 10 }, Effects = { grinding = { sound = "mill" } }, Acts = { bench = {} } }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local function recipe(over)
    local out = { name = "flour", takes = { { item = "rice", count = 2 } }, gives = { { item = "flour" } } }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local function place(over, own)
    local out = { name = "mill", way = "steady", points = vector3(1, 2, 3), recipes = { recipe(own) } }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

--@ The only place of a book, and what the console would say
local function read(over, own, change)
    local book = ProcessBook.new(config({ place(over, own) }, change))
    return book.places[1], book.problems, book
end

local function complains(text, over, own, change)
    local mine, problems = read(over, own, change)
    for _, line in ipairs(problems) do
        if line:find(text, 1, true) then
            return mine
        end
    end
    error(("nobody said %q, only %s"):format(text, table.concat(problems, " | ")), 2)
end

local function shipped(change)
    Config = nil
    for _, name in ipairs({ "general", "features", "effects", "locale", "events", "extensions" }) do
        load_module(("raven_process/config/config.%s.lua"):format(name))
    end
    for _, name in ipairs({ "fish_table", "foundry", "garden_kitchen", "rice_mill", "smelter", "soy_press" }) do
        load_module(("raven_process/config/places/%s.lua"):format(name))
    end
    if change then
        change(Config)
    end
    return ProcessBook.new(Config)
end

test("the places that come with it are read without a word and show all five ways", function()
    local book = shipped()
    eq(book.problems, {})
    local ways = {}
    for _, mine in ipairs(book.places) do
        ways[mine.way] = (ways[mine.way] and ways[mine.way] .. " " or "") .. mine.name
    end
    eq(ways, { hand = "fish_table", steady = "garden_kitchen rice_mill", batch = "soy_press", furnace = "smelter", chain = "foundry" })
    eq(book.place("foundry").stations[2].icon, "flame")
    eq(book.place("smelter").recipes[1].fuel, { kind = "item", name = "mat_wood", count = 1, every = 5 })
end)

test("every way and every part can be turned off", function()
    for _, way in ipairs(ProcessBook.WAYS) do
        local book = shipped(function(c)
            c.Features[way] = false
        end)
        eq(#book.places, way == "steady" and 4 or 5, way)
    end
    local mine = read({ helpers = 10, police = 2, blip = { sprite = 1 } }, { tools = "hammer", skill = "farmer", game = "ring", extra = 20 }, {
        Features = { helpers = false, police = false, blips = false, tools = false, levels = false, games = false, extras = false },
    })
    eq({ mine.helpers, mine.police, mine.blip }, {})
    local first = mine.recipes[1]
    eq({ #first.tools, first.skill, first.game, first.extra }, { 0, nil, nil, 0 })
end)

test("a gang rule that can not be asked closes the place", function()
    eq((read({ gang = true }, nil, { Features = { gangs = false } })), nil)
    eq(read({ gang = { names = { "Vagos" } } }).gang, { names = { vagos = true } })
end)

test("points are written in four ways", function()
    eq(#read().points, 1)
    eq(#read({ points = { vector3(1, 2, 3), vector3(4, 5, 6) } }).points, 2)
    eq(read({ points = { coords = vector3(1, 2, 3), radius = 1.5, heading = 90 } }).points[1], { index = 1, coords = { x = 1.0, y = 2.0, z = 3.0 }, radius = 1.5, heading = 90 })
    eq(#read({ points = { { coords = vector3(1, 2, 3) }, vector3(4, 5, 6) } }).points, 2)
    complains("point 2 needs coords", { points = { vector3(1, 2, 3), { x = 1 } } })
    eq(complains("needs points", { points = {} }), nil)
end)

test("the recipe counts before the place, the place before the defaults", function()
    eq(read().recipes[1].duration, 4000)
    eq(read({ duration = 5000 }).recipes[1].duration, 5000)
    eq(read({ duration = 5000 }, { duration = 6000 }).recipes[1].duration, 6000)
    eq(read({ tools = "hammer" }, { tools = false }).recipes[1].tools, {})
end)

test("jobs are written in three ways, and one nobody can read closes it", function()
    eq(read({ jobs = "miner" }).jobs, { miner = true })
    eq(read({ jobs = { "miner", "police" } }).jobs, { miner = true, police = true })
    eq(read({ jobs = { miner = 2 } }).jobs, { miner = 2 })
    eq(read(nil, { jobs = "miner" }).recipes[1].jobs, { miner = true })
    local mine = complains("jobs has to look like", { jobs = 5 })
    eq({ mine.jobs, RavenThings.jobOk(mine.jobs, "miner", 9) }, { {}, false })
    eq(complains("jobs has to look like", nil, { jobs = 5 }).recipes[1].jobs, {})
end)

test("gives can be a range and a chance", function()
    local gives = read(nil, { gives = { { item = "flour", count = { 1, 3 }, chance = 40 }, { account = "money", count = 5 } } }).recipes[1].gives
    eq({ gives[1].least, gives[1].most, gives[1].chance }, { 1, 3, 40 })
    eq({ gives[2].kind, gives[2].least, gives[2].most, gives[2].chance }, { "account", 5, 5, 100 })
    complains("count has to look like", nil, { gives = { { item = "flour", count = { 3, 1 } } } })
    complains("chance has to be", nil, { gives = { { item = "flour", chance = 0 } } })
end)

local RATES <const> = {
    { takes = { { item = "rice", count = 3 } }, gives = { { item = "flour", count = 1 } } },
    { takes = { { item = "rice", count = 25 } }, gives = { { item = "flour", count = 10 } }, duration = 20000, most = 5, label = "Sack" },
}

local function names(mine)
    local out = {}
    for i, one in ipairs(mine.recipes) do
        out[i] = one.name
        assert(one.index == i)
    end
    return out
end

test("every rate is one more thing to choose, and the short name is the first", function()
    local mine, problems = read({ recipes = { { name = "rice", rates = RATES, tools = "hammer" }, recipe() } }, nil)
    eq(problems, {})
    eq(names(mine), { "rice/3", "rice/25", "flour" })
    eq({ #mine.products, #mine.products[1], mine.recipes[2].product, mine.recipes[3].product }, { 2, 2, 1, 2 })
    local sack = mine.byName["rice/25"]
    eq({ sack.duration, sack.most, sack.rateLabel, sack.tools[1].name, sack.takes[1].count, sack.gives[1].least }, { 20000, 5, "Sack", "hammer", 25, 10 })
    eq(mine.byName.rice, mine.recipes[1])
    eq(names(read(nil, { rates = RATES }, { Features = { rates = false } })), { "flour/3" })
end)

test("a choice says what comes out, with every rate and with what comes anyway", function()
    local own = {
        rates = { { takes = { { item = "rice", count = 3 } } }, { name = "big", takes = { { item = "rice", count = 9 } } } },
        choices = { { name = "milk", label = "Milk", gives = { { item = "milk" } } }, { gives = { { item = "tofu" } } } },
    }
    local mine, problems = read(nil, own)
    eq(problems, {})
    eq(names(mine), { "flour/3/milk", "flour/3/tofu", "flour/big/milk", "flour/big/tofu" })
    eq({ mine.recipes[1].product, mine.recipes[2].product, mine.recipes[3].product, mine.recipes[4].product }, { 1, 2, 1, 2 })
    eq({ mine.recipes[1].label, mine.recipes[1].gives[1].name, mine.recipes[1].gives[2].name }, { "Milk", "milk", "flour" })
    eq(names(read(nil, own, { Features = { choices = false } })), { "flour/3/milk", "flour/big/milk" })
end)

test("what a round can give is listed once, with how likely it is", function()
    local mine = read(nil, {
        gives = { { item = "a", count = { 1, 2 } }, { oneOf = { { item = "b", weight = 60 }, { item = "a", weight = 30 }, { nothing = true, weight = 10 } }, chance = 50 } },
        bonus = { { item = "c", chance = 10 }, { item = "b", chance = 100 } },
    })
    local out = {}
    for i, thing in ipairs(mine.recipes[1].outs) do
        out[i] = ("%s %d-%d %g %s"):format(thing.name, thing.least, thing.most, thing.chance, tostring(thing.bonus))
    end
    eq(out, { "a 1-3 100 nil", "b 1-2 100 nil", "c 1-1 10 true" })
    eq(#read(nil, { bonus = { { item = "c" } } }, { Features = { bonus = false } }).recipes[1].outs, 1)
end)

test("wrong weights, rates and choices are named with the file, and the others still work", function()
    local mine = complains("mill.lua: place mill: recipe flour: gives 1 part 2: weight has to be", { file = "mill.lua" }, { gives = { { oneOf = { { item = "a", weight = 1 }, { item = "b", weight = 0 } } } } })
    eq(mine, nil)
    for _, weight in ipairs({ -1, 1 / 0, "much" }) do
        complains("weight has to be", nil, { gives = { { oneOf = { { item = "a", weight = 1 }, { item = "b", weight = weight } } } } })
    end
    complains("oneOf needs two parts", nil, { gives = { { oneOf = { { item = "a", weight = 1 } } } } })
    complains("chance has to be", nil, { gives = { { oneOf = { { item = "a", weight = 1 }, { item = "b", weight = 1 } }, chance = 120 } } })
    complains("there is no option wieght", nil, { gives = { { oneOf = { { item = "a", weight = 1, wieght = 2 }, { item = "b", weight = 1 } } } } })
    complains("there is no option chnace", nil, { gives = { { item = "a", chnace = 2 } } })
    complains("bonusFull has to be", nil, { bonusFull = "wait" })
    eq(names(complains("rate 2: needs takes", nil, { rates = { RATES[1], { takes = {} }, RATES[2] } })), { "flour/3", "flour/25" })
    eq(names(complains("there are two called flour/3", nil, { rates = { RATES[1], RATES[1] } })), { "flour/3" })
    eq(names(complains("choice 1: needs gives", nil, { choices = { { name = "a", gives = {} }, { name = "b", gives = { { item = "b" } } } } })), { "flour/b" })
end)

test("without the arrows it is the first thing somebody may make, with all its rates", function()
    local mine = read({ recipes = { recipe({ name = "gold", jobs = "miner" }), { name = "rice", rates = RATES }, recipe() } })
    local function may(on, job)
        local out = {}
        for i, one in ipairs(ProcessBook.choices({ arrows = on }, mine, job, 0)) do
            out[i] = one.name
        end
        return out
    end
    eq(may(false, "none"), { "rice/3", "rice/25" })
    eq(may(false, "miner"), { "gold" })
    eq(may(true, "none"), { "rice/3", "rice/25", "flour" })
end)

test("a level gives nothing extra when extras are off", function()
    eq(read(nil, { skill = { name = "farmer", extra = 5, faster = 1 } }, { Features = { extras = false } }).recipes[1].skill.extra, nil)
end)

test("a mistake is named, and what is left still works", function()
    complains("there is no option pionts", { pionts = 1 })
    complains("there is no option takse", nil, { takse = 1 })
    eq(complains("way has to be", { way = "fast" }), nil)
    eq(complains("duration has to be", nil, { duration = 10 }), nil)
    eq(complains("most has to be", nil, { most = 0 }), nil)
    eq(complains("needs takes", nil, { takes = {} }), nil)
    eq(complains("needs gives", nil, { gives = { { item = "a" }, { count = 1 } } }), nil)
    eq(complains("is a weapon", nil, { gives = { { weapon = "WEAPON_PISTOL" } } }), nil)
    complains("faster has to be", nil, { boosts = { { item = "card" } } })
    complains("there is no grinder", nil, { effects = { work = "grinder" } })
    eq(complains("furnaces has to be", { way = "furnace", furnaces = 9 }).furnaces, 1)
    eq(complains("a chain needs", { way = "chain", stations = { { points = vector3(1, 2, 3) } } }), nil)
    complains("there is no icon", { way = "chain", stations = { { points = vector3(1, 2, 3), icon = "x" }, { points = vector3(1, 2, 3) } } })
    local book = ProcessBook.new(config({ place(), place(), { way = "hand" }, place({ name = "other", recipes = { recipe(), recipe(), recipe({ name = "bran" }) } }) }))
    eq({ #book.places, #book.place("other").recipes, #book.problems }, { 2, 2, 3 })
end)

test("a rule nobody can read leaves the place or the recipe out, it never opens it", function()
    for text, over in pairs({
        ["open 1"] = { open = { { from = "25:00" } } }, ["police has to be"] = { police = "two" }, ["gang has to be"] = { gang = 5 },
        ["people has to be"] = { people = 0 }, ["bucket has to be"] = { bucket = "vip" },
    }) do
        eq(complains(text, over), nil, text)
    end
    for text, own in pairs({
        ["breaks has to be"] = { tools = { { item = "hammer", breaks = 200 } } }, ["skill has to look"] = { skill = { level = 5 } },
        ["skill: level has to be"] = { skill = { name = "farmer", level = "ten" } }, ["fuel has to look"] = { fuel = { count = 1 } },
    }) do
        eq(complains(text, { way = "furnace" }, own), nil, text)
    end
    eq(#complains("there is no option lable", nil, { tools = { { item = "hammer", lable = "Hammer" } } }).recipes, 1, "a name that is not known changes no rule")
    eq(#complains("faster has to be", nil, { boosts = { { item = "card" } } }).recipes, 1, "less speed opens nothing")
    eq(read({ open = { { from = "25:00" } }, police = "two" }, nil, { Features = { hours = false, police = false } }) ~= nil, true, "what is off is not looked at")
end)

test("more extra than there can be is said", function()
    eq(complains("extra ends at 50", nil, { extra = 80 }).recipes[1].extra, 50)
end)

test("the order does not follow the order of the files", function()
    local one = ProcessBook.new(config({ place({ name = "b" }), place({ name = "a" }) }))
    local two = ProcessBook.new(config({ place({ name = "a" }), place({ name = "b" }) }))
    eq({ one.places[1].name, two.places[1].name, one.place("b").index }, { "a", "a", 2 })
end)
