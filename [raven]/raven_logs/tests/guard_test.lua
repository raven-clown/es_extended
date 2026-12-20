local world

local function run(loops, proven, opts)
    opts = opts or {}
    world = { clock = 0, loops = 0, flags = {}, handlers = {}, threads = {} }
    Config = { Guard = { Enabled = true, Grace = 1000, Interval = 1000000000, ProbeEvery = opts.every or 1000, ProbeMisses = 2 }, EventRoute = { playerLoaded = "esx:playerLoaded" } }
    Config.FrameworkStarted = function() return true end
    Config.FrameworkFlag = function() return false end
    GetGameTimer = function() return world.clock end
    GetPlayerLastMsg = function() return 0 end
    GetResourceState = function() return "missing" end
    GetPlayers = function() return {} end
    TriggerClientEvent = function() end
    RegisterNetEvent = function() end
    AddEventHandler = function(name, fn) world.handlers[name] = fn end
    CreateThread = function(fn) world.threads[#world.threads + 1] = fn end
    SetTimeout = function() end
    People = { esx = function() return true end }
    Logs = { write = function(e) world.flags[#world.flags + 1] = e.event end }
    Media = {
        provider = function() return "custom" end,
        clientResource = function() return nil end,
        uses = function() return opts.changeAt ~= nil end,
        probe = function(_, cb)
            if opts.answersFrom and world.clock >= opts.answersFrom then
                return cb(true)
            end
            cb(nil, "timeout")
        end,
        worksElsewhere = function(_, since)
            if type(proven) == "number" then
                return proven <= world.clock and proven >= since
            end
            return proven
        end,
    }
    Wait = function(ms)
        world.clock = world.clock + ms
        world.loops = world.loops + 1
        if world.loops == opts.changeAt then
            world.handlers.onResourceStart("cam")
            world.before = #world.flags
        end
        if world.loops > loops then
            error("stop")
        end
    end
    load_module("raven_logs/server/guard.lua")
    world.handlers["esx:playerLoaded"](7)
    pcall(world.threads[1])
    local blocked = 0
    for _, event in ipairs(world.flags) do
        if event == "captureBlocked" then
            blocked = blocked + 1
        end
    end
    return blocked
end

test("a_capture_that_works_for_nobody_flags_nobody", function()
    eq(run(400, false), 0)
end)

test("a_client_that_alone_does_not_answer_is_flagged", function()
    eq(run(400, true) > 0, true)
end)

test("nobody_is_flagged_right_after_the_server_starts", function()
    eq(run(100, true), 0)
end)

test("a_picture_from_long_before_the_missed_tests_proves_nothing", function()
    eq(run(2000, 150000, { every = 1000000 }), 0)
end)

test("nobody_is_flagged_right_after_the_capture_resource_changes", function()
    eq(run(400, true, { changeAt = 200 }) > 0, true)
    run(300, true, { changeAt = 200 })
    eq(#world.flags, world.before)
end)

test("tests_missed_while_the_resource_settles_are_not_counted", function()
    eq(run(400, true, { answersFrom = 150000 }), 0)
end)
