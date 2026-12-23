load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/adapters/hooks.lua")

local clock, state, threads
function GetCurrentResourceName() return "some_resource" end
function CreateThread(fn) threads[#threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end
GlobalState = { set = function(_, name, value) state[name] = value end }
os.time = function() return clock end

local function start(entry)
    clock, state, threads, Config = 1000, {}, {}, { Hooks = {} }
    load_module("raven_lib/adapters/spots.lua")
    entry.index, entry.name, entry.points = 1, "a", { { index = 1 }, { index = 2 } }
    RavenSpots.start({ entry })
    for i = 1, #threads do
        coroutine.resume(threads[i])
    end
    return entry
end

local function shown() return state.some_resource["1"] end

test("a_point_that_is_away_comes_back_after_its_time", function()
    local entry = start({ gone = true })
    eq(shown(), { 1, 2 })
    RavenSpots.away(entry, entry.points[1], 60)
    eq({ shown(), RavenSpots.at(entry, entry.points[1]), RavenSpots.at(entry, entry.points[2]) }, { { 2 }, false, true })
    clock = clock + 60
    coroutine.resume(threads[1])
    eq(shown(), { 1, 2 })
end)

test("points_come_back_early_and_only_gone_ones_go", function()
    local entry = start({ gone = true })
    RavenSpots.away(entry, entry.points[2], 60)
    RavenSpots.back(entry)
    eq(shown(), { 1, 2 })
    local fixed = start({})
    RavenSpots.away(fixed, fixed.points[1], 60)
    eq({ #threads, RavenSpots.at(fixed, fixed.points[1]) }, { 0, true })
end)
