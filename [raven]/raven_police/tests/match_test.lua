load_module("raven_police/tests/world.lua")
local W = _G.W

local THEFT <const> = 4

--@ Two officers and somebody with their hands up, all next to each other
local function scene(change)
    W.fresh()
    W.state.raven_battleworld = "started"
    W.boot(change)
    W.officer(1, "cop")
    W.join(2, "thief", { at = 1.0 })
    W.officer(3, "partner", { at = 1.0 })
    W.players[2].hands = true
end

local function clean()
    eq(W.errors, {})
end

local function charge(officer, target)
    W.said = {}
    return W.page(officer, { targets = tostring(target), charges = tostring(THEFT) }, PoliceWire.PAGE.charge)
end

--@ A script that runs an event says it with the export
local function forbid(by, id, on)
    W.caller = by
    local ok, why = W.out.forbidPolice(id, on)
    W.caller = nil
    W.run(50)
    return ok, why
end

test("nobody puts handcuffs on somebody in a match, and afterwards it works again", function()
    scene()
    W.match(2, true)
    W.act(1, "cuff", 2)
    eq({ W.told(1), W.out.isCuffed(2), W.count("work", 1) }, { "target_in_event", false, 0 })
    W.match(2, false)
    W.act(1, "cuff", 2)
    eq(W.out.isCuffed(2), true)
    clean()
end)

