function vector3(x, y, z) return { x = x, y = y, z = z } end

for _, name in ipairs({ "check", "features", "poses", "rules", "book", "forbid" }) do
    load_module(("raven_hold/shared/domain/%s.lua"):format(name))
end

local said

local function say(text, ...)
    said[#said + 1] = text:format(...)
end

local function features(raw)
    said = {}
    return HoldFeatures.read(raw, say)
end

local ALL <const> = features({})

local function pose(change)
    local out = { key = "arms", who = "alive", distance = 2.0, carried = { dict = "d", clip = "c", flag = 33, pos = vector3(0, 0, 0), rot = vector3(0, 0, 0) } }
    for key, value in pairs(change or {}) do
        out[key] = value
    end
    return out
end

local function poses(list, given)
    said = {}
    return HoldPoses.read(list, given or ALL, say)
end

test("true takes the defaults, a table changes them, a missing one is on except rot", function()
    local out = features({ living = { seconds = 9 }, takeover = true, free = false })
    eq(out.living, { seconds = 9, again = 10 })
    eq(out.takeover, { pause = 5, jobs = true })
    eq(out.free, false)
    eq(out.menu, {})
    eq(out.rot, false)
    eq(features({ rot = true }).rot, { after = 600, every = 2, loss = 5, least = 110, shake = true })
    eq(said, {})
end)

test("mistakes in the features are told and never turn something on", function()
    local out = features({ manu = true, living = { seconds = "six", agian = 3 }, takeover = "yes", rot = 1 })
    eq(out.living.seconds, 6)
    eq({ out.takeover, out.rot }, { false, false })
    table.sort(said)
    eq(#said, 5)
    eq(said[1], "does not know manu")
    out = features("all")
    for name, value in pairs(out) do
        eq(value, false, name)
    end
end)

test("a pose that is left out keeps its number free", function()
    local out = poses({ pose({ key = "a" }), pose({ key = "b", enabled = false }), pose({ key = "c", who = "every" }), pose({ key = "d" }) })
    eq({ out.byIndex[1].key, out.byIndex[2], out.byIndex[3], out.byIndex[4].key }, { "a", nil, nil, "d" })
    eq(#out.list, 2)
    eq(#said, 1)
end)

test("mistakes in the poses are told", function()
    local cases = {
        pose({ key = "two words" }), pose({ distance = 0 }), pose({ distance = 0 / 0 }), pose({ carried = false }),
        pose({ carried = { dict = "d", clip = "c", pos = vector3(0, 0, 0) } }), "arms",
    }
    for i, entry in ipairs(cases) do
        eq({ #poses({ entry }).list, #said }, { 0, 1 }, "case " .. i)
    end
    eq({ #poses({ pose(), pose() }).list, #said }, { 1, 1 }, "twice")
    eq({ #poses({ pose({ hand = true, carrier = { dict = "d" } }) }).list, #said }, { 1, 2 })
    eq({ #poses(nil).list, #said }, { 0, 1 })
end)

test("features take poses away, a pose for both keeps the other half", function()
    local list = { pose({ key = "a", who = "dead", vehicle = true }), pose({ key = "b" }), pose({ key = "c", who = "any" }) }
    local out = poses(list, features({ living = false, vehicle = false }))
    eq({ #out.list, out.byKey.b, out.byKey.a.vehicle, out.byKey.c.alive, out.byKey.c.dead }, { 2, nil, false, false, true })
    eq(poses({ pose({ vehicle = true }) }).byKey.arms.vehicle, false, "the living never go along")
end)

test("a pose for handcuffs is never the first one that fits, and only for the living", function()
    local out = poses({ pose({ key = "a", cuffed = true }), pose({ key = "b" }) })
    eq({ HoldPoses.find(out, nil, false).key, HoldPoses.find(out, "a", false).key }, { "b", "a" })
    eq(poses({ pose({ key = "a", cuffed = true }), pose({ key = "b" }) }, features({ living = false })).byKey.a.alive, true)
    eq({ #poses({ pose({ cuffed = true, who = "any" }) }).list, #said }, { 0, 1 })
end)

test("a pose is found by key, by number or by who it is for", function()
    local out = poses({ pose({ key = "a", who = "dead" }), pose({ key = "b" }) })
    eq(HoldPoses.find(out, "b", true).key, "b")
    eq(HoldPoses.find(out, 1, false).key, "a")
    eq(HoldPoses.find(out, nil, false).key, "b")
    eq(HoldPoses.find(out, nil, true).key, "a")
    eq(HoldPoses.find(out, "z", true), nil)
end)

test("jobs are a list, a table of grades or both", function()
    said = {}
    local jobs = HoldCheck.jobs({ "ambulance", police = 2, bad = "x", 5 }, say)
    eq(jobs, { ambulance = 0, police = 2 })
    eq(#said, 2)
    eq(HoldRules.inJobs(jobs, { job = "police", grade = 1 }, true), false)
    eq(HoldRules.inJobs(jobs, { job = "police", grade = 2 }, true), true)
    eq(HoldRules.inJobs(jobs, { job = "police", grade = 2, onDuty = false }, true), false)
    eq(HoldRules.inJobs(jobs, { job = "police", grade = 2, onDuty = false }, false), true)
    eq(HoldRules.inJobs(jobs, {}, false), false)
end)

test("a distance that is no number is too far", function()
    local one = poses({ pose() }).byKey.arms
    local side = { bucket = 0 }
    eq(HoldRules.start(one, side, side, 3.5, 1.5), nil)
    eq(HoldRules.start(one, side, side, 3.6, 1.5), "too_far")
    eq(HoldRules.start(one, side, side, 0 / 0, 1.5), "too_far")
end)

test("zones are spheres, and a wrong one is told", function()
    said = {}
    local zones = HoldRules.zones({ { coords = vector3(0, 0, 0), radius = 5 }, { coords = vector3(0, 0, 0) }, 7 }, say)
    eq({ #zones, #said }, { 1, 2 })
    eq(HoldRules.inZone(zones, vector3(3, 0, 4)), true)
    eq(HoldRules.inZone(zones, vector3(3, 0, 4.1)), false)
end)

test("numbers of the config fall back when they do not fit", function()
    said = {}
    eq(HoldCheck.numbers({ check = 5, gapp = 1 }, { check = { 1000, 200, 10000 } }, say), { check = 1000 })
    eq(#said, 2)
end)

test("keys and controls that do not fit are told", function()
    said = {}
    local keys = HoldCheck.keys({ menu = { command = "lift", key = 5 }, body = { command = "two words" }, extra = {} }, say)
    eq(keys.menu, { command = "lift", key = "" })
    eq(keys.body, { command = "carrybody", key = "" })
    eq(keys.accept, { command = "carryaccept", key = "E" })
    eq(#said, 5)
    said = {}
    eq(HoldCheck.controls({ hands = { 24, "x", 25 }, carried = 5, feet = {} }, say), { hands = { 24, 25 }, carried = {}, asked = {} })
    eq(#said, 3)
end)

test("a player is forbidden until the last resource takes it back", function()
    local list = HoldForbid.new()
    list.set(1, "a", true)
    list.set(1, "b", true)
    list.set(2, "a", true)
    list.set(1, "a", false)
    list.set(3, "a", false)
    eq({ list.has(1), list.has(2), list.has(3) }, { true, true, false })
    list.drop("a")
    eq({ list.has(1), list.has(2) }, { true, false })
    list.forget(1)
    eq(list.has(1), false)
end)

test("the book lets nobody into two carryings or two questions", function()
    local book = HoldBook.new()
    local one = book.begin(1, 2, {}, true, 0)
    eq(book.begin(1, 3, {}, true, 0), nil)
    eq(book.begin(3, 2, {}, true, 0), nil)
    eq(book.begin(2, 3, {}, true, 0), nil)
    eq(book.begin(3, 1, {}, true, 0), nil)
    eq(book.begin(4, 4, {}, true, 0), nil)
    eq({ book.finish(one), book.finish(one), book.empty() }, { true, false, true })
    local two = book.begin(1, 2, {}, true, 0)
    eq({ book.finish(one), book.lasts(two) }, { false, true }, "an old one does not end the new one")
    local ask = book.ask(1, 2, {}, 5)
    eq({ book.ask(3, 1, {}, 5), book.ask(2, 3, {}, 5) }, {})
    eq({ book.close(ask), book.close(ask) }, { true, false })
    book.rest(1, 2, 100)
    eq({ book.rests(1, 2, 99), book.rests(2, 1, 99), book.rests(1, 2, 100) }, { true, false, false })
end)

test("every code of the rules has a text", function()
    load_module("raven_hold/config/config.general.lua")
    load_module("raven_hold/config/config.locale.lua")
    local texts = Config.Locale
    for _, file in ipairs({ "shared/domain/rules.lua", "server/holds.lua", "server/questions.lua", "server/main.lua", "client/main.lua" }) do
        local code = __read("raven_hold/" .. file)
        for _, pattern in ipairs({ 'return "([%w_]+)"', 'return false, "([%w_]+)"', 'return true, "([%w_]+)"', 'say%("([%w_]+)"', 'Notify%([%w_%.]+, "([%w_]+)"' }) do
            for key in code:gmatch(pattern) do
                local reason = key == "uncuffed" or key == "carrier_dead" or key == "vehicle" or key == "apart" or key == "woke_up" or key == "died"
                assert(texts[key] or reason, ("%s uses %s"):format(file, key))
            end
        end
    end
end)
