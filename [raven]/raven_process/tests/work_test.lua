load_module("raven_process/tests/world.lua")

local function recipe(over)
    local out = { name = "flour", takes = { { item = "rice", count = 2 } }, gives = { { item = "flour", count = 1 } }, duration = 1000, most = 10, extra = 0 }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local function place(way, over, own)
    local out = { name = "mill", way = way, points = { W.at() }, helpers = false, recipes = { recipe(own) } }
    if way == "chain" then
        out.points = nil
        out.stations = { { points = { W.at() } }, { points = { W.at(20) } }, { points = { W.at(40) } } }
    end
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local live

local function start(way, over, own, items, change)
    W.fresh()
    W.character("anna", items or { rice = 20 })
    W.boot({ place(way, over, own) }, change)
    live = W.enter(1, "anna")
end

local function go(rounds)
    W.send(1, "start", 1, 1, 1, rounds or 10)
end

local function clean(where)
    eq(W.errors, {}, (where or "") .. " no errors")
    eq(W.out.getWork(1), nil, (where or "") .. " nobody works any more")
end

test("by hand one press is one round, however many are asked for", function()
    start("hand")
    go(10)
    eq(live.items, { rice = 20 }, "nothing happens before the time is over")
    W.run(1200)
    eq(live.items, { rice = 18, flour = 1 })
    W.run(5000)
    eq(live.items, { rice = 18, flour = 1 }, "and no second one")
    clean()
end)

test("continuous goes on until the goods are gone", function()
    start("steady", nil, nil, { rice = 7 })
    go(10)
    W.run(1200)
    eq(live.items, { rice = 5, flour = 1 }, "the product comes with every round")
    W.run(1100)
    eq(live.items, { rice = 3, flour = 2 })
    W.run(8000)
    eq(live.items, { rice = 1, flour = 3 })
    clean()
end)

test("a batch keeps the goods in the bag and pays everything at the end", function()
    start("batch")
    go(4)
    W.run(3500)
    eq(live.items, { rice = 20 })
    eq(W.out.getWork(1).done, 3)
    W.run(1000)
    eq(live.items, { rice = 12, flour = 4 })
    clean()
end)

test("a chain is paid at the last station", function()
    start("chain")
    go(3)
    W.run(1200)
    eq(live.items, { rice = 20 })
    W.send(1, "next")
    eq(W.said(1), "wrong_station", "still at the first one")
    live.coords = W.at(20)
    W.send(1, "next")
    W.run(1200)
    live.coords = W.at(40)
    W.send(1, "next")
    eq(live.items, { rice = 20 })
    W.run(1200)
    eq(live.items, { rice = 14, flour = 3 })
    clean()
end)

test("stopping in the middle of every way", function()
    for _, case in ipairs({
        { "hand", 500, { rice = 20 } }, { "steady", 2500, { rice = 16, flour = 2 } }, { "batch", 2500, { rice = 16, flour = 2 } }, { "chain", 1500, { rice = 20 } },
    }) do
        start(case[1])
        go(10)
        W.run(case[2])
        W.send(1, "stop")
        W.run(5000)
        eq(live.items, case[3], case[1])
        clean(case[1])
        go(1)
        eq(W.out.getWork(1) ~= nil, true, case[1] .. " can start again")
    end
end)

test("walking away, a car, dying, handcuffs, a search and another bucket end every way", function()
    local ways = { "hand", "steady", "batch", "chain" }
    for _, way in ipairs(ways) do
        for why, change in pairs({
            too_far = function() live.coords = W.at(8) end, vehicle = function() live.vehicle = 5 end, dead = function() live.dead = true end,
            guarded = function() live.guarded = true end, cuffed = function() live.cuffed = true end, no_access = function() live.bucket = 3 end,
        }) do
            start(way)
            go(5)
            W.run(200)
            change()
            W.run(9000)
            eq(live.items, { rice = 20 }, way .. " " .. why)
            eq(W.said(1), why == "cuffed" and "guarded" or why, way .. " " .. why)
            clean(way .. " " .. why)
            eq(W.flags, {}, "nobody is called a cheater for it")
            eq(W.reports, {})
        end
    end
end)

test("a batch pays what is done to who walks away, not to who dies", function()
    start("batch")
    go(5)
    W.run(2500)
    live.coords = W.at(8)
    W.run(3000)
    eq(live.items, { rice = 16, flour = 2 })
    start("batch")
    go(5)
    W.run(2500)
    live.dead = true
    W.run(3000)
    eq(live.items, { rice = 20 })
    clean()
end)

