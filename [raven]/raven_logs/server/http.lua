if not Config.Http or not Config.Http.Enabled then
    return
end

local RESOURCE <const> = GetCurrentResourceName()
local readers <const>, wrong <const> = LogAccess.readers({ roles = Config.Roles, staff = Config.Staff, parts = Config.City and Config.City.Parts }, function(name)
    return GetConvar(name and "raven_logs_key_" .. name or "raven_logs_token", "")
end)
local enabled = #readers > 0
local fails, swept = {}, 0
local WINDOW <const> = math.max(1, tonumber(Config.Http.LockSeconds) or 600)
local STATIC <const> = {
    ["/"] = { "web/index.html", "text/html; charset=utf-8" },
    ["/index.html"] = { "web/index.html", "text/html; charset=utf-8" },
    ["/app.js"] = { "web/app.js", "application/javascript; charset=utf-8" },
    ["/charts.js"] = { "web/charts.js", "application/javascript; charset=utf-8" },
    ["/economy.js"] = { "web/economy.js", "application/javascript; charset=utf-8" },
    ["/economy.css"] = { "web/economy.css", "text/css; charset=utf-8" },
    ["/city.js"] = { "web/city.js", "application/javascript; charset=utf-8" },
    ["/city.css"] = { "web/city.css", "text/css; charset=utf-8" },
    ["/app.css"] = { "web/app.css", "text/css; charset=utf-8" },
    ["/tokens.css"] = { "web/tokens.css", "text/css; charset=utf-8" },
}
local SECURITY <const> = {
    ["Content-Security-Policy"] = "default-src 'self'; img-src 'self' data: https://cdn.discordapp.com; media-src 'self'; style-src 'self'; script-src 'self'; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'",
    ["X-Content-Type-Options"] = "nosniff",
    ["Referrer-Policy"] = "no-referrer",
    ["X-Frame-Options"] = "DENY",
}

if not enabled then
    Console.warning("page", "the log page is closed, set raven_logs_token in server.cfg (24 characters or more)")
end
for _, line in ipairs(wrong) do
    Console.warning("page", "config.city.lua: %s", line)
end

local function headers(extra)
    local out = {}
    for k, v in pairs(SECURITY) do
        out[k] = v
    end
    for k, v in pairs(extra or {}) do
        out[k] = v
    end
    return out
end

local function reply(res, status, body, kind, extra)
    local h = headers(extra)
    h["Content-Type"] = kind or "application/json; charset=utf-8"
    res.writeHead(status, h)
    res.send(body)
end

local proxies = {}
for _, ip in ipairs(Config.Http.Proxies or {}) do
    proxies[ip] = true
end

--@ The last address of X-Forwarded-For is the one the proxy itself saw, the ones before it can be made up
local function address(req)
    local ip = tostring(req.address or ""):gsub(":%d+$", "")
    if proxies[ip] then
        for name, value in pairs(req.headers or {}) do
            if name:lower() == "x-forwarded-for" and type(value) == "string" then
                return value:match("([^,%s]+)%s*$") or ip
            end
        end
    end
    return ip
end

local function blocked(ip)
    local f = fails[ip]
    if not f then
        return false
    end
    if os.time() > f.ends then
        fails[ip] = nil
        return false
    end
    return f.count >= (Config.Http.MaxFails or 10)
end

local function failed(ip)
    local f, now = fails[ip], os.time()
    if now > swept + WINDOW then
        local kept = {}
        for other, entry in pairs(fails) do
            kept[other] = now <= entry.ends and entry or nil
        end
        fails, swept = kept, now
    end
    if not f or now > f.ends then
        f = { count = 0, ends = now + WINDOW }
        fails[ip] = f
    end
    f.count = f.count + 1
end

---@return table|nil reader see LogAccess
local function authorized(req, ip)
    local h = req.headers or {}
    local value = h.Authorization or h.authorization or ""
    local reader = LogAccess.find(readers, value:match("^Bearer%s+(.+)$"))
    if reader then
        fails[ip] = nil
        return reader
    end
    failed(ip)
end

local function unescape(s)
    s = s:gsub("+", " ")
    return (s:gsub("%%(%x%x)", function(h)
        return string.char(tonumber(h, 16))
    end))
end

local LONG <const> = { seeds = 800, ids = 1100 }

local function query(raw)
    local out = {}
    for pair in (raw or ""):gmatch("[^&]+") do
        local k, v = pair:match("^([^=]+)=?(.*)$")
        if k and #k <= 32 then
            local key = unescape(k)
            out[key] = unescape(v):sub(1, LONG[key] or 128)
        end
    end
    return out
