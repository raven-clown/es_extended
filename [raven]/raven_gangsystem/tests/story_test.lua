load_module("raven_gangsystem/shared/domain/text.lua")
load_module("raven_gangsystem/shared/domain/story.lua")
Config = {}
load_module("raven_gangsystem/config/config.story.lua")

local Story, Text, rules = GangStory, GangText, Config.Story
local NOW <const> = 1800000000
local HOUR <const> = 3600

local function read(given, story, now)
    return Story.read(given, story, rules, now or NOW, Text.clean)
end

local function made(more)
    local story = { id = 1, a = 10, b = 20, state = Story.RUNNING, sa = 0, sb = 0, name = "Old debts", fights = 9, need = 5, count = "", place = "", stake = 0, from = NOW, till = NOW + 4 * HOUR, created = NOW }
    for key, value in pairs(more or {}) do story[key] = value or nil end
    return story
end

test("a contract takes from the config what nobody wrote", function()
    local story = read({ name = "  Old   debts " })
    eq({ story.name, story.fights, story.need, story.count, story.stake, story.from, story.till }, { "Old debts", 9, 5, "", 0, NOW, NOW + 4 * 86400 })
end)

test("odd values in a contract are named", function()
    for _, case in ipairs({
        { { name = "x" }, "bad_story_name" }, { { name = 7 }, "bad_story_name" }, { { name = "Debts", fights = 0 }, "bad_fights" }, { { name = "Debts", fights = 1.5 }, "bad_fights" },
        { { name = "Debts", need = -1 }, "bad_need" }, { { name = "Debts", need = "5" }, "bad_need" }, { { name = "Debts", place = ("x"):rep(121) }, "bad_story_text" },
        { { name = "Debts", stake = -1 }, "bad_stake" }, { { name = "Debts", stake = 0 / 0 }, "bad_stake" }, { { name = "Debts", stake = 2000000000 }, "bad_stake" },
        { { name = "Debts", from = NOW - HOUR }, "bad_from" }, { { name = "Debts", from = NOW + HOUR, till = NOW + HOUR }, "bad_till" }, { { name = "Debts", till = 1 }, "bad_till" },
    }) do
        eq({ read(case[1]) }, { nil, case[2] })
    end
    eq({ read("Debts") }, { nil, "failed" })
    eq(read({ name = "Debts", need = 0 }).need, nil)
end)

test("a running contract keeps its start, and points that are there still have to be reached", function()
    local story = made({ sa = 3 })
    eq(read({ from = NOW + HOUR }, story).from, NOW)
    eq({ read({ need = 3 }, story) }, { nil, "bad_need" })
    eq(read({ need = 4 }, story).need, 4)
    --@ In the last minute the name can still change
    eq(read({ name = "New name" }, story, NOW + 4 * HOUR - 10).till, story.till)
end)

test("states go only where they can", function()
    local W, R, P, E, C = Story.WAITING, Story.RUNNING, Story.PAUSED, Story.ENDED, Story.CANCELLED
    local fine = { [W] = { R, C }, [R] = { P, E, C }, [P] = { R, E, C }, [E] = { R }, [C] = {} }
    for from, list in pairs(fine) do
        local can = {}
        for _, to in ipairs(list) do can[to] = true end
        for to = W, C do
            eq(Story.move(made({ state = from }), to) == nil, can[to] == true, from .. " to " .. to)
        end
    end
    eq(Story.move(made({ state = E, sa = 5 }), R), "story_decided")
end)

test("a pause moves the end by as much", function()
    local story = made({ state = Story.PAUSED, paused = NOW + HOUR })
    eq(Story.till(story, NOW + 3 * HOUR), story.till + 2 * HOUR)
    eq((Story.moved(story, Story.RUNNING, NOW + 3 * HOUR)), { state = Story.RUNNING, till = story.till + 2 * HOUR, paused = false, at = false })
    eq((Story.moved(made(), Story.PAUSED, NOW + 5)), { state = Story.PAUSED, paused = NOW + 5, at = false })
    eq(select(2, Story.moved(made({ state = Story.ENDED }), Story.RUNNING, NOW + 5 * HOUR)), "story_late")
end)

test("a paused story that ends keeps the time of its pause", function()
    local story = made({ state = Story.PAUSED, paused = NOW + HOUR })
    eq((Story.moved(story, Story.ENDED, NOW + 9 * HOUR)), { state = Story.ENDED, till = story.till + 8 * HOUR, paused = false, at = NOW + 9 * HOUR })
end)

test("lower limits in the config do not stop a change of an old contract", function()
    local story, less = made({ stake = 5000, place = ("x"):rep(100) }), {}
    for key, value in pairs(rules) do less[key] = value end
    less.stake, less.text = 1000, 50
    eq(Story.read({ name = "New name" }, story, less, NOW, Text.clean).name, "New name")
    eq(select(2, Story.read({ stake = 5001 }, story, less, NOW, Text.clean)), "bad_stake")
    eq(select(2, Story.read({ place = ("y"):rep(51) }, story, less, NOW, Text.clean)), "bad_story_text")
end)

test("the longest time of the config fits into a contract", function()
    eq(read({ name = "Debts", from = false, till = NOW + 3600 + 365 * 86400 }) ~= nil, true)
end)

