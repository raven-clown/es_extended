Discord = {}

local hooks = {}
local order = {}
local cursor, refills = 0, 0
local globalUntil = 0
local MAX_EMBEDS <const> = 10
local MAX_CHARS <const> = 6000
local TICK <const> = 250
local PAGE <const> = 500
local MAX_EXTRA <const> = 1000
local STUCK_MS <const> = 60000
local UNEXPLAINED <const> = 3
local MAX_STARTS <const> = 10
local MAX_REFILLS <const> = 4

local function cfg()
    return Config.Discord
end

local function hookFor(url)
    local h = hooks[url]
    if not h then
        h = { url = url, queue = {}, head = 1, tail = 0, extra = {}, busy = false, nextAt = 0, fails = 0, deadUntil = 0, behind = nil }
        hooks[url] = h
        order[#order + 1] = h
    end
    return h
end

local base = GetConvar("raven_logs_url", ""):gsub("/+$", "")
Discord.baseUrl = base

local embedOpts = {
    colors = Config.Colors,
    labels = Config.Labels,
    server = Config.ServerName or "raven",
    shotUrl = base ~= "" and function(name)
        return base .. "/media/" .. name
    end or nil,
}

---The name and picture a webhook posts under, instead of Config.Discord
function Discord.identity(url, username, avatar)
    local h = hookFor(url)
    h.username = type(username) == "string" and #username > 0 and #username <= 80 and username or nil
    h.avatar = type(avatar) == "string" and avatar:find("^https://") and avatar or nil
end

---The entry changed after it was rendered, so a message still in the queue picks that up.
function Discord.redo(entry)
    if entry.embed then
        entry.embed = nil
        Discord.render(entry)
    end
end

function Discord.render(entry)
    if not entry.embed then
        entry.embed, entry.size = LogEmbed.build(entry, embedOpts)
    end
    return entry.embed
end

local function size(h)
    return h.tail - h.head + 1
end

local function enqueue(h, entry)
    Discord.render(entry)
    h.tail = h.tail + 1
    h.queue[h.tail] = entry
end

local function behind(h, id)
    if not h.behind or id < h.behind then
        h.behind = id
    end
end

function Discord.push(url, entry)
    local h = hookFor(url)
    if entry.transient then
        if size(h) < (cfg().MaxQueue or 2000) then
            enqueue(h, entry)
        elseif #h.extra < MAX_EXTRA then
            h.extra[#h.extra + 1] = entry
        else
            h.lost = (h.lost or 0) + 1
            if h.lost % 100 == 1 then
                print(("^3[raven_logs] the Discord queue is full, %d video links were not sent, the clips are still on the log page^7"):format(h.lost))
            end
        end
        return
    end
    if h.behind or h.refilling or GetGameTimer() < h.deadUntil or size(h) >= (cfg().MaxQueue or 2000) then
        behind(h, entry.id)
        return
    end
    enqueue(h, entry)
end

local function headerMap(headers)
    local out = {}
    if type(headers) == "table" then
        for k, v in pairs(headers) do
            out[tostring(k):lower()] = v
        end
    end
    return out
end

local function drop(h, count)
    for i = h.head, h.head + count - 1 do
        h.queue[i] = nil
    end
    h.head = h.head + count
    if h.head > h.tail then
        h.queue, h.head, h.tail = {}, 1, 0
    end
end

local function finish(h, count, status)
    for i = h.head, h.head + count - 1 do
        local entry = h.queue[i]
        if not entry.transient then
            Store.mark(entry.id, status)
        end
    end
    drop(h, count)
end

local function pause(h, now, why)
    for i = h.head, h.tail do
        local entry = h.queue[i]
        if not entry.transient then
            behind(h, entry.id)
        end
    end
    h.queue, h.head, h.tail = {}, 1, 0
    h.isolate, h.refused = nil, 0
    h.deadUntil = now + (cfg().DeadRetry or 900000)
    print(("^1[raven_logs] %s. Its logs wait in SQL and it is tried again in %d minutes^7"):format(why, (cfg().DeadRetry or 900000) // 60000))
end

local function onResponse(h, count, status, body, headers, errorData)
    h.busy = false
    local now = GetGameTimer()
    local hdr = headerMap(headers)

    if status >= 200 and status < 300 then
        finish(h, count, 1)
        h.fails = 0
        h.isolate = nil
        h.refused = 0
        local remaining = tonumber(hdr["x-ratelimit-remaining"])
        local reset = tonumber(hdr["x-ratelimit-reset-after"])
        if remaining and remaining <= 0 and reset then
            h.nextAt = now + math.ceil(reset * 1000) + 50
        else
            h.nextAt = now + (cfg().MinInterval or 2000)
        end
        return
    end

    if status == 429 then
        local retry = tonumber(hdr["retry-after"])
        local ok, decoded = pcall(json.decode, body or (errorData and errorData:match("{.*}")) or "")
        if ok and type(decoded) == "table" then
            retry = tonumber(decoded.retry_after) or retry
            if decoded.global then
                globalUntil = now + math.ceil((retry or 1) * 1000) + 100
            end
        end
        h.nextAt = now + math.ceil((retry or 2) * 1000) + 100
        return
    end

    if status == 401 or status == 403 or status == 404 then
        pause(h, now, ("a Discord webhook answered %d (deleted or wrong link)"):format(status))
        return
    end

    if status == 400 then
        if count > 1 then
            h.isolate = true
            h.nextAt = now + 500
            return
        end
        local reason = tostring(body or "") .. tostring(errorData or "")
        if reason:find('"username"', 1, true) or reason:find('"avatar_url"', 1, true) or reason:find('"code"%s*:%s*22000%d') then
            pause(h, now, "a Discord webhook refused its settings: " .. LogText.cut(reason, 200))
            return
        end
        if not reason:find('"embeds"', 1, true) then
            h.refused = (h.refused or 0) + 1
            if h.refused > UNEXPLAINED then
                pause(h, now, "a Discord webhook refused several logs in a row, check its username, avatar and channel type")
                return
            end
        end
        local entry = h.queue[h.head]
        print(("^1[raven_logs] Discord refused log #%s: %s^7"):format(tostring(entry.id), LogText.cut(reason, 200)))
        finish(h, 1, 3)
        h.nextAt = now + 500
        return
    end

    h.fails = h.fails + 1
    h.nextAt = now + math.min(60000, 1000 * 2 ^ math.min(h.fails, 6))
end

local function send(h)
    local count = 1
    if not h.isolate then
        count = LogEmbed.take(h.queue, h.head, h.tail, MAX_EMBEDS, MAX_CHARS)
    end
    local embeds = {}
    for i = 1, count do
        embeds[i] = Discord.render(h.queue[h.head + i - 1])
    end
    h.busy = true
    h.busySince = GetGameTimer()
    h.request = (h.request or 0) + 1
    local request = h.request
    local body = LogEmbed.payload(embeds, h.username or cfg().Username or "raven_logs", h.avatar or cfg().Avatar)
    PerformHttpRequest(h.url, function(status, response, headers, errorData)
        if request == h.request then
            onResponse(h, count, tonumber(status) or 0, response, headers, errorData)
        end
    end, "POST", body, { ["Content-Type"] = "application/json" })
end

local function categories(url)
    local mine, others = {}, {}
    for name in pairs(Config.Categories) do
        if Logs.route(name) == url then
            mine[#mine + 1] = name
        else
            others[#others + 1] = name
        end
    end
    if Logs.route("default") == url then
        return "NOT IN", #others > 0 and others or { "" }
    end
    return "IN", #mine > 0 and mine or { "" }
end

local function refill(h)
    local from = h.behind
    local op, cats = categories(h.url)
    local limit = cfg().MaxQueue or 2000
    local added = 0
    h.behind = nil
    h.refilling = true
    local ok, err = pcall(function()
        while true do
            local rows = Store.pending(from, PAGE, op, cats)
            for i = 1, #rows do
                local id = math.tointeger(tonumber(rows[i].id))
                if added >= limit then
                    behind(h, id)
                    return
                end
                from = id + 1
                if not Store.marked(id) then
                    local entry = LogSql.entry(rows[i], json.decode)
                    entry.id = id
                    enqueue(h, entry)
                    added = added + 1
                end
            end
            if #rows < PAGE then
                return
            end
            Wait(0)
        end
    end)
    h.refilling = false
    if not ok then
        behind(h, from)
        error(err, 0)
    end
end

function Discord.resend()
    local hours = cfg().ResendHours
    if hours == false then
        return
    end
    hours = tonumber(hours) or 0
    Discord.catchUp(hours > 0 and LogId.floor(os.time() - hours * 3600) or 0)
end

---Sends the unsent logs from this id on, once what is already queued has gone.
function Discord.catchUp(from)
    local seen = {}
    for name in pairs(Config.Categories) do
        local url = Logs.route(name)
        if url and not seen[url] then
            seen[url] = true
            behind(hookFor(url), from)
        end
    end
end

function Discord.backlog()
    local n = 0
    for _, h in pairs(hooks) do
        n = n + size(h) + #h.extra
    end
    return n
end

local function readPending(h)
    h.busy = true
    h.busySince = nil
    refills = refills + 1
    CreateThread(function()
        local ok, err = pcall(refill, h)
        refills = refills - 1
        h.busy = false
        if not ok then
            print(("^1[raven_logs] could not read pending logs: %s^7"):format(tostring(err)))
            h.nextAt = GetGameTimer() + 10000
        end
    end)
end

--@ Hundreds of webhooks can be set up, so each tick starts a few and the next one carries on from there
local function step(now)
    local total, starts, last = #order, 0, cursor
    for n = 1, total do
        local i = (cursor + n - 1) % total + 1
        local h = order[i]
        if h.busy and h.busySince and now - h.busySince > STUCK_MS then
            h.busy, h.busySince = false, nil
            h.request = h.request + 1
        end
        if not h.busy and now >= h.deadUntil and now >= h.nextAt then
            if h.head > h.tail and #h.extra > 0 then
                local extra = h.extra
                h.extra = {}
                for j = 1, #extra do
                    enqueue(h, extra[j])
                end
            end
            if h.head <= h.tail then
                if starts >= MAX_STARTS then
                    break
                end
                send(h)
                starts, last = starts + 1, i
            elseif h.behind and refills < MAX_REFILLS then
                readPending(h)
                last = i
            end
        end
    end
    cursor = last
end

CreateThread(function()
    while true do
        Wait(TICK)
        if Store.ready() then
            local now = GetGameTimer()
            if now >= globalUntil then
                step(now)
            end
        end
    end
end)
