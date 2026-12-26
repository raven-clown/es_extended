load_module("raven_council/tests/world.lua")

--@ One player with service, brought to the beach and ready to work
local function start(count, change, place)
    W.fresh()
    W.character("thief", { name = "Theo Vance" })
    W.boot(change)
    W.enter(4, "thief", 2, 2)
    eq({ W.call(W.out.giveService, 4, count or 5, "Because", { place = place or "vespucci" }) }, { true })
    W.seconds(12)
end

local function left()
    local service = CouncilServices.of("thief")
    return service and CouncilServices.left(service)
end

test("one task after the other until it is done, and it is over once", function()
    start(3)
    for want = 2, 1, -1 do
        W.task(4)
        eq(left(), want)
        eq({ select(2, W.spot(4)) }, { want, 3 })
    end
    W.task(4)
    eq(left(), nil)
    eq(W.sentTo("over", 4), 1)
    eq(W.told(4), "you_done")
    eq(#W.heardAll("taskDone"), 3)
    eq(#W.heardAll("ended"), 1)
    eq(W.heardAll("ended")[1][3], "done")
    eq(W.logs[#W.logs].title, "Service done")
    eq(W.logs[#W.logs].actor, "thief")
    eq(W.held[4], nil)
    W.run(100)
    eq({ W.services[1].done, W.services[1].ended > 0 }, { 3, true })
    eq(W.flags, {})
    eq(W.errors, {})
end)

test("without anybody nothing runs", function()
    start(1)
    eq(W.handlers("weaponDamageEvent"), 1)
    W.task(4)
    W.seconds(3)
    eq(W.busy(60000), 0)
    eq(W.handlers("weaponDamageEvent"), 0)
end)

test("the key from far away does nothing, and is written down", function()
    start()
    W.move(4, -1370, -1390)
    local spot = W.spot(4)
    W.move(4, spot.x + 60, spot.y)
    W.press(4)
    W.seconds(6)
    eq(left(), 5)
    eq(W.told(4), "not_there")
    eq(#W.flags, 1)
end)

test("a little too far away is only lag", function()
    start()
    local spot = W.spot(4)
    W.seconds(20)
    W.move(4, spot.x + 5, spot.y)
    W.press(4)
    W.seconds(6)
    eq({ left(), #W.flags }, { 5, 0 })
    W.move(4, spot.x + 3, spot.y)
    W.press(4)
    W.seconds(6)
    eq(left(), 4)
end)

test("pressing many times at once is one task", function()
    start()
    W.walk(4)
    for _ = 1, 20 do
        W.press(4)
    end
    W.run(300)
    W.press(4)
    W.seconds(6)
    eq(left(), 4)
    W.press(4)
    W.seconds(6)
    eq(left(), 4)
end)

test("the time runs on the server", function()
    start()
    W.walk(4)
    W.press(4)
    W.run(4900)
    eq(left(), 5)
    W.run(200)
    eq(left(), 4)
end)

test("walking away in the middle does not count", function()
    start()
    W.walk(4)
    W.press(4)
    W.run(2000)
    local spot = W.spot(4)
    W.move(4, spot.x + 30, spot.y)
    W.run(600)
    eq(W.told(4), "stopped")
    eq(W.last("work", 4), { false, n = 1 })
    W.seconds(6)
    eq(left(), 5)
end)

test("dying, a vehicle and stopping in the middle do not count", function()
    start()
    for _, how in ipairs({ "dead", "car", "stop" }) do
        W.walk(4)
        W.press(4)
        W.run(1000)
        if how == "dead" then
            W.players[4].health = 0
        elseif how == "car" then
            W.players[4].car = 55
        else
            W.events["raven_council:stop"](4)
        end
        W.run(6000)
        W.players[4].health, W.players[4].car = 200, nil
        eq(left(), 5, how)
    end
    W.task(4)
    eq(left(), 4)
end)

test("at the next one sooner than anybody can be does not count", function()
    start(5, function(config)
        config.Work.apart = 100
    end)
    W.task(4)
    eq(left(), 4)
    local spot = W.spot(4)
    W.move(4, spot.x, spot.y)
    W.press(4)
    W.seconds(6)
    eq(left(), 4)
    eq(W.told(4), "too_fast")
    eq(#W.flags, 1)
    W.seconds(20)
    W.task(4)
    eq(left(), 3)
    eq(#W.flags, 1)
end)

test("the key while nobody has service, or before they arrived, is nothing", function()
    start()
    W.enter(5, "other", 0, 0)
    W.press(5)
    W.run(6000)
    eq(W.sentTo("work", 5), 0)
    eq(W.errors, {})
end)

test("whoever leaves is brought back, and the anti-cheat hears of it first", function()
    start()
    eq(W.sentTo("bring", 4), 1)
    W.move(4, 0, 0)
    W.seconds(3)
    eq(W.sentTo("bring", 4), 2)
    eq(W.told(4), "brought_back")
    eq(#W.exempt, 2)
    for _, exempt in ipairs(W.exempt) do
        eq(W.sent[exempt.before + 1].name, "raven_council:bring")
    end
    W.seconds(20)
    eq(W.sentTo("bring", 4), 2)
end)

test("another dimension is leaving too", function()
    start()
    W.players[4].bucket = 9
    W.seconds(3)
    eq(W.players[4].bucket, 0)
    eq(W.sentTo("bring", 4), 2)
end)

test("a client that does not go is written down again and again, and the anti-cheat looks at it as before", function()
    start()
    W.players[4].stubborn = true
    W.move(4, 0, 0)
    local before = #W.exempt
    W.seconds(180)
    eq(#W.flags, 3)
    eq(W.sentTo("bring", 4) > 12, true)
    eq(#W.exempt - before, Config.Watch.strikes)
end)

test("coming back for a moment does not start the count again, a minute of staying does", function()
    start()
    W.seconds(70)
    local function leave(times)
        for _ = 1, times do
            W.move(4, 0, 0)
            W.seconds(14)
        end
    end
    local before = #W.exempt
    leave(8)
    eq({ #W.flags, #W.exempt - before }, { 1, Config.Watch.strikes })
    W.seconds(70)
    before = #W.exempt
    leave(5)
    eq({ #W.flags, #W.exempt - before }, { 1, 5 })
end)

test("the anti-cheat looks away no longer than somebody has to arrive", function()
    start()
    W.move(4, 0, 0)
    W.seconds(3)
    for _, exempt in ipairs(W.exempt) do
        eq(exempt.ms, Config.Watch.settle * 1000)
    end
end)

test("nobody is brought back while they are down, in jail, or away for a reason of a hook", function()
    start()
    W.move(4, 0, 0)
    W.players[4].health = 0
    W.seconds(20)
    eq(W.sentTo("bring", 4), 1)
    W.players[4].health, W.jailed[4] = 200, true
    W.seconds(20)
    eq(W.sentTo("bring", 4), 1)
    W.jailed[4] = nil
    Config.Hooks.IsAway = function(playerId)
        return playerId == 4
    end
    W.seconds(20)
    eq(W.sentTo("bring", 4), 1)
    Config.Hooks.IsAway = nil
    W.seconds(3)
    eq(W.sentTo("bring", 4), 2)
end)

test("without the area nobody is brought back, only there once", function()
    start(5, function(config)
        config.Features.area = false
    end)
    eq(W.sentTo("bring", 4), 1)
    W.move(4, 0, 0)
    W.seconds(30)
    eq(W.sentTo("bring", 4), 1)
end)

test("without the area somebody in jail or dead is taken there once they are out", function()
    start(5, function(config)
        config.Features.area = false
    end)
    W.call(W.out.endService, 4)
    local before = W.sentTo("bring", 4)
    W.move(4, 0, 0)
    W.jailed[4] = true
    W.call(W.out.giveService, 4, 5, "Because")
    W.seconds(10)
    W.jailed[4], W.players[4].health = nil, 0
    W.seconds(10)
    eq(W.sentTo("bring", 4), before)
    W.players[4].health = 200
    W.seconds(3)
    eq(W.sentTo("bring", 4), before + 1)
end)

test("a hook that takes its time holds nobody else up, and what it says is old when the service is over", function()
    start()
    W.character("other")
    W.enter(6, "other", 0, 0)
    W.call(W.out.giveService, 6, 5, "Because", { place = "vespucci" })
    W.seconds(12)
    Config.Hooks.IsAway = function(playerId)
        if playerId == 4 then
            Wait(30000)
        end
        return false
    end
    W.move(4, 0, 0)
    W.move(6, 0, 0)
    local slow, quick = W.sentTo("bring", 4), W.sentTo("bring", 6)
    W.seconds(5)
    eq({ W.sentTo("bring", 4), W.sentTo("bring", 6) }, { slow, quick + 1 })
    eq(W.call(W.out.endService, 4), true)
    W.seconds(40)
    eq(W.sentTo("bring", 4), slow)
end)

test("somebody who ends the service when they hear of a task ends it once", function()
    for total = 1, 2 do
        start(total)
        AddEventHandler("raven_council:taskDone", function(service)
            eq(W.out.endService(service.playerId), true)
        end)
        W.task(4)
        W.run(100)
        eq({ left(), #W.heardAll("ended"), W.heardAll("ended")[1][3] }, { nil, 1, "cancelled" })
        eq(W.sent[#W.sent].name ~= "raven_council:service", true)
        eq(#W.log, 2)
    end
end)

test("tasks that are added with the last one count", function()
    start(1)
    AddEventHandler("raven_council:taskDone", function(service)
        if service.left == 0 then
            eq(W.out.changeService(service.playerId, 5), true)
        end
    end)
    W.task(4)
    eq({ left(), #W.heardAll("ended") }, { 5, 0 })
    W.run(100)
    eq({ W.services[1].total, W.services[1].done, W.services[1].ended }, { 6, 1, 0 })
end)

test("whoever joins next to the rubbish can work at once", function()
    start()
    W.quit(4)
    W.enter(4, "thief", -1370, -1390)
    local spot = W.spot(4)
    W.move(4, spot.x, spot.y)
    W.press(4)
    W.run(5100)
    eq(left(), 4)
end)

test("brought back, nobody is at the next spot sooner than they can walk", function()
    local spot
    repeat
        start()
        spot = W.spot(4)
    until CouncilRules.flat(Config.Places.vespucci.arrive, spot) > 80
    W.move(4, 0, 0)
    W.seconds(3)
    W.move(4, spot.x, spot.y)
    W.press(4)
    W.run(6000)
    eq(left(), 5)
end)

test("still loading is no cheating, never coming is", function()
    start()
    W.quit(4)
    W.enter(4, "thief", 0, 0)
    W.players[4].stubborn = true
    W.seconds(120)
    eq(#W.flags, 0)
    W.seconds(180)
    eq(#W.flags > 0, true)
end)

test("out of the vehicle, unless it is allowed", function()
    start()
    W.players[4].car = 55
    W.seconds(3)
    eq(W.players[4].car, nil)
    W.players[4].car = 55
    W.walk(4)
    W.players[4].car = 55
    W.press(4)
    W.run(10)
    eq(W.told(4), "on_foot")
    start(5, function(config)
        config.Features.peace = { car = false }
    end)
    W.players[4].car = 55
    W.seconds(3)
    eq(W.players[4].car, 55)
end)

test("they hurt nobody, others are not touched", function()
    start()
    W.fire("weaponDamageEvent", "4", {})
    W.fire("weaponDamageEvent", 5, {})
    eq(W.cancelled, 1)
    start(5, function(config)
        config.Features.peace = { fight = false }
    end)
    eq(W.handlers("weaponDamageEvent"), 0)
end)

test("a spot nobody could finish is another one after a while", function()
    start()
    local before = W.spot(4)
    W.seconds(125)
    local after = W.spot(4)
    eq(CouncilRules.flat(before, after) > 0, true)
    W.move(4, before.x, before.y)
    W.press(4)
    W.run(100)
    eq(#W.flags, 0)
end)

test("nobody carries them, also after raven_hold started again", function()
    start()
    eq(W.held[4], true)
    W.held = {}
    W.fire("onServerResourceStart", "raven_hold")
    W.seconds(2)
    eq(W.held[4], true)
end)

test("two players get spots of their own", function()
    start()
    W.enter(5, "other", 0, 0)
    W.call(W.out.giveService, 5, 5, "Because", { place = "vespucci" })
    W.seconds(12)
    W.task(4)
    eq(CouncilServices.of("other").done, 0)
    W.task(5)
    eq({ CouncilServices.of("other").done, CouncilServices.of("thief").done }, { 1, 1 })
end)

test("more tasks and a cancel in the middle of one", function()
    start(2)
    W.walk(4)
    W.press(4)
    W.run(2000)
    W.call(W.out.changeService, 4, 10)
    W.run(3500)
    eq(left(), 11)
    W.walk(4)
    W.press(4)
    W.run(2000)
    W.call(W.out.endService, 4)
    W.run(4000)
    eq(left(), nil)
    eq(#W.heardAll("taskDone"), 1)
    eq(#W.heardAll("ended"), 1)
    eq(W.last("work", 4)[1], false)
end)

test("the client asks again what is on the screen, and gets nothing without a service", function()
    start()
    local before = W.sentTo("service", 4)
    W.events["raven_council:hello"](4)
    W.enter(5, "other")
    W.events["raven_council:hello"](5)
    W.run(100)
    eq(W.sentTo("service", 4), before + 1)
    eq(W.sentTo("service", 5), 0)
end)

test("2,000 players without service cost nothing, 200 with it one loop", function()
    W.fresh()
    W.boot()
    for id = 1, 2000 do
        W.players[id] = { source = id, identifier = "p" .. id, name = "P" .. id, coords = vector3(0, 0, 0), health = 200, bucket = 0, job = "unemployed", grade = 0 }
        W.fire("esx:playerLoaded", id)
    end
    W.run(20)
    eq(W.busy(60000), 0)
    for id = 1, 200 do
        W.start(W.out.giveService, id, 5, "Because")
    end
    W.seconds(1)
    eq(W.busy(60000), 1)
    W.seconds(12)
    eq(CouncilWork.count(), 200)
    eq(W.errors, {})
end)
