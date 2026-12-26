load_module("raven_agency/tests/world.lua")

local ACCOUNT <const> = "job:ambulance"
local HOUR <const> = 3600

local function start(change, features)
    W.fresh()
    W.duty.ambulance = true
    W.character("kit", { job = "ambulance", grade = 1, name = "Kit Arden" })
    W.character("mara", { job = "ambulance", grade = 4, name = "Mara Holt" })
    W.character("noor", { job = "ambulance", grade = 3, name = "Noor Sand" })
    W.character("tess", { job = "ambulance", grade = 0, name = "Tess Orman" })
    W.character("anna", { name = "Anna Reed" })
    W.boot(function(config)
        config.Features.idle = false
        config.Features.pay = features == nil and true or features
        config.Duty.cooldown = 0
        config.Agencies.police.pay, config.Agencies.council.pay = false, false
        if change then
            change(config)
        end
    end)
    W.enter(1, "kit", 500.0)
    W.enter(2, "mara", 500.0)
    W.enter(3, "noor", 500.0)
end

local function duty(id, on)
    W.setDuty(id, on)
    W.run(50)
end

local function case(id, more)
    local out = { id = id, at = os.time(), paid = 1000, about = "anna", crew = { { member = "kit", name = "Kit Arden", counts = true, seconds = 100 } } }
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    W.work[#W.work + 1] = out
    return out
end

--@ To the Sunday of the epoch, a minute after the pay
local function sunday()
    local moment = os.time({ year = 2026, month = 12, day = 27, hour = 23, min = 59, sec = 0 })
    W.seconds(moment - os.time() + 60)
end

local function got(name)
    return W.bank["main:" .. name] or 0
end

--@ One hour of Kit and one of Mara, and one case. 1200 + 1800 for the hours, 600 + 350 for the case, and 10 percent off
local KIT <const>, MARA <const> = 1935, 1620

local function week()
    duty(1, true)
    duty(2, true)
    W.seconds(HOUR)
    duty(1, false)
    duty(2, false)
    case(1)
    W.seconds(1)
end

--@ What has to be true no matter when the power went
local function whole(name)
    eq({ got("kit"), got("mara"), W.bank[ACCOUNT] }, { KIT, MARA, 100000 - KIT - MARA }, name)
    eq(#W.runs, 1, name)
    for _, line in ipairs(W.runs[1].lines) do
        eq(line.state, AgencyPay.PAID, name)
    end
end

--@ Runs up to right before the time, then something breaks at every place there is
local function broken(name, act)
    start()
    week()
    sunday()
    whole("without anything")
    local function before()
        start()
        week()
        W.seconds(os.time({ year = 2026, month = 12, day = 27, hour = 23, min = 58, sec = 50 }) - os.time())
        W.steps = 0
    end
    before()
    W.seconds(30)
    local steps = W.steps
    assert(steps > 20, "too little happened")
    for at = 1, steps do
        before()
        act(at)
        W.seconds(30)
        if W.down then
            W.crash()
        end
        W.crashAt, W.failAt = nil, nil
        W.seconds(120)
        whole(("%s at %d of %d"):format(name, at, steps))
    end
end

test("the power goes at every step of a run", function()
    broken("crash", function(at)
        W.crashAt = at
    end)
end)

test("the power goes twice", function()
    for first = 1, 60, 3 do
        for second = 1, 40, 5 do
            start()
            week()
            W.seconds(os.time({ year = 2026, month = 12, day = 27, hour = 23, min = 58, sec = 50 }) - os.time())
            W.steps, W.crashAt = 0, first
            W.seconds(30)
            if W.down then
                W.crash()
            end
            W.steps, W.crashAt = 0, second
            W.seconds(30)
            if W.down then
                W.crash()
            end
            W.crashAt = nil
            W.seconds(120)
            whole(("crash at %d and %d"):format(first, second))
        end
    end
end)

test("a run that is written after everybody stopped waiting is the only one", function()
    for _, late in ipairs({ 19000, 21000, 34000, 36000 }) do
        start()
        week()
        W.seconds(os.time({ year = 2026, month = 12, day = 27, hour = 23, min = 58, sec = 50 }) - os.time())
        W.late = late
        W.seconds(300)
        whole("late " .. late)
    end
end)
