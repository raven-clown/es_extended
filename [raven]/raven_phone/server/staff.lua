PhoneStaff = {}

--@ What a script for the staff may read: who somebody talks to, their calls and their chats. Who gets to see it is up to that script

local Staff = PhoneStaff
local People, Outbox, Chat, Plain = PhonePeople, PhoneOutbox, PhoneChat, PhonePlain

local NEVER <const> = 1 << 53
local MOST <const> = 100
local MOST_ROOMS <const> = 300

--@ The database gives large numbers and sums back with a fraction
local function whole(value)
    return math.tointeger(tonumber(value) or 0) or 0
end

---@return integer|nil uid
---@return string|nil why "off" with staffRead turned off, "not_ready" while the script starts, "no_phone" for somebody who never had one
local function uidOf(identifier)
    if not Config.Features.staffRead then
        return nil, "off"
    elseif not People.ready then
        return nil, "not_ready"
    end
    local uid = type(identifier) == "string" and identifier ~= "" and Config.DatabaseUid(identifier)
    if not uid then
        return nil, "no_phone"
    end
    Outbox.flush()
    return uid
end

---@return boolean on whether staffRead lets scripts of the staff read
function Staff.open()
    return Config.Features.staffRead and true or false
end

local function page(options)
    options = type(options) == "table" and options or {}
    local before, count = math.tointeger(tonumber(options.before)), math.tointeger(tonumber(options.count))
    return before and Chat.isId(before) and before or NEVER, math.max(1, math.min(MOST, count or 50))
end

local function cards(by, list)
    local out = {}
    for _, card in ipairs(Config.DatabaseStaffCards(by, list)) do
        out[card[by]] = { number = card.number, name = card.name, identifier = card.identifier, uid = card.uid }
    end
    return out
end

