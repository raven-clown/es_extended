load_module("raven_market/tests/world.lua")

local ITEM, MONEY, WEAPON, GANGCAR, OWNCAR = 1, 2, 3, 4, 5
local PRICE = { 5, 10, 60, 40, 50 }

local function start(level)
    W.fresh()
    W.hooks = nil
    W.character("anna", 100, 100)
    W.gang(7, 500, { "anna" }, level or 3)
    W.boot()
    W.enter(1, "anna")
    W.open(1, "back")
end

--@ How many times anna has what the good is, in the tables
local function has(n)
    local row, cars = W.users.anna, 0
    for _, car in pairs(W.cars) do
        if n == GANGCAR and car.owner == "gang:7" or n == OWNCAR and car.owner == "anna" then
            cars = cars + 1
        end
    end
    if n >= GANGCAR then
        return cars
    elseif n == ITEM then
        return (row.items.bandage or 0) / 10
    elseif n == MONEY then
        return row.money.black_money / 1000
    end
    return row.weapons.WEAPON_PISTOL and 1 or 0
end

local function spent()
    return 500 - W.gangs[7].tickets
end

local function openRows()
    local count = 0
    for _, row in pairs(W.orders) do
        count = count + ((row.state == 1 or row.state == 5) and 1 or 0)
    end
    return count
end

--@ Either the gang paid and anna has it, or neither, and nothing is left open
local function whole(n, where)
    eq(spent(), has(n) * PRICE[n], where .. ": tickets and goods fit together")
    eq(has(n) <= 1, true, where .. ": never twice")
    eq(openRows(), 0, where .. ": nothing left open")
    eq(W.errors, {}, where .. ": no errors")
end

local function to(n)
    return n == OWNCAR and 2 or nil
end

test("a purchase takes tickets and hands out the thing", function()
    for n = ITEM, OWNCAR do
        start()
        eq({ W.click(1, "gangbuy", n, 1, to(n)) }, { true }, "good " .. n)
        W.quit(1)
        eq(has(n), 1)
        whole(n, "good " .. n)
        eq(W.logs, { "Bought with tickets" })
    end
end)

test("the mark is gone from the player once a purchase is over", function()
    start()
    W.click(1, "gangbuy", ITEM, 1)
    eq(W.players[1].marks, {})
end)

test("a crash at every step keeps tickets and goods together", function()
    for n = ITEM, OWNCAR do
        start()
        local before = W.steps
        W.click(1, "gangbuy", n, 1, to(n))
        local steps = W.steps - before
        eq(steps > 6, true, "there are steps")
        for at = 1, steps do
            start()
            W.crashAt = W.steps + at
            W.click(1, "gangbuy", n, 1, to(n))
            eq(W.down, true, "it crashed")
            W.crash()
            W.enter(1, "anna")
            W.run(120000)
            W.quit(1)
            whole(n, ("good %d, step %d, back at once"):format(n, at))

            start()
            W.crashAt = W.steps + at
            W.click(1, "gangbuy", n, 1, to(n))
            W.crash()
            W.run(1200000)
            whole(n, ("good %d, step %d, never back"):format(n, at))
        end
    end
end)

test("a crash in the middle of the repair is repaired as well", function()
    for n = ITEM, OWNCAR do
        for at = 1, 14 do
            for again = 1, 8 do
                start()
                W.crashAt = W.steps + at
                W.click(1, "gangbuy", n, 1, to(n))
                if W.down then
                    W.crash()
                    W.enter(1, "anna")
                    W.crashAt = W.steps + again
                    W.run(120000)
                    if W.down then
                        W.crash()
                        W.enter(1, "anna")
                    end
                    W.crashAt = nil
                    W.run(120000)
                    W.quit(1)
                    whole(n, ("good %d, step %d, then %d"):format(n, at, again))
                end
            end
        end
    end
end)