test("an officer in a match does nothing to anybody", function()
    scene()
    W.car(5000, { at = 1.0 })
    W.match(1, true)
    W.act(1, "cuff", 2)
    eq({ W.told(1), W.out.isCuffed(2) }, { "you_in_event", false })
    W.cuff(2)
    W.pose = nil
    for _, what in ipairs({ "uncuff", "escort", "enter", "search" }) do
        W.said = {}
        W.act(1, what, 2, 5000)
        eq({ what, W.told(1) }, { what, "you_in_event" })
    end
    --@ raven_hold was never asked, not even for a moment
    eq(W.pose, nil)
    W.sit(2, 5000)
    W.act(1, "exit", 2)
    eq({ W.told(1), GetVehiclePedIsIn(1002) }, { "you_in_event", 5000 })
    W.sit(2, nil)
    eq({ charge(1, 2), W.told(1) }, { false, "you_in_event" })
    eq({ W.out.isCuffed(2), W.carried[1], W.searched, #W.logs }, { true, nil, nil, 1 })
    clean()
end)

test("somebody in a match is not walked along, seated, searched or charged", function()
    scene()
    W.car(5000, { at = 1.0 })
    W.match(2, true)
    for _, what in ipairs({ "uncuff", "escort", "enter", "search" }) do
        W.act(1, what, 2, 5000)
    end
    eq({ W.carried[1], W.searched, W.cars[5000].seats }, { nil, nil, {} })
    eq({ charge(1, 2), W.told(1) }, { false, "target_in_event" })
    W.players[2].down = true
    W.act(1, "search", 2)
    eq({ W.told(1), W.searched }, { "target_in_event", nil })
    eq(next(W.rows.records), nil)
    clean()
end)

test("the card of somebody in a match can still be looked at", function()
    scene()
    W.match(2, true)
    W.act(1, "card", 2)
    eq(W.count("card", 1), 1)
    clean()
end)

test("a match that starts while the bar runs ends it, for both sides", function()
    for _, who in ipairs({ 1, 2 }) do
        scene()
        W.act(1, "cuff", 2, nil, 1000)
        W.match(who, true)
        W.run(4000)
        eq({ W.out.isCuffed(2), W.told(1), W.last("work", 1)[1], W.last("held", 2)[1] }, { false, who == 1 and "you_in_event" or "target_in_event", false, false })
        clean()
    end
end)

test("a match that starts while a hook waits", function()
    scene()
    W.hooks = function(hooks)
        hooks.WillCuff = function()
            Wait(500)
            return true
        end
        hooks.WillAct = hooks.WillCuff
        hooks.WillCharge = hooks.WillCuff
    end
    W.boot()
    W.car(5000, { at = 1.0 })
    local function during(run)
        W.match(1, false)
        SetTimeout(200, function()
            W.fire("raven_battleworld:entered", 1, "ABCD", 1)
        end)
        W.said = {}
        run()
        W.run(1000)
        return W.told(1)
    end
    eq(during(function()
        W.act(1, "cuff", 2)
    end), "you_in_event")
    eq(W.out.isCuffed(2), false)
    W.cuff(2)
    for _, what in ipairs({ "escort", "enter", "search" }) do
        eq({ what, during(function()
            W.act(1, what, 2, 5000)
        end) }, { what, "you_in_event" })
    end
    eq(during(function()
        charge(1, 2)
    end), "you_in_event")
    eq({ W.carried[1], W.cars[5000].seats, W.searched, next(W.rows.records) }, { nil, {}, nil, nil })
    clean()
end)

test("a match that starts between letting go and the vehicle", function()
    scene()
    W.car(5000, { at = 1.0 })
    W.cuff(2)
    W.act(1, "escort", 2)
    W.act(1, "enter", 2, 5000, 100)
    eq(W.carried[1], nil)
    W.match(2, true)
    W.run(8000)
    eq({ W.count("seat", 2), W.cars[5000].seats, W.told(1) }, { 0, {}, "target_in_event" })
    clean()
end)

test("an event that starts while raven_hold waits", function()
    scene()
    W.cuff(2)
    local hold = exports.raven_hold
    local carry = hold.carry
    hold.carry = function(...)
        Wait(500)
        return carry(...)
    end
    W.act(1, "escort", 2, nil, 200)
    forbid("race", 2, true)
    W.run(1000)
    hold.carry = carry
    eq({ W.carried[1], W.told(1) }, { nil, "target_in_event" })
    clean()
end)

test("a search that is open ends, for both sides", function()
    for _, who in ipairs({ 1, 2 }) do
        scene()
        W.act(1, "search", 2)
        eq(W.open, { 1, 2 })
        forbid("race", 3, true)
        eq(W.open, { 1, 2 })
        forbid("race", who, true)
        eq({ who, W.open }, { who, nil })
        clean()
    end
end)

test("an event that starts while raven_inventory waits closes the search again", function()
    scene()
    W.searchWaits = 500
    W.act(1, "search", 2, nil, 200)
    forbid("race", 1, true)
    W.run(1000)
    eq({ W.open, W.told(1), #W.logs }, { nil, "you_in_event", 0 })
    clean()
end)

test("only a search of an officer ends, a robbery is not our business", function()
    scene()
    W.act(1, "search", 2)
    W.open = { 1, 2, true }
    forbid("race", 1, true)
    eq(W.open, { 1, 2, true })
    W.open = { 3, 2 }
    forbid("race", 1, false)
    forbid("race", 1, true)
    eq(W.open, { 3, 2 })
    clean()
end)

test("handcuffs rest during a match, and are back on when it is over", function()
    scene()
    W.cuff(2)
    W.match(2, true)
    eq({ W.out.isCuffed(2), Player(2).state.cuffed, W.last("cuffs", 2)[1], W.told(2) }, { false, false, false, "cuffs_rest" })
    eq(W.rows.cuffs.thief ~= nil, true)
    W.match(2, true)
    W.players[2].hands = true
    W.match(2, false)
    eq({ W.out.isCuffed(2), Player(2).state.cuffed, W.last("cuffs", 2)[1], W.told(2), W.players[2].hands }, { true, true, true, "you_cuffed", false })
    local heard = {}
    for i, args in ipairs(W.events_of("cuffed")) do
        heard[i] = args[2]
    end
    eq(heard, { true, false, true })
    W.act(1, "uncuff", 2)
    eq({ W.out.isCuffed(2), W.rows.cuffs.thief }, { false, nil })
    clean()
end)

test("handcuffs with a time do not come back when it ran out in the match", function()
    scene()
    assert(W.out.setCuffed(2, true, { minutes = 2 }))
    W.match(2, true)
    W.minutes(3)
    W.match(2, false)
    eq({ W.out.isCuffed(2), W.rows.cuffs.thief }, { false, nil })
    clean()
end)

test("who leaves the server in a match comes back in handcuffs, whoever hears of it first", function()
    for _, first in ipairs({ true, false }) do
        scene()
        W.cuff(2)
        W.match(2, true)
        if first then
            W.match(2, false)
        end
        W.leave(2)
        W.fire("raven_battleworld:left", 2, "ABCD")
        W.run(50)
        W.matches = {}
        W.join(2, "thief", { at = 1.0 })
        eq(W.out.isCuffed(2), true)
        clean()
    end
end)

test("somebody who is down when the match ends is brought home and keeps the handcuffs, also without raven_ambulance", function()
    for step = 0, 900, 100 do
        scene()
        W.state.raven_ambulance = nil
        W.cuff(3)
        W.cuff(2)
        W.match(2, true)
        W.go(2, 3000)
        W.players[2].down = true
        W.bag(2, "isDead", true)
        W.run(step)
        W.match(2, false)
        W.run(600)
        W.players[2].down = false
        W.bag(2, "isDead", false)
        W.go(2, 1.0)
        W.seconds(3)
        eq({ step, W.out.isCuffed(2) }, { step, true })
        --@ The next time they die it counts again
        W.bag(2, "isDead", true)
        W.seconds(2)
        W.bag(2, "isDead", false)
        W.go(2, 3000)
        W.seconds(2)
        eq({ step, W.out.isCuffed(2) }, { step, false })
        clean()
    end
end)

test("another character of the same player is still in the event", function()
    scene()
    forbid("race", 2, true)
    W.fire("esx:playerDropped", 2, "logout")
    W.run(50)
    W.join(2, "other", { at = 1.0 })
    W.act(1, "cuff", 2)
    eq(W.told(1), "target_in_event")
    clean()
end)

test("a crash in a match does not lose the handcuffs", function()
    scene()
    W.cuff(2)
    W.match(2, true)
    W.seconds(1)
    W.matches = {}
    W.crash()
    W.join(2, "thief", { at = 1.0 })
    eq(W.out.isCuffed(2), true)
    clean()
end)

test("raven_police starts again during a match: it asks who is in one", function()
    scene()
    W.cuff(2)
    W.match(2, true)
    W.seconds(1)
    W.restart()
    W.seconds(1)
    eq({ W.out.isCuffed(2), Player(2).state.cuffed == true }, { false, false })
    W.act(1, "cuff", 2)
    eq(W.told(1), "target_in_event")
    W.match(2, false)
    eq(W.out.isCuffed(2), true)
    clean()
end)

test("raven_battleworld refuses handcuffs and jail with its own code, and the pause does not get in its way", function()
    scene()
    W.names = { thief = "thief" }
    BattleBook, BattleRules, BattleState = { features = { custody = true } }, {}, { brief = function()
        return {}
    end }
    load_module("raven_battleworld/server/sides.lua")
    W.state.raven_police = "started"
    exports.raven_police = setmetatable({}, { __index = function(_, name)
        return function(_, ...)
            return W.out[name](...)
        end
    end })
    local function allowed()
        return { W.call(BattleSides.allowed, {}, 2, 1) }
    end
    eq(allowed(), { true })
    W.cuff(2)
    eq(allowed(), { false, "is_cuffed" })
    --@ They were put on after the match asked. It takes them in, and does not throw them out for handcuffs that rest
    W.match(2, true)
    eq(allowed(), { true })
    W.match(2, false)
    eq(allowed(), { false, "is_cuffed" })
    W.out.setCuffed(2, false)
    eq(allowed(), { true })
    assert(W.call(W.out.jail, 2, 10))
    eq(allowed(), { false, "is_jailed" })
    exports.raven_police, W.state.raven_police = nil, nil
    BattleBook, BattleRules, BattleState, BattleSides = nil, nil, nil, nil
    clean()
end)

test("the end of raven_battleworld and leaving the server clear it", function()
    scene()
    W.cuff(2)
    W.match(1, true)
    W.match(2, true)
    W.fire("onResourceStop", "something_else")
    W.run(50)
    eq(W.out.isCuffed(2), false)
    W.state.raven_battleworld = nil
    W.fire("onResourceStop", "raven_battleworld")
    W.run(50)
    eq(W.out.isCuffed(2), true)
    W.act(1, "uncuff", 2)
    eq(W.out.isCuffed(2), false)
    W.match(1, true)
    W.leave(1)
    W.officer(1, "cop")
    W.players[2].hands = true
    W.act(1, "cuff", 2)
    eq({ W.out.isCuffed(2), (W.told(1)) }, { true, "cuffed" })
    clean()
end)

test("every script has its own word, and only for somebody who is here", function()
    scene()
    eq({ forbid("race", 2, true), forbid("arena", 2, true), forbid("race", 99, true) }, { true, true, false })
    forbid("race", 2, false)
    W.act(1, "cuff", 2)
    eq(W.told(1), "target_in_event")
    W.fire("onResourceStop", "arena")
    W.act(1, "cuff", 2)
    eq(W.out.isCuffed(2), true)
    eq({ W.out.forbidPolice("x", true), W.out.forbidPolice(nil, true) }, { false, false })
    clean()
end)

test("a script gives nobody in a match handcuffs, but takes off for good what rests", function()
    scene()
    W.cuff(2)
    W.match(2, true)
    eq({ W.out.setCuffed(2, true) }, { false, "target_in_event" })
    eq(W.out.setCuffed(2, false), true)
    W.match(2, false)
    eq({ W.out.isCuffed(2), W.rows.cuffs.thief }, { false, nil })
    clean()
end)

test("somebody who is walked along is let go, carrying a friend is not the police", function()
    scene()
    W.cuff(2)
    W.act(1, "escort", 2)
    forbid("race", 2, true)
    eq(W.carried[1], nil)
    forbid("race", 2, false)
    W.act(1, "escort", 2)
    forbid("race", 1, true)
    eq(W.carried[1], nil)
    forbid("race", 1, false)
    W.join(4, "friend", { at = 1.0 })
    W.carried[1] = 4
    forbid("race", 1, true)
    forbid("race", 4, true)
    eq(W.carried[1], 4)
    clean()
end)

test("turned off: a match changes nothing, the export still works", function()
    scene(function(config)
        config.Features.match = false
    end)
    W.match(1, true)
    W.match(2, true)
    W.act(1, "cuff", 2)
    eq(W.out.isCuffed(2), true)
    forbid("race", 2, true)
    eq(W.out.isCuffed(2), false)
    clean()
end)