test("requests from far away start nothing and are reported", function()
    start("steady")
    live.coords = W.at(300)
    go()
    eq(W.out.getWork(1), nil)
    eq(#W.reports, 1)
    eq(W.reports[1][2], "process")
    live.coords = W.at(6)
    go()
    eq(W.said(1), "too_far")
    eq(#W.reports, 1, "a few steps too far is not cheating")
    W.run(3000)
    eq(live.items, { rice = 20 })
end)

test("odd numbers, unknown places and the wrong way are reported and do nothing", function()
    start("steady")
    local bad = {
        { 2, 1, 1, 1 }, { 1, 2, 1, 1 }, { 1, 1, 2, 1 }, { 1, 1, 1, 0 }, { 1, 1, 1, -5 }, { 1, 1, 1, 11 }, { 1, 1, 1, 1.5 }, { 1, 1, 1, math.huge }, { 1, 1, 1, 0 / 0 },
        { 0, 1, 1, 1 }, { true, 1, 1, 1 }, { 1, 1, 1 }, {}, { 1, {}, 1, 1 }, { 2 ^ 60, 1, 1, 1 },
    }
    for i, args in ipairs(bad) do
        W.send(1, "start", table.unpack(args, 1, 4))
        eq(#W.reports, i, "case " .. i)
        eq(W.out.getWork(1), nil)
    end
    W.send(1, "fill", 1, 1, 1, 1, 1)
    W.send(1, "take", 1, 1, 1)
    W.send(1, "open", 1, 1)
    eq(#W.reports, #bad + 3)
    eq(live.items, { rice = 20 })
end)

test("starting twice, or a second thing meanwhile, is one job", function()
    start("steady")
    for _ = 1, 5 do
        go(2)
    end
    W.run(6000)
    eq(live.items, { rice = 16, flour = 2 })
    eq(W.countOf("started"), 1)
end)

test("saying next too early or without a chain does nothing", function()
    start("chain")
    W.send(1, "next")
    go(1)
    live.coords = W.at(20)
    W.send(1, "next")
    W.run(500)
    W.send(1, "next")
    eq(W.countOf("next"), 0)
    W.run(1000)
    clean()
    eq(live.items, { rice = 20 })
    go(1)
    eq(W.said(1), "too_far", "a chain only starts at the first station")
end)

test("nobody skips a station and too long is too long", function()
    start("chain")
    go(1)
    W.run(1200)
    live.coords = W.at(40)
    W.send(1, "next")
    eq(W.said(1), "wrong_station")
    W.run(61000)
    eq(W.said(1), "too_late")
    eq(live.items, { rice = 20 })
    clean()
end)

test("not enough goods, no tool, a full bag and a limit are told and take nothing", function()
    for _, way in ipairs({ "hand", "steady", "batch", "chain" }) do
        start(way, nil, nil, { rice = 1 })
        go(5)
        eq(W.said(1), "missing", way)
        eq(live.items, { rice = 1 })
        start(way, nil, { tools = { "hammer" } })
        go(5)
        eq(W.said(1), "missing_tool", way)
        start(way, nil, { gives = { { item = "iron", count = 5 } } })
        live.max = 21
        go(5)
        eq(W.said(1), "full", way)
        start(way, nil, { gives = { { item = "gold", count = 6 } } })
        go(5)
        eq(W.said(1), "full", way)
        eq(live.items, { rice = 20 })
        clean(way)
    end
end)

test("goods that leave the bag during the round are not paid with", function()
    for _, way in ipairs({ "hand", "steady", "batch" }) do
        start(way)
        go(5)
        W.run(500)
        live.items = { rice = 1 }
        W.run(5000)
        eq(live.items, { rice = 1 }, way)
        clean(way)
    end
end)

test("a batch that lost some of its goods gives only what is left to pay for", function()
    start("batch")
    go(5)
    W.run(3500)
    live.items = { rice = 4 }
    W.run(3000)
    eq(live.items, { flour = 2 })
    clean()
end)

test("when the framework refuses a part everything goes back", function()
    for _, way in ipairs({ "hand", "steady", "batch" }) do
        start(way, nil, { takes = { { item = "rice", count = 2 }, { item = "wood", count = 1 } }, gives = { { item = "flour" }, { item = "bran" } } }, { rice = 10, wood = 5 })
        W.refuse = "give:bran"
        go(2)
        W.run(4000)
        eq(live.items, { rice = 10, wood = 5 }, way)
        W.refuse = "take:wood"
        go(2)
        W.run(4000)
        eq(live.items, { rice = 10, wood = 5 }, way)
        clean(way)
    end
end)

test("money can be paid and earned", function()
    start("steady", nil, { takes = { { account = "black_money", count = 100 } }, gives = { { account = "money", count = 80 } } }, {})
    live.money.black_money = 250
    go(10)
    W.run(5000)
    eq(live.money, { money = 160, black_money = 50 })
end)

test("tools break, and without another one the work ends", function()
    start("steady", nil, { tools = { { item = "hammer", breaks = 100 } } }, { rice = 20, hammer = 2 })
    go(5)
    W.run(8000)
    eq(live.items, { rice = 16, flour = 2 })
    eq(W.said(1), "missing_tool")
end)

test("others at the same point make it faster, each with their own goods", function()
    start("steady", { helpers = { faster = 25, most = 40 } })
    W.character("ben", { rice = 20 })
    W.character("cleo", { rice = 20 })
    W.enter(2, "ben")
    W.enter(3, "cleo")
    go(10)
    eq(W.got("started", 1)[5], 1000)
    W.send(2, "start", 1, 1, 1, 10)
    eq(W.got("started", 2)[5], 750)
    W.send(3, "start", 1, 1, 1, 10)
    eq(W.got("started", 3)[5], 600, "not more than most")
    W.run(1100)
    eq(W.got("round", 1)[2], 600)
    W.send(2, "stop")
    W.send(3, "stop")
    W.run(700)
    eq(W.got("round", 1)[2], 1000, "alone again")
    eq(live.items.flour, 2)
end)

test("a place for one is full for the second", function()
    start("steady", { people = 1 })
    W.character("ben", { rice = 20 })
    W.enter(2, "ben")
    go(5)
    W.send(2, "start", 1, 1, 1, 5)
    eq(W.said(2), "full_place")
    W.send(1, "stop")
    W.send(2, "start", 1, 1, 1, 5)
    eq(W.out.getWork(2) ~= nil, true)
end)

test("something in the bag makes it faster, only the best of them and never past the limit", function()
    start("steady", nil, { boosts = { { item = "card", faster = 20 }, { item = "wood", faster = 50 } } }, { rice = 20, card = 1 })
    go(1)
    eq(W.got("started", 1)[5], 800)
    W.run(3000)
    live.items.wood = 1
    go(1)
    eq(W.got("started", 1)[5], 500)
    W.run(3000)
    W.boot({ place("steady", nil, { boosts = { { item = "wood", faster = 90 } }, duration = 10000 }) })
    go(1)
    eq(W.got("started", 1)[5], 4000)
end)

test("levels of raven_alljob, and working without it", function()
    local skill = { skill = { name = "miller", level = 5, xp = 2, faster = 2, extra = 100 }, duration = 1000 }
    start("steady", nil, skill)
    go(1)
    eq(W.got("started", 1)[5], 1000, "nobody has a level without the script")
    W.run(2000)
    eq(W.xp, {})
    start("steady", nil, skill)
    W.state.raven_alljob, W.levels = "started", { miller = 4 }
    go(1)
    eq(W.said(1), "low_level")
    W.levels.miller = 10
    go(3)
    eq(W.got("started", 1)[5], 800)
    W.run(5000)
    eq(W.xp.miller, 6)
end)

test("a won game only raises the chance, a lost one costs nothing", function()
    start("hand", nil, { game = "ring", extra = 50 })
    W.state.raven_minigames = "started"
    math.randomseed(4)
    local won, lost = 0, 0
    for i = 1, 60 do
        for _, result in ipairs({ true, false }) do
            live.items = { rice = 2 }
            go(1)
            W.run(300)
            W.game.over(result)
            W.run(2000)
            if result then
                won = won + live.items.flour
            else
                lost = lost + live.items.flour
            end
        end
    end
    eq(lost, 60)
    eq(won > 75 and won < 105, true, "about half of them get one more, got " .. won)
    clean()
end)

test("a round waits for its game, and goes on when the script with the games stops", function()
    start("hand", nil, { game = "ring" })
    W.state.raven_minigames = "started"
    go(1)
    W.run(5000)
    eq(live.items, { rice = 20 })
    W.state.raven_minigames = "stopped"
    W.fire("onResourceStop", "raven_minigames")
    W.run(500)
    eq(live.items, { rice = 18, flour = 1 })
    go(1)
    W.run(1200)
    eq(live.items, { rice = 16, flour = 2 }, "and it works without games")
    clean()
end)

test("a game nobody ends does not hold the player forever", function()
    start("hand", nil, { game = "ring" })
    W.state.raven_minigames = "started"
    go(1)
    W.run(125000)
    eq(live.items, { rice = 20 })
    clean()
end)

test("stars of a chain", function()
    start("chain", { stations = { { points = { W.at() }, game = "ring" }, { points = { W.at(20) } } } })
    W.state.raven_minigames = "started"
    go(1)
    W.game.over(false)
    W.run(1200)
    eq(table.pack(table.unpack(W.got("station", 1), 1, 2)), { 1, 1, n = 2 }, "a lost game is one star")
    live.coords = W.at(20)
    W.run(10000)
    W.send(1, "next")
    W.run(1200)
    eq(W.got("station", 1)[2], 2, "slowly there is two")
    eq(live.items, { rice = 18, flour = 1 })
end)

test("jobs, gangs, police, hours and the rules of the core", function()
    start("steady", { jobs = { miner = 2 } })
    go(1)
    eq(W.said(1), "no_access")
    live.job, live.grade = "miner", 2
    go(1)
    eq(W.out.getWork(1) ~= nil, true)
    W.run(200)
    live.job = "none"
    W.run(3000)
    eq(live.items, { rice = 20 }, "fired in the middle")

    start("steady", { gang = { kind = "family", names = { "Vagos" } } })
    go(1)
    eq(W.said(1), "not_your_gang", "without the gangs the place stays closed")
    W.state.raven_gangsystem = "started"
    W.gangs[1] = { type = "family", name = "Ballas", tag = "BLS" }
    go(1)
    eq(W.said(1), "not_your_gang")
    W.gangs[1].name = "VAGOS"
    go(1)
    eq(W.out.getWork(1) ~= nil, true)

    start("steady", { police = 2 })
    W.police = { [50] = true, [51] = false }
    go(1)
    eq(W.said(1), "few_police")
    W.police[51] = true
    W.run(6000)
    go(1)
    eq(W.out.getWork(1) ~= nil, true)

    start("steady", { open = { from = "20:00", to = "23:00" } })
    go(1)
    eq(W.said(1), "closed")
    eq(W.got("notify", 1)[2], math.ceil((W.epoch + 8 * 3600 - os.time()) / 60), "minutes until it opens")

    start("steady", { require = { vip = true } })
    go(1)
    eq(W.said(1), "no_access")
    live.vip = true
    go(1)
    eq(W.out.getWork(1) ~= nil, true)
end)

test("what is switched off is refused", function()
    for _, way in ipairs({ "hand", "steady", "batch", "chain" }) do
        start(way, nil, nil, nil, function(config)
            config.Features[way] = false
        end)
        go(1)
        eq(W.out.getWork(1), nil, way)
    end
    start("steady", nil, nil, nil, function(config)
        config.Features.stop = false
    end)
    go(2)
    W.send(1, "stop")
    W.run(4000)
    eq(live.items, { rice = 16, flour = 2 })
    start("steady", { recipes = { recipe(), recipe({ name = "bran", gives = { { item = "bran" } } }) } }, nil, nil, function(config)
        config.Features.arrows = false
    end)
    W.send(1, "start", 1, 1, 2, 1)
    eq(W.out.getWork(1), nil)
end)

test("leaving the server in the middle loses nothing but the time", function()
    for _, way in ipairs({ "hand", "steady", "batch", "chain" }) do
        start(way)
        go(5)
        W.run(way == "hand" and 500 or 2500)
        W.quit(1)
        W.run(5000)
        local user = W.users.anna.items
        eq(user.rice + 2 * (user.flour or 0), 20, way)
        eq(W.errors, {}, way)
        W.enter(1, "anna")
        go(1)
        eq(W.out.getWork(1) ~= nil, true, way)
    end
end)

test("a crash in the middle never splits a round", function()
    for _, way in ipairs({ "steady", "batch" }) do
        start(way)
        go(5)
        W.run(2500)
        W.down = true
        W.run(0)
        W.again()
        eq(W.users.anna.items, { rice = 20 }, "nothing was saved, so nothing happened")
        W.enter(1, "anna")
        go(1)
        W.run(1200)
        eq(W.players[1].items, { rice = 18, flour = 1 }, way)
    end
end)

test("hooks can refuse and change the time, and one with a mistake stops the work", function()
    start("steady")
    Config.Hooks.WillWork = function(_, work)
        return work.recipe ~= "flour", "no_access"
    end
    go(1)
    eq(W.said(1), "no_access")
    Config.Hooks.WillWork = nil
    Config.Hooks.Faster = function()
        return 40
    end
    local made = {}
    Config.Hooks.Made = function(_, work, things)
        made[#made + 1] = { work.done, things[1].name, things[1].count }
    end
    go(2)
    eq(W.got("started", 1)[5], 600)
    W.run(3000)
    eq(#made, 2)
    Config.Hooks.WillMake = function()
        error("typing mistake")
    end
    go(2)
    W.run(3000)
    eq(live.items, { rice = 16, flour = 2 })
    clean()
end)

test("a hook that waits holds nobody else up and can not be used to do it twice", function()
    start("steady")
    W.character("ben", { rice = 20 })
    W.enter(2, "ben")
    Config.Hooks.WillMake = function(playerId)
        if playerId == 1 then
            Wait(3000)
        end
    end
    go(1)
    W.send(2, "start", 1, 1, 1, 3)
    W.run(2500)
    eq(W.players[2].items, { rice = 16, flour = 2 })
    eq(live.items, { rice = 20 })
    W.send(1, "stop")
    go(1)
    W.run(4000)
    eq(live.items, { rice = 18, flour = 1 })
    clean()
end)

test("a hook for the speed that never answers does not keep anybody from working", function()
    start("steady")
    Config.Hooks.Faster = function()
        Citizen.Await(promise.new())
    end
    go(1)
    W.run(31000)
    Config.Hooks.Faster = nil
    W.run(5000)
    eq(live.items, { rice = 18, flour = 1 })
    clean()
end)

test("done counts the rounds that were just made, whatever the way", function()
    for way, wanted in pairs({ hand = { 1 }, steady = { 1, 2, 3 }, batch = { 3 }, chain = { 3 } }) do
        start(way, way == "chain" and { stations = { { points = { W.at() } }, { points = { W.at(1) } } } } or nil)
        local hook, event = {}, {}
        Config.Hooks.Made = function(_, work)
            hook[#hook + 1] = work.done
        end
        AddEventHandler("raven_process:made", function(_, work)
            event[#event + 1] = work.done
        end)
        go(3)
        W.run(1500)
        if way == "chain" then
            W.send(1, "next")
        end
        W.run(5000)
        eq({ hook, event }, { wanted, wanted }, way)
        clean(way)
    end
end)

test("stopping from inside of Made ends after the round and counts it", function()
    start("steady")
    Config.Hooks.Made = function(playerId)
        W.out.stop(playerId)
    end
    local over = {}
    Config.Hooks.Stopped = function(_, work)
        over[#over + 1] = work.done
    end
    go(5)
    W.run(4000)
    eq(live.items, { rice = 18, flour = 1 })
    eq(over, { 1 })
    local order = {}
    for _, row in ipairs(W.sent) do
        order[#order + 1] = (row.name == "round" or row.name == "ended") and row.name or nil
    end
    eq({ order, W.got("round", 1)[1], W.got("ended", 1)[1] }, { { "round", "ended" }, 1, 1 })
    clean()
end)

test("a full station leaves the work where it was", function()
    start("chain", { people = 1, effects = { stop = { sound = "bell" } }, stations = { { points = { W.at() } }, { points = { W.at(40), W.at(20) } } } })
    W.character("ben", { rice = 20 })
    local ben = W.enter(2, "ben")
    go(2)
    W.run(1500)
    W.send(2, "start", 1, 1, 1, 2)
    W.run(1500)
    live.coords, ben.coords = W.at(20), W.at(20)
    W.send(1, "next")
    W.send(2, "next")
    eq({ W.said(2), W.out.getWork(2).station }, { "full_place", 1 })
    W.sent = {}
    W.send(2, "stop")
    eq({ W.got("nearby", 1)[3], W.got("nearby", 1)[5] }, { 1, 1 }, "it ends at the first station, where it was")
end)

test("the same odd request again and again is one line in the logs with their number", function()
    start("steady")
    for _ = 1, 40 do
        W.send(1, "start", 9, 9, 9, 9)
    end
    eq({ #W.logs, #W.reports }, { 1, 40 }, "the core hears of all of them")
    W.run(11000)
    W.send(1, "start", 9, 9, 9, 9)
    eq(#W.logs, 2)
    eq(W.logs[2].message:find("39 more", 1, true) ~= nil, true, W.logs[2].message)
end)

test("who made too much in an hour is only told to the staff, once", function()
    start("steady", nil, { gives = { { item = "flour", count = 10 } }, takes = { { item = "rice", count = 1 } } }, nil, function(config)
        config.OutputMost = 25
    end)
    go(5)
    W.run(8000)
    eq(live.items.flour, 50)
    eq(W.out.getOutput(1), 50)
    local count = 0
    for _, log in ipairs(W.logs) do
        count = count + (log.title == "High output" and 1 or 0)
    end
    eq(count, 1)
    eq(W.reports, {})
    W.run(3700000)
    go(1)
    W.run(1200)
    eq(W.out.getOutput(1), 10, "an hour later it starts over")
end)

test("the logs get one line for many rounds", function()
    start("hand")
    for _ = 1, 4 do
        go(1)
        W.run(1500)
    end
    eq(#W.logs, 0)
    W.quit(1)
    eq(#W.logs, 1)
    eq(W.logs[1].message, "anna made flour x4 out of rice x8 at mill, 4 rounds")
end)

test("the line of the logs comes a minute after the last round, without anybody leaving", function()
    start("steady")
    go(2)
    W.run(3000)
    eq(#W.logs, 0)
    W.run(130000)
    eq(#W.logs, 1)
    eq(W.logs[1].message, "anna made flour x2 out of rice x4 at mill, 2 rounds")
end)

local function rates(over)
    local out = { takes = false, gives = false, rates = {
        { takes = { { item = "rice", count = 3 } }, gives = { { item = "flour", count = 1 } } },
        { takes = { { item = "rice", count = 5 } }, gives = { { item = "flour", count = 3 } }, duration = 3000, most = 2 },
    } }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

test("3 to 1 and 5 to 3, and what does not fill a round stays", function()
    for _, way in ipairs({ "steady", "batch", "chain" }) do
        start(way, nil, rates(), { rice = 14 })
        go(10)
        eq(W.out.getWork(1).recipe, "flour/3")
        eq(W.got("started", 1)[4], 4, way)
        if way ~= "chain" then
            W.run(6000)
            eq(live.items, { rice = 2, flour = 4 }, way)
        end
    end
    start("steady", nil, rates(), { rice = 14 })
    W.send(1, "start", 1, 1, 2, 2)
    eq({ W.got("started", 1)[4], W.got("started", 1)[5], W.out.getWork(1).recipe }, { 2, 3000, "flour/5" })
    W.run(8000)
    eq(live.items, { rice = 4, flour = 6 })
    eq(W.out.start(1, "mill", "flour/3", 1), true, "scripts name the rate")
end)

test("a rate the config does not have is reported, and so are more rounds than this rate allows", function()
    start("steady", nil, rates(), { rice = 50 })
    for i, args in ipairs({ { 1, 1, 3, 1 }, { 1, 1, 0, 1 }, { 1, 1, -1, 1 }, { 1, 1, 1.5, 1 }, { 1, 1, 2, 3 } }) do
        W.send(1, "start", table.unpack(args))
        eq({ #W.reports, W.out.getWork(1) }, { i })
    end
    start("steady", nil, rates(), { rice = 50 }, function(config)
        config.Features.rates = false
    end)
    W.send(1, "start", 1, 1, 2, 1)
    eq({ #W.reports, W.out.getWork(1) }, { 1 }, "switched off there is only the first")
end)

test("the player says what comes out", function()
    start("steady", nil, { gives = false, choices = { { gives = { { item = "flour" } } }, { gives = { { item = "bran" } } } } })
    W.send(1, "start", 1, 1, 2, 1)
    W.run(1500)
    eq(live.items, { rice = 18, bran = 1 })
end)

--@ Dice of the server that fall as written, and then always at 99
local function fixed(list, run)
    local real, i = math.random, 0
    math.random = function(a, b)
        if a then
            return real(a, b)
        end
        i = i + 1
        return (list[i] or 99) / 100
    end
    local ok, problem = pcall(run)
    math.random = real
    assert(ok, problem)
end

test("one of several comes out by its weight, and the page gets counts and no names", function()
    local own = { gives = { { oneOf = { { item = "iron", weight = 60 }, { item = "gold", weight = 30 }, { nothing = true, weight = 10 } } } } }
    for mark, want in pairs({ [10] = "iron", [70] = "gold" }) do
        start("steady", nil, own)
        fixed({ 0, mark, 0 }, function()
            go(1)
            W.run(1500)
        end)
        eq(live.items, { rice = 18, [want] = 1 })
        eq(W.got("round", 1)[3], want == "iron" and { 1, 0 } or { 0, 1 })
    end
    start("steady", nil, own)
    fixed({ 0, 95, 0 }, function()
        go(1)
        W.run(1500)
    end)
    eq(live.items, { rice = 18 }, "nothing is a result as well")
end)

test("a bonus that does not fit is left out or stops the work, by the config", function()
    for _, way in ipairs({ "steady", "batch" }) do
        local own = { takes = { { item = "card", count = 1 } }, bonus = { { item = "bran", count = 3 } } }
        start(way, nil, own, { card = 9 })
        live.max = 6
        go(4)
        W.run(9000)
        eq(live.items, way == "steady" and { card = 7, flour = 2, bran = 4 } or { card = 5, flour = 4, bran = 2 }, way)
        eq(W.errors, {})
        own.bonusFull = "stop"
        start(way, nil, own, { card = 9 })
        live.max = 6
        go(4)
        W.run(9000)
        eq(live.items, { card = 8, flour = 1, bran = 3 }, way .. " stop")
        eq(W.said(1), "full")
    end
end)

test("the player hears of a lost bonus once", function()
    start("steady", nil, { takes = { { item = "card", count = 1 } }, bonus = { { item = "gold", count = 4 } } }, { card = 9 })
    go(4)
    W.run(9000)
    eq(live.items, { card = 5, flour = 4, gold = 5 })
    eq({ W.said(1), W.countOf("notify") }, { "bonus_lost", 1 })
end)

test("a full bag can not wait for better dice", function()
    local own = { takes = { { item = "card", count = 1 } }, gives = { { oneOf = { { item = "bran", weight = 99 }, { item = "gold", count = 6, weight = 1 } } } } }
    for _, way in ipairs({ "hand", "steady", "batch" }) do
        start(way, nil, own, { card = 9 })
        go(1)
        eq({ W.said(1), W.out.getWork(1) }, { "full" }, way)
        eq(live.items, { card = 9 })
    end
end)

test("who stops a batch is not told what it would have been", function()
    start("batch")
    go(5)
    W.run(3500)
    for _, row in ipairs(W.sent) do
        if row.name == "round" then
            eq({ row.args[3], row.args[4] }, { {} })
        end
    end
end)

test("something that goes in and comes out again", function()
    start("steady", nil, { takes = { { item = "rice", count = 3 } }, gives = { { item = "rice", count = 1 }, { item = "flour", count = 1 } } }, { rice = 9 })
    go(10)
    W.run(9000)
    eq(live.items, { rice = 3, flour = 3 }, "as many rounds as there were goods for at the start")
    clean()
end)

test("the best step for more speed is looked up again every round", function()
    start("steady", nil, { boosts = { { item = "card", faster = 10 }, { item = "gold", faster = 50 } } }, { rice = 20, card = 1, gold = 1 })
    go(4)
    eq(W.got("started", 1)[5], 500)
    live.items.gold = nil
    W.run(700)
    eq(W.got("round", 1)[2], 900)
    live.items.card = nil
    W.run(1000)
    eq(W.got("round", 1)[2], 1000)
end)

test("the only tool of a batch can break and everything that was done is still paid", function()
    for _, at in ipairs({ 1, 3, 5 }) do
        start("batch", nil, { tools = { { item = "hammer", breaks = 50 } } }, { rice = 20, hammer = 1 })
        local dice = {}
        for i = 1, at do
            dice[i] = i == at and 0 or 99
        end
        fixed(dice, function()
            go(5)
            W.run(8000)
        end)
        eq(live.items, { rice = 20 - 2 * at, flour = at }, "breaks in round " .. at)
    end
end)

test("without the arrows a recipe for another job is stepped over, and nobody is reported", function()
    local function off(config)
        config.Features.arrows = false
    end
    local list = { recipe({ name = "gold", jobs = "miner" }), recipe(), recipe({ name = "bran" }) }
    start("steady", { recipes = list }, nil, nil, off)
    W.send(1, "start", 1, 1, 3, 1)
    eq({ W.said(1), W.out.getWork(1) }, { "no_access" })
    W.send(1, "start", 1, 1, 2, 1)
    eq(W.out.getWork(1).recipe, "flour")
    eq(W.reports, {})
end)

test("no extra from a level when extras are off", function()
    start("steady", nil, { skill = { name = "miller", extra = 100 } }, nil, function(config)
        config.Features.extras = false
    end)
    W.state.raven_alljob, W.levels = "started", { miller = 10 }
    go(10)
    W.run(15000)
    eq(live.items, { flour = 10 })
end)

test("a level that can not be read closes what needs one, and only that", function()
    start("steady", nil, { skill = { name = "miller", level = 5 } })
    W.state.raven_alljob = "started"
    go(1)
    eq({ W.said(1), W.out.getWork(1) }, { "later" })
    start("steady", nil, { skill = { name = "miller" } })
    W.state.raven_alljob = "started"
    go(1)
    eq(W.out.getWork(1) ~= nil, true)
end)

test("what other scripts ask for is never the fault of the player", function()
    start("steady")
    live.coords = W.at(300)
    eq({ W.out.start(1, "mill", "flour", 2) }, { false, "too_far" })
    start("chain")
    go(1)
    W.run(1200)
    live.coords = W.at(300)
    eq({ W.out.next(1) }, { false, "wrong_station" })
    eq(W.reports, {})
end)

test("a hook that never answers does not hold a place or a player forever", function()
    start("steady", { people = 1 })
    Config.Hooks.WillMake = function()
        Citizen.Await(promise.new())
    end
    go(2)
    W.run(3000)
    W.quit(1)
    eq({ W.out.getWork(1), ProcessClock.size() }, { nil, 0 })
    W.enter(1, "anna")
    go(1)
    eq(W.out.getWork(1) ~= nil, true, "the place is free again")
    W.run(40000)
    eq({ W.out.getWork(1), W.said(1) }, { nil, "unavailable" }, "who stays gets free after a while")
    Config.Hooks.WillWork = Config.Hooks.WillMake
    W.call(function()
        CreateThread(function()
            W.out.start(1, "mill")
        end)
        Wait(35000)
        Config.Hooks.WillWork = nil
        Config.Hooks.WillMake = nil
    end)
    W.run(36000)
    go(1)
    eq(W.out.getWork(1) ~= nil, true)
end)

test("a hook that ends a batch lets the player keep what is done, with a reason or without", function()
    for _, text in ipairs({ false, "closed_over" }) do
        start("batch")
        go(5)
        W.run(2500)
        Config.Hooks.WillMake = function()
            return false, text or nil
        end
        W.run(3000)
        eq({ live.items, W.said(1) }, { { rice = 16, flour = 2 }, text or "unavailable" })
    end
end)

test("a chain takes no more pieces than the bag can hold in the end", function()
    start("chain", nil, { takes = { { item = "card", count = 1 } }, gives = { { item = "flour", count = 2 } } }, { card = 9 })
    live.max = 7
    go(9)
    eq(W.got("started", 1)[4], 3)
end)

test("an item the server does not have turns only its recipe off", function()
    start("steady", { recipes = { recipe({ name = "ghost", gives = { { item = "ghost" } } }), recipe() } })
    W.send(1, "start", 1, 1, 1, 1)
    eq(W.said(1), "unavailable")
    W.send(1, "start", 1, 1, 2, 1)
    eq(W.out.getWork(1) ~= nil, true)
end)

test("other scripts start and stop it, the player still has to stand there", function()
    start("steady")
    eq(W.out.start(1, "mill", "flour", 2), true)
    eq(W.out.getWork(1), { place = "mill", recipe = "flour", way = "steady", rounds = 2, done = 0 })
    eq(W.out.stop(1), true)
    eq(W.out.stop(1), false)
    live.coords = W.at(9)
    local ok, why = W.out.start(1, "mill", "flour", 2)
    eq({ ok, why }, { false, "too_far" })
    eq(W.out.start(1, "nowhere"), false)
    eq(W.out.start(99, "mill"), false)
    eq(W.out.getPlaces()[1].working, 0)
end)

test("the clock stands still while nobody works", function()
    start("steady")
    W.run(1000)
    eq(ProcessClock.size(), 0)
    go(1)
    eq(ProcessClock.size(), 1)
    W.run(1500)
    eq(ProcessClock.size(), 0)
end)

test("stopping the resource hands out what a batch has", function()
    start("batch")
    go(5)
    W.run(2500)
    W.fire("onResourceStop", "raven_process")
    eq(live.items, { rice = 16, flour = 2 })
end)