test("the resource starts again at every step while the player stays", function()
    for n = ITEM, OWNCAR do
        for at = 1, 14 do
            start()
            W.crashAt = W.steps + at
            W.click(1, "gangbuy", n, 1, to(n))
            if W.down then
                W.restart()
                W.run(120000)
                W.quit(1)
                whole(n, ("good %d, step %d"):format(n, at))
            end
        end
    end
end)

test("an answer that gets lost at every step is found out later", function()
    for _, how in ipairs({ "before", "after" }) do
        for n = ITEM, OWNCAR do
            for at = 1, 14 do
                start()
                W.failAt, W.failHow = W.steps + at, how
                local ok, why = W.click(1, "gangbuy", n, 1, to(n))
                W.failAt = nil
                W.run(180000)
                W.quit(1)
                whole(n, ("good %d, step %d, %s"):format(n, at, how))
                if ok then
                    eq(has(n), 1, "who was told yes has it")
                else
                    eq(why ~= nil, true, "a no says why")
                end
            end
        end
    end
end)

test("a player who leaves at every step", function()
    for _, lost in ipairs({ false, true }) do
        for n = ITEM, OWNCAR do
            for at = 1, 14 do
                start()
                local left = false
                W.during = { W.steps + at, function()
                    left = true
                    W.slowQuit(1)
                    SetTimeout(5000, function()
                        W.landed("anna", lost)
                    end)
                end }
                W.click(1, "gangbuy", n, 1, to(n))
                W.during = nil
                W.run(1200000)
                if not left then
                    W.quit(1)
                end
                whole(n, ("good %d, step %d, %s"):format(n, at, lost and "not saved" or "saved"))
            end
        end
    end
end)

test("two purchases at once are two purchases", function()
    start()
    for i = 1, 2 do
        W.events["raven_market:do"](1, 90000 + i, MarketWire.DOES.gangbuy, ITEM, 1)
    end
    W.run(5000)
    W.quit(1)
    eq(W.users.anna.items.bandage, 20)
    eq(spent(), 10)
end)

test("the same request twice is done once", function()
    start()
    for _ = 1, 2 do
        W.events["raven_market:do"](1, 90010, MarketWire.DOES.gangbuy, ITEM, 1)
    end
    W.run(5000)
    W.events["raven_market:do"](1, 90010, MarketWire.DOES.gangbuy, ITEM, 1)
    W.run(5000)
    W.quit(1)
    eq(W.users.anna.items.bandage, 10)
    eq(spent(), 5)
end)

test("every refusal says why and takes nothing", function()
    local function refused(n, times, chosen, want, prepare, level)
        start(level)
        if prepare then
            prepare()
        end
        local ok, why = W.click(1, "gangbuy", n, times, chosen)
        eq({ ok, why }, { false, want })
        W.run(1000)
        eq(spent(), W.taken or 0, want)
        eq(openRows(), 0)
        W.taken = nil
    end
    refused(ITEM, 200, nil, "bad_amount")
    refused(ITEM, 0, nil, "bad_amount")
    refused(ITEM, 1.5, nil, "bad_amount")
    refused(WEAPON, 1, nil, "low_level", nil, 1)
    refused(ITEM, 1, nil, "few_tickets", function()
        W.gangs[7].tickets, W.taken = 4, 496
    end)
    refused(ITEM, 1, nil, "no_right", function()
        W.gangs[7].members.anna.shop = false
    end)
    refused(ITEM, 1, nil, "no_space", function()
        W.limit = 5
    end)
    refused(WEAPON, 1, nil, "have_weapon", function()
        W.players[1].weapons.WEAPON_PISTOL = {}
    end)
    refused(OWNCAR, 1, nil, "choose_to")
    refused(GANGCAR, 1, 2, "choose_to")
    refused(GANGCAR, 1, nil, "cars_full", function()
        W.full = true
    end)
    W.full = nil
    refused(OWNCAR, 1, 2, "no_garage", function()
        W.state.raven_garage = "stopped"
    end)
    refused(ITEM, 1, nil, "gangs_off", function()
        W.state.raven_gangsystem = "stopped"
    end)
    refused(ITEM, 1, nil, "too_far", function()
        W.players[1].coords = vector3(10.0, 0.0, 0.0)
    end)
    refused(ITEM, 1, nil, "locked", function()
        W.locked = true
    end)
    refused(ITEM, 1, nil, "no_gang", function()
        W.gangs[7].members.anna = nil
    end)
end)