test("a story starts and ends by itself, a paused one does not", function()
    eq({ Story.next(made({ state = Story.WAITING, from = NOW + 9 })) }, { NOW + 9, Story.RUNNING })
    eq({ Story.next(made()) }, { NOW + 4 * HOUR, Story.ENDED })
    eq(Story.next(made({ state = Story.PAUSED })), nil)
end)

test("points stay between nothing and the winning ones, for one gang only", function()
    local story = made({ sa = 1 })
    for _, points in ipairs({ { -1, 0 }, { 6, 0 }, { 1.5, 0 }, { "2", 0 }, { nil, 0 }, { 5, 5 } }) do
        eq(Story.score(story, points[1], points[2]), "bad_score")
    end
    eq({ Story.score(story, 1, 0), Story.score(story, 5, 4) }, { "same", nil })
    eq(Story.score(made({ state = Story.WAITING }), 1, 0), "story_waits")
    eq(Story.score(made({ state = Story.CANCELLED }), 1, 0), "story_state")
    eq(Story.score(made({ need = false }), 7, 7), nil)
end)

test("more points win, as many are a draw", function()
    local over = Story.ENDED
    eq({ Story.result(made({ state = over, sa = 5, sb = 2 }), 10), Story.result(made({ state = over, sa = 5, sb = 2 }), 20) }, { "won", "lost" })
    eq({ Story.result(made({ state = over, sa = 2, sb = 2 }), 10), Story.winner(made({ state = over, sa = 2, sb = 2 })) }, { "draw", nil })
    eq({ Story.result(made({ state = Story.CANCELLED, sa = 4 }), 10), Story.result(made(), 10) }, { "cancelled", nil })
end)

local function over(id, sa, sb, more)
    local story = made({ id = id, state = Story.ENDED, sa = sa, sb = sb, at = NOW + id })
    for key, value in pairs(more or {}) do story[key] = value end
    return story
end

local ALL <const> = { days = 0, last = 7 }

test("draws and cancelled stories do not count for the rate but are in the row", function()
    local ledger = Story.ledger()
    ledger:put(over(1, 5, 1))
    ledger:put(over(2, 1, 5))
    ledger:put(over(3, 5, 1))
    ledger:put(over(4, 2, 2))
    ledger:put(over(5, 0, 0, { state = Story.CANCELLED }))
    local mine = ledger:record(10, ALL, NOW)
    eq({ mine.won, mine.lost, mine.draw, mine.cancelled, mine.last, math.floor(mine.rate * 100) }, { 2, 1, 1, 1, "wlwdc", 66 })
    eq(ledger:record(20, ALL, NOW).last, "lwldc")
    eq(ledger:record(30, ALL, NOW).rate, nil)
end)

test("a corrected story counts again, once and in its place", function()
    local ledger = Story.ledger()
    ledger:put(over(1, 5, 1))
    ledger:put(over(2, 5, 1))
    eq(ledger:record(10, ALL, NOW).last, "ww")
    ledger:put(over(1, 1, 5))
    eq({ ledger:record(10, ALL, NOW).last, #ledger.list }, { "lw", 2 })
    ledger:put(made({ id = 2, sa = 4, sb = 1 }))
    eq({ ledger:record(10, ALL, NOW).last, ledger:busy(10), ledger:busy(20), #ledger.list }, { "l", 1, 1, 1 })
    ledger:put(over(2, 5, 1))
    eq({ ledger:busy(10), ledger:record(10, ALL, NOW).won }, { 0, 1 })
end)

test("only the last days count when the config says so", function()
    local ledger, last = Story.ledger(), { days = 30, last = 7 }
    local late = NOW + 30 * 86400
    ledger:put(over(1, 5, 1))
    ledger:put(over(HOUR, 1, 5))
    eq({ ledger:record(10, last, NOW + HOUR).won, ledger:record(10, last, late).won, ledger:record(10, last, late + 1).won }, { 1, 1, 0 })
    ledger:aged(last, NOW + HOUR)
    eq(ledger:ages(last, NOW + HOUR), late + 1)
    eq({ ledger:aged(last, late), ledger:aged(last, late + 1), ledger:aged(last, late + 1) }, { {}, { 10, 20 }, {} })
    eq({ ledger:ages(last, late + 1), ledger:ages(last, late + HOUR), ledger:ages(ALL, NOW) }, { late + HOUR, nil, nil })
end)

test("pages go from the newest to the oldest without a gap", function()
    local ledger = Story.ledger()
    for i = 1, 5 do ledger:put(over(i, 5, 1, { b = i == 3 and 30 or 20 })) end
    local function at(id) return { at = NOW + id, id = id } end
    eq({ ledger:page(nil, nil, 2) }, { { 5, 4 }, at(4) })
    eq({ ledger:page(nil, at(4), 2) }, { { 3, 2 }, at(2) })
    eq({ ledger:page(nil, at(2), 2) }, { { 1 }, false })
    eq({ ledger:page({ [20] = true }, at(4), 5) }, { { 2, 1 }, false })
    --@ The last one of the page goes on in the meantime
    ledger:put(made({ id = 4 }))
    eq({ ledger:page(nil, at(4), 5) }, { { 3, 2, 1 }, false })
end)