end

local function api(entry)
    local base = "media/"
    return {
        id = tostring(entry.id),
        time = LogId.time(entry.id),
        category = entry.category,
        event = entry.event,
        title = entry.title,
        message = entry.message,
        actor = entry.actor,
        target = entry.target,
        fields = entry.fields,
        data = entry.data,
        color = entry.color,
        refs = entry.refs,
        shot = entry.shot and (base .. entry.shot) or nil,
        clip = entry.clip and (base .. entry.clip) or nil,
        sent = entry.sent,
    }
end

local function itemApi(r)
    return {
        id = tostring(r.id),
        time = LogId.time(r.id),
        identifier = r.identifier,
        char = r.char,
        kind = r.kind,
        name = r.name,
        delta = r.delta,
        after = r.after,
        resource = r.resource,
        event = r.event,
        by = r.by,
        where = r.where,
        reason = r.reason,
        place = r.place,
        move = r.move,
        peer = r.peer,
        peerChar = r.peerChar,
    }
end

local function carApi(out)
    for _, e in ipairs(out.events or {}) do
        e.id = tostring(e.id)
    end
    for _, e in ipairs(out.moves or {}) do
        e.id = tostring(e.id)
    end
    return out
end

local function historyApi(out)
    for i, r in ipairs(out.rows) do
        local e = r
        if r.type == "log" then
            e = api(r)
        elseif r.type == "item" then
            e = itemApi(r)
        else
            e.id, e.vid = tostring(e.id), tostring(e.vid)
        end
        e.type = r.type
        out.rows[i] = e
    end
    return out
end

--@ Each returns what the page gets, or nil when there is no such player or name
local HISTORY <const> = {
    ["/api/players"] = function(f)
        return { rows = History.players(f) }
    end,
    ["/api/player"] = function(f)
        return History.person(f)
    end,
    ["/api/timeline"] = function(f)
        local out = History.timeline(f)
        return out and historyApi(out)
    end,
    ["/api/link"] = function(f)
        local out = History.link(f)
        return out and historyApi(out)
    end,
}

local ECONOMY <const> = {
    ["/api/economy"] = function(f)
        return Economy.view(f)
    end,
    ["/api/economy/people"] = function(f)
        return Economy.people(f)
    end,
}

--@ part is what the role of the reader needs for it
local CITY <const> = {
    ["/api/city"] = { read = City.view },
    ["/api/calls"] = { part = "calls", read = City.calls },
    ["/api/chats"] = { part = "messages", read = City.chats },
    ["/api/chat"] = { part = "messages", read = City.chat },
}