test("the framework hands out half or breaks: the tickets are back at once", function()
    for _, how in ipairs({ "hand", "half", "break" }) do
        start()
        W.refuse = how
        eq({ W.click(1, "gangbuy", ITEM, 1) }, { false, "not_handed", "error" })
        eq(spent(), 0)
        eq(W.players[1].items.bandage or 0, 0)
        eq(W.players[1].marks, {})
        eq(openRows(), 0)
    end
end)

test("a bag that is full after the tickets were taken gives them back", function()
    start()
    W.during = { W.steps + 3, function()
        W.limit = 5
    end }
    eq({ W.click(1, "gangbuy", ITEM, 1) }, { false, "no_space", "error" })
    eq(spent(), 0)
    eq(openRows(), 0)
end)

test("somebody else gets the plate in the meantime: no vehicle, and the tickets are back", function()
    for _, n in ipairs({ GANGCAR, OWNCAR }) do
        start()
        W.steps = 0
        W.during = { 1, function()
            W.cars[("MKT %03d"):format(W.plates)] = { owner = "bob", model = "blista" }
        end }
        eq((W.click(1, "gangbuy", n, 1, to(n))), false)
        W.run(120000)
        eq({ spent(), has(n), openRows() }, { 0, 0, 0 })
    end
end)

test("somebody else got the plate and the tickets can not go back at first: they do later, also after a restart", function()
    for _, n in ipairs({ GANGCAR, OWNCAR }) do
        for at = 3, 12 do
            for _, again in ipairs({ false, true }) do
                start()
                W.steps = 0
                W.during = { 1, function()
                    W.cars[("MKT %03d"):format(W.plates)] = { owner = "bob", model = "blista" }
                end }
                W.failAt = at
                eq((W.click(1, "gangbuy", n, 1, to(n))), false)
                W.failAt = nil
                if again then
                    W.restart()
                end
                W.run(300000)
                eq({ spent(), has(n), openRows() }, { 0, 0, 0 }, ("good %d, step %d, %s"):format(n, at, again and "restart" or "no restart"))
            end
        end
    end
end)

--@ The resource stops while it is asked and never answers. done: what it was asked for happened before that
local function silent(resource, name, done)
    local api = exports[resource]
    local real = api[name]
    api[name] = function(self, ...)
        api[name] = real
        if done then
            real(self, ...)
        end
        W.state[resource] = "stopped"
        SetTimeout(3000, function()
            W.state[resource] = "started"
        end)
        Citizen.Await(promise.new())
    end
    return function()
        api[name] = real
    end
end

test("a resource that stops in the middle of a purchase holds nobody up", function()
    for _, case in ipairs({
        { ITEM, "raven_gangsystem", "payTickets" }, { GANGCAR, "raven_gangsystem", "payTickets" }, { GANGCAR, "raven_gangsystem", "giveGangVehicle" },
        { OWNCAR, "raven_garage", "addVehicle" }, { OWNCAR, "raven_garage", "newPlate" },
    }) do
        for _, done in ipairs({ false, true }) do
            local n = case[1]
            start()
            local undo = silent(case[2], case[3], done)
            local ok, why = W.click(1, "gangbuy", n, 1, to(n))
            undo()
            --@ Only the garage can say yes afterwards, it has the plate
            eq(ok or why, done and has(n) == 1 or case[3] == "newPlate" and "no_garage" or "order_waits", case[3] .. ": the player hears something")
            --@ Another purchase of somebody else that has to be looked at later
            W.character("bob", 100, 100)
            W.gangs[7].members.bob = { shop = true }
            W.enter(2, "bob")
            W.open(2, "back")
            W.failAt = W.steps + 3
            W.click(2, "gangbuy", ITEM, 1)
            W.failAt = nil
            W.run(300000)
            eq(MarketOrders.count(), 0, case[3] .. ": nobody waits for it")
            W.quit(2)
            eq(spent() - (W.users.bob.items.bandage or 0) / 10 * PRICE[ITEM], (W.quit(1) or has(n)) * PRICE[n], case[3] .. ": tickets and goods fit together")
            eq(openRows(), 0)
        end
    end
end)

