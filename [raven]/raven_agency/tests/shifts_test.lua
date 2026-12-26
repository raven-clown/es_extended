load_module("raven_agency/tests/world.lua")

local MINUTE <const>, HOUR <const>, DAY <const> = 60, 3600, 86400

local function start(change)
    W.fresh()
    W.character("kit", { job = "police", grade = 1 })
    W.character("mara", { job = "police", grade = 4 })
    W.character("rosa", { job = "council", grade = 1 })
    W.character("anna")
    W.boot(change)
    W.enter(1, "kit")
    W.enter(2, "mara")
end

local function fine()
    eq({ W.errors, W.flags, W.console }, { {}, {}, {} })
end

local function duty(id, on)
    W.events["raven_agency:duty"](id, on)
    W.run(50)
end

--@ Moves around so nobody counts as standing still
local function work(id, seconds)
    for _ = 1, seconds // 30 do
        W.players[id].coords = vector3(W.players[id].coords.x == 0.0 and 10.0 or 0.0, 0.0, 0.0)
        W.seconds(30)
    end
end

local function hours(target, from, to, agency)
    return (W.call(W.out.getHours, target, from or 0, to or os.time() + DAY, agency))
end

local function near(actual, expected, slack, text)
    assert(math.abs(actual - expected) <= (slack or 1), ("%s: %s instead of %s"):format(text or "the time", actual, expected))
end