--@ Numbers of the list, each once
local function numbers(rows)
    local out, seen = {}, {}
    for _, row in ipairs(rows) do
        if row.number and row.number ~= "" and not seen[row.number] then
            seen[row.number] = true
            out[#out + 1] = row.number
        end
    end
    return out
end

---@return table|nil { number, calls, seconds, people = { { number, name, identifier, messages, calls, seconds, last }, ... } } the most talked to first
function Staff.talk(identifier)
    local uid, why = uidOf(identifier)
    if not uid then
        return nil, why
    end
    local out, by = { number = Config.DatabaseNumberOf(identifier), calls = 0, seconds = 0, people = {} }, {}
    local function person(number)
        if not by[number] then
            by[number] = { number = number, messages = 0, calls = 0, seconds = 0, last = 0 }
            out.people[#out.people + 1] = by[number]
        end
        return by[number]
    end
    local called = Config.DatabaseStaffTalked(uid)
    local known = cards("number", numbers(called))
    for _, row in ipairs(called) do
        out.calls, out.seconds = out.calls + whole(row.calls), out.seconds + whole(row.seconds)
        if row.number ~= "" then
            local one, card = person(row.number), known[row.number] or {}
            one.name, one.identifier = card.name, card.identifier
            one.calls, one.seconds, one.last = whole(row.calls), whole(row.seconds), Chat.secondsOf(whole(row.last))
        end
    end
    for _, room in ipairs(Config.DatabaseStaffRooms(uid, MOST_ROOMS, Chat.PAIR)) do
        if room.number and whole(room.messages) > 0 then
            local one = person(room.number)
            one.name, one.identifier, one.messages = room.shown, room.identifier, whole(room.messages)
            one.last = math.max(one.last, Chat.secondsOf(whole(room.last_id)))
        end
    end
    table.sort(out.people, function(a, b)
        local left, right = a.messages + a.calls, b.messages + b.calls
        if left ~= right then
            return left > right
        end
        return a.number < b.number
    end)
    return out
end

---@param options table|nil { before = id of the last call you have, count = 50 }
---@return table[]|nil calls { id, at, state = "out", "in" or "missed", number, name, identifier, seconds, hidden, removed }, the newest first
function Staff.calls(identifier, options)
    local uid, why = uidOf(identifier)
    if not uid then
        return nil, why
    end
    local rows, unknown = Config.DatabaseStaffCalls(uid, page(options)), {}
    for _, row in ipairs(rows) do
        row.id = whole(row.id)
        if row.number == "" then
            unknown[#unknown + 1] = row.id
        end
    end
    local owners, callers = {}, {}
    for _, row in ipairs(Config.DatabaseStaffCallers(unknown)) do
        if row.owner ~= uid then
            callers[whole(row.id)] = row.owner
            owners[#owners + 1] = row.owner
        end
    end
    local byNumber, byUid, out = cards("number", numbers(rows)), cards("uid", owners), {}
    for i, row in ipairs(rows) do
        local state, hidden = whole(row.state), row.number == ""
        local gone = state > Config.CallGone
        local card = hidden and byUid[callers[row.id]] or byNumber[row.number] or {}
        out[i] = {
            id = row.id, at = Chat.secondsOf(row.id), state = Plain.CALLS[gone and state - Config.CallGone or state] or "missed", seconds = whole(row.seconds),
            number = not hidden and row.number or card.number, name = card.name, identifier = card.identifier, hidden = hidden or nil, removed = gone or nil,
        }
    end
    return out
end

---@return table[]|nil chats { id, kind = "pair", "group" or "service", name, number, identifier, people, messages, last }, the last used first
function Staff.chats(identifier)
    local uid, why = uidOf(identifier)
    if not uid then
        return nil, why
    end
    local out = {}
    for i, room in ipairs(Config.DatabaseStaffRooms(uid, MOST_ROOMS)) do
        out[i] = {
            id = whole(room.chat), kind = Plain.ROOMS[room.kind], name = room.name or room.shown, number = room.number, identifier = room.identifier,
            people = whole(room.people), messages = whole(room.messages), last = room.last_id and whole(room.last_id) > 0 and Chat.secondsOf(whole(room.last_id)) or nil,
        }
    end
    return out
end

--@ One room of somebody, with what was cleared, hidden or taken back on the phones
---@param options table|nil { before = id of the oldest message you have, count = 50 }
---@return table|nil chat { id, kind, name, people = { [uid as text] = { name, number, identifier, left } }, rows = { { id, at, from, kind, ..., unsent, ref }, ... }, more, files }
---@   files is the address the pictures are under when it is not http://<server>/raven_phone/p
function Staff.read(identifier, chat, options)
    local uid, why = uidOf(identifier)
    if not uid then
        return nil, why
    end
    chat = math.tointeger(tonumber(chat))
    if not chat or not Chat.isId(chat) then
        return nil
    end
    local room, members = Config.DatabaseRoom(chat)
    local inside = {}
    for _, member in ipairs(room and members or {}) do
        inside[member.uid] = true
    end
    if not inside[uid] then
        return nil
    end
    local before, count = page(options)
    local list, uids, rows = Config.DatabaseStaffMessages(chat, before, count + 1), {}, {}
    local more = #list > count
    list[count + 1] = nil
    for i, m in ipairs(list) do
        local taken = m.was ~= nil
        local row = Plain.read(taken and m.was or m.kind, taken and m.said or m.body)
        row.id, row.at, row.from = whole(m.id), Chat.secondsOf(whole(m.id)), m.sender ~= 0 and m.sender or nil
        row.ref, row.unsent = m.ref and whole(m.ref) or nil, taken and whole(m.unsent) or nil
        rows[i] = row
        if row.from and not inside[row.from] then
            inside[row.from] = false
        end
    end
    for one in pairs(inside) do
        uids[#uids + 1] = one
    end
    local people = {}
    for one, card in pairs(cards("uid", uids)) do
        people[tostring(one)] = { name = card.name, number = card.number, identifier = card.identifier, left = not inside[one] or nil }
    end
    return { id = chat, kind = Plain.ROOMS[room.kind], name = room.name, people = people, rows = rows, more = more, files = Config.Pictures.public }
end

exports("canStaffRead", Staff.open)
exports("getTalk", Staff.talk)
exports("getCalls", Staff.calls)
exports("getChats", Staff.chats)
exports("readChat", Staff.read)

return Staff
