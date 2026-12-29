local Settings = load_module("raven_breakdown/shared/domain/settings.lua")
local Damage = load_module("raven_breakdown/shared/domain/damage.lua")
local Ledger = load_module("raven_breakdown/shared/domain/ledger.lua")
local Holds = load_module("raven_breakdown/shared/domain/holds.lua")
local Extras = load_module("raven_breakdown/shared/domain/extras.lua")
local Speed = load_module("raven_breakdown/shared/domain/speed.lua")

local function shipped()
    for _, name in ipairs({ "general", "features", "classes", "speeds", "locale", "events" }) do
        load_module(("raven_breakdown/config/config.%s.lua"):format(name))
    end
    return Config
end

local told
local function say(text, ...)
    told[#told + 1] = select("#", ...) > 0 and text:format(...) or text
end

local function read(config)
    told = {}
    return Settings.read(config, say)
end

--@ Only what a test names is on
local function rules(features)
    local all = { crash = true, dents = false, shots = false, impacts = false, power = false, stall = true, sputter = false, cascade = false,
        limp = false, leave = false, notice = false, overturned = false, punctures = false, pads = false }
    for name, value in pairs(features or {}) do
        all[name] = value
    end
    return read({ Features = all })
end

local function car(engine, body, tank)
    return { engine = engine or 1000.0, body = body or 1000.0, tank = tank or 1000.0 }
end

local function near(actual, expected, msg)
    if math.abs(actual - expected) > 1e-6 then
        error(("%s: expected %s, got %s"):format(msg or "number", expected, actual), 2)
    end
end

test("the shipped config has no mistake in it and the values of the plan", function()
    local s = read(shipped())
    eq(told, {})
    eq(s.features.crash, { engine = 10, body = 10, tank = 16, ignore = 0.5 })
    eq({ s.features.dents.factor, s.features.shots.factor }, { 0.1, 0.1 })
    eq({ s.health.floor, s.features.power.from }, { 100, 900 })
    eq({ s.features.stall, s.features.leave ~= false, s.features.notice }, { {}, true, {} })
    for _, name in ipairs({ "cascade", "limp", "overturned", "punctures", "pads" }) do
        eq(s.features[name], false, name)
    end
end)

test("cascade begins at 360 when it is only turned on", function()
    eq(rules({ cascade = true }).features.cascade.below, 360)
end)

test("every class from 0 to 22 has a value", function()
    local s = read(shipped())
    local off = { [13] = true, [15] = true, [16] = true, [21] = true }
    for class = 0, 22 do
        eq(s.classes[class] ~= nil, true, "class " .. class)
        local expected = class == 14 and 0.01 or 0.3
        if off[class] then
            expected = false
        end
        eq(Settings.class(s, class), expected, "class " .. class)
    end
end)

test("a class that is not in the list takes the default", function()
    local s = read({ Classes = { [0] = 0.5 }, ClassDefault = 0.7 })
    eq({ Settings.class(s, 0), Settings.class(s, 22), Settings.class(s, 99) }, { 0.5, 0.7, 0.7 })
    eq(Settings.class(read({}), 22), 0.3)
end)

test("a class can be turned on with true and mistakes take the default", function()
    local s = read({ Classes = { [13] = true, [1] = "a lot", sedan = 1 }, ClassDefault = 0.4 })
    eq({ Settings.class(s, 13), Settings.class(s, 1) }, { 0.4, 0.4 })
    eq(#told, 2)
    eq(read({ ClassDefault = -1 }).default, 0.3)
end)

test("mistakes in the features are told and the default takes their place", function()
    local s = read({ Features = { crash = { engine = "ten", wheels = 1 }, stall = 5, turbo = true } })
    eq({ s.features.crash.engine, s.features.stall }, { 10, false })
    eq(#told, 4)
end)

test("a missing table keeps the defaults, a broken one turns everything off", function()
    local s = read({})
    eq({ s.features.crash.body, s.features.cascade, s.checks.calm, s.health.tank }, { 10, false, 250, 700 })
    s = read({ Features = "all", Health = 5, Checks = 7 })
    for name, value in pairs(s.features) do
        eq(value, false, name)
    end
    eq({ s.health.floor, s.checks.passenger, #told }, { 100, 1000, 3 })
end)

test("mistakes in events, texts and messages are told and nothing is missing afterwards", function()
    local s = read({ EventRoute = { notify = 5, seat = "x" }, Locale = "none", Notify = 3 })
    eq({ s.events.notify, s.events.enteredVehicle, s.events.propertiesState }, { "esx:showNotification", "esx:enteredVehicle", "VehicleProperties" })
    eq({ s.texts, #told }, { {}, 4 })
    eq(read({ EventRoute = { propertiesState = "" }, Locale = { broken = "Gone", limping = 1 } }).events.propertiesState, "")
    eq(#told, 1)
end)

test("the first look lifts a wreck to the floor and changes nothing else", function()
    local health = { floor = 100, tank = 700 }
    eq(Damage.first(car(-500.0, -20.0, 10.0), health), car(100.0, 0.0, 700.0))
    eq(Damage.first(car(640.5, 900.0, 950.0), health), car(640.5, 900.0, 950.0))
    eq(Damage.first(car(0 / 0, 1200.0, 1000.0), health), car(100.0, 1000.0, 1000.0))
end)

test("the largest of the three losses counts, each times its own number and the class", function()
    local crash = { engine = 10, body = 10, tank = 16, ignore = 0.5 }
    near(Damage.hit(car(), car(990.0), crash, 0.3), 30, "engine")
    near(Damage.hit(car(), car(nil, 980.0), crash, 0.3), 60, "body")
    near(Damage.hit(car(), car(nil, nil, 990.0), crash, 0.3), 48, "tank")
    near(Damage.hit(car(), car(990.0, 980.0, 990.0), crash, 0.3), 60, "all three")
    near(Damage.hit(car(), car(985.0, 980.0, 985.0), crash, 0.3), 72, "tank wins through its number")
    near(Damage.hit(car(), car(nil, 900.0), crash, 0.01), 10, "boat")
    near(Damage.hit(car(), car(nil, 900.0), { engine = 1, body = 2, tank = 3, ignore = 0 }, 1), 200, "own numbers")
end)

test("no loss, wear and a part that got better are no crash", function()
    local crash = { engine = 10, body = 10, tank = 16, ignore = 0.5 }
    eq(Damage.hit(car(), car(), crash, 0.3), nil)
    eq(Damage.hit(car(500.0), car(499.7), crash, 0.3), nil)
    eq(Damage.hit(car(500.0, 500.0), car(1000.0, 1000.0), crash, 0.3), nil)
    eq(Damage.hit(car(), car(500.0), false, 0.3), nil)
    near(Damage.hit(car(500.0, 900.0), car(1000.0, 890.0), crash, 0.3), 30, "repaired and hit at once")
end)

test("a crash comes off the engine, body and tank stay as the game has them", function()
    local s = rules()
    eq(Damage.step(car(), car(990.0, 980.0, 995.0), 60, s, 0.25, true), car(940.0, 980.0, 995.0))
end)

test("a tough class loses less than the game took", function()
    eq(Damage.step(car(), car(900.0), 10, rules(), 0.25, true).engine, 990.0)
end)

test("engine, body and tank never fall below their floor", function()
    local out = Damage.step(car(300.0), car(-900.0, -50.0, 100.0), 5000, rules(), 0.25, true)
    eq(out, car(100.0, 0.0, 700.0))
    eq(Damage.isDead(out.engine, 100), true)
    out = Damage.step(car(300.0), car(-900.0), nil, rules({ crash = false }), 0.25, true)
    eq(out.engine, 100.0)
end)

test("every repair is taken as it is, full or partial", function()
    local s = rules()
    eq(Damage.step(car(200.0, 300.0, 700.0), car(), nil, s, 0.25, true), car())
    eq(Damage.step(car(200.0, 300.0), car(450.0, 300.0), nil, s, 0.25, true).engine, 450.0)
    eq(Damage.step(car(200.0, 300.0), car(200.0, 600.0), nil, s, 0.25, true).body, 600.0)
    eq(Damage.step(car(100.0), car(130.0), nil, s, 0.25, true).engine, 130.0)
    eq(Damage.step(car(500.0, 900.0), car(1000.0, 890.0), 30, s, 0.25, true).engine, 970.0)
end)

test("one crash that would kill a good engine leaves it running for a moment", function()
    local s = rules({ sputter = { left = 40, seconds = 4 } })
    local out = Damage.step(car(), car(nil, 500.0), 1500, s, 0.25, true)
    eq({ out.engine, out.drain }, { 140.0, 10.0 })
    local looks = 0
    while not Damage.isDead(out.engine, 100) do
        out = Damage.step(out, out, nil, s, 0.1, true)
        looks = looks + 1
        assert(looks < 100, "it never dies")
    end
    eq({ looks >= 39 and looks <= 41, out.engine, out.drain }, { true, 100.0, nil })
end)

test("without sputter, or with a bad engine, a hard crash kills at once", function()
    eq(Damage.step(car(), car(nil, 500.0), 1500, rules(), 0.25, true).engine, 100.0)
    local s = rules({ sputter = { left = 40, seconds = 4 } })
    local out = Damage.step(car(135.0), car(135.0, 500.0), 1500, s, 0.25, true)
    eq({ out.engine, out.drain }, { 100.0, nil })
end)

test("a repair stops an engine from running out, a repair of the body does not", function()
    local s = rules({ sputter = true })
    local last = car(140.0, 500.0)
    last.drain = 10.0
    local out = Damage.step(last, car(600.0, 500.0), nil, s, 0.1, true)
    eq({ out.engine, out.drain }, { 600.0, nil })
    out = Damage.step(last, car(140.0, 900.0), nil, s, 0.1, true)
    eq({ out.engine, out.body, out.drain }, { 139.0, 900.0, 10.0 })
end)

test("cascade makes a bad engine worse, only below its number, only while it runs, only when it is on", function()
    local s = rules({ cascade = { below = 360, loss = 3 } })
    eq(Damage.step(car(300.0), car(300.0), nil, s, 0.5, true).engine, 298.5)
    eq(Damage.step(car(300.0), car(300.0), nil, s, 0.5, false).engine, 300.0)
    eq(Damage.step(car(400.0), car(400.0), nil, s, 0.5, true).engine, 400.0)
    eq(Damage.step(car(300.0), car(300.0), nil, rules(), 0.5, true).engine, 300.0)
    eq(Damage.step(car(101.0), car(101.0), nil, s, 0.5, true).engine, 100.0)
end)

test("the power falls in steps from 900 to what is left", function()
    local s = rules({ power = { from = 900, least = 0.4, steps = 8 } })
    local function power(engine) return Damage.power(engine, 100, s.features) end
    eq({ power(1000), power(900) }, { 1.0, 1.0 })
    near(power(899), 0.925, "first step")
    near(power(800), 0.925, "still the first")
    near(power(500), 0.7, "half way")
    near(power(100), 0.4, "at the floor")
    local before = 1.0
    for engine = 1000, 100, -1 do
        assert(power(engine) <= before, "it got stronger at " .. engine)
        before = power(engine)
    end
    eq(Damage.power(300, 100, rules().features), 1.0)
end)

test("limp has its own power, only at the floor and also without power", function()
    local s = rules({ limp = { power = 0.15, speed = 15 } })
    eq({ Damage.power(100, 100, s.features), Damage.power(101, 100, s.features) }, { 0.15, 1.0 })
end)

test("a rounded value from another player still counts as dead", function()
    eq({ Damage.looksDead(100.4, 100), Damage.looksDead(101.0, 100), Damage.looksDead(-300, 100) }, { true, false, true })
end)

test("the handling is put back exactly as it was", function()
    local ledger = Ledger.new()
    local own = 0.30000001192093
    eq(ledger.set("force", own, 0.5), own * 0.5)
    eq(ledger.set("force", own * 0.5, 0.5), nil)
    eq(ledger.set("force", own * 0.5, 0.25), own * 0.25)
    eq(ledger.restore("force", own * 0.25), own)
    eq(ledger.restore("force", own), nil)
end)

test("full power writes the value of the car and nothing when it is there", function()
    local ledger = Ledger.new()
    eq(ledger.set("force", 0.3, 1.0), nil)
    ledger.set("force", 0.3, 0.5)
    eq(ledger.set("force", 0.15, 1.0), 0.3)
    eq(ledger.restore("force", 0.3), nil)
end)

test("what another script changed meanwhile is kept", function()
    local ledger = Ledger.new()
    ledger.set("force", 0.3, 0.5)
    eq(ledger.set("force", 0.6, 0.5), 0.3)
    eq(ledger.restore("force", 0.3), 0.6)
    ledger.set("force", 0.3, 0.5)
    eq(ledger.restore("force", 0.8), nil)
end)

test("a vehicle is free when the last resource lets go", function()
    local holds = Holds.new()
    eq({ holds.set(7, "race", true), holds.set(7, "event", true) }, { true, true })
    eq({ holds.set(7, "race", false), holds.held(7) }, { true, true })
    eq(holds.set(7, "other", false), true)
    eq({ holds.set(7, "event", false), holds.held(7), holds.set(8, "event", false) }, { false, false, false })
end)

test("a resource that stops lets go of everything it held", function()
    local holds = Holds.new()
    holds.set(7, "race", true)
    holds.set(8, "race", true)
    holds.set(8, "event", true)
    eq(holds.drop("race"), { 7 })
    eq({ holds.held(7), holds.held(8), holds.drop("race") }, { false, true, {} })
    holds.forget(8)
    eq(holds.all(), {})
end)

test("a car is overturned on its side or roof while it is slow", function()
    eq({ Extras.overturned(180, 0), Extras.overturned(-90, 1), Extras.overturned(40, 0), Extras.overturned(180, 9) }, { true, true, false, false })
end)

test("tyres go flat at about the time of the config and never on a standing car", function()
    eq({ Extras.punctured(0, 1, 1, 0), Extras.punctured(20, 1, 60, 0), Extras.punctured(20, 1, 60, 0.5) }, { false, true, false })
    local seed, flat = 1, 0
    for _ = 1, 40000 do
        seed = (seed * 16807) % 2147483647
        flat = flat + (Extras.punctured(20, 0.25, 1, seed / 2147483647) and 1 or 0)
    end
    assert(flat > 130 and flat < 205, "10000 seconds with one a minute gave " .. flat)
end)

test("only tyres the vehicle has are picked", function()
    eq({ Extras.tyre(0, 0.5), Extras.tyre(2, 0.99), Extras.tyre(4, 0.5), Extras.tyre(6, 0.5), Extras.tyre(10, 1.0) }, { nil, 4, 4, 3, 5 })
end)

test("a pedal pressed halfway does less, fully pressed all of it", function()
    eq({ Extras.soften(0, 1.6), Extras.soften(1, 1.6), Extras.soften(0.5, 1) }, { 1.0, 1.0, 1.0 })
    near(Extras.soften(0.5, 2), 0.5, "half")
    eq({ Extras.soften(0.02, 4), Extras.softenBrake(0.5, 1.6) }, { 0.1, 0.7 })
end)

local function hash(name) return #name * 1000 + name:lower():byte(1) - 2147483648 end

test("the shipped top speeds have no mistake in them", function()
    told = {}
    local limits = Speed.read(shipped().TopSpeed, hash, say)
    eq({ told, limits.default }, { {}, { speed = 320, ease = 12 } })
    eq(Speed.of(limits, hash("ELEGY")), { speed = 250, ease = 0.24 })
end)

test("a model has its own limit, the default or none", function()
    told = {}
    local limits = Speed.read({ default = { speed = 300, ease = 2 }, models = { kuruma = { speed = 200, ease = 6 }, elegy = 250, fmj = false, sultan2 = { speed = false } } }, hash, say)
    eq(told, {})
    eq(Speed.of(limits, hash("kuruma")), { speed = 200, ease = 6 })
    eq(Speed.of(limits, hash("elegy") & 0xFFFFFFFF), { speed = 250, ease = 2 })
    eq({ Speed.of(limits, hash("fmj")), Speed.of(limits, hash("sultan2")) }, { false, false })
    eq(Speed.of(limits, 1), { speed = 300, ease = 2 })
end)

test("mistakes in the top speeds are told and take the default", function()
    told = {}
    local limits = Speed.read({ default = 300, models = { elegy = "fast", fmj = { speed = 100, ease = 0 }, [1] = 200 } }, hash, say)
    eq({ #told, Speed.of(limits, hash("elegy")), Speed.of(limits, hash("fmj")) }, { 3, { speed = 300, ease = 12 }, { speed = 300, ease = 12 } })
    eq({ Speed.read(nil, hash, say).default, Speed.read({ default = false }, hash, say).default, #told }, { false, false, 3 })
    eq({ Speed.read(5, hash, say).default, Speed.read({ default = -1 }, hash, say).default, #told }, { false, false, 5 })
end)

test("the power goes away by time and not by frames", function()
    local slow, quick = 1.0, 1.0
    for _ = 1, 30 do slow = Speed.ease(slow, 0.6, 1 / 30) end
    for _ = 1, 144 do quick = Speed.ease(quick, 0.6, 1 / 144) end
    near(slow, 0.4, "30 frames")
    near(quick, 0.4, "144 frames")
    eq(Speed.ease(-1.9, 12, 1), -2.0)
end)

test("in reverse the pedals swap", function()
    eq({ Extras.pedals(10, 0.6, 0.2) }, { 0.6, 0.2 })
    eq({ Extras.pedals(-5, 0.2, 0.6) }, { 0.6, 0.2 })
    eq({ Extras.pedals(0, 0.0, 0.6) }, { 0.6, 0.0 })
    eq({ Extras.pedals(0, 0.6, 0.0) }, { 0.6, 0.0 })
end)
