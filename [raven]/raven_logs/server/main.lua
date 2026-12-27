Logs = {}

local L = Config.Labels
local fold = LogFold.new()
local routes = {}
local MAX_MESSAGE <const> = 8000
local MAX_SUMMARY <const> = 2000
local MAX_DATA <const> = 16384

local function category(name)
    name = type(name) == "string" and name:lower():gsub("[^%w_%-]", ""):sub(1, 32) or ""
    return name ~= "" and name or "default"
end

local function webhook(convar)
    local value = convar and GetConvar(convar, "") or ""
    return (value:gsub("^[%s\"']+", ""):gsub("[%s\"']+$", ""))
end

local function resolve(name)
    local cached = routes[name]
    if cached then
        return cached
    end
    local cat = Config.Categories[name] or Config.Categories.default
    local out = { url = nil, status = 2 }
    if cat and cat.discord ~= false then
        local value = webhook(cat.webhook)
        if value == "" then
            value = cat.url or ""
        end
        local fallback = Config.Categories.default
        if value == "" and cat.waits then
            out.status = 0
        elseif value == "" and fallback then
            value = webhook(fallback.webhook)
            if value == "" then
                value = fallback.url or ""
            end
        end
        if value:find("^https://") then
            out.url, out.status = value, 0
        elseif value ~= "" then
            out.status = 0
        end
    end
    routes[name] = out
    return out
end

function Logs.route(name)
    return resolve(name).url
end

function Logs.forgetRoutes()
    routes = {}
end

---0 when the log is still owed to Discord, 2 when it stays in SQL only.
function Logs.status(name)
    return resolve(name).status
end

