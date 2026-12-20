local world

local function setup(reply)
    world = { sent = {}, marks = {}, now = 1000, ticks = 0 }
    Config = { Discord = { MinInterval = 0, DeadRetry = 60000 }, Categories = {}, Colors = { default = 1 }, Labels = { player = "P", target = "T", video = "Video" } }
    json = {
        encode = function() return "{}" end,
        decode = function() error("bad json") end,
    }
    GetConvar = function() return "" end
    GetGameTimer = function() return world.now end
    CreateThread = function(fn)
        world.thread = world.thread or fn
    end
    Wait = function()
        world.ticks = world.ticks + 1
        world.now = world.now + 1000
        if world.ticks > 3 then
            error("stop")
        end
    end
    Store = {
        ready = function() return true end,
        mark = function(id, status)
            world.marks[#world.marks + 1] = { id, status }
        end,
        marked = function() return false end,
        pending = function() return {} end,
    }
    Logs = { route = function() return nil end }
    PerformHttpRequest = function(url, cb)
        world.sent[#world.sent + 1] = url
        cb(table.unpack(reply))
    end
    load_module("raven_logs/server/lib/id.lua")
    load_module("raven_logs/shared/domain/text.lua")
    load_module("raven_logs/server/lib/embed.lua")
    LogDb = { bounded = function(fn, ...) return pcall(fn, ...) end }
    load_module("raven_logs/server/discord.lua")
end

local function run()
    pcall(world.thread)
end

local function entry(id)
    return { id = id * 100000, category = "c", event = "e", title = "t" }
end

test("a_refused_webhook_setting_keeps_the_logs_unsent", function()
    setup({ 400, nil, {}, 'HTTP 400: {"code": 50035, "errors": {"username": {}}}' })
    Discord.push("https://d/1", entry(1))
    Discord.push("https://d/1", entry(2))
    run()
    eq(#world.marks, 0)
    eq(#world.sent, 2)
end)

test("a_refused_embed_marks_only_that_log", function()
    setup({ 400, '{"errors": {"embeds": {}}}', {} })
    Discord.push("https://d/1", entry(1))
    run()
    eq(world.marks, { { 100000, 3 } })
end)

test("refusals_without_a_reason_pause_after_three_logs", function()
    setup({ 400, nil, {} })
    for i = 1, 6 do
        Discord.push("https://d/1", entry(i))
    end
    world.thread, world.ticks = world.thread, -20
    run()
    eq(#world.marks, 3)
end)

test("a_reply_that_never_comes_does_not_stop_the_webhook", function()
    setup({ 204, "", {} })
    local answered = false
    PerformHttpRequest = function(url)
        world.sent[#world.sent + 1] = url
        answered = true
    end
    Discord.push("https://d/1", entry(1))
    world.ticks = -100
    run()
    eq(answered, true)
    eq(#world.sent >= 2, true)
end)

test("a_log_discord_will_not_take_does_not_block_the_webhook", function()
    setup({ 400, nil, {}, 'HTTP 400: {"message": "blocked link", "code": 240000}' })
    Discord.push("https://d/1", entry(1))
    run()
    eq(world.marks, { { 100000, 3 } })
end)

test("a_429_without_a_body_still_waits", function()
    setup({ 429, nil, {}, 'HTTP 429: {"retry_after": 600, "global": true}' })
    json.decode = function(s)
        eq(s, '{"retry_after": 600, "global": true}')
        return { retry_after = 600, global = true }
    end
    Discord.push("https://d/1", entry(1))
    world.ticks = -60
    run()
    eq(#world.sent, 1)
end)

test("a_clip_that_finishes_before_the_log_is_sent_is_linked", function()
    setup({ 204, "", {} })
    local e = entry(1)
    local before = Discord.render(e)
    e.clip = "ab12.webm"
    Discord.redo(e)
    eq(e.embed ~= nil and e.embed ~= before, true)
end)