local function meta(reader)
    local cats = {}
    for name in pairs(Config.Categories) do
        cats[#cats + 1] = name
    end
    table.sort(cats)
    local economy
    if Economy.enabled then
        local offset, today = Economy.clock()
        economy = { days = Economy.days, maxDays = Economy.maxDays, hoursUpTo = Economy.hoursUpTo, offset = offset, today = today }
    end
    return {
        reader = { name = reader.name, role = reader.role }, city = City.enabled and City.may(reader) or nil,
        economy = economy,
        server = Config.ServerName, categories = cats, discord = Discord.backlog(), buffer = Store.backlog(),
        history = History.enabled and { days = History.days, maxDays = History.maxDays } or nil,
    }
end

SetHttpHandler(function(req, res)
    local path, raw = tostring(req.path or "/"):match("^([^?]*)%??(.*)$")
    path = path ~= "" and path or "/"

    local static = STATIC[path]
    if static and req.method == "GET" then
        local body = LoadResourceFile(RESOURCE, static[1])
        if not body then
            return reply(res, 404, "{}")
        end
        return reply(res, 200, body, static[2], { ["Cache-Control"] = "no-cache" })
    end

    local media = path:match("^/media/([%x]+%.%a+)$")
    if media and req.method == "GET" then
        local data, mime = Media.read(media)
        if not data then
            return reply(res, 404, "{}")
        end
        return reply(res, 200, data, mime, { ["Cache-Control"] = "private, max-age=86400" })
    end

    if path:sub(1, 5) ~= "/api/" then
        return reply(res, 404, "{}")
    end

    local ip = address(req)
    if not enabled then
        return reply(res, 503, json.encode({ error = "closed" }))
    end
    if blocked(ip) then
        return reply(res, 429, json.encode({ error = "too_many_attempts" }))
    end
    local reader = authorized(req, ip)
    if not reader then
        return reply(res, 401, json.encode({ error = "unauthorized" }))
    end

    if path == "/api/meta" then
        return reply(res, 200, json.encode(meta(reader)))
    end

    local ask = History.enabled and HISTORY[path] or Economy.enabled and ECONOMY[path]
    local city = City.enabled and CITY[path]
    if city then
        if city.part and not City.may(reader)[city.part] then
            return reply(res, 403, json.encode({ error = "not_allowed" }))
        end
        ask = function(f)
            return city.read(reader, f)
        end
    end
    if ask then
        local f = query(raw)
        CreateThread(function()
            if not Store.ready() then
                return reply(res, 500, json.encode({ error = "starting" }))
            end
            local ok, body = pcall(function()
                local out = ask(f)
                return out and json.encode(out) or nil
            end)
            if not ok then
                Console.error("page", "reading %s failed: %s", path:sub(6), tostring(body))
                return reply(res, 500, json.encode({ error = "failed" }))
            end
            reply(res, body and 200 or 404, body or json.encode({ error = "not_found" }))
        end)
        return
    end

    if path == "/api/logs" then
        local f = query(raw)
        CreateThread(function()
            local ok, rows = pcall(Store.search, f)
            if not ok then
                Console.error("page", "a search failed: %s", tostring(rows))
                return reply(res, 500, json.encode({ error = "search_failed" }))
            end
            local out = {}
            for i = 1, #rows do
                out[i] = api(rows[i])
            end
            reply(res, 200, json.encode({ rows = out }))
        end)
        return
    end

    if path == "/api/items" then
        local f = query(raw)
        CreateThread(function()
            local ok, rows = pcall(Items.search, f)
            if not ok then
                Console.error("page", "an item search failed: %s", tostring(rows))
                return reply(res, 500, json.encode({ error = "search_failed" }))
            end
            for i = 1, #rows do
                rows[i] = itemApi(rows[i])
            end
            reply(res, 200, json.encode({ rows = rows }))
        end)
        return
    end

    if path == "/api/graph" then
        local f = query(raw)
        CreateThread(function()
            local g, err = Items.graph(f)
            if not g then
                local code = err == "busy" and 409 or err == "not_found" and 404 or err == "failed" and 500 or 400
                return reply(res, code, json.encode({ error = err or "failed" }))
            end
            local ok, body = pcall(json.encode, g)
            reply(res, ok and 200 or 500, ok and body or json.encode({ error = "failed" }))
        end)
        return
    end

    if path == "/api/vehicles" or path == "/api/vehicle" then
        local f = query(raw)
        CreateThread(function()
            local ok, body = pcall(function()
                local out
                if path == "/api/vehicle" then
                    out = Cars.detail(f.vid)
                else
                    out = Cars.search(f)
                end
                return out and json.encode(carApi(out)) or nil
            end)
            if not ok then
                Console.error("page", "looking up a vehicle failed: %s", tostring(body))
                return reply(res, 500, json.encode({ error = "failed" }))
            end
            if not body then
                return reply(res, 404, json.encode({ error = "not_found" }))
            end
            reply(res, 200, body)
        end)
        return
    end

    if path == "/api/rows" then
        local f = query(raw)
        CreateThread(function()
            local ok, rows = pcall(Items.rows, f.ids)
            if not ok then
                Console.error("page", "looking up a record failed: %s", tostring(rows))
                return reply(res, 500, json.encode({ error = "failed" }))
            end
            for i = 1, #rows do
                rows[i] = itemApi(rows[i])
            end
            reply(res, 200, json.encode({ rows = rows }))
        end)
        return
    end

    if path == "/api/trace" then
        local f = query(raw)
        CreateThread(function()
            local ok, t = pcall(Items.trace, f.id, f.dir)
            if not ok then
                Console.error("page", "following an item failed: %s", tostring(t))
                return reply(res, 500, json.encode({ error = "trace_failed" }))
            end
            if not t then
                return reply(res, 404, json.encode({ error = "not_found" }))
            end
            local back, forward = {}, {}
            for i = 1, #t.back do
                back[i] = itemApi(t.back[i])
            end
            for i = 1, #t.forward do
                forward[i] = itemApi(t.forward[i])
            end
            reply(res, 200, json.encode({ start = itemApi(t.start), back = back, forward = forward }))
        end)
        return
    end

    return reply(res, 404, "{}")
end)