local function warnWebhooks()
    local silent, broken = {}, {}
    for name, cat in pairs(Config.Categories) do
        if cat.discord ~= false and not cat.waits and not Logs.route(name) then
            local list = Logs.status(name) == 0 and broken or silent
            list[#list + 1] = name
        end
    end
    table.sort(silent)
    table.sort(broken)
    if #silent > 0 then
        Console.warning("discord", "these have no webhook and are kept in the database only: %s", table.concat(silent, ", "))
    end
    if #broken > 0 then
        Console.error("discord", "the webhook of these is not an https link, their logs wait in the database until it is fixed: %s", table.concat(broken, ", "))
    end
end

local function label(value)
    local out = LogText.cut(value == nil and "-" or value, 256)
    return out:find("%S") and out or "-"
end

local function content(value)
    local out = LogText.cut(value == nil and "-" or value, 1024)
    return out:find("%S") and out or "-"
end

local function fields(input)
    if type(input) ~= "table" then
        return nil
    end
    local out = {}
    if #input > 0 then
        for i = 1, math.min(#input, 25) do
            local f = input[i]
            if type(f) == "table" then
                out[#out + 1] = { name = label(f.name), value = content(f.value), inline = f.inline == true or nil }
            end
        end
    else
        local keys = {}
        for k in pairs(input) do
            keys[#keys + 1] = tostring(k)
        end
        table.sort(keys)
        for i = 1, math.min(#keys, 25) do
            local v = input[keys[i]]
            out[#out + 1] = { name = label(keys[i]), value = content(v), inline = true }
        end
    end
    return #out > 0 and out or nil
end

local function data(input)
    if type(input) ~= "table" then
        return nil
    end
    local ok, encoded = pcall(json.encode, input)
    if not ok then
        return nil
    end
    if #encoded > MAX_DATA then
        return { truncated = true, size = #encoded, head = LogText.cut(encoded, 4000) }
    end
    return input
end

local function about(name, input)
    local target, found = LogAbout.read(Config.About and Config.About[name], input.data, input.actor)
    local refs = type(input.refs) == "string" and { input.refs } or type(input.refs) == "table" and { table.unpack(input.refs, 1, 32) } or {}
    for i = 1, #found do
        refs[#refs + 1] = found[i]
    end
    return input.target ~= nil and input.target or target, LogLinks.clean(refs)
end

local function normalize(input)
    if type(input) ~= "table" then
        return nil
    end
    local name = category(input.category)
    local cat = Config.Categories[name] or Config.Categories.default or {}
    local title = input.title ~= nil and LogText.cut(input.title, 256) or nil
    local slug = tostring(input.event or title or name):lower():gsub(":%s+", ":"):gsub("[^%w_:%.%-\128-\255]+", "_")
    local event = LogText.cut(slug, 64)
    local message = input.message ~= nil and LogText.cut(input.message, MAX_MESSAGE) or nil
    local actor = People.resolve(input.actor)
    local target, refs = about(name, input)
    target = People.resolve(target)
    if target and actor and input.target == nil and target.identifier == actor.identifier then
        target = nil
    end
    return {
        category = name,
        event = event,
        title = title or event,
        message = message,
        actor = actor,
        target = target,
        fields = fields(input.fields),
        data = data(input.data),
        color = type(input.color) == "string" and input.color or cat.color or "default",
        screenshot = input.screenshot,
        shot = type(input.shot) == "string" and input.shot:match("^%x+%.%a+$") or nil,
        video = input.video,
        coalesce = input.coalesce,
        public = input.public == true or nil,
        image = type(input.image) == "string" and #input.image <= 1024 and input.image:match("^https://%S+$") or nil,
        refs = refs,
        quiet = input.discord == false or nil,
    }, cat
end

local function commit(entry)
    Store.add(entry)
end

local function clipReady(entry, name)
    entry.clip = name
    Discord.redo(entry)
    if entry.stored then
        Store.setClip(entry.id, name)
    end
    local url = Logs.route(entry.category)
    local base = Discord.baseUrl
    if url and base and base ~= "" and entry.sent ~= 2 and entry.sent ~= 4 then
        Discord.push(url, {
            id = entry.id,
            transient = true,
            category = entry.category,
            event = entry.event,
            title = entry.title,
            message = base .. "/media/" .. name,
            actor = entry.actor,
            color = entry.color,
            public = entry.public,
        })
    end
end

local function media(entry, cat)
    local src = entry.actor and entry.actor.src
    local wantShot = entry.screenshot
    if wantShot == nil then
        wantShot = cat.screenshot
    end
    local seconds = tonumber(entry.video) or (entry.video ~= false and tonumber(cat.video)) or nil
    entry.screenshot, entry.video = nil, nil

    if src and seconds and seconds > 0 then
        Media.video(src, seconds, function(name)
            if name then
                clipReady(entry, name)
            end
        end)
    end

    if src and wantShot then
        Media.image(src, function(name, why)
            entry.shot = name
            if not name and why and why ~= "off" then
                local noted = {}
                for k, v in pairs(entry.data or {}) do
                    noted[k] = v
                end
                noted.noPicture = why
                entry.data = noted
            end
            commit(entry)
        end)
        return
    end
    commit(entry)
end

local function floodKey(entry)
    local a = entry.actor
    return a and (a.license or a.identifier or a.src) or nil
end

---@return integer|nil id
---@return boolean|nil onDisk true when the journal has it already, otherwise it is in memory until the next write to SQL
function Logs.write(input)
    local entry, cat = normalize(input)
    if not entry then
        return nil
    end
    local now = os.time()

    local folded = false
    local window = tonumber(entry.coalesce) or tonumber(cat.coalesce)
    local who = floodKey(entry)
    if window and window > 0 and entry.coalesce ~= false then
        local key = ("c|%s|%s|%s"):format(entry.category, entry.event, who or "-")
        folded = not LogFold.hit(fold, key, now, window, 1, entry)
    end
    local limit = tonumber(Config.FloodLimit) or 0
    if not folded and who and limit > 0 and cat.flood ~= false then
        folded = not LogFold.hit(fold, ("f|%s|%s"):format(entry.category, who), now, 60, limit, entry)
    end

    entry.id = LogId.next(now)
    if folded then
        entry.sent = 4
        entry.screenshot, entry.video = nil, nil
        Journal.append(entry)
        commit(entry)
        return entry.id
    end
    entry.sent = entry.quiet and 2 or Logs.status(entry.category)
    Journal.append(entry)
    local onDisk = entry.seg ~= nil
    media(entry, cat)
    return entry.id, onDisk
end

local function summarize(k)
    local sample = k.sample
    if not sample then
        return
    end
    local entry = {
        category = sample.category,
        event = sample.event,
        title = sample.title,
        message = LogText.cut(L.repeated:format(k.folded, k.window, LogFold.summary(k)) .. L.repeatedNote, MAX_SUMMARY),
        actor = sample.actor,
        target = sample.target,
        fields = sample.fields,
        data = data({ folded = k.folded, events = k.events, last = sample.data }),
        color = sample.color,
        public = sample.public,
        refs = sample.refs,
        quiet = sample.quiet,
    }
    entry.id = LogId.next(os.time())
    entry.sent = entry.quiet and 2 or Logs.status(entry.category)
    Journal.append(entry)
    commit(entry)
end

local function flushFolds(now)
    local due = LogFold.due(fold, now)
    for i = 1, #due do
        summarize(due[i])
    end
end

CreateThread(function()
    while true do
        Wait(1000)
        flushFolds(os.time())
    end
end)

AddEventHandler("raven_logs:ready", function()
    warnWebhooks()
    Discord.resend()
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        flushFolds(math.huge)
    end
end)

AddEventHandler("raven_logs:log", function(input)
    if type(source) == "number" and source > 0 then
        return
    end
    Logs.write(input)
end)

exports("log", function(input)
    return (Logs.write(input))
end)

exports("player", function(src, categoryName, event, message, extra)
    return Logs.write({ category = categoryName, event = event, message = message, actor = src, data = extra })
end)

exports("search", function(filters)
    return Store.search(filters)
end)

exports("snapshot", function(src)
    return People.snapshot(tonumber(src))
end)

exports("capture", function(src, kind, seconds, cb)
    src = tonumber(src)
    if not src or not GetPlayerName(src) then
        return false
    end
    local done = type(cb) == "function" and cb or function() end
    if kind == "video" then
        Media.video(src, tonumber(seconds) or 10, done)
    else
        Media.image(src, done, true)
    end
    return true
end)

AddEventHandler("playerJoining", function()
    local src = source
    People.save(src)
    if Config.Connections then
        Logs.write(LogExternal.builtin("join", { category = "connection", event = "join", title = L.joined, actor = src }, { src = src, name = GetPlayerName(src) }))
    end
end)

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId, player)
    if type(source) == "number" and source > 0 then
        return
    end
    if type(player) == "table" then
        People.loaded(playerId, Config.FrameworkLoadedPlayer(player))
    end
end)

AddEventHandler("playerDropped", function(reason)
    local src = source
    if Config.Connections then
        Logs.write(LogExternal.builtin("leave", { category = "connection", event = "leave", title = L.left:format(tostring(reason or "-")), actor = src }, { src = src, name = GetPlayerName(src) }))
    end
    if Deaths then
        Deaths.leaving(src)
    end
    --@ Last seen is when they left, not when they came
    People.save(src)
    People.forget(src)
    Media.forget(src)
end)

CreateThread(function()
    Wait(2000)
    for _, id in ipairs(GetPlayers()) do
        People.save(tonumber(id))
    end
end)
