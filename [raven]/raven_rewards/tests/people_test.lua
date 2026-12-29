load_module("raven_rewards/tests/world.lua")
local W = _G.W
local ANNA <const> = "char1:anna"
local MONDAY <const> = 20815

local function begin(change)
    W.fresh()
    W.change, W.setup = nil, nil
    W.boot(change or function() end)
end

local function look(playerId)
    local _, page = W.click(playerId, "look")
    return page
end

local function clean()
    eq({ W.errors, W.console }, { {}, {} })
end

local function near(value, wanted, slack)
    assert(math.abs(value - wanted) <= (slack or 3), ("expected about %s, got %s"):format(wanted, value))
end

test("the time goes on over leaving and coming back, away does not count", function()
    begin()
    W.enter(1, ANNA)
    W.run(600000)
    W.quit(1)
    W.run(900000)
    eq(next(RewardPeople.all()), nil)
    near(W.days.anna[MONDAY], 600)
    W.enter(5, ANNA)
    W.run(300000)
    near(look(5).seconds, 900)
    clean()
end)

test("leaving and coming back at once loses nothing and counts nothing twice", function()
    begin()
    W.enter(1, ANNA)
    for i = 1, 20 do
        W.run(60000)
        W.quit(1)
        W.enter(1, ANNA)
        W.run(i % 3)
    end
    near(look(1).seconds, 1200, 25)
    clean()
end)

test("a crash only loses the time since the last round, a restart none", function()
    begin()
    W.enter(1, ANNA)
    W.run(1000000)
    W.restart()
    near(look(1).seconds, 1000)
    W.run(320000)
    W.crash()
    W.enter(1, ANNA)
    W.run(100)
    near(look(1).seconds, 1300, 25)
    clean()
end)

test("a stop sends everything at once, also what was still being written", function()
    begin()
    for i = 1, 1000 do
        W.enter(i, "char1:p" .. i)
    end
    W.run(240000)
    local days, streaks = {}, {}
    --@ A resource that stops never gets an answer
    local function sent(list)
        return function(rows)
            for _, row in ipairs(rows) do
                list[row[1]] = true
            end
            coroutine.yield({})
        end
    end
    Config.DatabaseSaveDays, Config.DatabaseSavePeople = sent(days), sent(streaks)
    W.run(100000)
    W.fire("onResourceStop", "raven_rewards")
    local count = { 0, 0 }
    for i, list in ipairs({ days, streaks }) do
        for _ in pairs(list) do
            count[i] = count[i] + 1
        end
    end
    eq(count, { 1000, 1000 })
end)

test("time over midnight belongs to both days", function()
    begin()
    W.hours(23)
    W.enter(1, ANNA)
    W.hours(3)
    local page = look(1)
    near(page.seconds, 7200)
    near(page.left, 22 * 3600)
    near(page.played, 10800)
    eq({ page.days, page.streak }, { 2, 2 })
    W.quit(1)
    W.run(3000)
    near(W.days.anna[MONDAY], 3600)
    near(W.days.anna[MONDAY + 1], 7200)
    clean()
end)

test("somebody who stays for days without a look has every day", function()
    begin()
    W.enter(1, ANNA)
    W.hours(24 * 3 + 1)
    eq({ look(1).days, look(1).streak }, { 4, 4 })
    --@ The first of January begins a new round, the days in a row go on
    W.hours(24)
    eq({ look(1).days, look(1).streak, look(1).length }, { 1, 5, 31 })
    clean()
end)

test("a database that is away at the start counts from when they came", function()
    W.fresh()
    W.away = true
    W.boot(function() end)
    W.enter(1, ANNA)
    W.run(600000)
    local ok, page, why = W.click(1, "look")
    eq({ ok, page, why }, { false, false, "not_ready" })
    W.away = nil
    W.run(20000)
    near(look(1).seconds, 620)
    eq(W.errors, {})
end)

test("time of somebody who left while the database was away is written later", function()
    begin()
    W.enter(1, ANNA)
    W.run(1000)
    W.away = true
    W.run(600000)
    W.quit(1)
    W.enter(2, "char1:ben")
    W.run(400000)
    W.quit(2)
    W.run(5000)
    W.away = nil
    W.run(310000)
    near(W.days.anna[MONDAY], 601)
    near(W.days.ben[MONDAY], 400)
    eq({ W.errors, next(RewardPeople.all()) }, { {}, nil })
end)