test("coming on duty and leaving it writes one shift with its time", function()
    start()
    duty(1, true)
    eq({ W.players[1].onDuty, W.told(1) }, { true, "duty_on" })
    work(1, HOUR)
    duty(1, false)
    eq(W.players[1].onDuty, false)
    near(W.saved("kit"), HOUR)
    eq(#W.shifts, 1)
    eq(W.shifts[1].open, false)
    local ended = W.told_all("shiftEnded")[1]
    eq({ ended[1], ended[2], ended[3].why, ended[3].playerId }, { "police", "kit", "off", 1 })
    near(ended[3].seconds, HOUR)
    eq(#W.told_all("shiftStarted"), 1)
    fine()
end)

test("a point has to be near, and nobody changes it all the time", function()
    start()
    W.players[1].coords = vector3(30.0, 0.0, 0.0)
    duty(1, true)
    eq({ W.players[1].onDuty, W.told(1) }, { false, "duty_place" })
    W.players[1].coords = vector3(1.0, 0.0, 0.0)
    duty(1, true)
    duty(1, false)
    eq({ W.players[1].onDuty, W.told(1) }, { true, "duty_wait" })
    W.quit(1)
    W.enter(1, "kit")
    duty(1, true)
    eq({ W.players[1].onDuty, W.told(1) }, { false, "duty_wait" }, "leaving the game does not help")
    W.seconds(31)
    duty(1, true)
    eq(W.players[1].onDuty, true)
    duty(1, true)
    eq(W.told(1), "is_on")
    fine()
end)

test("the point of another agency is none, and somebody without an agency has none", function()
    start()
    W.players[1].coords = vector3(500.0, 0.0, 0.0)
    duty(1, true)
    eq({ W.players[1].onDuty, W.told(1) }, { false, "duty_place" })
    W.enter(3, "anna")
    duty(3, true)
    eq({ W.told(3), next(W.shifts) }, { "no_agency", nil })
end)

test("the button of the window works only where the config says so", function()
    start()
    W.players[1].coords = vector3(30.0, 0.0, 0.0)
    eq({ W.ask(1, "duty", { on = true }), W.told(1) }, { false, "duty_place" })
    W.players[1].coords = vector3(0.0, 0.0, 0.0)
    eq(W.ask(1, "duty", { on = true }) ~= false, true)
    W.players[1].coords = vector3(30.0, 0.0, 0.0)
    W.seconds(31)
    eq(W.ask(1, "duty", { on = false }) ~= false, true)
    start(function(config)
        config.Features.duty = { points = true, button = false }
        config.Agencies.police.leaveAnywhere = true
    end)
    W.players[1].coords = vector3(30.0, 0.0, 0.0)
    eq({ W.ask(1, "duty", { on = true }), W.told(1) }, { false, "duty_place" })
    start(function(config)
        config.Features.duty = false
    end)
    eq({ W.events["raven_agency:duty"], W.ask(1, "duty", { on = true }) }, { nil, false })
    fine()
end)

test("a job without duty counts the whole time in the game", function()
    start()
    W.enter(3, "rosa")
    work(3, 10 * MINUTE)
    duty(3, false)
    eq(W.told(3), "always_on")
    W.quit(3)
    near(W.saved("rosa"), 10 * MINUTE)
    eq(W.told_all("shiftEnded")[1][3].why, "gone")
end)

test("a crash loses at most what came after the last save, and nothing is counted while the server was away", function()
    for _, seconds in ipairs({ 61, 119, 3601, 3659 }) do
        start(function(config)
            config.Features.idle = false
        end)
        duty(1, true)
        W.seconds(seconds)
        W.crash()
        local lost = seconds - W.saved("kit")
        assert(lost >= 0 and lost <= 61, seconds .. " lost " .. lost)
        W.seconds(HOUR)
        eq(W.saved("kit"), seconds - lost)
        W.enter(1, "kit")
        eq(hours(1), seconds - lost)
    end
end)

test("a crash at every step of a shift never makes the time longer, and the next shift is a new one", function()
    local crashed = 0
    for at = 1, 40 do
        start(function(config)
            config.Features.idle = false
        end)
        W.steps, W.crashAt = 0, at
        duty(1, true)
        if not W.down then
            W.seconds(150)
        end
        if not W.down then
            duty(1, false)
        end
        crashed = crashed + (W.down and 1 or 0)
        W.crash()
        assert(W.saved("kit") <= 151, "step " .. at)
        W.enter(1, "kit")
        duty(1, true)
        W.seconds(100)
        W.quit(1)
        near(hours("kit") - W.saved("kit"), 0, 0)
        assert(W.saved("kit") >= 100 and W.saved("kit") <= 253, "step " .. at .. " " .. W.saved("kit"))
        eq(W.errors, {})
    end
    assert(crashed > 5)
end)

test("leaving and coming back never counts a second twice", function()
    start(function(config)
        config.Features.idle = false
        config.Duty.cooldown = 0
    end)
    local from = os.time()
    for _ = 1, 20 do
        duty(1, true)
        W.seconds(17)
        W.leave(1)
        W.join(1, "kit")
        W.run(300)
        W.enter(1, "kit")
    end
    local passed = os.time() - from
    local sum = hours("kit")
    assert(sum <= passed and sum >= 20 * 17 - 20, sum .. " of " .. passed)
    eq(sum, W.saved("kit"))
end)

test("another character on the same seat ends the shift of the first", function()
    start(function(config)
        config.Features.idle = false
    end)
    duty(1, true)
    W.seconds(100)
    W.quit(1)
    W.enter(1, "anna")
    W.seconds(500)
    near(hours("kit"), 100)
    eq(hours("anna"), 0)
    eq(next(AgencyShifts.all()), nil)
end)

test("losing the job ends the shift, and a job in another agency starts its own", function()
    start(function(config)
        config.Features.idle = false
    end)
    duty(1, true)
    W.seconds(100)
    W.setJob(1, "council", 0)
    W.seconds(50)
    W.quit(1)
    near(hours("kit", nil, nil, "police"), 100)
    near(hours("kit", nil, nil, "council"), 50)
    near(hours("kit"), 150, 2)
    eq(W.told_all("shiftEnded")[1][3].why, "left")
end)

test("a new rank does not touch the shift", function()
    start(function(config)
        config.Features.idle = false
    end)
    duty(1, true)
    W.seconds(100)
    W.call(W.out.setRank, 1, 3)
    W.seconds(100)
    W.quit(1)
    --@ A line for each rank, in the same shift
    eq({ #W.shifts, W.shifts[1].shift == W.shifts[2].shift, W.shifts[2].grade }, { 2, true, 3 })
    eq(#W.told_all("shiftEnded"), 1)
    near(W.saved("kit"), 200)
end)

test("the resource restarts: the time goes on in a new shift, and nothing is lost", function()
    start(function(config)
        config.Features.idle = false
    end)
    duty(1, true)
    W.seconds(95)
    W.restart()
    W.seconds(95)
    W.quit(1)
    near(W.saved("kit"), 190, 3)
    eq(#W.shifts, 2)
end)

test("standing still stops counting after the time in the config, and moving goes on", function()
    start()
    duty(1, true)
    work(1, 5 * MINUTE)
    W.seconds(40 * MINUTE)
    near(hours("kit"), 15 * MINUTE, 40)
    eq(W.players[1].onDuty, true)
    work(1, 5 * MINUTE)
    duty(1, false)
    near(hours("kit"), 20 * MINUTE, 60)
    near(W.told_all("shiftEnded")[1][3].seconds, 20 * MINUTE, 60)
    eq({ #W.told_all("shiftEnded"), W.shifts[1].shift, W.shifts[2].shift }, { 1, 1, 1 })
    fine()
end)

test("who stands still for much longer leaves duty when the config wants it", function()
    start(function(config)
        config.Idle.out = 20
    end)
    duty(1, true)
    W.seconds(25 * MINUTE)
    eq({ W.players[1].onDuty, W.told(1), W.told_all("shiftEnded")[1][3].why }, { false, "idle_out", "idle" })
    near(W.saved("kit"), 10 * MINUTE, 15)
end)

test("two spans next to each other are together exactly the whole, whatever moment lies between them", function()
    start(function(config)
        config.Features.idle = false
        config.Duty.cooldown = 0
    end)
    local from = os.time()
    for i = 1, 6 do
        duty(1, true)
        W.seconds(60 + i * 7)
        duty(1, false)
        W.seconds(13)
    end
    duty(1, true)
    W.seconds(45)
    local now = os.time()
    local whole = hours(1, from, now)
    assert(whole > 500)
    for _, cut in ipairs({ 0, 1, 59, 67, 80, 133, 300, 431, 555 }) do
        eq(hours(1, from, from + cut) + hours(1, from + cut, now), whole, "cut after " .. cut)
    end
end)

test("asking right after the end of a shift waits until it is written", function()
    start(function(config)
        config.Features.idle = false
    end)
    duty(1, true)
    duty(2, true)
    W.seconds(50)
    W.slow = 400
    W.leave(2)
    W.leave(1)
    near(hours("kit"), 50)
    W.slow = nil
end)

test("the hours of everybody are those of each one, and an unknown database is not zero", function()
    start(function(config)
        config.Features.idle = false
    end)
    duty(1, true)
    duty(2, true)
    W.seconds(100)
    W.quit(2)
    W.seconds(100)
    local all = W.call(W.out.getHours, nil, 0, os.time() + 1, "police")
    near(all.kit, 200, 2)
    near(all.mara, 100, 2)
    eq({ W.call(W.out.getHours, nil, 0, 1) }, { nil, "no_agency" })
    eq({ W.call(W.out.getHours, 1, "x", 1) }, { nil, "from and to have to be moments" })
    W.dead = true
    eq({ W.call(W.out.getHours, 1, 0, os.time()) }, { nil, "database" })
end)

test("a database that is away for a while loses nothing", function()
    start(function(config)
        config.Features.idle = false
    end)
    W.dead = true
    duty(1, true)
    W.seconds(100)
    W.quit(1)
    eq(next(W.shifts), nil)
    W.dead = nil
    W.seconds(20)
    near(W.saved("kit"), 100)
    eq({ W.shifts[1].open, #W.log }, { false, 2 })
end)

test("a line the database never takes does not hold up the others", function()
    start(function(config)
        config.Features.idle = false
    end)
    local open = Config.DatabaseShiftOpen
    Config.DatabaseShiftOpen = function(line)
        if line.identifier == "kit" then
            error("too long", 0)
        end
        open(line)
    end
    duty(1, true)
    duty(2, true)
    W.seconds(100)
    W.quit(2)
    near(W.saved("mara"), 100)
    eq(#W.console, 2)
end)

test("who is on duty is known at once, with what counts", function()
    start(function(config)
        config.Features.idle = false
    end)
    duty(2, true)
    W.seconds(10)
    duty(1, true)
    W.seconds(10)
    local list = W.out.getOnDuty("police")
    eq({ #list, list[1].identifier, list[2].identifier, list[2].playerId, list[2].grade }, { 2, "mara", "kit", 1, 1 })
    near(list[1].seconds, 20)
    eq(W.out.getOnDuty("council"), {})
end)

test("without the feature nothing is written, and duty works all the same", function()
    start(function(config)
        config.Features.shifts = false
    end)
    duty(1, true)
    W.seconds(200)
    eq({ next(W.shifts), #W.out.getOnDuty("police") }, { nil, 1 })
    eq({ W.call(W.out.getHours, 1, 0, 1) }, { nil, "the feature shifts is off" })
    duty(1, false)
    eq(#W.told_all("shiftEnded"), 1)
    fine()
end)

test("a script puts people on duty wherever they are", function()
    start()
    W.players[1].coords = vector3(90.0, 0.0, 0.0)
    eq({ W.out.setDuty(1, true) }, { true })
    eq({ W.out.setDuty(1, true) }, { false, "is_on" })
    eq({ W.out.setDuty(1, false) }, { true })
    eq({ W.out.setDuty(77, true) }, { false, "no_agency" })
end)

--@ Gear

local function geared(config)
    config.Features.gear = true
    config.Features.idle = false
    config.Duty.cooldown = 0
    config.Agencies.police.gear = { armband = 1, radio = 2 }
end

test("gear is given on duty and taken back after it", function()
    start(geared)
    duty(1, true)
    eq(W.players[1].items, { armband = 1, radio = 2 })
    W.players[1].items.radio = 5
    duty(1, false)
    eq({ W.players[1].items, W.players[1].meta }, { { armband = 0, radio = 3 }, {} })
    fine()
end)

test("gear that is gone is not given again before its time, however often they come on duty", function()
    start(geared)
    for _ = 1, 5 do
        duty(1, true)
        W.players[1].items = {}
        duty(1, false)
        W.seconds(10)
    end
    duty(1, true)
    eq(W.players[1].items, {})
    duty(1, false)
    W.seconds(DAY)
    duty(1, true)
    eq(W.players[1].items, { armband = 1, radio = 2 })
end)

test("gear comes back when they leave the game, lose the job, or the server crashed", function()
    start(geared)
    duty(1, true)
    W.quit(1)
    eq(W.users.kit.items, { armband = 0, radio = 0 })
    W.enter(1, "kit")
    duty(1, true)
    W.setJob(1, "unemployed", 0)
    eq(W.players[1].items, { armband = 0, radio = 0 })
    start(geared)
    duty(1, true)
    Config.FrameworkPlayer(1)
    W.call(Config.FrameworkSave, 1)
    W.crash()
    eq(W.users.kit.items, { armband = 1, radio = 2 })
    W.enter(1, "kit")
    eq({ W.players[1].items, W.players[1].meta }, { { armband = 0, radio = 0 }, {} })
end)

test("a full bag gets what fits, and only that is taken back", function()
    start(geared)
    W.room = 1
    duty(1, true)
    eq({ W.players[1].items, W.told(1) }, { { armband = 1, radio = 1 }, "duty_on" })
    W.players[1].items.radio = 4
    W.room = nil
    duty(1, false)
    eq(W.players[1].items, { armband = 0, radio = 3 })
end)
