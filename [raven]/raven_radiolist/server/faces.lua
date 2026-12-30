RadioFaces = {}

--@ The picture next to a name: a given one, the one of the phone or an own one from a link. The server loads the link, the player's own
--@ page makes it small and sends it back with a ticket that works once. What arrives is read again before it is kept

local Faces, Picture = RadioFaces, RadioPicture
local HOLD_MS <const> = 60000
local TICKET_MS <const> = 30000
local HOLD_BYTES <const> = 32 * 1024 * 1024
local HOUR_MS <const> = 3600000
--@ When a site neither answers nor hangs up, its place is free again
local GONE_MS <const> = 120000

local settings = RadioSettings.read(Config)
local F <const>, P <const> = settings.features, settings.pictures

--@ [playerId] = 0 for none, 1 to Config.Avatars, "phone" or the name of a file
local chosen = {}
--@ Loaded links that wait for the player: { [key] = { data, kind, playerId, ends } }, and { [key] = { playerId, bytes, ends } }
local held, heldBytes = {}, 0
local tickets = {}
--@ [playerId] = until when they may send the small copy of a link they fetched
local fetched = {}
local loading, busy = 0, {}
--@ When a person loaded links within the last hour, by license
local recent = {}

local seed = { os.time(), os.clock(), GetGameTimer(), tostring({}), tostring(print) }
for _ = 1, 8 do
    seed[#seed + 1] = math.random(0)
end
local make = RadioSecret.maker(table.concat(seed, ":"))

local function key()
    return make(GetGameTimer() .. ":" .. math.random(0))
end

--@ Called with the player id when a picture is another one now
local changed = function() end

---@param run fun(playerId: integer)
function Faces.onChange(run)
    changed = run
end

---@return string
function Faces.who(playerId)
    return GetPlayerIdentifierByType(playerId, "license") or ("id:%s"):format(playerId)
end

local function kvp(playerId)
    return "face:" .. Faces.who(playerId)
end

--@ What a value may be. Pictures that are turned off or no longer there count as none
local function fits(value)
    if math.type(value) == "integer" then
        return F.avatars and value >= 0 and value <= settings.avatars
    end
    return value == "phone" and F.phonePicture or Picture.isName(value) and F.ownPicture
end

---@return integer|string
function Faces.choice(playerId)
    if not F.avatars then
        return 0
    end
    if chosen[playerId] == nil then
        local saved = GetResourceKvpString(kvp(playerId))
        chosen[playerId] = not saved and 0 or Picture.isName(saved) and saved or math.tointeger(tonumber(saved)) or saved
    end
    return fits(chosen[playerId]) and chosen[playerId] or 0
end

--@ What the pages of the others need: the number, "phone/<name>" or the name of the file
---@return integer|string
function Faces.of(playerId)
    local choice = Faces.choice(playerId)
    if choice ~= "phone" then
        return choice
    end
    local name = Config.PhonePicture(playerId)
    return name and "phone/" .. name or 0
end

local function remove(value)
    if Picture.isName(value) then
        CreateThread(function()
            if not Config.StorageRemove(value .. ".webp") then
                Console.warning("pictures", "the picture %s could not be deleted", value)
            end
        end)
    end
end

---@param value integer|string
local function keep(playerId, value)
    local before = chosen[playerId]
    if before == nil then
        Faces.choice(playerId)
        before = chosen[playerId]
    end
    chosen[playerId] = value
    if value == 0 then
        DeleteResourceKvp(kvp(playerId))
    else
        SetResourceKvp(kvp(playerId), tostring(value))
    end
    if before ~= value then
        remove(before)
    end
    changed(playerId)
    RavenHooks.run("PictureSet", playerId, value)
end

local function here(playerId)
    return GetPlayerName(playerId) ~= nil
end

--@ A given picture, none, or the one of the phone
---@param byScript boolean|nil true: the hook is not asked
---@return string|nil why
function Faces.choose(playerId, value, byScript)
    if type(value) == "number" then
        value = math.tointeger(value)
    end
    if not F.avatars or value == nil or Picture.isName(value) or not fits(value) then
        return "picture_off"
    end
    if value == "phone" and not Config.PhonePicture(playerId) then
        return "picture_phone"
    end
    if not byScript then
        local allowed, reason = RavenHooks.allow("WillSetPicture", playerId, value)
        if not allowed then
            return type(reason) == "string" and reason or "picture_off"
        end
        if not here(playerId) then
            return "picture_off"
        end
    end
    keep(playerId, value)
end

local function drop(name)
    local entry = held[name]
    if entry then
        held[name], heldBytes = nil, heldBytes - #entry.data
    end
end

local function tidy()
    local now = GetGameTimer()
    for name, entry in pairs(held) do
        if now > entry.ends then
            drop(name)
        end
    end
    for name, ticket in pairs(tickets) do
        if now > ticket.ends then
            tickets[name] = nil
        end
    end
    for who, list in pairs(recent) do
        while list[1] and list[1] <= now - HOUR_MS do
            table.remove(list, 1)
        end
        if #list == 0 then
            recent[who] = nil
        end
    end
end

--@ Asks for no more than what is allowed. A site that sends everything anyway is refused by its size
---@return string|nil data, string|nil why
local function load(url)
    local answer, open, most = promise.new(), true, P.linkSize * 1024
    --@ Until the site is done its file may still be on its way into the memory, also after the player was told it took too long
    local counted = true
    loading = loading + 1
    local function free()
        if counted then
            counted, loading = false, loading - 1
        end
    end
    SetTimeout(GONE_MS, free)
    local function finish(value)
        if open then
            open = false
            answer:resolve(value)
        end
    end
    SetTimeout(P.timeout, function()
        finish({})
    end)
    PerformHttpRequest(url, function(status, body)
        free()
        finish({ status = status, body = body })
    end, "GET", "", { ["Accept"] = "image/webp,image/png,image/jpeg,image/gif", ["Range"] = ("bytes=0-%d"):format(most) }, { followLocation = false })
    local got = Citizen.Await(answer)
    if not got.status then
        return nil, "link_slow"
    end
    if got.status >= 300 and got.status < 400 then
        return nil, "link_moved"
    end
    if got.status ~= 200 and got.status ~= 206 or type(got.body) ~= "string" then
        return nil, "link_gone"
    end
    if #got.body > most then
        return nil, "link_big"
    end
    return got.body
end

---@return string|nil key, string|nil why
function Faces.link(playerId, url)
    if not F.ownPicture then
        return nil, "picture_off"
    end
    local allowed, why = Picture.allowed(url, P.hosts)
    if not allowed then
        return nil, why
    end
    tidy()
    if busy[playerId] or loading >= P.atOnce or heldBytes > HOLD_BYTES then
        return nil, "picture_busy"
    end
    local who = Faces.who(playerId)
    local list = recent[who] or {}
    if #list >= P.hourly then
        return nil, "picture_hourly"
    end
    list[#list + 1], recent[who] = GetGameTimer(), list
    busy[playerId] = true
    local ok, data, reason = pcall(load, url)
    busy[playerId] = nil
    if not ok then
        Console.error("pictures", "a link could not be loaded: %s", tostring(data))
        return nil, "picture_failed"
    end
    if not data then
        return nil, reason
    end
    local kind = Picture.read(data)
    if not kind or not here(playerId) then
        return nil, "link_type"
    end
    --@ One waiting link for each player, the older one goes
    for name, entry in pairs(held) do
        if entry.playerId == playerId then
            drop(name)
        end
    end
    local name = key()
    held[name] = { data = data, kind = kind, playerId = playerId, ends = GetGameTimer() + HOLD_MS }
    heldBytes = heldBytes + #data
    SetTimeout(HOLD_MS + 1000, tidy)
    return name
end

---@return string|nil key, string|nil why
function Faces.ticket(playerId, bytes)
    if not F.ownPicture then
        return nil, "picture_off"
    end
    if math.type(bytes) ~= "integer" or bytes < 32 or bytes > P.size * 1024 then
        return nil, "link_big"
    end
    local ends = fetched[playerId]
    fetched[playerId] = nil
    if not ends or GetGameTimer() > ends then
        return nil, "link_gone"
    end
    local allowed, reason = RavenHooks.allow("WillSetPicture", playerId, "own")
    if not allowed then
        return nil, type(reason) == "string" and reason or "picture_off"
    end
    if not here(playerId) then
        return nil, "picture_off"
    end
    tidy()
    for name, ticket in pairs(tickets) do
        if ticket.playerId == playerId then
            tickets[name] = nil
        end
    end
    local name = key()
    tickets[name] = { playerId = playerId, bytes = bytes, ends = GetGameTimer() + TICKET_MS }
    return name
end

---@return string|nil name, string|nil why
local function accept(ticket, body)
    if #body ~= ticket.bytes or not Picture.keep(body, P.side, P.size * 1024) then
        return nil, "link_type"
    end
    local name = RadioSecret.short(key())
    if not Config.StorageSave(name .. ".webp", body) then
        Console.error("pictures", "a picture could not be saved, is the folder %s there?", tostring(Config.Pictures.folder or "pictures"))
        return nil, "picture_failed"
    end
    --@ A store of its own may have waited
    if not here(ticket.playerId) then
        remove(name)
        return nil, "picture_off"
    end
    keep(ticket.playerId, name)
    return name
end

local CORS <const> = {
    ["Access-Control-Allow-Origin"] = "*",
    ["Access-Control-Allow-Methods"] = "GET, POST",
    ["Access-Control-Allow-Headers"] = "Content-Type",
    ["X-Content-Type-Options"] = "nosniff",
}
local TYPES <const> = { webp = "image/webp", jpg = "image/jpeg", png = "image/png", gif = "image/gif" }

local function reply(res, status, body, kind, cache)
    local headers = { ["Content-Type"] = kind or "application/json; charset=utf-8", ["Cache-Control"] = cache or "no-store" }
    for name, value in pairs(CORS) do
        headers[name] = value
    end
    res.writeHead(status, headers)
    res.send(body or "")
end

local function give(res, path)
    local file = Picture.file(path)
    if file then
        local ok, data = pcall(Config.StorageRead, file)
        if not ok or not data then
            return reply(res, 404)
        end
        return reply(res, 200, data, TYPES.webp, "public, max-age=86400")
    end
    local name = path:match("^/in/(%x+)$")
    local entry = name and held[name]
    if not entry then
        return reply(res, 404)
    end
    drop(name)
    fetched[entry.playerId] = GetGameTimer() + HOLD_MS
    reply(res, 200, entry.data, TYPES[entry.kind])
end

local function handle(req, res)
    local path = tostring(req.path or ""):match("^[^?]*")
    if req.method == "OPTIONS" then
        return reply(res, 204)
    elseif req.method == "GET" then
        return give(res, path)
    end
    local name = req.method == "POST" and path:match("^/up/(%x+)$")
    local ticket = name and tickets[name]
    if not ticket or GetGameTimer() > ticket.ends then
        return reply(res, 404)
    end
    tickets[name] = nil
    --@ The size has to be said before anything is read, or a body without an end would fill the memory
    local size
    for header, value in pairs(req.headers or {}) do
        header = header:lower()
        if header == "transfer-encoding" then
            return reply(res, 411)
        elseif header == "content-length" then
            size = tonumber(value)
        end
    end
    if size ~= ticket.bytes then
        return reply(res, size and 413 or 411)
    end
    req.setDataHandler(function(body)
        CreateThread(function()
            local ok, saved, why = pcall(accept, ticket, body)
            if not ok then
                Console.error("pictures", "an upload failed: %s", tostring(saved))
                saved, why = nil, "picture_failed"
            end
            reply(res, saved and 200 or 400, json.encode({ name = saved, why = why }))
        end)
    end)
end

--@ The character or the player is gone. What they chose stays saved
function Faces.forget(playerId)
    chosen[playerId], busy[playerId], fetched[playerId] = nil, nil, nil
    for name, entry in pairs(held) do
        if entry.playerId == playerId then
            drop(name)
        end
    end
    for name, ticket in pairs(tickets) do
        if ticket.playerId == playerId then
            tickets[name] = nil
        end
    end
end

if F.ownPicture then
    SetHttpHandler(function(req, res)
        CreateThread(function()
            local ok, err = pcall(handle, req, res)
            if not ok then
                Console.error("pictures", "a request failed: %s", tostring(err))
                pcall(reply, res, 500)
            end
        end)
    end)
end

return Faces