test("a clock that goes back gives no day and no reward twice", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(25.5)
    eq({ (W.click(1, "claim", 1, 60, 0)), look(1).streak }, { true, 2 })
    W.skew = -86400
    W.hours(1)
    local ok, _, why = W.click(1, "claim", 2, 2, 0)
    eq({ ok, look(1).streak }, { false, 2 })
    assert(why == "not_yet", why)
    W.skew = 0
    eq({ select(3, W.click(1, "claim", 1, 60, 0)) }, { "had" })
    eq({ look(1).streak, anna.items.bread }, { 2, 4 })
    clean()
end)

test("a clock that was years ahead does not stop the days for good", function()
    begin()
    W.enter(1, ANNA)
    W.run(1000)
    W.skew = 86400 * 900
    W.run(400000)
    W.skew = 0
    W.hours(24)
    eq(look(1).streak, 2)
    W.quit(1)
    W.crash()
    W.enter(1, ANNA)
    W.run(100)
    eq(look(1).streak, 2)
    clean()
end)

test("standing still counts, until the feature is on", function()
    begin()
    W.enter(1, ANNA)
    W.hours(2)
    local page = look(1)
    near(page.seconds, 7200)
    eq(page.still, false)
    begin(function(config)
        config.Features.idle = { minutes = 10, meters = 2 }
    end)
    local anna = W.enter(1, ANNA)
    W.hours(2)
    page = look(1)
    near(page.seconds, 600, 11)
    eq(page.still, true)
    anna.coords = vector3(1.0, 0.0, 0.0)
    W.run(60000)
    near(look(1).seconds, 600, 11)
    for i = 1, 60 do
        anna.coords = vector3(i * 5.0, 0.0, 0.0)
        W.run(60000)
    end
    near(look(1).seconds, 4200, 25)
    clean()
end)

test("a least time holds the day back until it is reached", function()
    begin(function(config)
        config.Day.least = 30
    end)
    W.enter(1, ANNA)
    W.run(1700000)
    eq({ look(1).days, look(1).streak }, { 0, 0 })
    W.run(120000)
    eq({ look(1).days, look(1).streak }, { 1, 1 })
    clean()
end)

test("a config that changed keeps what was taken", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(2.1)
    W.click(1, "claim", 1, 60, 0)
    W.change = function(config)
        table.insert(config.Today, 1, { minutes = 30, give = { item = "water" } })
        config.Today[2].give = { item = "gold", count = 9 }
    end
    W.restart()
    eq({ select(3, W.click(1, "claim", 1, 60, 0)) }, { "had" })
    eq({ (W.click(1, "claim", 1, 30, 0)), anna.items.bread, anna.items.water, anna.items.gold }, { true, 4, 1, nil })
    clean()
end)

test("old rows go, by the days of the config", function()
    begin()
    W.run(70000)
    eq(W.cleaned, MONDAY - 200)
    clean()
end)

test("two thousand players come, stay, claim and leave with few commands", function()
    begin()
    for i = 1, 2000 do
        W.enter(i, "char1:p" .. i)
    end
    local before, began = W.queries, os.clock()
    W.run(1000)
    local came = W.queries - before
    before = W.queries
    local at = os.clock()
    W.hours(1.05)
    local stayed, spent = W.queries - before, os.clock() - at
    before, at = W.queries, os.clock()
    for i = 1, 2000 do
        W.send(i, "claim", 1, 60, 0)
    end
    W.run(20000)
    local claimed, busy = W.queries - before, os.clock() - at
    local given = 0
    for i = 1, 2000 do
        given = given + ((W.players[i].items.bread == 4) and 1 or 0)
    end
    before = W.queries
    for i = 1, 2000 do
        W.quit(i)
    end
    W.run(3000)
    print(("     2000 players: %d queries to come, %d in an hour (%.0f ms of Lua), %d for 2000 claims at once (%.0f ms), %d to leave, %.1f s in all"):format(
        came, stayed, spent * 1000, claimed, busy * 1000, W.queries - before, os.clock() - began))
    eq({ given, came, next(RewardPeople.all()) }, { 2000, 6000, nil })
    assert(stayed <= 12 * 11 + 60, "the hour took " .. stayed)
    assert(W.queries - before <= 25, "leaving took " .. (W.queries - before))
    clean()
end)
