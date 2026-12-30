load_module("raven_travel/tests/world.lua")

local function start(change, more)
    W.fresh()
    W.boot(change)
    return W.enter(1, "char1:anna", more)
end

local function clean()
    eq({ W.errors, W.console }, { {}, {} })
end

test("somebody at a point opens, picks a number, waits, pays and is there", function()
    local anna = start()
    local ok, point, codes = W.click(1, "look")
    eq({ ok, point, codes }, { true, 1, { 0, 8, 5, -1, 0 } })
    eq(W.click(1, "go", 1), true)
    eq(W.got(1, "trip")[1], { 1, 5, n = 2 })
    W.run(4900)
    eq({ anna.at.x, anna.money.money }, { 0.0, 1000 })
    W.run(1200)
    eq({ anna.at.x, anna.money.money, anna.exempt, anna.meta }, { 1000.0, 900, false, {} })
    eq({ W.got(1, "leave")[1], W.got(1, "there")[1] }, { { 1, 1, 0, n = 3 }, { 1, n = 1 } })
    eq({ W.logs, W.heard[1][1], W.heard[2] }, { { "Travelled" }, "raven_travel:left", { "raven_travel:arrived", 1, "square", 100, n = 4 } })
    clean()
end)

test("several landing places are used in turn", function()
    start(function(config) config.Features.waits = false config.Features.anywhere = true end)
    local seen = {}
    for i = 1, 4 do
        eq(W.click(1, "go", 1), true)
        W.run(6000)
        seen[i] = W.players[1].at.x
    end
    eq(seen, { 1000.0, 1010.0, 1020.0, 1000.0 })
end)

