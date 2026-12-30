local About = load_module("raven_logs/shared/domain/about.lua")
load_module("raven_logs/shared/domain/text.lua")
local Links = load_module("raven_logs/shared/domain/links.lua")

local function read(rule, data, actor)
    return { About.read(rule, data, actor) }
end

test("the first name that is there is the target, everything else is a link", function()
    local rule = { target = { "player", "target" }, refs = { bill = "bill", agency = "job" } }
    eq(read(rule, { target = "char1:b", bill = 12, agency = "police", amount = 5 }, 3), { "char1:b", { "job:police", "bill:12" } })
    eq(read(rule, { player = "char1:a", target = "char1:b", bill = 12.0 }, 3), { "char1:a", { "bill:12" } })
end)

test("who did it and an owner that is no player are not the target", function()
    local rule = { target = { "owner" }, refs = { account = "account" } }
    eq(read(rule, { owner = "char1:a", account = 1000001 }, "char1:a"), { nil, { "account:1000001" } })
    for _, owner in ipairs({ "job:police", "gang:12", "", 7, {} }) do
        eq((About.read(rule, { owner = owner }, 1)), nil)
    end
    eq((About.read(rule, { owner = "license:abc" }, 1)), "license:abc")
end)

test("odd data and rules that are off give nothing", function()
    eq(read(nil, { a = 1 }), { nil, {} })
    eq(read(false, { a = 1 }), { nil, {} })
    eq(read({ refs = { a = "x" } }, "text"), { nil, {} })
    eq(read({ refs = { a = "x", b = "y", c = "z", d = "w" } }, { a = 1.5, b = {}, c = "  ", d = true }), { nil, {} })
end)

test("a list in the data is a link for each, and a slip in the config breaks nothing", function()
    eq(read({ refs = { bills = "bill" } }, { bills = { 3, 5, {}, 3.5, "7" } }), { nil, { "bill:3", "bill:5", "bill:7" } })
    eq(read({ target = "player", refs = { a = true, [1] = "x", b = "y" } }, { player = "char1:b", a = 1, b = 2 }), { "char1:b", { "y:2" } })
    eq(read({ target = true, refs = "a" }, { a = 1 }), { nil, {} })
    local _, refs = About.read({ refs = { a = "x" } }, { a = ("a "):rep(20000) })
    eq(#refs[1] < 300, true)
end)

test("every rule of the config makes links the page can open", function()
    Config = {}
    load_module("raven_logs/config/config.general.lua")
    local checked = 0
    for category, rule in pairs(Config.About) do
        assert(Config.Categories[category], category .. " has no category")
        for name, kind in pairs(rule.refs or {}) do
            local _, refs = About.read(rule, { [name] = 12 }, 1)
            eq(Links.clean(refs), { kind .. ":12" })
            checked = checked + 1
        end
    end
    assert(checked > 15)
end)

test("processing, plants and trips open everything around them", function()
    Config = {}
    load_module("raven_logs/config/config.general.lua")
    eq(read(Config.About.process, { place = "quarry", recipe = "stone", rounds = 4 }, 3), { nil, { "process_place:quarry", "process_recipe:stone" } })
    eq(read(Config.About.garden, { plant = 41, kind = "corn" }, 3), { nil, { "plant:41" } })
    eq(read(Config.About.travel, { to = "airport", price = 500 }, 3), { nil, { "travel_place:airport" } })
end)

test("clothes: who got an outfit is the target, a lock is a link", function()
    Config = {}
    load_module("raven_logs/config/config.general.lua")
    eq(Config.Categories.clothes ~= nil, true)
    local rule = Config.About.clothes
    eq(read(rule, { target = "char1:b" }, "char1:a"), { "char1:b", {} })
    eq(read(rule, { part = "torso", piece = 55, colour = -1, sex = 0, lock = 12 }, 3), { nil, { "clothes_lock:12" } })
    eq(read(rule, { shop = "barber", parts = "hair", price = 40, account = "money" }, 3), { nil, {} })
end)
