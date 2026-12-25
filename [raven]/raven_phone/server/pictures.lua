PhonePictures = {}

--@ Pictures from outside. The server loads a link, the player's own phone makes it smaller and sends it back with a ticket that
--@ works once. What arrives is read again before it is kept, a player can send anything

local Pictures, Picture = PhonePictures, PhonePicture
local P <const>, F <const> = Config.Pictures, Config.Features
local HOLD_MS <const> = 60000
local TICKET_MS <const> = 30000
local HOLD_BYTES <const> = 64 * 1024 * 1024
--@ Files asked for at the same time, only a store lets them wait
local READS <const> = 32

--@ Loaded links that wait for the player: { [key] = { data, kind, ends } }
local held = {}
local heldBytes = 0
--@ { [key] = { person, bytes, small, ends } }
local tickets = {}
local loading = 0
--@ Players whose link or upload is on its way
local busy = {}
--@ Characters with an upload that is being saved, and files that are being read for players
local sending, reading = {}, 0
--@ Characters whose pictures are changing, and files that are being moved. One after the other for each of them
local saving, locked = {}, {}
--@ How often a phone was erased. A ticket from before is worth nothing
local erased = {}
--@ When a character loaded links and added pictures within the last hour. Taking a picture away does not give the try back
local recent = { link = {}, add = {}, move = {} }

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
    if sending[person.uid] then
        return nil, "picture_busy"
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
    tickets[name] = { person = person, bytes = bytes, small = small, ends = GetGameTimer() + TICKET_MS, erased = erased[person.uid] }
    return name
end

local function take(set, what)
    while set[what] do
        Wait(20)
    end
    set[what] = true
end

--@ Nothing else changes the pictures of the character meanwhile
local function alone(uid, run, ...)
    take(saving, uid)
    local out = table.pack(pcall(run, ...))
    saving[uid] = nil
    if not out[1] then
        error(out[2], 0)
    end
    return table.unpack(out, 2, out.n)
end

--@ A store that does not answer is not asked for the second one
local function removeFiles(name)
    return Config.StorageRemove(name .. ".webp") and Config.StorageRemove(name .. "_s.webp")
end

--@ The same files under another name. The old ones stay
---@return boolean copied, boolean|nil missing true: it is certain that there is nothing to copy
local function copy(from, to)
    local files = {}
    for _, ending in ipairs({ ".webp", "_s.webp" }) do
        local data, missing = Config.StorageRead(from .. ending)
        if not data and (not missing or ending == ".webp") then
            return false, missing
        end
        files[ending] = data
    end
    Config.DatabaseLeave({ to })
    for ending, data in pairs(files) do
        if not Config.StorageSave(to .. ending, data) then
            return false
        end
    end
    return true
end

local sweeping, again, planned = false, false, false
--@ Files just deleted go first, and the ones that failed go last and wait longer each time: { [name] = { at, wait } }
local first, later = {}, {}
--@ The name a file gets is the same in every try, or a store that takes nothing leaves a row behind each time
local newName = {}

--@ A picture in the trash gets a name nobody knows
---@return boolean done
local function hide(row, name)
    local hidden = newName[name] or PhoneSecret.short(key())
    newName[name] = hidden
    take(locked, hidden)
    local ok, done = pcall(function()
        local copied, missing = copy(name, hidden)
        if missing then
            --@ Without its file there is nothing to bring back
            return Config.DatabaseDropTrash({ row.id })
        end
        --@ When it came back meanwhile nothing changes, and the copy is what is left over
        return copied and Config.DatabaseHidePicture(row.id, name, hidden) ~= nil
    end)
    locked[hidden] = nil
    if ok and done == true then
        newName[name] = nil
    end
    --@ The new name was skipped while it was locked. After a failure the next try is later, not now
    again = again or ok and done == true
    return ok and done == true
end

--@ Looks at one file that may be left over. What the database says about it now decides, not why it was written down
---@return boolean done
local function settle(name)
    local use = Config.DatabaseFileUse(name)
    if type(use) == "table" then
        if not hide(use, name) then
            return false
        end
        use = Config.DatabaseFileUse(name)
    end
    if use == nil and not removeFiles(name) then
        return false
    end
    if type(use) ~= "table" then
        newName[name] = nil
    end
    --@ A picture deleted at this moment keeps its row, whoever deleted it looks again
    return type(use) ~= "table" and Config.DatabaseDropLeftover(name, use == true) ~= nil
end

local AT_ONCE <const>, GIVE_UP <const>, RETRY_MS <const>, WAIT_MOST_MS <const> = 4, 4, 300000, 3600000