test("only a number of the list goes through, anything else is written down", function()
    local anna = start()
    for _, value in ipairs({ 0, 6, -1, 1.5, "1", true }) do
        local ok, why = W.click(1, "go", value)
        eq({ ok, why }, { false, "gone" })
    end
    eq({ W.click(1, "go") }, { false, "gone" })
    eq(#W.flags, 7)
    eq(W.click(1, 9, 1), nil)
    W.events["raven_travel:do"](1, "x", 2, 1)
    W.events["raven_travel:do"](1, 1.5, 2, 1)
    eq(#W.flags, 10)
    W.run(9000)
    eq({ anna.at.x, anna.money.money }, { 0.0, 1000 })
    clean()
end)

test("away from the points nothing opens and nothing goes, unless a script opened it or it is on", function()
    local anna = start()
    anna.at.x = 100.0
    eq({ W.click(1, "look") }, { false, "not_here" })
    eq({ W.click(1, "go", 1) }, { false, "not_here" })
    eq(W.out.open(1), true)
    eq(#W.got(1, "open"), 1)
    eq({ W.click(1, "look") }, { true, 0, { 0, 8, 5, -1, 0 } })
    W.run(120000)
    eq({ W.click(1, "go", 1) }, { false, "not_here" })
    W.out.open(1)
    eq(W.click(1, "go", 1), true)
    W.click(1, "stop")
    eq({ W.click(1, "go", 1) }, { false, "not_here" })
    eq(W.out.open(9), false)
    anna = start(function(config) config.Features.anywhere = true end)
    anna.at.x = 100.0
    eq(W.click(1, "go", 1), true)
    anna = start(function(config) config.Features.points = false end)
    eq({ W.click(1, "look") }, { false, "not_here" })
end)

test("a point with zones only offers those", function()
    local anna = start()
    anna.at.x = 604.0
    eq({ W.click(1, "look") }, { true, 2, { -1, -1, -1, -1, 0 } })
    eq({ W.click(1, "go", 1) }, { false, "gone" })
    eq(W.click(1, "go", 5), true)
end)

test("between two points the nearer one counts", function()
    local anna = start(function(config)
        config.Points = { { name = "a", points = { x = 0.0, y = 0.0, z = 30.0 }, zones = { "first" } }, { name = "b", points = { x = 3.0, y = 0.0, z = 30.0 }, zones = { "second" } } }
    end)
    eq(select(2, W.click(1, "look")), 1)
    anna.at.x = 3.0
    eq(select(2, W.click(1, "look")), 2)
    eq({ W.click(1, "go", 1) }, { false, "gone" })
    eq(W.click(1, "go", 5), true)
end)

test("a hidden destination says that it is closed, not why", function()
    local anna = start()
    anna.at.x = 500.0
    eq({ W.click(1, "go", 4) }, { false, "gone" })
    anna.job, anna.grade = "police", 2
    eq(select(3, W.click(1, "look")), { -1, -1, -1, 0, 0 })
    eq(W.click(1, "go", 4), true)
end)

test("who can not travel is told why, and each reason has its switch", function()
    for _, name in ipairs({ "dead", "cuffed", "jailed", "carried", "activity", "wanted" }) do
        start()
        W.states[name] = { [1] = true }
        eq({ W.click(1, "look") }, { false, name })
        eq({ W.click(1, "go", 1) }, { false, name })
        eq(W.out.getBlock(1), name)
        start(function(config) config.Features[name] = false end)
        W.states[name] = { [1] = true }
        eq(W.click(1, "go", 1), true)
    end
    start()
    W.states.cuffed = "broken"
    eq({ W.click(1, "go", 1) }, { false, "cuffed" })
    eq(#W.console, 1)
end)

test("whoever becomes one of these during the countdown stays and pays nothing", function()
    for _, name in ipairs({ "dead", "cuffed", "jailed", "carried", "activity", "wanted" }) do
        local anna = start()
        W.click(1, "go", 1)
        W.run(5100)
        W.states[name] = { [1] = true }
        W.run(9000)
        eq({ anna.at.x, anna.money.money, W.got(1, "over")[1][1] }, { 0.0, 1000, name })
    end
end)

test("a fight keeps both of them for a while", function()
    local anna = start()
    W.enter(2, "char1:ben")
    W.hit(1, 2)
    eq({ W.click(1, "go", 1) }, { false, "fight", 30 })
    eq({ W.click(2, "go", 1) }, { false, "fight", 30 })
    W.run(29500)
    eq({ W.click(1, "go", 1) }, { false, "fight", 1 })
    W.run(500)
    eq(W.click(1, "go", 1), true)
    eq(anna.money.money, 1000)
    start(function(config) config.Features.fight = false config.Features.countdown = { hit = false } end)
    eq(W.hit, nil)
end)

test("a hit ends the countdown, by a player or anything else", function()
    local anna = start(function(config) config.Features.fight = false end)
    W.enter(2, "char1:ben")
    W.click(1, "go", 1)
    W.run(1000)
    W.hit(2, 1)
    W.run(300)
    eq(W.got(1, "over")[1][1], "hit")
    eq(W.click(1, "go", 1), true)
    W.run(1000)
    anna.health = 195
    W.run(300)
    eq(W.got(1, "over")[2][1], "hit")
    eq(W.click(1, "go", 1), true)
    W.hit(1, 2)
    anna.health = 200
    W.run(6000)
    eq(anna.at.x, 1000.0)
    anna = start(function(config) config.Features.countdown = { hit = false } end)
    W.click(1, "go", 1)
    anna.health = 100
    W.run(6000)
    eq(anna.at.x, 1000.0)
end)

test("a hit counts until they are gone, also in the dark and while a hook thinks", function()
    for _, slow in ipairs({ false, true }) do
        local anna = start(function(config) config.Features.fight = false end)
        W.enter(2, "char1:ben")
        local asked = 0
        Config.Hooks.WillTravel = function()
            asked = asked + 1
            if slow and asked == 2 then
                Wait(1000)
            end
            return true
        end
        W.click(1, "go", 1)
        W.run(5100)
        if slow then
            anna.health = 100
        else
            W.hit(2, 1)
        end
        W.run(5000)
        eq({ anna.at.x, anna.money.money, W.got(1, "over")[1][1] }, { 0.0, 1000, "hit" })
    end
end)

test("the countdown lasts as long as it shows, however slow a hook is", function()
    start()
    local asked = 0
    Config.Hooks.WillTravel = function()
        asked = asked + 1
        if asked == 1 then
            Wait(4500)
        end
        return true
    end
    W.click(1, "go", 1)
    W.run(4500)
    eq(W.got(1, "trip")[1][2], 5)
    W.run(4900)
    eq(#W.got(1, "leave"), 0)
    W.run(300)
    eq(#W.got(1, "leave"), 1)
end)

test("walking away ends the countdown, a few steps do not", function()
    local anna = start()
    W.click(1, "go", 1)
    anna.at.x = 3.5
    W.run(1000)
    eq(#W.got(1, "over"), 0)
    anna.at.x = 4.5
    W.run(300)
    eq(W.got(1, "over")[1][1], "walked")
    anna = start(function(config) config.Features.countdown = { meters = 0 } end)
    W.click(1, "go", 1)
    anna.at.x = 90.0
    W.run(6000)
    eq(anna.at.x, 1000.0)
end)

test("the player can stop it, but not once they are leaving", function()
    local anna = start()
    W.click(1, "go", 1)
    eq({ W.click(1, "go", 1) }, { false, "busy" })
    eq({ W.click(1, "look") }, { false, "busy" })
    eq(W.click(1, "stop"), true)
    eq(W.got(1, "over")[1][1], "stopped")
    eq(W.click(1, "stop"), false)
    W.click(1, "go", 1)
    W.run(5100)
    eq(W.click(1, "stop"), false)
    W.run(1000)
    eq({ anna.at.x, anna.money.money }, { 1000.0, 900 })
end)

test("the same place waits, for the character and not for the id", function()
    local anna = start()
    W.click(1, "go", 1)
    W.run(6000)
    anna.at.x = 0.0
    local _, _, codes = W.click(1, "look")
    eq(codes[1], 7 + 59 * 100)
    eq({ W.click(1, "go", 1) }, { false, "wait" })
    W.quit(1)
    W.enter(1, "char1:ben")
    eq(select(3, W.click(1, "look"))[1], 0)
    W.quit(1)
    W.enter(2, "char1:anna", { at = { x = 0.0, y = 0.0, z = 30.0 } })
    eq({ W.click(2, "go", 1) }, { false, "wait" })
    W.run(60000)
    eq(W.click(2, "go", 1), true)
end)

test("opening hours count when they leave as well", function()
    local anna = start(function(config) config.Zones[1].list[1].open = { from = "00:00", to = "12:00" } end)
    W.epoch = W.epoch - os.time() % 86400 + 12 * 3600 - 3
    eq(os.date("!%H:%M:%S"), "11:59:57")
    local clock = tonumber(os.date("%H")) * 3600 + tonumber(os.date("%M")) * 60 + tonumber(os.date("%S"))
    W.epoch = W.epoch + (43197 - clock)
    eq(W.click(1, "go", 1), true)
    W.run(9000)
    eq({ anna.at.x, anna.money.money, W.got(1, "over")[1][1] }, { 0.0, 1000, "closed" })
    eq(select(3, W.click(1, "look"))[1] % 100, 6)
end)

test("the first account with enough pays, and none is not enough", function()
    local anna = start(nil, { money = { money = 50, bank = 150 } })
    W.click(1, "go", 1)
    W.run(6000)
    eq(anna.money, { money = 50, bank = 50 })
    anna = start(nil, { money = { money = 50, bank = 60 } })
    eq({ W.click(1, "go", 1) }, { false, "no_money" })
    anna = start()
    W.click(1, "go", 1)
    anna.money = { money = 0, bank = 0 }
    W.run(9000)
    eq({ anna.at.x, anna.money.money, W.got(1, "over")[1][1] }, { 0.0, 0, "no_money" })
    anna = start(function(config) config.Zones[1].list[1].account = "bank" end, { money = { money = 500, bank = 60 } })
    eq({ W.click(1, "go", 1) }, { false, "no_money" })
end)

test("whoever can not be moved, or never arrives, has everything back", function()
    for _, how in ipairs({ "move", "break", "item", "stuck" }) do
        local anna = start(nil, { items = { ticket = 1 } })
        W.refuse, W.stuck = how ~= "stuck" and how or nil, how == "stuck"
        eq(W.click(1, "go", 3), true)
        W.run(16000)
        eq({ anna.at.x, anna.money, anna.items, anna.meta, anna.bucket }, { 0.0, { money = 1000, bank = 1000 }, { ticket = 1 }, {}, 0 }, how)
        eq(W.got(1, "over")[1][1], ({ move = "full", ["break"] = "failed", item = "failed", stuck = "returned" })[how])
        eq(select(3, W.click(1, "look"))[3] % 100, how == "stuck" and 7 or 0)
        eq({ W.errors, W.flags }, { {}, {} })
        eq(W.logs, how == "stuck" and { "Price returned" } or {})
    end
end)

test("whoever has the price back is back where they were, however late they are", function()
    for lag = 8600, 14000, 300 do
        local anna = start()
        W.lag = lag
        W.click(1, "go", 1)
        W.run(40000)
        local paid = anna.money.money == 900
        eq(anna.at.x, paid and 1000.0 or 0.0, lag)
        eq(#W.got(1, "over"), paid and 0 or 1)
    end
    local anna = start()
    W.lag = 2000
    W.click(1, "go", 1)
    W.run(6000)
    eq(anna.money.money, 900)
    W.fire("onResourceStop", "raven_travel")
    W.run(9000)
    eq({ anna.at.x, anna.money.money }, { 0.0, 1000 })
end)

test("a journey that failed cannot be begun again at once, whatever the destination asks for", function()
    local anna = start(function(config) config.Zones[1].list[1].wait = 0 end)
    W.stuck = true
    local rounds = 0
    for _ = 1, 4 do
        rounds = rounds + (W.click(1, "go", 1) and 1 or 0)
        W.run(15500)
    end
    eq(rounds, 1)
    eq({ W.click(1, "go", 5) }, { false, "wait" })
    eq(anna.money.money, 1000)
    eq(W.out.travel(1, "square", { free = true }), true)
end)

test("whoever is somewhere else when the time is over is written down and brought back", function()
    local anna = start()
    W.stuck = true
    W.click(1, "go", 1)
    W.run(6000)
    anna.at.x = -5000.0
    W.stuck = false
    W.run(12000)
    eq({ anna.at.x, anna.money.money, #W.flags }, { 0.0, 1000, 1 })
    anna = start()
    W.stuck = true
    W.click(1, "go", 1)
    W.run(6000)
    anna.at.x, W.states.jailed, W.stuck = -5000.0, { [1] = true }, false
    W.run(12000)
    eq({ anna.at.x, anna.money.money, W.flags, anna.exempt }, { -5000.0, 1000, {}, false })
end)

test("who comes back is asked for each of them, a passenger somebody else has now stays where they are", function()
    local function ride(change)
        local anna = start()
        anna.items.ticket = 1
        local people = { anna, W.enter(2, "ben"), W.enter(3, "cleo") }
        W.car({ 1, 2, 3 })
        W.stuck = true
        eq({ W.click(1, "go", 3) }, { true })
        W.run(6000)
        change(people)
        W.stuck = false
        W.run(12000)
        eq(anna.money.money, 1000)
        return { people[1].at.x, people[2].at.x, people[3].at.x }, { people[1].exempt, people[2].exempt, people[3].exempt }
    end
    local places, exempt = ride(function(people)
        W.states.jailed, W.states.cuffed, people[2].at.x = { [2] = true }, { [2] = true }, 700.0
        people[3].at.x = 3100.0
    end)
    eq({ places, exempt }, { { 0.0, 700.0, 0.0 }, { true, false, true } })
    places, exempt = ride(function(people)
        people[2].at.x = -5000.0
    end)
    eq({ places, exempt, #W.flags }, { { 0.0, 0.0, 0.0 }, { true, true, true }, 1 })
    places = ride(function(people)
        W.states.jailed, people[1].at.x = { [1] = true }, 700.0
        people[2].at.x = 3100.0
    end)
    eq({ places, #W.flags }, { { 700.0, 0.0, 0.0 }, 0 })
    places = ride(function(people)
        W.states.cuffed, W.states.dead, W.states.carried = { [2] = true }, { [3] = true }, { [2] = true }
        people[2].at.x, people[3].at.x = 3100.0, 3100.0
    end)
    eq({ places, #W.flags }, { { 0.0, 0.0, 0.0 }, 0 })
end)

test("a passenger who stays there although the price went back is written down", function()
    local anna = start()
    anna.items.ticket = 1
    local ben = W.enter(2, "ben")
    W.car({ 1, 2 })
    W.stuck = true
    W.click(1, "go", 3)
    W.run(6000)
    ben.at.x = 3100.0
    W.run(16000)
    eq({ anna.at.x, anna.money.money, #W.flags, W.flags[1] and W.flags[1][1] }, { 0.0, 1000, 1, 2 })
end)

test("whoever was left where another script had them is looked at as well, unless it still has them", function()
    for _, out in ipairs({ true, false }) do
        local anna = start()
        W.stuck = true
        W.click(1, "go", 1)
        W.run(6000)
        W.states.jailed = { [1] = true }
        W.run(9500)
        eq({ anna.money.money, #W.flags }, { 1000, 0 })
        W.states.jailed[1] = not out
        anna.at.x = 1000.0
        W.run(5000)
        eq(#W.flags, out and 1 or 0)
    end
end)

test("the anti-cheat looks away until somebody has landed, and no longer", function()
    local anna = start(nil, { items = { ticket = 1 } })
    local ben = W.enter(2, "char1:ben")
    W.car({ 1, 2 })
    ben.lag = 3000
    W.click(1, "go", 3)
    W.run(6500)
    eq({ anna.exempt, ben.exempt, #W.got(1, "there") }, { false, true, 1 })
end)

test("an item that can not be given back is kept in mind until it can", function()
    local anna = start(nil, { items = { ticket = 1 } })
    W.stuck = true
    W.click(1, "go", 3)
    W.run(6000)
    W.refuse = "give"
    W.run(12000)
    eq({ anna.money.money, anna.items.ticket, anna.meta.travel }, { 1000, 0, { { kind = "item", name = "ticket", count = 1 } } })
    W.quit(1)
    anna = W.enter(1, "char1:anna")
    eq({ anna.items.ticket, #anna.meta.travel, #W.said }, { 0, 1, 0 })
    W.refuse = nil
    W.quit(1)
    anna = W.enter(1, "char1:anna")
    eq({ anna.items.ticket, anna.meta, #W.said, anna.money.money }, { 1, {}, 1, 1000 })
end)

test("whoever is moved late still arrives", function()
    local anna = start()
    W.lag = 7000
    W.click(1, "go", 1)
    W.run(13000)
    eq({ anna.at.x, anna.money.money, #W.got(1, "there") }, { 1000.0, 900, 1 })
end)

test("a crash at any moment loses no money: it is there, or they have arrived", function()
    local moments, last = {}, nil
    start(nil, { items = { ticket = 1 } })
    W.lag = 600
    W.each = function(now)
        if now ~= last then
            moments[#moments + 1], last = now, now
        end
    end
    local begin = GetGameTimer()
    W.click(1, "go", 3)
    W.run(9000)
    assert(#moments > 20, #moments)
    for i = 1, #moments do
        moments[i] = moments[i] - begin
    end
    local ways = {}
    for _, saved in ipairs(moments) do
        for _, crashed in ipairs({ saved, saved + 1000, saved + 20000 }) do
            local anna = start(nil, { items = { ticket = 1 } })
            W.save(1)
            W.lag = 600
            local from = GetGameTimer()
            W.each = function(now)
                if now - from <= saved then
                    W.save(1)
                end
            end
            W.click(1, "go", 3)
            W.run(crashed)
            W.crash()
            anna = W.enter(1, "char1:anna")
            local whole = anna.money.money == 1000 and anna.items.ticket == 1
            local there = anna.at.x == 3000.0 and anna.money.money == 800 and anna.items.ticket == 0
            assert(whole or there, ("saved %d crashed %d: %s at %s"):format(saved, crashed, anna.money.money, anna.at.x))
            eq(anna.meta, {})
            ways[whole and "whole" or "there"] = true
            W.quit(1)
            anna = W.enter(1, "char1:anna")
            assert(anna.money.money <= 1000 and anna.items.ticket <= 1)
        end
    end
    eq(ways, { whole = true, there = true })
end)

test("leaving at any moment settles it before the save", function()
    for ms = 0, 9000, 200 do
        start(nil, { items = { ticket = 1 } })
        W.lag = 600
        W.click(1, "go", 3)
        W.run(ms)
        W.quit(1)
        W.run(20000)
        local row = W.users["char1:anna"]
        local whole, there = row.money.money == 1000 and row.items.ticket == 1, row.at.x == 3000.0 and row.money.money == 800
        assert((whole or there) and row.meta.travel == nil, ms)
        clean()
    end
end)

test("a stop of the resource settles it as well", function()
    for ms = 0, 9000, 200 do
        local anna = start(nil, { items = { ticket = 1 } })
        W.lag = 600
        W.click(1, "go", 3)
        W.run(ms)
        W.fire("onResourceStop", "raven_travel")
        local whole, there = anna.money.money == 1000 and anna.items.ticket == 1, anna.at.x == 3000.0 and anna.money.money == 800
        assert((whole or there) and anna.meta.travel == nil, ms)
    end
end)

test("nobody goes from inside a vehicle, except where it comes along or stays", function()
    start()
    W.car({ 1 })
    eq({ W.click(1, "go", 1) }, { false, "get_out" })
    local anna = start(function(config) config.Zones[1].list[1].vehicle = "leave" end)
    W.car({ 1 })
    W.click(1, "go", 1)
    W.run(6000)
    eq({ anna.at.x, W.got(1, "leave")[1][3] }, { 1000.0, 0 })
    start(function(config) config.Features.vehicles = false end, { items = { ticket = 1 } })
    W.car({ 1 })
    eq({ W.click(1, "go", 3) }, { false, "get_out" })
end)

test("a vehicle comes along with everybody in it, the driver pays", function()
    local anna = start(nil, { items = { ticket = 1 } })
    local ben = W.enter(2, "char1:ben")
    W.car({ 1, 2 })
    eq({ W.click(2, "go", 3) }, { false, "no_item", "ticket" })
    ben.items.ticket = 1
    eq({ W.click(2, "go", 3) }, { false, "not_driver" })
    eq(W.click(1, "go", 3), true)
    eq({ W.click(2, "go", 1) }, { false, "busy" })
    eq(W.click(2, "stop"), false)
    W.run(6500)
    eq({ anna.at.x, ben.at.x, anna.money.money, ben.money.money, anna.items.ticket, ben.items.ticket }, { 3100.0, 3100.0, 800, 1000, 0, 1 })
    eq({ W.got(1, "leave")[1][3], W.got(2, "leave")[1][3], #W.got(2, "there") }, { 1, 2, 1 })
    eq({ W.got(1, "trip")[1], W.got(2, "trip")[1] }, { { 3, 5, n = 2 }, { 3, 5, true, n = 3 } })
end)

test("a passenger who may not go there keeps the vehicle", function()
    for _, name in ipairs({ "cuffed", "wanted", "dead" }) do
        start(nil, { items = { ticket = 1 } })
        W.enter(2, "char1:ben")
        W.car({ 1, 2 })
        W.states[name] = { [2] = true }
        eq({ W.click(1, "go", 3) }, { false, "passenger" })
    end
    local anna = start(nil, { items = { ticket = 1 } })
    W.enter(2, "char1:ben")
    local car = W.car({ 1 })
    W.states.cuffed = { [2] = true }
    W.click(1, "go", 3)
    W.run(4900)
    W.players[2].car, car.people[2] = car, 2
    W.run(6000)
    eq({ anna.at.x, anna.money.money, W.got(1, "over")[1][1] }, { 0.0, 1000, "passenger" })
end)

test("getting out or changing the vehicle on the way costs nothing", function()
    local anna = start(nil, { items = { ticket = 1 } })
    local ben = W.enter(2, "char1:ben")
    local car = W.car({ 1, 2 })
    W.click(1, "go", 3)
    W.run(3000)
    ben.car, car.people = nil, { 1 }
    W.run(4000)
    eq({ anna.at.x, ben.at.x, #W.got(2, "over"), W.out.getJourney(2) }, { 3100.0, 0.0, 1, nil })
    anna = start(nil, { items = { ticket = 1 } })
    W.car({ 1 })
    W.click(1, "go", 3)
    W.run(5100)
    anna.car = nil
    W.run(6000)
    eq({ anna.at.x, anna.money.money, W.got(1, "over")[1][1] }, { 0.0, 1000, "refused" })
end)

test("a passenger who leaves the server does not hold the others up", function()
    local anna = start(nil, { items = { ticket = 1 } })
    W.enter(2, "char1:ben")
    local car = W.car({ 1, 2 })
    W.click(1, "go", 3)
    W.run(2000)
    car.people = { 1 }
    W.quit(2)
    W.run(5000)
    eq({ anna.at.x, anna.money.money }, { 3100.0, 800 })
    clean()
end)

test("a dimension is entered, and left again when they do not arrive", function()
    local anna = start()
    W.click(1, "go", 5)
    W.run(1000)
    eq({ anna.bucket, anna.at.x }, { "club", 5000.0 })
    anna = start()
    W.stuck = true
    W.click(1, "go", 5)
    W.run(1000)
    eq({ anna.bucket, anna.exempt }, { "club", true })
    W.run(10000)
    eq({ anna.bucket, anna.exempt, W.got(1, "over")[1][1] }, { 0, true, "stopped" })
end)

test("a hook can refuse, at the start and at the end, and may take its time", function()
    local anna = start()
    local asked = 0
    Config.Hooks.WillTravel = function(id, what)
        asked = asked + 1
        eq({ id, what.name, what.zone, what.price, what.vehicle }, { 1, "square", "first", 100, false })
        return asked == 1, "Not today"
    end
    eq(W.click(1, "go", 1), true)
    W.run(9000)
    eq({ asked, anna.at.x, anna.money.money, W.got(1, "over")[1][1] }, { 2, 0.0, 1000, "Not today" })
    eq({ W.click(1, "go", 1) }, { false, "Not today" })
    Config.Hooks.WillTravel = function() Wait(500) return true end
    eq(W.click(1, "go", 1), nil)
    eq({ W.click(1, "go", 1) }, { false, "busy" })
    W.run(200)
    W.quit(1)
    W.run(9000)
    clean()
    eq({ W.users["char1:anna"].money.money, W.out.getJourney(1) }, { 1000, nil })
end)

test("two hundred clicks go once and pay once", function()
    local anna = start()
    for _ = 1, 200 do
        W.click(1, "go", 1)
    end
    W.run(9000)
    eq({ anna.money.money, #W.got(1, "there") }, { 900, 1 })
end)

test("other scripts send, stop, hold back and ask", function()
    local anna = start()
    anna.at.x = 100.0
    eq({ W.out.travel(1, "nowhere") }, { false, "gone" })
    eq({ W.out.travel(9, "square") }, { false, "refused" })
    eq(W.out.travel(1, "square", { free = true }), true)
    eq({ W.out.getJourney(1), W.out.stop(1), W.out.getJourney(1) }, { "square", true, nil })
    W.out.travel(1, "square", { free = true })
    W.run(6000)
    eq({ anna.at.x, anna.money.money }, { 1000.0, 1000 })
    eq(W.out.getDestinations(1)[1].why, nil)
    anna.items.ticket = 1
    eq(W.out.travel(1, "farm", { free = true }), true)
    W.run(6000)
    eq({ anna.at.x, anna.money.money, anna.items.ticket }, { 3000.0, 1000, 1 })
    anna.items.ticket = 0
    W.caller = "game"
    W.out.travel(1, "square")
    W.out.block(1, true)
    eq({ W.out.getBlock(1), W.out.getJourney(1) }, { "refused", nil })
    W.caller = "other"
    W.out.block(1, true)
    W.out.block(1, false)
    eq(W.out.getBlock(1), "refused")
    W.fire("onResourceStop", "game")
    eq(W.out.getBlock(1), nil)
    local list = W.out.getDestinations(1)
    eq({ #list, list[2].name, list[2].why, list[3].why }, { 4, "arena", "no_money", "no_item" })
    eq(#W.out.getDestinations(), 5)
end)

test("a journey nobody pays for says so to nobody", function()
    local anna = start(function(config) config.Features.prices = false end, { money = { money = 0, bank = 0 } })
    W.click(1, "go", 1)
    W.run(6000)
    eq({ anna.at.x, anna.money.money, anna.meta }, { 1000.0, 0, {} })
end)

test("what the server does not have is said when it starts", function()
    W.fresh()
    W.unknown = { ticket = true, club = true }
    W.boot()
    table.sort(W.console)
    eq(W.console, { "club: the server has no dimension club, nobody can go there", "farm: the server has no item ticket, nobody can go there" })
    W.unknown = { club = "room", cash = true }
    W.boot(function(config) config.Pay = "cash" end)
    table.sort(W.console)
    eq(W.console, { "Config.Pay: the server has no account cash, nobody can pay with it", "club: the dimension club has rooms, write room = \"own\" or a name" })
    W.boot(function(config) config.Zones[2].list[2].room = "own" config.Pay = { 5 } end)
    eq(W.console, { "Config.Pay: 5 is no name of an account, it is left out" })
end)

test("two thousand on the way at once take one thread and little time", function()
    W.fresh()
    W.boot()
    for id = 1, 2000 do
        W.enter(id, "char1:p" .. id)
    end
    local begin = os.clock()
    for id = 1, 2000 do
        eq(TravelTrips.start(id, TravelTrips.book.list[1]), true)
    end
    local started = os.clock()
    W.run(6500)
    local done = os.clock()
    local there = 0
    for id = 1, 2000 do
        there = there + (W.players[id].at.x >= 1000 and W.players[id].money.money == 900 and 1 or 0)
    end
    eq(there, 2000)
    print(("2000 at once: %.0f ms to begin, %.0f ms for the countdown and the way of all"):format((started - begin) * 1000, (done - started) * 1000))
end)
