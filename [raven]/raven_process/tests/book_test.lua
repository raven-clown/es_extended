vector3 = function(x, y, z)
    return { x = x, y = y, z = z }
end

GetConvar = function(_, value)
    return value
end

load_module("raven_lib/shared/domain/things.lua")
load_module("raven_process/shared/domain/book.lua")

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
    for _, name in ipairs({ "fish_table", "foundry", "rice_mill", "smelter", "soy_press" }) do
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
        ways[mine.way] = mine.name
    end
    eq(ways, { hand = "fish_table", steady = "rice_mill", batch = "soy_press", furnace = "smelter", chain = "foundry" })
    eq(book.place("foundry").stations[2].icon, "flame")
    eq(book.place("smelter").recipes[1].fuel, { kind = "item", name = "mat_wood", count = 1, every = 5 })
end)

test("every way and every part can be turned off", function()
    for _, way in ipairs(ProcessBook.WAYS) do
        local book = shipped(function(c)
            c.Features[way] = false
        end)
        eq(#book.places, 4, way)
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

test("a mistake is named, and what is left still works", function()
    complains("there is no option pionts", { pionts = 1 })
    complains("there is no option takse", nil, { takse = 1 })
    eq(complains("way has to be", { way = "fast" }), nil)
    eq(complains("duration has to be", nil, { duration = 10 }), nil)
    eq(complains("most has to be", nil, { most = 0 }), nil)
    eq(complains("needs takes", nil, { takes = {} }), nil)
    eq(complains("needs gives", nil, { gives = { { item = "a" }, { count = 1 } } }), nil)
    eq(complains("is a weapon", nil, { gives = { { weapon = "WEAPON_PISTOL" } } }), nil)
    complains("breaks has to be", nil, { tools = { { item = "hammer", breaks = 200 } } })
    complains("faster has to be", nil, { boosts = { { item = "card" } } })
    complains("there is no grinder", nil, { effects = { work = "grinder" } })
    eq(complains("furnaces has to be", { way = "furnace", furnaces = 9 }).furnaces, 1)
    eq(complains("a chain needs", { way = "chain", stations = { { points = vector3(1, 2, 3) } } }), nil)
    complains("there is no icon", { way = "chain", stations = { { points = vector3(1, 2, 3), icon = "x" }, { points = vector3(1, 2, 3) } } })
    local book = ProcessBook.new(config({ place(), place(), { way = "hand" }, place({ name = "other", recipes = { recipe(), recipe(), recipe({ name = "bran" }) } }) }))
    eq({ #book.places, #book.place("other").recipes, #book.problems }, { 2, 2, 3 })
end)

test("the order does not follow the order of the files", function()
    local one = ProcessBook.new(config({ place({ name = "b" }), place({ name = "a" }) }))
    local two = ProcessBook.new(config({ place({ name = "a" }), place({ name = "b" }) }))
    eq({ one.places[1].name, two.places[1].name, one.place("b").index }, { "a", "a", 2 })
end)
