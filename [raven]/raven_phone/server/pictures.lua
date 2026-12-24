PhonePictures = {}

--@ Pictures from outside. The server loads a link, the player's own phone makes it smaller and sends it back with a ticket that
--@ works once. What arrives is read again before it is kept, a player can send anything

local Pictures, Picture = PhonePictures, PhonePicture
local P <const>, F <const> = Config.Pictures, Config.Features
local HOLD_MS <const> = 60000
local TICKET_MS <const> = 30000
local HOLD_BYTES <const> = 64 * 1024 * 1024

--@ Loaded links that wait for the player: { [key] = { data, kind, ends } }
local held = {}
local heldBytes = 0
--@ { [key] = { person, bytes, small, ends } }
local tickets = {}
local loading = 0
--@ Players whose link or upload is on its way
local busy = {}
--@ Characters whose picture is being saved
local saving = {}
--@ When a character loaded links and added pictures within the last hour. Taking a picture away does not give the try back
local recent = { link = {}, add = {} }

local seed = { os.time(), os.clock(), GetGameTimer(), tostring({}), tostring(print) }
for i = 1, 8 do
    seed[#seed + 1] = math.random(0)
end
local make = PhoneSecret.maker(table.concat(seed, ":"))

local function key()
    return make(GetGameTimer() .. ":" .. math.random(0))
end

local function drop(name)
    local entry = held[name]
    if entry then
        held[name] = nil
        heldBytes = heldBytes - #entry.data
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
end

---@return integer
local function lately(what, uid)
    local list, from = recent[what][uid], GetGameTimer() - 3600000
    while list and list[1] and list[1] <= from do
        table.remove(list, 1)
    end
    return list and #list or 0
end

local function count(what, uid)
    local list = recent[what][uid] or {}
    recent[what][uid] = list
    list[#list + 1] = GetGameTimer()
end

--@ Whether the player may add one more. The database still knows the last hour after a restart
---@return string|nil why
local function full(person)
    local all, saved = Config.DatabaseCountPictures(person.uid, os.time() - 3600)
    if all >= P.most then
        return "picture_most"
    end
    return math.max(saved, lately("add", person.uid)) >= P.hourly and "picture_hourly" or nil
end

--@ Asks for no more than what is allowed. A site that sends everything anyway is refused by its size
local function load(url)
    local answer = promise.new()
    local open = true
    local most = P.linkSize * 1024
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
function Pictures.link(person, url)
    if not P.enable or not P.ways.link then
        return nil, "picture_off"
    end
    local allowed, why = Picture.allowed(url, P.hosts)
    if not allowed then
        return nil, why
    end
    tidy()
    if busy[person.source] or loading >= P.atOnce or heldBytes > HOLD_BYTES then
        return nil, "picture_busy"
    end
    if lately("link", person.uid) >= P.links then
        return nil, "picture_hourly"
    end
    count("link", person.uid)
    busy[person.source], loading = true, loading + 1
    local ok, data, reason = pcall(function()
        local stop = full(person)
        if stop then
            return nil, stop
        end
        return load(url)
    end)
    busy[person.source], loading = nil, loading - 1
    if not ok then
        Console.error("pictures", "a link could not be loaded: %s", tostring(data))
        return nil, "failed"
    end
    if not data then
        return nil, reason
    end
    local kind = Picture.read(data)
    if not kind then
        return nil, "link_type"
    end
    --@ One waiting link for each player, the older one goes
    for name, entry in pairs(held) do
        if entry.uid == person.uid then
            drop(name)
        end
    end
    local name = key()
    held[name] = { data = data, kind = kind, uid = person.uid, ends = GetGameTimer() + HOLD_MS }
    heldBytes = heldBytes + #data
    SetTimeout(HOLD_MS + 1000, tidy)
    return name
end

--@ A ticket for one picture and its small one, sent in one piece
---@param own boolean|nil Made with the phone: by its camera or out of a picture that is there already
---@return string|nil key, string|nil why
function Pictures.ticket(person, bytes, small, own)
    local may = own == true and (F.camera or F.edit) or own ~= true and (P.ways.link or P.ways.paste or P.ways.file)
    if not P.enable or not may then
        return nil, "picture_off"
    end
    if math.type(bytes) ~= "integer" or math.type(small) ~= "integer" or bytes < 32 or small < 32 or bytes > P.size * 1024 or small > P.smallSize * 1024 then
        return nil, "picture_big"
    end
    local why = full(person)
    if why then
        return nil, why
    end
    local allowed, reason = RavenHooks.allow("WillAddPicture", person.source, { bytes = bytes })
    if not allowed then
        return nil, reason or "picture_off"
    end
    tidy()
    --@ One ticket for each player, the older one ends
    for name, ticket in pairs(tickets) do
        if ticket.person == person then
            tickets[name] = nil
        end
    end
    local name = key()
    tickets[name] = { person = person, bytes = bytes, small = small, ends = GetGameTimer() + TICKET_MS }
    return name
end

---@return table|nil picture { id, name, width, height, created }, string|nil why
local function accept(ticket, body)
    if #body ~= ticket.bytes + ticket.small then
        return nil, "picture_bad"
    end
    local big, small = body:sub(1, ticket.bytes), body:sub(ticket.bytes + 1)
    local kind, width, height = Picture.keep(big, P.side, P.size * 1024)
    if not kind or not Picture.keep(small, P.smallSide, P.smallSize * 1024) then
        return nil, "picture_bad"
    end
    --@ Asked again, more than one upload can be on its way
    local why = full(ticket.person)
    if why then
        return nil, why
    end
    count("add", ticket.person.uid)
    local name = PhoneSecret.short(key())
    --@ The ending is always the same, the browser looks at the file
    if not Config.StorageSave(name .. ".webp", big) or not Config.StorageSave(name .. "_s.webp", small) then
        Config.StorageRemove(name .. ".webp")
        Console.error("pictures", "a picture could not be saved, is the folder %s there?", tostring(P.folder))
        return nil, "failed"
    end
    local row = { name = name, bytes = #body, width = width, height = height, created = os.time() }
    local ok, id = pcall(Config.DatabaseAddPicture, ticket.person.uid, row)
    if not ok or not id then
        Config.StorageRemove(name .. ".webp")
        Config.StorageRemove(name .. "_s.webp")
        return nil, "failed"
    end
    row.id = id
    Config.FrameworkLog("New picture", name, ticket.person.identifier, { { name = "Size", value = ("%d x %d, %d KB"):format(width, height, #body // 1024) } }, { picture = name })
    RavenHooks.run("PictureAdded", ticket.person.source, name)
    return row
end

function Pictures.dropFiles(name)
    Config.StorageRemove(name .. ".webp")
    Config.StorageRemove(name .. "_s.webp")
end

--@ The same files under another name. The old ones stay
---@return boolean copied
local function copy(from, to)
    for _, ending in ipairs({ ".webp", "_s.webp" }) do
        local data = Config.StorageRead(from .. ending)
        if not data or not Config.StorageSave(to .. ending, data) then
            Pictures.dropFiles(to)
            return false
        end
    end
    return true
end

--@ Deleted for good
---@param rows table[] { { id, hidden }, ... }
---@return boolean done
function Pictures.forget(rows)
    local ids = {}
    for i, row in ipairs(rows) do
        ids[i] = row.id
    end
    if not Config.DatabaseDropTrash(ids) then
        return false
    end
    for _, row in ipairs(rows) do
        Pictures.dropFiles(row.hidden)
    end
    return true
end

--@ Into the trash. The files get a new name first, then the rows change, then the old files go: whatever stops in between, a picture
--@ is in one of both places and never lost
---@return boolean done
function Pictures.trash(uid, name)
    if not Picture.isName(name) or not Config.DatabasePicture(uid, name) then
        return false
    end
    local full = Config.DatabaseTrash(uid)
    if #full >= P.most then
        Pictures.forget({ full[#full] })
    end
    local hidden = PhoneSecret.short(key())
    if not copy(name, hidden) then
        --@ Without its file there is nothing to bring back
        return Config.StorageRead(name .. ".webp") == nil and Pictures.remove(uid, name)
    end
    pcall(Config.DatabaseTrashPicture, uid, name, hidden, os.time())
    --@ Asked instead of trusting the answer: the staff may have removed it, or the answer got lost. When nobody knows both copies stay
    local sure, row = pcall(Config.DatabaseTrashOf, name)
    if not sure then
        return false
    end
    Pictures.dropFiles(row and name or hidden)
    return row ~= nil
end

--@ Out of the trash, with the name it had, so chats and posts show it again
---@return table|nil row, string|nil why
function Pictures.untrash(person, id)
    local row
    for _, one in ipairs(Config.DatabaseTrash(person.uid)) do
        if tonumber(one.id) == id then
            row = one
        end
    end
    if not row then
        return nil, "picture_gone"
    end
    if Config.DatabaseCountPictures(person.uid, 0) >= P.most then
        return nil, "picture_most"
    end
    if not copy(row.hidden, row.name) then
        return nil, "failed"
    end
    pcall(Config.DatabaseUntrashPicture, person.uid, row.id)
    local sure, there = pcall(Config.DatabasePicture, person.uid, row.name)
    if not sure then
        return nil, "failed"
    end
    Pictures.dropFiles(there and row.hidden or row.name)
    if not there then
        return nil, "failed"
    end
    return row
end

---@param uid integer|nil nil for the staff, who may remove everybody's
---@return boolean removed
function Pictures.remove(uid, name, by)
    if not Picture.isName(name) then
        return false
    end
    local owner = Config.DatabaseOwnsPicture(uid, name)
    if owner then
        if not Config.DatabaseDropPicture(owner, name) then
            return false
        end
        Pictures.dropFiles(name)
    else
        --@ What the staff removes does not come back out of the trash
        local row = not uid and Config.DatabaseTrashOf(name)
        if not row or not Pictures.forget({ row }) then
            return false
        end
        owner = row.owner
    end
    if by then
        Config.FrameworkLog("Picture removed", name, by, nil, { picture = name, owner = owner })
    end
    return true
end

function Pictures.wiped(rows)
    for _, row in ipairs(rows) do
        Pictures.dropFiles(row.name)
    end
end

local CORS <const> = {
    ["Access-Control-Allow-Origin"] = "*",
    ["Access-Control-Allow-Methods"] = "GET, POST",
    ["Access-Control-Allow-Headers"] = "Content-Type",
    ["X-Content-Type-Options"] = "nosniff",
}

local function reply(res, status, body, kind, cache)
    local headers = { ["Content-Type"] = kind or "application/json; charset=utf-8", ["Cache-Control"] = cache or "no-store" }
    for name, value in pairs(CORS) do
        headers[name] = value
    end
    res.writeHead(status, headers)
    res.send(body or "")
end

local TYPES <const> = { webp = "image/webp", jpg = "image/jpeg", png = "image/png", gif = "image/gif" }

local function handle(req, res)
    local path = tostring(req.path or ""):match("^[^?]*")
    if req.method == "OPTIONS" then
        return reply(res, 204)
    end
    if req.method == "GET" then
        local file = Picture.file(path)
        if file then
            local data = Config.StorageRead(file)
            if not data then
                return reply(res, 404)
            end
            return reply(res, 200, data, TYPES[Picture.read(data) or "webp"], "public, max-age=31536000, immutable")
        end
        local name = path:match("^/in/(%x+)$")
        local entry = name and held[name]
        if entry then
            drop(name)
            return reply(res, 200, entry.data, TYPES[entry.kind])
        end
        return reply(res, 404)
    end
    local name = req.method == "POST" and path:match("^/up/(%x+)$")
    local ticket = name and tickets[name]
    if not ticket then
        return reply(res, 404)
    end
    --@ Used up now, or two uploads could share it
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
    if size ~= ticket.bytes + ticket.small then
        return reply(res, size and 413 or 411)
    end
    req.setDataHandler(function(body)
        CreateThread(function()
            local uid = ticket.person.uid
            if saving[uid] then
                return reply(res, 400, json.encode({ why = "picture_busy" }))
            end
            saving[uid] = true
            local ok, row, why = pcall(accept, ticket, body)
            saving[uid] = nil
            if not ok then
                Console.error("pictures", "an upload failed: %s", tostring(row))
                row, why = nil, "failed"
            end
            reply(res, row and 200 or 400, json.encode(row or { why = why }))
        end)
    end)
end

if P.enable then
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

return Pictures
