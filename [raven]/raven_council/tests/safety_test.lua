load_module("raven_council/tests/world.lua")

local function start(count)
    W.fresh()
    W.character("mayor", { job = "council", grade = 4, name = "Mira Stone" })
    W.character("thief", { name = "Theo Vance" })
    W.character("second", { name = "Sam Doyle" })
    W.boot()
    W.enter(1, "mayor", 0, 0)
    W.enter(4, "thief", 2, 2)
    if count then
        W.call(W.out.giveService, 4, count, "Because", { place = "vespucci" })
        W.seconds(12)
    end
end

local function service()
    return CouncilServices.of("thief")
end

test("leaving in the middle of a task: it goes on later with the same number", function()
    start(5)
    W.task(4)
    W.walk(4)
    W.press(4)
    W.run(3000)
    W.quit(4)
    W.seconds(10)
    eq({ service().done, service().playerId }, { 1 })
    eq(W.busy(60000), 0)
    W.enter(9, "thief", 0, 0)
    eq({ W.told(9) }, { "you_go_on", { 4 } })
    eq(W.sentTo("bring", 9), 0, "they are still loading")
    W.seconds(24)
    eq(W.sentTo("bring", 9), 1)
    W.seconds(9)
    W.task(9)
    eq(service().done, 2)
end)

test("another character is free, the first one still has it", function()
    start(5)
    W.quit(4)
    W.enter(4, "second", 0, 0)
    W.seconds(30)
    eq(W.sentTo("bring", 4), 1)
    W.press(4)
    W.run(6000)
    eq(service().done, 0)
    eq(W.held[4], nil)
    W.quit(4)
    W.enter(4, "thief", 0, 0)
    W.seconds(30)
    eq(W.sentTo("bring", 4), 2)
end)

test("the whole server is gone in the middle", function()
    start(5)
    W.task(4)
    W.task(4)
    W.run(50)
    W.crash()
    eq({ service().done, service().total, service().reason, service().place }, { 2, 5, "Because", "vespucci" })
    W.enter(4, "thief", 0, 0)
    W.seconds(35)
    W.task(4)
    eq(service().done, 3)
end)

test("only raven_council starts again: whoever is here goes on", function()
    start(5)
    W.task(4)
    W.run(50)
    W.restart()
    eq({ service().playerId, service().done }, { 4, 1 })
    eq(W.sentTo("service", 4), 1)
    W.seconds(22)
    W.task(4)
    eq(service().done, 2)
    eq(W.held[4], true)
end)

test("a power cut at every step never makes it less than it was, and never gives it twice", function()
    for at = 1, 40 do
        start()
        W.crashAt = W.steps + at
        W.call(W.out.giveService, 4, 3, "Because", { place = "vespucci" })
        if not W.down then
            W.seconds(12)
        end
        for _ = 1, 3 do
            if not W.down then
                W.task(4)
            end
        end
        W.run(100)
        local crashed = W.down
        W.crash()
        local rows, saved = 0, nil
        for _, row in pairs(W.services) do
            rows, saved = rows + 1, row
        end
        assert(rows <= 1)
        if saved then
            eq(service() ~= nil, saved.ended == 0, "step " .. at)
            assert(saved.ended == 0 or saved.done == 3)
        end
        if not crashed then
            eq({ saved.done, service() }, { 3 })
            break
        end
        assert(at < 40, "it never ended")
    end
end)

test("a write that fails or whose answer got lost is made again, and changes nothing twice", function()
    for _, how in ipairs({ "before", "after" }) do
        for at = 1, 12 do
            start()
            W.failAt, W.failHow = W.steps + at, how
            W.call(W.out.giveService, 4, 2, "Because", { place = "vespucci" })
            W.seconds(12)
            W.task(4)
            W.task(4)
            W.seconds(30)
            eq({ W.services[1].done, W.services[1].ended > 0 }, { 2, true }, how .. at)
            eq({ W.log[1].kind, W.log[2].kind, W.log[3] }, { 1, 5 }, how .. at)
        end
    end
end)