---@param names string[]
---@param failed integer So many failed in this pass before
---@return integer failed
local function settleAll(names, failed)
    local place, running = 0, AT_ONCE
    for _ = 1, AT_ONCE do
        CreateThread(function()
            while place < #names and failed < GIVE_UP do
                place = place + 1
                local name = names[place]
                --@ Whoever works with it looks again afterwards
                if not locked[name] then
                    locked[name] = true
                    local ok, done = pcall(settle, name)
                    locked[name] = nil
                    if ok and done then
                        later[name] = nil
                    else
                        failed = failed + 1
                        local wait = later[name] and math.min(later[name].wait * 2, WAIT_MOST_MS) or RETRY_MS
                        later[name] = { at = GetGameTimer() + wait, wait = wait }
                    end
                end
            end
            running = running - 1
        end)
    end
    while running > 0 do
        Wait(20)
    end
    return failed
end

--@ A few files that always fail do not keep the others from their turn
---@return integer failed, boolean waits true: something is left for a later pass
local function pass()
    local now = {}
    for name in pairs(first) do
        now[#now + 1] = name
    end
    first = {}
    local failed = settleAll(now, 0)
    local due, after, waits = {}, "", false
    while failed < GIVE_UP do
        local rows = Config.DatabaseLeftovers(after, 50)
        if #rows == 0 then
            break
        end
        after = rows[#rows].name
        local names = {}
        for _, row in ipairs(rows) do
            local last = later[row.name]
            if not last then
                names[#names + 1] = row.name
            elseif last.at <= GetGameTimer() then
                due[#due + 1] = row.name
            else
                waits = true
            end
        end
        failed = settleAll(names, failed)
    end
    failed = settleAll(due, failed)
    return failed, waits or failed > 0
end

--@ Files nobody needs go, and those of deleted pictures get their new name. Nobody waits for that
---@param name string|nil The one that was just deleted
function Pictures.sweep(name)
    if name then
        first[name] = true
    end
    again = true
    if sweeping then
        return
    end
    sweeping = true
    CreateThread(function()
        local ok, failed, waits
        repeat
            again = false
            ok, failed, waits = pcall(pass)
        until not again or not ok or failed >= GIVE_UP
        sweeping = false
        if (not ok or waits) and not planned then
            planned = true
            SetTimeout(RETRY_MS, function()
                planned = false
                Pictures.sweep()
            end)
        end
    end)
end

---@return table|nil picture { id, name, width, height, created }, string|nil why
local function accept(ticket, body)
    if ticket.erased ~= erased[ticket.person.uid] then
        return nil, "picture_off"
    end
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
    local row = { name = name, bytes = #body, width = width, height = height, created = os.time() }
    locked[name] = true
    local ok, id = pcall(function()
        --@ Written down first, so files without a picture go when it stops in between
        Config.DatabaseLeave({ name })
        --@ The ending is always the same, the browser looks at the file
        if not Config.StorageSave(name .. ".webp", big) or not Config.StorageSave(name .. "_s.webp", small) then
            Console.error("pictures", "a picture could not be saved, is the folder %s there?", tostring(P.folder))
            return nil
        end
        return Config.DatabaseAddPicture(ticket.person.uid, row)
    end)
    locked[name] = nil
    Pictures.sweep()
    if not ok or not id then
        return nil, "failed"
    end
    row.id = id
    Config.FrameworkLog("New picture", name, ticket.person.identifier, { { name = "Size", value = ("%d x %d, %d KB"):format(width, height, #body // 1024) } }, { picture = name })
    RavenHooks.run("PictureAdded", ticket.person.source, name)
    return row
end

--@ Each way into the trash and out of it copies the files
local function mayMove(uid)
    if lately("move", uid) >= (P.moves or 200) then
        return false
    end
    count("move", uid)
    return true
end

--@ Deleted for good
---@param rows table[] { { id }, ... }
---@return boolean done
function Pictures.forget(rows)
    local ids = {}
    for i, row in ipairs(rows) do
        ids[i] = row.id
    end
    if not Config.DatabaseDropTrash(ids) then
        return false
    end
    Pictures.sweep()
    return true
end

--@ Into the trash. The files follow by themselves
---@return boolean done, string|nil why
function Pictures.trash(uid, name)
    if not Picture.isName(name) or not Config.DatabasePicture(uid, name) then
        return false
    end
    if not mayMove(uid) then
        return false, "picture_moves"
    end
    pcall(Config.DatabaseTrashPicture, uid, name, os.time())
    --@ Asked instead of trusting the answer: the staff may have removed it, or the answer got lost
    local sure, row = pcall(Config.DatabaseTrashOf, name)
    if not sure or not row then
        return false
    end
    local full = Config.DatabaseTrash(uid)
    for i = P.most + 1, #full do
        Pictures.forget({ full[i] })
    end
    Pictures.sweep(name)
    return true
end

--@ The names of the files are only of use once they stay the same
function Pictures.trashOf(uid)
    local rows
    for _ = 1, 20 do
        rows = Config.DatabaseTrash(uid)
        local moves = false
        for _, row in ipairs(rows) do
            moves = moves or row.hidden == row.name
        end
        if not moves or not sweeping then
            break
        end
        Wait(100)
    end
    return rows
end

local function trashed(uid, id)
    for _, row in ipairs(Config.DatabaseTrash(uid)) do
        if tonumber(row.id) == id then
            return row
        end
    end
end

---@return table|nil row, string|nil why
local function bring(uid, id, name)
    --@ Its file may have got a new name since
    local row = trashed(uid, id)
    if not row then
        return nil, "picture_gone"
    end
    if Config.DatabaseCountPictures(uid, 0) >= P.most then
        return nil, "picture_most"
    end
    if row.hidden ~= name then
        local copied, missing = copy(row.hidden, name)
        if missing then
            Pictures.forget({ row })
            return nil, "picture_gone"
        end
        if not copied then
            return nil, "failed"
        end
    end
    pcall(Config.DatabaseUntrashPicture, uid, row.id)
    if not Config.DatabasePicture(uid, name) then
        return nil, "failed"
    end
    return row
end

--@ Out of the trash, with the name it had, so chats and posts show it again
---@return table|nil row, string|nil why
function Pictures.untrash(person, id)
    local uid = person.uid
    local row = trashed(uid, id)
    if not row then
        return nil, "picture_gone"
    end
    if not mayMove(uid) then
        return nil, "picture_moves"
    end
    return alone(uid, function()
        take(locked, row.name)
        local ok, got, why = pcall(bring, uid, id, row.name)
        locked[row.name] = nil
        Pictures.sweep()
        if not ok then
            return nil, "failed"
        end
        return got, why
    end)
end

---@param uid integer|nil nil for the staff, who may remove everybody's
---@return boolean removed
function Pictures.remove(uid, name, by)
    if not Picture.isName(name) then
        return false
    end
    local owner
    --@ Looked for twice, the owner can put it into the trash or bring it back between two questions
    for _ = 1, 2 do
        local has = Config.DatabaseOwnsPicture(uid, name)
        if has and Config.DatabaseDropPicture(has, name) then
            owner = has
        end
        --@ What the staff removes does not come back out of the trash
        local row = not uid and Config.DatabaseTrashOf(name)
        if row and Config.DatabaseDropTrash({ row.id }) then
            owner = row.owner
        end
        if owner then
            break
        end
    end
    if not owner then
        return false
    end
    Pictures.sweep()
    if by then
        Config.FrameworkLog("Picture removed", name, by, nil, { picture = name, owner = owner })
    end
    return true
end

--@ Empties the phone in the database, with every picture and the trash. An upload that is still on its way is refused
---@return boolean done
function Pictures.wipe(person)
    local uid = person.uid
    return alone(uid, function()
        erased[uid] = (erased[uid] or 0) + 1
        for name, entry in pairs(held) do
            if entry.uid == uid then
                drop(name)
            end
        end
        local done = Config.DatabaseWipe(uid) and Config.DatabaseWipeAlbums(uid)
        Pictures.sweep()
        return done and true or false
    end)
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
            --@ Players have the address of the store, only somebody else asks here
            if Config.StorageOutside and P.public then
                return reply(res, 404)
            end
            if reading >= READS then
                return reply(res, 503)
            end
            reading = reading + 1
            local ok, data = pcall(Config.StorageRead, file)
            reading = reading - 1
            if not ok or not data then
                return reply(res, 404)
            end
            return reply(res, 200, data, TYPES[Picture.read(data) or "webp"], "public, max-age=86400")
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
    local uid = ticket.person.uid
    req.setDataHandler(function(body)
        --@ One after the other, or a slow store fills the memory with pictures that wait
        if sending[uid] then
            return reply(res, 400, json.encode({ why = "picture_busy" }))
        end
        sending[uid] = true
        CreateThread(function()
            local ok, row, why = pcall(alone, uid, accept, ticket, body)
            sending[uid] = nil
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
