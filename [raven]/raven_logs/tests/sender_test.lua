local requests, refills, tick

local function setup()
    requests, refills = {}, {}
    Config = { Discord = {}, Colors = { default = 0 }, Labels = {}, Categories = { default = {} } }
    GetConvar = function(_, default) return default end
    GetGameTimer = function() return 1000 end
    Wait = function() coroutine.yield() end
    PerformHttpRequest = function(url) requests[#requests + 1] = url end
    LogEmbed = {
        build = function() return {}, 10 end,
        take = function() return 1 end,
        payload = function() return "{}" end,
    }
    Store = { ready = function() return true end }
    Logs = { route = function() return nil end }
    local loop
    CreateThread = function(fn)
        if loop then
            refills[#refills + 1] = fn
        else
            loop = coroutine.create(fn)
        end
    end
    load_module("raven_logs/server/discord.lua")
    coroutine.resume(loop)
    tick = function()
        assert(coroutine.resume(loop))
    end
end

local function url(i)
    return "https://d/" .. i
end

test("many_webhooks_are_not_all_posted_in_the_same_tick", function()
    setup()
    for i = 1, 35 do
        Discord.push(url(i), { id = i })
    end
    tick()
    eq(#requests, 10)
    tick()
    tick()
    tick()
    eq(#requests, 35)
    local seen = {}
    for _, to in ipairs(requests) do
        seen[to] = true
    end
    local n = 0
    for _ in pairs(seen) do
        n = n + 1
    end
    eq(n, 35)
end)

test("pending_logs_are_read_a_few_webhooks_at_a_time", function()
    setup()
    for i = 1, 30 do
        Logs.route = function() return url(i) end
        Discord.catchUp(1)
    end
    tick()
    eq(#refills, 4)
    tick()
    eq(#refills, 4)
end)
