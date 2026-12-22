local world
local realTime, realDate = os.time, os.date

local function boot(restarts)
    world = { now = 1000, sent = {}, clock = {} }
    os.time = function() return world.now end
    os.date = function(format) return format == "*t" and { hour = 1, min = 0, sec = 0 } or "01:00" end
    Config = { Restarts = restarts, FrameworkMessage = function(key, _, ...) return key, ... end }
    Locale = {}
    AdminActions = {}
    AdminCore = { fail = function(code) return { ok = false, err = code } end, log = function() end }
    AdminRestartMath = load_module("raven_admin/server/lib/restart.lua")
    RavenHooks = {
        run = function(name, seconds) world.clock[#world.clock + 1] = name == "RestartCountdown" and seconds end,
        ask = function() end,
    }
    TriggerClientEvent = function(_, _, _, key) world.sent[#world.sent + 1] = key end
    CreateThread = function(fn) world.loop = coroutine.create(fn) end
    Wait = function() coroutine.yield() end
    load_module("raven_admin/server/restart.lua")
    assert(coroutine.resume(world.loop))
end

local function pass(seconds)
    for _ = 1, seconds do
        world.now = world.now + 1
        assert(coroutine.resume(world.loop))
    end
end

local function act(p)
    return AdminActions.restart.run({ name = "Som" }, p).ok
end

local function check(name, fn)
    test(name, function()
        local ok, err = pcall(fn)
        os.time, os.date = realTime, realDate
        assert(ok, err)
    end)
end

check("the_clock_starts_once_and_stops_with_the_restart", function()
    boot({ Times = {}, Warn = {}, Countdown = 5 })
    eq(act({ op = "plan", minutes = 6 }), true)
    pass(59)
    eq(world.clock, {})
    pass(30)
    eq(world.clock, { 300 })
    eq(act({ op = "cancel" }), true)
    pass(5)
    eq(world.clock, { 300, false })
end)

check("a_new_plan_takes_the_old_clock_away", function()
    boot({ Times = {}, Warn = {} })
    act({ op = "plan", minutes = 3 })
    pass(1)
    act({ op = "plan", minutes = 30 })
    pass(5)
    eq(world.clock, { 179, false }, "an older config without the setting counts from 5 minutes")
    act({ op = "cancel" })
    eq(#world.clock, 2, "no clock, nothing to stop")
end)

check("no_clock_when_it_is_off", function()
    boot({ Times = {}, Warn = {}, Countdown = false })
    act({ op = "plan", minutes = 1 })
    pass(30)
    eq(world.clock, {})
end)
