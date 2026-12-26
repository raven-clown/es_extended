load_module("raven_police/tests/world.lua")
local W = _G.W

--@ 1 is an officer who may, 2 somebody close, 3 a citizen far away
local function scene(change)
    W.fresh()
    W.boot(change)
    W.officer(1, "cop", { name = "Kit Arden", grade = 2 })
    W.join(2, "thief", { at = 5.0, name = "Nora Vance" })
    W.join(3, "citizen", { at = 900.0, name = "Joel Reyes" })
end

local function clean()
    eq(W.errors, {})
end

local function ask(id, what, a, b)
    W.events["raven_police:ring"](id, PoliceWire.CURFEWS[what] or what, a, b)
    W.run(100)
end

local function open()
    return #W.out.getCurfews()
end

test("an officer opens one around themself, everybody hears of it, and it ends by itself", function()
    scene()
    W.go(1, 200)
    ask(1, "start", 3, "Harbour <b>")
    local area = W.out.getCurfews()[1]
    eq({ area.coords.x, area.radius, area.name, area.by, area.byName }, { 200.0, 60, "Harbour b", "cop", "Kit Arden" })
    eq({ W.told(1) }, { "curfew_on", { 60, 30 } })
    local row = PoliceWire.curfew.unpack(W.last("curfew", -1)[1])
    eq({ row.id, row.x, row.radius, row.name, row.left }, { area.id, 200.0, 60, "Harbour b", 1800 })
    eq({ W.out.inCurfew(vector3(255.0, 0.0, 0.0)).id, W.out.inCurfew(vector3(265.0, 0.0, 0.0)), W.out.inCurfew(vector3(200.0, 0.0, 300.0)), W.out.inCurfew("here") }, { area.id, false, false, false })
    W.minutes(29)
    eq(open(), 1)
    W.minutes(2)
    eq({ open(), W.last("curfewOver", -1)[1], W.out.inCurfew(vector3(200.0, 0.0, 0.0)) }, { 0, area.id, false })
    eq(#W.events_of("curfew"), 2)
    clean()
end)

test("without a name it is called like its street, which only the game of a player knows", function()
    scene()
    ask(1, "start", 1, "   ")
    eq({ W.out.getCurfews()[1].name, PoliceWire.curfew.unpack(W.last("curfew", -1)[1]).name }, { nil, nil })
    clean()
end)

test("nobody without the right opens or ends one, and who has no such job is reported", function()
    scene()
    ask(2, "start", 3)
    eq({ open(), #W.flags }, { 0, 1 })
    W.setJob(1, "police", 1)
    ask(1, "start", 3)
    eq({ open(), W.told(1) }, { 0, "no_right" })
    W.setJob(1, "police", 4, false)
    ask(1, "start", 3)
    eq(open(), 0)
    W.setJob(1, "police", 4)
    ask(1, "start", 3)
    ask(2, "stop", 1)
    eq({ open(), #W.flags }, { 1, 2 })
    W.setJob(1, "council", 2)
    ask(1, "stop", 1)
    eq({ open(), W.told(1) }, { 0, "curfew_off" })
    clean()
end)

test("made up values open nothing", function()
    scene()
    for _, size in ipairs({ 0, 7, -1, 1.5, "3x", 1e300, 0 / 0, { 3 } }) do
        ask(1, "start", size)
    end
    ask(1, "start", nil)
    ask(1, "start", 3, ("x"):rep(161))
    eq(open(), 0)
    ask(1, "stop", 99)
    ask(1, "stop", "all")
    eq({ open(), W.told(1), #W.flags }, { 0, "curfew_gone", 0 })
    ask(1, 77)
    eq(#W.flags, 1)
    clean()
end)

test("not while in handcuffs, down or in jail, and not when that happens behind a hook that waits", function()
    scene()
    W.cuff(1)
    ask(1, "start", 3)
    eq({ open(), W.told(1) }, { 0, "you_in_cuffs" })
    scene()
    W.players[1].down = true
    ask(1, "start", 3)
    eq(open(), 0)
    scene()
    W.call(W.out.jail, 1, 10)
    W.run(100)
    ask(1, "start", 3)
    eq(open(), 0)
    scene()
    Config.Hooks.WillCurfew = function()
        Wait(500)
        return true
    end
    ask(1, "start", 3)
    W.setJob(1, "unemployed", 0)
    W.run(1000)
    eq(open(), 0)
    Config.Hooks.WillCurfew = function()
        return false, "Not today"
    end
    W.setJob(1, "police", 2)
    ask(1, "start", 3)
    eq({ open(), W.told(1) }, { 0, "Not today" })
    clean()
end)

test("no more than the config says, also with ten officers at once", function()
    scene(function(config)
        config.Curfew.most = 4
    end)
    for id = 11, 20 do
        W.officer(id, "cop" .. id, { grade = 3, at = id * 10.0 })
    end
    Config.Hooks.WillCurfew = function()
        Wait(300)
        return true
    end
    for id = 11, 20 do
        W.events["raven_police:ring"](id, PoliceWire.CURFEWS.start, 1)
    end
    W.run(1000)
    eq({ open(), W.told(20) }, { 4, "curfew_full" })
    clean()
end)

test("who walks in is told to leave, but only when they are really there and have to", function()
    scene()
    ask(1, "start", 1)
    ask(2, "inside", 1)
    eq(W.count("leave", 2), 1)
    ask(3, "inside", 1)
    ask(1, "inside", 1)
    ask(2, "inside", 5)
    ask(2, "inside", "x")
    eq({ W.count("leave", 3), W.count("leave", 1), W.count("leave", 2), #W.flags }, { 0, 0, 1, 0 })
    local two = W.players[2]
    local function heard(change, back)
        change()
        ask(2, "inside", 1)
        back()
        return W.count("leave", 2) - 1
    end
    eq(heard(function() two.bucket = 4 end, function() two.bucket = 0 end), 0)
    eq(heard(function() two.down = true end, function() two.down = false end), 0)
    eq(heard(function() W.go(2, 31) end, function() W.go(2, 5) end), 0)
    eq(heard(function() two.coords = vector3(5.0, 0.0, 95.0) end, function() W.go(2, 5) end), 0)
    eq(heard(function() W.go(2, 28) end, function() end), 1)
    W.cuff(2)
    ask(2, "inside", 1)
    eq(W.count("leave", 2), 2)
    clean()
    scene(function(config)
        config.Features.curfew = { warn = false }
    end)
    ask(1, "start", 1)
    ask(2, "inside", 1)
    eq({ open(), W.count("leave", 2) }, { 1, 0 })
    clean()
end)

test("who joins later gets the ones there are, and nothing when there are none", function()
    scene()
    W.join(4, "late", { at = 0.0 })
    W.events["raven_police:hello"](4)
    W.run(100)
    eq(W.count("curfews", 4), 0)
    ask(1, "start", 1, "One")
    W.minutes(10)
    ask(1, "start", 2, "Two")
    W.events["raven_police:hello"](4)
    W.run(100)
    local left = {}
    for _, row in ipairs(W.last("curfews", 4)[1]) do
        row = PoliceWire.curfew.unpack(row)
        left[row.name] = row.left
    end
    eq({ left.One, left.Two }, { 1200, 1800 })
    clean()
end)

test("one that ended makes room for another, also after many", function()
    scene(function(config)
        config.Curfew.most, config.Curfew.pause = 2, 0
    end)
    for _ = 1, 5 do
        ask(1, "start", 1)
        ask(1, "stop", W.out.getCurfews()[1].id)
    end
    ask(1, "start", 1)
    ask(1, "start", 1)
    eq({ open(), W.count("curfew", -1) }, { 2, 7 })
    clean()
end)

test("a pause for the officer, also when two are asked for behind a hook that waits", function()
    scene()
    Config.Hooks.WillCurfew = function()
        Wait(300)
        return true
    end
    W.events["raven_police:ring"](1, PoliceWire.CURFEWS.start, 1)
    W.events["raven_police:ring"](1, PoliceWire.CURFEWS.start, 1)
    W.run(1000)
    eq({ open(), W.told(1) }, { 1, "curfew_early" })
    ask(1, "stop", 1)
    ask(1, "start", 1)
    eq({ open(), W.told(1) }, { 0, "curfew_early" })
    W.seconds(10)
    ask(1, "start", 1)
    W.run(1000)
    eq(open(), 1)
    clean()
end)

test("it opens where the hook agreed to it, or not at all", function()
    scene()
    Config.Hooks.WillCurfew = function()
        Wait(500)
        return true
    end
    ask(1, "start", 1)
    W.go(1, 900)
    W.run(1000)
    eq({ open(), W.told(1) }, { 0, "curfew_moved" })
    ask(1, "start", 1)
    W.players[1].bucket = 7
    W.run(1000)
    eq(open(), 0)
    ask(1, "start", 1)
    W.go(1, 904)
    W.run(1000)
    eq({ open(), W.out.getCurfews()[1].coords.x, W.out.getCurfews()[1].bucket }, { 1, 900.0, 7 })
    clean()
end)

test("scripts: start, stop and bad numbers", function()
    scene()
    for _, case in ipairs({ { "x", 50 }, { vector3(0.0, 0.0, 0.0), 0 }, { vector3(0.0, 0.0, 0.0), 0 / 0 }, { vector3(0.0, 0.0, 0.0), 5000 }, { vector3(0.0, 0.0, 0.0), 50, { minutes = 0 } } }) do
        eq({ W.out.startCurfew(case[1], case[2], case[3]) }, { false, "bad_numbers" })
    end
    local id = W.out.startCurfew(vector3(10.0, 0.0, 0.0), 300, { name = "Event", minutes = 2, bucket = 6 })
    eq({ W.out.inCurfew(vector3(0.0, 0.0, 0.0), 0), W.out.inCurfew(vector3(0.0, 0.0, 0.0), 6).id, W.out.inCurfew(vector3(0.0, 0.0, 0.0)).id }, { false, id, id })
    eq({ W.out.stopCurfew(id), W.out.stopCurfew(id), open() }, { true, false, 0 })
    W.minutes(3)
    eq(#W.events_of("curfew"), 2)
    clean()
end)

test("the countdown: everybody close by, one at a time for a vehicle and for an officer", function()
    scene()
    W.officer(5, "mate", { at = 2.0 })
    W.join(6, "near", { at = 19.0 })
    W.join(7, "off", { at = 22.0 })
    W.act(1, "chase", nil, nil, 100)
    eq({ W.told(1), W.count("chase", 1) }, { "no_seat", 0 })
    W.car(5000, { at = 0.0 })
    W.car(5001, { at = 0.0 })
    W.sit(1, 5000, -1)
    W.sit(5, 5000, 0)
    W.players[2].bucket = 3
    W.act(1, "chase", nil, nil, 100)
    eq({ W.count("chase", 1), W.count("chase", 2), W.count("chase", 3), W.count("chase", 5), W.count("chase", 6), W.count("chase", 7) }, { 1, 0, 0, 1, 1, 0 })
    W.act(5, "chase", nil, nil, 100)
    eq({ W.count("chase", 5), W.told(5) }, { 1, "chase_early" })
    W.sit(1, 5001, -1)
    W.act(1, "chase", nil, nil, 100)
    eq(W.count("chase", 1), 1)
    W.players[2].bucket = 0
    W.seconds(31)
    W.act(5, "chase", nil, nil, 100)
    eq({ W.count("chase", 5), W.count("chase", 2) }, { 2, 1 })
    W.sit(2, 5000, 1)
    W.act(2, "chase", nil, nil, 100)
    eq({ W.count("chase", 2), #W.flags }, { 1, 1 })
    clean()
end)
