local world

local function run(loops, works)
    world = { clock = 0, loops = 0, flags = {}, handlers = {}, threads = {} }
    Config = { Guard = { Enabled = true, Grace = 1000, Interval = 1000000000, ProbeEvery = 1000, ProbeMisses = 2 } }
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
        uses = function() return false end,
        probe = function(_, cb) cb(nil, "timeout") end,
        worksElsewhere = function() return works end,
    }
    Wait = function(ms)
        world.clock = world.clock + ms
        world.loops = world.loops + 1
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

test("nobody_is_flagged_right_after_the_capture_resource_changes", function()
    eq(run(100, true), 0)
end)