test("tickets are not given back while the gang system may still be taking them", function()
    start()
    local G = exports.raven_gangsystem
    local real = G.payTickets
    G.payTickets = function(self, ...)
        G.payTickets = real
        Wait(45000)
        return real(self, ...)
    end
    eq({ W.click(1, "gangbuy", ITEM, 1) }, { false, "order_waits", "info" })
    G.payTickets = real
    W.run(300000)
    W.quit(1)
    whole(ITEM, "late")
end)

test("a hook that never answers holds up nobody else", function()
    W.hooks = function(hooks)
        local asked = 0
        hooks.WillBuy = function(playerId)
            asked = asked + (playerId == 1 and 1 or 0)
            if playerId == 1 and asked == 2 then
                Citizen.Await(promise.new())
            end
        end
    end
    W.fresh()
    W.character("anna", 100, 100)
    W.character("bob", 100, 100)
    W.gang(7, 500, { "anna", "bob" }, 3)
    W.boot()
    W.enter(1, "anna")
    W.enter(2, "bob")
    W.open(1, "back")
    W.open(2, "back")
    for _, playerId in ipairs({ 1, 2 }) do
        W.failAt = W.steps + 3
        eq({ W.click(playerId, "gangbuy", ITEM, 1) }, { false, "order_waits", "info" })
    end
    W.failAt = nil
    W.events["raven_market:do"](1, 90020, MarketWire.DOES.gangbuy, ITEM, 1)
    W.run(300000)
    eq(MarketOrders.count(), 1)
    W.hooks = nil
end)

test("tickets that come back later are told", function()
    start()
    W.crashAt = W.steps + 4
    W.click(1, "gangbuy", ITEM, 1)
    W.crash()
    W.enter(1, "anna")
    W.run(120000)
    eq(spent(), 0)
    eq(W.said[#W.said].key, "tickets_back")
    eq(W.said[#W.said].args, { 5 })
    eq(W.heard[#W.heard].name, "raven_market:returned")
end)

test("a number the gang system knows from an older purchase hands nothing out and gives nothing back", function()
    start()
    W.click(1, "gangbuy", ITEM, 1)
    local first = next(W.orders)
    --@ The table of raven_market was emptied, the clock went back
    W.orders = {}
    W.epoch = W.epoch - 1000000
    for second = 0, 2 do
        W.refs["market:" .. RavenMarks.stamp(0, os.time() + second)] = { gang = 7, price = 5 }
    end
    W.restart()
    W.open(1, "back")
    local before = W.gangs[7].tickets
    eq({ W.click(1, "gangbuy", ITEM, 1) }, { false, "refused", "error" })
    W.run(120000)
    eq({ W.gangs[7].tickets, W.players[1].items.bandage, openRows() }, { before, 10, 0 })
    eq(first ~= next(W.orders), true)
    W.epoch = W.epoch + 1000000
end)

test("purchases that are over are deleted after a while, open ones never", function()
    start()
    W.click(1, "gangbuy", ITEM, 1)
    W.orders[5] = { id = 5, state = 1, identifier = "gone", gang = 7, shop = "back", price = 1, kind = 1, name = "x", count = 1 }
    Config.DatabaseClean(RavenMarks.from(os.time() + 31 * 86400))
    eq(next(W.orders), 5)
end)
