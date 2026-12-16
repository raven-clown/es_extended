if not Config.Http or not Config.Http.Enabled then
    return
end

local RESOURCE <const> = GetCurrentResourceName()
local token = GetConvar("raven_logs_token", "")
local enabled = #token >= 24
local fails = {}
local WINDOW <const> = 600
local STATIC <const> = {
    ["/"] = { "web/index.html", "text/html; charset=utf-8" },
    ["/index.html"] = { "web/index.html", "text/html; charset=utf-8" },
    ["/app.js"] = { "web/app.js", "application/javascript; charset=utf-8" },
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
    print("^3[raven_logs] the log page is closed: set raven_logs_token in server.cfg (24 characters or more)^7")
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

local function same(a, b)
    if type(a) ~= "string" or #a ~= #b then
        return false
    end
    local diff = 0
    for i = 1, #a do
        diff = diff | (a:byte(i) ~ b:byte(i))
    end
    return diff == 0
end

local function address(req)
    return tostring(req.address or ""):gsub(":%d+$", "")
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
    local f = fails[ip]
    if not f or os.time() > f.ends then
        f = { count = 0, ends = os.time() + WINDOW }
        fails[ip] = f
    end
    f.count = f.count + 1
end

local function authorized(req, ip)
    local h = req.headers or {}
    local value = h.Authorization or h.authorization or ""
    local given = value:match("^Bearer%s+(.+)$")
    if same(given, token) then
        fails[ip] = nil
        return true
    end
    failed(ip)
    return false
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

local function meta()
    local cats = {}
    for name in pairs(Config.Categories) do
        cats[#cats + 1] = name
    end
    table.sort(cats)
    return { server = Config.ServerName, categories = cats, discord = Discord.backlog(), buffer = Store.backlog() }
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
    if not authorized(req, ip) then
        return reply(res, 401, json.encode({ error = "unauthorized" }))
    end

    if path == "/api/meta" then
        return reply(res, 200, json.encode(meta()))
    end

    if path == "/api/logs" then
        local f = query(raw)
        CreateThread(function()
            local ok, rows = pcall(Store.search, f)
            if not ok then
                print(("^1[raven_logs] search failed: %s^7"):format(tostring(rows)))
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
                print(("^1[raven_logs] item search failed: %s^7"):format(tostring(rows)))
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
                print(("^1[raven_logs] vehicle lookup failed: %s^7"):format(tostring(body)))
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
                print(("^1[raven_logs] row lookup failed: %s^7"):format(tostring(rows)))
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
                print(("^1[raven_logs] trace failed: %s^7"):format(tostring(t)))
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