test("the database is dead in the middle: working and orders go on, everything is written later", function()
    start(5)
    W.dead = true
    W.task(4)
    W.task(4)
    eq(W.ask(1, "change", 1, 3), true)
    eq({ service().done, service().total }, { 2, 8 })
    eq(W.ask(1, "history", 0), false)
    eq(W.told(1), "not_now")
    eq(#W.console, 1)
    W.dead = nil
    W.seconds(10)
    eq({ W.services[1].done, W.services[1].total, W.log[2].kind }, { 2, 8, 2 })
    eq(CouncilWriter.waiting(), 0)
end)

test("the database is dead at the start: nobody gets service before it is known who has it", function()
    start(5)
    W.run(100)
    W.dead = true
    W.restart()
    eq({ W.call(W.out.giveService, 4, 5, "Because") }, { false, "not_ready" })
    eq(W.ask(1, "list"), false)
    eq(W.told(1), "not_ready")
    eq(#W.heardAll("ready"), 0)
    eq(W.out.getService(4), nil)
    W.seconds(20)
    eq(#W.console, 1)
    W.dead = nil
    W.seconds(6)
    eq(#W.heardAll("ready"), 1)
    eq(W.out.getService(4).total, 5)
    eq(W.sentTo("service", 4), 1)
end)

test("a line the database never takes does not hold up the others", function()
    start()
    W.refuse = 1
    W.call(W.out.giveService, 4, 2, "Because")
    W.call(W.out.giveService, "second", 2, "Because")
    W.seconds(40)
    eq(W.services[2].total, 2)
    eq(CouncilWriter.waiting(), 0)
end)

test("a database that can only be read loses nothing", function()
    start(1)
    W.run(100)
    local save, log = Config.DatabaseSave, Config.DatabaseLog
    Config.DatabaseSave = function()
        Wait(1)
        error("read only", 0)
    end
    Config.DatabaseLog = Config.DatabaseSave
    W.task(4)
    W.seconds(300)
    eq(CouncilWriter.waiting(), 2)
    Config.DatabaseSave, Config.DatabaseLog = save, log
    W.seconds(20)
    eq({ CouncilWriter.waiting(), W.services[1].done, W.services[1].ended > 0, #W.log }, { 0, 1, true, 2 })
end)

test("what waits is written when the resource or the server stops", function()
    for _, event in ipairs({ "onResourceStop", "txAdmin:events:serverShuttingDown" }) do
        start(1)
        W.slow = 3000
        W.task(4)
        W.run(100)
        eq(W.services[1].ended, 0)
        W.slow = nil
        W.fire(event, "raven_council")
        W.run(10)
        eq({ W.services[1].ended > 0, #W.log }, { true, 2 })
    end
end)

test("many changes while the database is slow become few writes", function()
    start(50)
    W.slow = 3000
    for _ = 1, 20 do
        W.call(W.out.changeService, 4, 1)
    end
    local before = W.steps
    W.seconds(200)
    eq(W.services[1].total, 70)
    eq((W.steps - before) // 2 <= 24, true, "20 lines and a few services")
end)

test("dying does not end it, and does not move anybody", function()
    start(5)
    W.players[4].health = 0
    W.seconds(60)
    eq({ service().done, W.sentTo("bring", 4) }, { 0, 1 })
    W.press(4)
    W.run(100)
    eq(W.sentTo("work", 4), 0)
end)

test("a place that is gone from the config becomes another one", function()
    start(5)
    W.quit(4)
    W.run(100)
    W.change = function(config)
        config.Places.vespucci = nil
    end
    W.crash()
    W.enter(4, "thief", 0, 0)
    W.seconds(35)
    eq(service().place, "delperro")
    W.task(4)
    eq(service().done, 1)
end)

test("old lines go, what is still open stays however old it is", function()
    start(5)
    W.quit(4)
    W.call(W.out.giveService, "second", 5, "Because")
    W.call(W.out.endService, "second")
    W.run(100)
    W.epoch = W.epoch + 100 * 86400
    W.crash()
    W.run(100)
    W.epoch = W.epoch - 100 * 86400
    eq({ W.services[1] ~= nil, W.services[2], next(W.log) }, { true })
    W.call(W.out.giveService, "second", 5, "Because")
    eq(CouncilServices.of("second").id > 1, true)
end)
