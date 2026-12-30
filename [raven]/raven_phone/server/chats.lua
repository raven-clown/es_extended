PhoneChats = {}

--@ Who writes with whom. Rooms people use stay in memory, everything a page asks for is checked against the members first

local Chats, Chat, People, Outbox = PhoneChats, PhoneChat, PhonePeople, PhoneOutbox
local Text, Number, Picture = PhoneText, PhoneNumber, PhonePicture
local M <const> = Config.Messages
local LIMITS <const> = { length = M.length, name = Config.Limits.contactName }
local IDLE_MS <const> = 600000
local HOUR <const>, DAY <const> = 3600000, 86400000
local MOST_ROOMS <const> = 200
local NEVER <const> = 1 << 53
local THEMES <const> = { [""] = true }
for _, theme in ipairs(M.themes) do
    THEMES[theme.name] = true
end

--@ { [id] = { id, kind, pair, name, picture, theme, pins = { id }, last, writer, members = { [uid] = member }, blocks = { [uid] = true }, used } }
local rooms = {}
local strangers = PhoneQuota.new(M.strangers, HOUR)
local groups = PhoneQuota.new(M.groups, DAY)
local invites = PhoneQuota.new(M.invites, HOUR)
local same = PhoneQuota.new(M.same.times, M.same.within * 1000)

local function push(uid, ...)
    local person = People.ofUid(uid)
    if person then
        TriggerClientEvent("raven_phone:push", person.source, ...)
        return true
    end
    return false
end

local function tell(room, except, ...)
    for uid in pairs(room.members) do
        if uid ~= except then
            push(uid, ...)
        end
    end
end

local function readMember(chat, row)
    return {
        chat = chat, uid = row.uid, number = row.number, name = row.name, picture = row.picture, nick = Config.Features.nicknames and row.nick or nil, role = tonumber(row.role) or 0, flags = tonumber(row.flags) or 0,
        --@ When a muted room is loud again, 0 is when they say so
        quiet = tonumber(row.quiet) or 0,
        unread = tonumber(row.unread) or 0, read = tonumber(row.read_id) or 0, clear = tonumber(row.clear_id) or 0, seen = tonumber(row.seen) or 0,
    }
end

--@ A room out of the memory, or out of the database when nobody used it lately
---@return table|nil room
local function load(id)
    --@ The database gives large numbers back with a fraction
    id = math.tointeger(id)
    while rooms[id] and rooms[id].loading do
        Wait(5)
    end
    if rooms[id] then
        rooms[id].used = GetGameTimer()
        return rooms[id]
    end
    rooms[id] = { loading = true }
    local ok, room = pcall(function()
        local head, list = Config.DatabaseRoom(id)
        if not head then
            return nil
        end
        local out = { id = id, kind = head.kind, pair = head.pair, name = head.name, picture = head.picture, theme = head.theme, pins = {}, last = tonumber(head.last_id) or 0, members = {}, blocks = {}, used = GetGameTimer() }
        for pin in (head.pins or ""):gmatch("%d+") do
            out.pins[#out.pins + 1] = math.tointeger(tonumber(pin))
        end
        for _, row in ipairs(list or {}) do
            out.members[row.uid] = readMember(id, row)
        end
        if out.kind == Chat.PAIR then
            local a, b = out.pair:match("^(%d+):(%d+)$")
            a, b = tonumber(a), tonumber(b)
            out.blocks[a], out.blocks[b] = Config.DatabaseBlocks(a, b)
        end
        return out
    end)
    rooms[id] = ok and room or nil
    if not ok then
        error(room, 0)
    end
    return room
end

--@ The room and the place of the player in it. nil for everybody else, whatever number they send
---@return table|nil room, table|nil member
local function enter(person, id)
    local room = Chat.isId(id) and load(id)
    local member = room and room.members[person.uid]
    if member then
        return room, member
    end
end

local function other(room, uid)
    for id, member in pairs(room.members) do
        if id ~= uid then
            return member
        end
    end
end

--@ Unread messages of all rooms that are not muted, for the number on the icon
local function badge(person, change)
    if person and person.unread then
        person.unread = math.max(0, person.unread + change)
    end
end

--@ Whether a room makes no sound for somebody. The time it was muted for may be over
local function muted(member)
    if member.flags & Chat.MUTED == 0 then
        return false
    end
    if member.quiet > 0 and os.time() >= member.quiet then
        member.flags, member.quiet = member.flags & ~Chat.MUTED, 0
        badge(People.ofUid(member.uid), member.unread)
        Outbox.member(member)
        return false
    end
    return true
end

--@ Who a message is from, for a phone that does not know the room yet
local function head(room, sender)
    local from = room.members[sender]
    return { room.kind, room.name or false, room.picture or false, from and from.number or false, from and from.name or false, from and from.picture or false, from and from.nick or false }
end

--@ quiet: something that happened in a group. It is not counted and makes no sound
---@param writer string|nil the name of who writes for a service, for Config.Requests.names
---@return integer id, boolean arrived
local function post(room, sender, kind, body, ref, quiet, writer)
    local row = { chat = room.id, id = Outbox.id(GetGameTimer()), sender = sender, kind = kind, body = body, ref = ref }
    room.last, room.writer, room.used = row.id, sender, GetGameTimer()
    Outbox.message(row)
    Outbox.room(room)
    local from, arrived = head(room, sender), false
    from[5] = from[5] or writer or false
    for uid, member in pairs(room.members) do
        local person = People.ofUid(uid)
        if uid == sender then
            member.read = row.id
            badge(person, not muted(member) and -member.unread or 0)
            member.unread = 0
            Outbox.member(member)
        elseif not quiet then
            local loud = not muted(member)
            member.unread = math.min(member.unread + 1, 60000)
            if loud then
                badge(person, 1)
            end
            Outbox.member(member)
        end
        if person and uid ~= sender then
            arrived = true
            TriggerClientEvent("raven_phone:push", person.source, "message", room.id, { row.id, sender, kind, body, ref or false }, from, person.unread or 0, member.flags)
        end
    end
    return row.id, arrived
end

local function event(room, uid, text)
    return post(room, uid, Chat.EVENT, text, nil, true)
end

--@ The room of two people. It is made with the first message
---@return table|nil room, string|nil why
local function between(person, number)
    number = Number.clean(number)
    if not number then
        return nil, "number_bad"
    end
    if number == person.number then
        return nil, "chat_self"
    end
    local card = Config.DatabaseCards("number", { number })[1]
    if not card then
        return nil, "number_none"
    end
    local pair = Chat.pair(person.uid, card.uid)
    local id = Config.DatabaseFindRoom(pair)
    if not id then
        local blocked, blocks = Config.DatabaseBlocks(card.uid, person.uid)
        if blocked or blocks then
            return nil, blocks and "chat_blocks" or "chat_blocked"
        end
        local now = GetGameTimer()
        if strangers.full(person.uid, now) then
            return nil, "chat_strangers"
        end
        strangers.add(person.uid, now)
        id = Config.DatabaseMakeRoom({ id = Outbox.id(now), kind = Chat.PAIR, pair = pair }, { { uid = person.uid, role = 0 }, { uid = card.uid, role = 0 } })
    end
    local room = id and load(id)
    if not room then
        return nil, "failed"
    end
    return room
end

---@return string|nil body, string|nil why
local function check(person, kind, body)
    if kind ~= Chat.PICTURE then
        body = Chat.read(kind, body, LIMITS)
        return body, not body and "chat_bad" or nil
    end
    local name, text = Chat.picture(body, LIMITS)
    if not name or not Picture.isName(name) then
        return nil, "chat_bad"
    end
    local size = Config.DatabasePictureSize(person.uid, name)
    if not size then
        return nil, "picture_gone"
    end
    return ("%s %d %d %s"):format(name, size.width, size.height, text)
end

--@ Each returns what the page gets, or false and why not
local ASK = {}
Chats.ASK = ASK

function ASK.rooms(person)
    Outbox.flush()
    local out = {}
    for _, r in ipairs(Config.DatabaseRooms(person.uid, MOST_ROOMS) or {}) do
        local last, clear = tonumber(r.last_id) or 0, tonumber(r.clear_id) or 0
        --@ A conversation that was deleted is there again with the next message
        if r.kind == Chat.GROUP or last > clear then
            local calm, mark = tonumber(r.quiet) or 0, r.flags
            if calm > 0 and calm <= os.time() then
                calm, mark = 0, mark & ~Chat.MUTED
            end
            out[#out + 1] = {
                r.chat, r.kind, r.name or r.shown or false, r.picture or r.face or false, last, r.sender or false, r.what or false, r.body or false,
                tonumber(r.unread) or 0, mark, r.role, r.other or false, r.number or false, Config.Features.nicknames and r.nick or false, calm,
            }
        end
    end
    return out
end

--@ before: the oldest message the page has, for more of them. Without it the members come along
function ASK.room(person, id, before)
    local room, me = enter(person, id)
    if not room then
        return false, "chat_gone"
    end
    Outbox.flush()
    before = Chat.isId(before) and before or nil
    local rows = Config.DatabaseMessages(id, person.uid, me.clear, before or NEVER, M.page) or {}
    local out, asked, known = { messages = {}, refs = {}, reactions = {}, people = {}, more = #rows >= M.page }, {}, {}
    local missing = {}
    for i, m in ipairs(rows) do
        known[m.id] = true
        out.messages[i] = { m.id, m.sender, m.kind, m.body, m.ref or false }
        if not room.members[m.sender] and m.sender ~= 0 and not missing[m.sender] then
            missing[m.sender] = true
            missing[#missing + 1] = m.sender
        end
    end
    for _, m in ipairs(rows) do
        if m.ref and not known[m.ref] then
            known[m.ref] = true
            asked[#asked + 1] = m.ref
        end
    end
    if #asked > 0 then
        for i, m in ipairs(Config.DatabaseMessagesOf(id, asked, me.clear) or {}) do
            out.refs[i] = { m.id, m.sender, m.kind, m.body, false }
        end
    end
    if #rows > 0 then
        for i, r in ipairs(Config.DatabaseReactions(id, rows[#rows].id, rows[1].id) or {}) do
            out.reactions[i] = { r.message, r.uid, r.kind }
        end
    end
    if room.kind == Chat.DESK and Config.Requests.names and #rows > 0 then
        out.names = {}
        for i, one in ipairs(Config.DatabaseRequestNames(id, rows[#rows].id, rows[1].id) or {}) do
            out.names[i] = { one.id, one.name }
        end
    end
    --@ People who left still have their name on what they wrote
    for i, card in ipairs(Config.DatabaseCards("uid", missing) or {}) do
        out.people[i] = { card.uid, card.number, card.name or false, card.picture or false }
    end
    if not before then
        out.room = Chats.show(room, person)
        out.pins = {}
        if #room.pins > 0 then
            for i, m in ipairs(Config.DatabaseMessagesOf(id, room.pins, me.clear) or {}) do
                out.pins[i] = { m.id, m.sender, m.kind, m.body, false }
            end
        end
    end
    return out
end

--@ What the page knows about a room
function Chats.show(room, person)
    local me = room.members[person.uid]
    muted(me)
    local members = {}
    for uid, m in pairs(room.members) do
        local online = People.ofUid(uid) ~= nil
        members[#members + 1] = { uid, m.number, m.name or false, m.picture or false, m.role, (Config.Features.read or m.uid == person.uid) and m.read or 0, online and room.last or Chat.idOf(m.seen), m.nick or false }
    end
    local partner = room.kind == Chat.PAIR and other(room, person.uid)
    return {
        id = room.id, kind = room.kind, name = room.name, picture = room.picture, theme = room.theme, flags = me.flags, quiet = me.quiet, unread = me.unread, members = members,
        blocks = partner and room.blocks[person.uid] or nil, last = room.last, desk = room.kind == Chat.DESK and Chats.deskState(room, person) or nil,
    }
end

--@ Set by server/requests.lua: the service behind a number, how a request of a player stands, and what is written to a service
function Chats.desk()
end

function Chats.deskState()
end

function Chats.toDesk()
    return false, "chat_service"
end

--@ Whom a number belongs to and the room with them, before anything is written
function ASK.find(person, number)
    number = Number.clean(number)
    local desk = number and Chats.desk(number)
    if desk then
        return { Config.DatabaseFindRoom(PhoneRequest.pair(desk.name, person.uid)) or false, 0, desk.number, desk.name, false, desk.index }
    end
    local card = number and Config.DatabaseCards("number", { number })[1]
    if not card then
        return false, number and "number_none" or "number_bad"
    end
    if card.uid == person.uid then
        return false, "chat_self"
    end
    return { Config.DatabaseFindRoom(Chat.pair(person.uid, card.uid)) or false, card.uid, card.number, card.name or false, card.picture or false }
end

--@ What a message of a player can be
local SENDS <const> = {
    [Chat.TEXT] = true, [Chat.PICTURE] = Config.Pictures.enable, [Chat.PLACE] = Config.Features.places, [Chat.CARD] = Config.Features.contacts,
}

--@ What a player wants to send, the way it is kept. count() is called when it goes out
---@return string|nil body, string|function why or count
local function ready(person, kind, body)
    if Outbox.full() then
        return nil, "chat_full"
    end
    if not SENDS[kind] then
        return nil, "chat_bad"
    end
    local clean, why = check(person, kind, body)
    if not clean then
        return nil, why
    end
    local now, mark = GetGameTimer(), ("%d:%s"):format(person.uid, clean)
    if same.full(mark, now) then
        return nil, "chat_same"
    end
    return clean, function()
        same.add(mark, now)
    end
end

--@ target is the number of a room, or a phone number as text for the first message
function ASK.send(person, target, kind, body, ref)
    local clean, count = ready(person, kind, body)
    if not clean then
        return false, count
    end
    local desk = type(target) == "string" and Chats.desk(Number.clean(target))
    if desk then
        return Chats.toDesk(person, desk.name, kind, clean, count)
    end
    local room, why
    if type(target) == "string" then
        room, why = between(person, target)
    else
        room, why = enter(person, target), "chat_gone"
    end
    if not room then
        return false, why
    end
    if room.kind == Chat.DESK then
        return Chats.toDesk(person, room.name, kind, clean, count)
    end
    if room.kind == Chat.SERVICE then
        return false, "chat_service"
    end
    if room.kind == Chat.PAIR then
        local partner = other(room, person.uid)
        if not partner or room.blocks[partner.uid] then
            return false, "chat_blocked"
        end
        if room.blocks[person.uid] then
            return false, "chat_blocks"
        end
    end
    local allowed, reason = RavenHooks.allow("WillSend", person.source, { chat = room.id, kind = kind, text = clean, group = room.kind == Chat.GROUP })
    if not allowed then
        return false, reason or "chat_bad"
    end
    --@ The hook may have waited, and the player may be out of the room by now
    if not room.members[person.uid] then
        return false, "chat_gone"
    end
    count()
    local id, arrived = post(room, person.uid, kind, clean, Chat.isId(ref) and ref or nil)
    RavenHooks.run("Sent", person.source, { chat = room.id, id = id, kind = kind, text = clean })
    return { room.id, id, clean, arrived }
end

function ASK.read(person, id)
    local room, me = enter(person, id)
    if not room then
        return false, "chat_gone"
    end
    if me.unread > 0 or me.read < room.last then
        if not muted(me) then
            badge(person, -me.unread)
        end
        me.unread, me.read = 0, room.last
        Outbox.member(me)
        if not Config.Features.read then
            return person.unread or 0
        end
        --@ In a group only who wrote last hears of it, or a full room would send hundreds of these
        if room.kind == Chat.PAIR then
            tell(room, person.uid, "read", id, person.uid, room.last)
        elseif room.writer and room.writer ~= person.uid then
            push(room.writer, "read", id, person.uid, room.last)
        end
    end
    return person.unread or 0
end

function ASK.typing(person, id)
    local room = enter(person, id)
    if room and room.kind ~= Chat.SERVICE and room.kind ~= Chat.DESK then
        local partner = room.kind == Chat.PAIR and other(room, person.uid)
        if not partner or not room.blocks[partner.uid] and not room.blocks[person.uid] then
            tell(room, person.uid, "typing", id, person.uid)
        end
    end
    return true
end

function ASK.react(person, id, message, kind)
    local room, me = enter(person, id)
    kind = math.type(kind) == "integer" and kind >= 1 and kind <= Chat.REACTIONS and kind or nil
    if not room or not Chat.isId(message) or message <= me.clear then
        return false, "chat_gone"
    end
    local partner = room.kind == Chat.PAIR and other(room, person.uid)
    if partner and room.blocks[partner.uid] then
        return false, "chat_blocked"
    end
    Outbox.flush()
    if Config.DatabaseReact(id, message, person.uid, kind) > 0 then
        tell(room, person.uid, "react", id, message, person.uid, kind or 0)
    end
    return true
end

function ASK.unsend(person, id, message)
    local room = enter(person, id)
    if not room or not Chat.isId(message) then
        return false, "chat_gone"
    end
    --@ Somebody may be on the way because of it
    if room.kind == Chat.DESK or os.time() - Chat.secondsOf(message) > M.unsend then
        return false, "chat_late"
    end
    if not Outbox.flush() then
        return false, "chat_late"
    end
    if Config.Features.staffKeep then
        Config.DatabaseKeepUnsent(id, message, person.uid, os.time())
    end
    if not Config.DatabaseUnsend(id, message, person.uid) then
        return false, "chat_late"
    end
    if Chats.unpin(room, message) then
        Config.DatabasePins(id, table.concat(room.pins, ","))
    end
    tell(room, person.uid, "unsent", id, message)
    return true
end

--@ Takes one message off the own phone
function ASK.hide(person, id, message)
    local room = enter(person, id)
    if not room or not Chat.isId(message) then
        return false, "chat_gone"
    end
    Outbox.flush()
    Config.DatabaseReact(id, message, person.uid, Chat.HIDDEN)
    return true
end

--@ Empties a room on the own phone
function ASK.clear(person, id)
    local room, me = enter(person, id)
    if not room then
        return false, "chat_gone"
    end
    if not muted(me) then
        badge(person, -me.unread)
    end
    me.clear, me.read, me.unread = room.last, room.last, 0
    Outbox.member(me)
    return person.unread or 0
end

local LONGEST = 0
for _, minutes in ipairs(M.mute) do
    LONGEST = math.max(LONGEST, minutes)
end

--@ minutes: how long a muted room stays quiet. Without it until they say so
function ASK.flags(person, id, flags, minutes)
    local room, me = enter(person, id)
    if not room or math.type(flags) ~= "integer" or flags < 0 or flags > 3 then
        return false, "chat_gone"
    end
    muted(me)
    if flags & Chat.MUTED == 0 then
        me.quiet = 0
    elseif minutes ~= nil then
        me.quiet = math.type(minutes) == "integer" and minutes > 0 and minutes <= LONGEST and os.time() + minutes * 60 or 0
    end
    local before, after = me.flags & Chat.MUTED, flags & Chat.MUTED
    if before ~= after then
        badge(person, after == 0 and me.unread or -me.unread)
    end
    me.flags = flags
    Outbox.member(me)
    return person.unread or 0
end

function ASK.search(person, id, text)
    local room, me = enter(person, id)
    text = Text.clean(text, 60)
    if not room or not text or utf8.len(text) < 2 then
        return {}
    end
    Outbox.flush()
    local out = {}
    for i, m in ipairs(Config.DatabaseFind(id, me.clear, text, M.page) or {}) do
        out[i] = { m.id, m.sender, m.kind, m.body, false }
    end
    return out
end

--@ The people behind numbers a player may bring into a group
local function guests(person, numbers, room)
    local cards, uids, out = Config.DatabaseCards("number", numbers) or {}, {}, {}
    for i, card in ipairs(cards) do
        uids[i] = card.uid
    end
    local against = Config.DatabaseWhoBlocked(person.uid, uids)
    for _, card in ipairs(cards) do
        if card.uid ~= person.uid and not (room and room.members[card.uid]) and not against[card.uid] then
            out[#out + 1] = card
        end
    end
    return out
end

--@ How many of them the player never had a chat with
local function unknown(person, list)
    local duos = {}
    for i, card in ipairs(list) do
        duos[i] = Chat.pair(person.uid, card.uid)
    end
    local known, count = Config.DatabaseKnownPairs(duos), 0
    for i = 1, #duos do
        count = count + (known[duos[i]] and 0 or 1)
    end
    return count
end

local function groupLook(person, name, picture, before)
    name = Text.clean(name, M.groupName)
    if not name or name == "" then
        return nil, "group_name"
    end
    picture = picture or nil
    if picture and picture ~= before and (not Picture.isName(picture) or not Config.DatabaseOwnsPicture(person.uid, picture)) then
        return nil, "picture_gone"
    end
    return name, picture
end

function ASK.group(person, name, picture, numbers)
    if groups.full(person.uid, GetGameTimer()) then
        return false, "group_most"
    end
    local clean, look = groupLook(person, name, picture)
    if not clean then
        return false, look
    end
    numbers = Chat.numbers(numbers, M.people - 1)
    local list = numbers and #numbers > 0 and guests(person, numbers) or {}
    if #list == 0 then
        return false, "group_empty"
    end
    local members = { { uid = person.uid, role = 1 } }
    for i, card in ipairs(list) do
        members[i + 1] = { uid = card.uid, role = 0 }
    end
    local new = unknown(person, list)
    --@ From here to the add nothing waits, so many at once can not pass a limit together
    local now = GetGameTimer()
    if groups.full(person.uid, now) then
        return false, "group_most"
    end
    if new > invites.left(person.uid, now) then
        return false, "group_invites"
    end
    groups.add(person.uid, now)
    invites.add(person.uid, now, new)
    local id = Config.DatabaseMakeRoom({ id = Outbox.id(now), kind = Chat.GROUP, name = clean, picture = look }, members)
    local room = id and load(id)
    if not room then
        return false, "failed"
    end
    event(room, person.uid, "made")
    return id
end

--@ A group where the player decides
local function lead(person, id)
    local room, me = enter(person, id)
    if not room or room.kind ~= Chat.GROUP then
        return nil, "chat_gone"
    end
    if me.role ~= 1 then
        return nil, "group_admin"
    end
    return room
end

function ASK.look(person, id, name, picture)
    local room, why = lead(person, id)
    if not room then
        return false, why
    end
    local clean, look = groupLook(person, name, picture, room.picture)
    if not clean then
        return false, look
    end
    Config.DatabaseRoomLook(id, clean, look)
    local renamed = clean ~= room.name
    room.name, room.picture = clean, look
    event(room, person.uid, renamed and "name " .. clean or "picture")
    tell(room, nil, "room", id)
    return true
end

--@ A room the player may change: both of two people, and the admins of a group. alone: something of the player alone
local function shape(person, id, alone)
    local room, me = enter(person, id)
    if not room then
        return nil, "chat_gone"
    end
    if room.kind == Chat.SERVICE or room.kind == Chat.DESK then
        return nil, "chat_service"
    end
    if room.kind == Chat.GROUP then
        if me.role ~= 1 and not alone then
            return nil, "group_admin"
        end
        return room
    end
    local partner = other(room, person.uid)
    if not partner or room.blocks[partner.uid] then
        return nil, "chat_blocked"
    end
    if room.blocks[person.uid] then
        return nil, "chat_blocks"
    end
    return room
end

function Chats.unpin(room, message)
    for i, pin in ipairs(room.pins) do
        if pin == message then
            table.remove(room.pins, i)
            return true
        end
    end
    return false
end

--@ Pins a message for everybody in the room, or takes it off
function ASK.pin(person, id, message, on)
    local room, why = shape(person, id, true)
    if not room then
        return false, why
    end
    if not Chat.isId(message) then
        return false, "chat_gone"
    end
    if on == true then
        Outbox.flush()
        local row = (Config.DatabaseMessagesOf(id, { message }, room.members[person.uid].clear) or {})[1]
        if not row or row.kind == Chat.GONE or row.kind == Chat.EVENT then
            return false, "chat_gone"
        end
        --@ Somebody else may have pinned it while the database was asked
        Chats.unpin(room, message)
        if #room.pins >= M.pins then
            --@ Pins of messages that were cleaned away make room
            local there = {}
            for i, m in ipairs(Config.DatabaseMessagesOf(id, room.pins, 0) or {}) do
                there[i] = m.id
            end
            table.sort(there)
            room.pins = there
        end
        if #room.pins >= M.pins then
            return false, "pins_full"
        end
        room.pins[#room.pins + 1] = message
    elseif not Chats.unpin(room, message) then
        return true
    end
    Config.DatabasePins(id, table.concat(room.pins, ","))
    if on == true then
        event(room, person.uid, "pin")
    end
    tell(room, nil, "room", id)
    return true
end

--@ What somebody is called in one room, for everybody in it
function ASK.nick(person, id, uid, nick)
    local room, why = shape(person, id, uid == person.uid)
    local member = room and room.members[uid]
    if not member then
        return false, why or "chat_gone"
    end
    nick = Text.clean(nick or "", M.nick)
    if not nick then
        return false, "chat_bad"
    end
    if nick == (member.nick or "") then
        return true
    end
    member.nick = nick ~= "" and nick or nil
    Config.DatabaseNick(id, uid, nick)
    event(room, person.uid, ("nick %s\t%s"):format(member.name or member.number, nick))
    tell(room, nil, "room", id)
    return true
end

function ASK.theme(person, id, theme)
    local room, why = shape(person, id)
    if not room then
        return false, why
    end
    theme = theme or ""
    if not THEMES[theme] then
        return false, "chat_bad"
    end
    if theme == (room.theme or "") then
        return true
    end
    room.theme = theme ~= "" and theme or nil
    Config.DatabaseTheme(id, theme)
    event(room, person.uid, "theme " .. theme)
    tell(room, nil, "room", id)
    return true
end

function ASK.add(person, id, numbers)
    local room, why = lead(person, id)
    while room and room.adding do
        Wait(5)
        room, why = lead(person, id)
    end
    if not room then
        return false, why
    end
    room.adding = true
    local ok, value, reason = pcall(function()
        local count = 0
        for _ in pairs(room.members) do
            count = count + 1
        end
        numbers = Chat.numbers(numbers, M.people)
        local list = numbers and #numbers > 0 and guests(person, numbers, room) or {}
        if #list == 0 then
            return false, "group_empty"
        end
        if count + #list > M.people then
            return false, "group_full"
        end
        local new, now = unknown(person, list), GetGameTimer()
        if new > invites.left(person.uid, now) then
            return false, "group_invites"
        end
        invites.add(person.uid, now, new)
        local uids = {}
        for i, card in ipairs(list) do
            uids[i] = card.uid
        end
        Config.DatabaseAddMembers(id, uids, room.last)
        for _, card in ipairs(list) do
            room.members[card.uid] = readMember(id, { uid = card.uid, number = card.number, name = card.name, picture = card.picture, read_id = room.last, clear_id = room.last })
        end
        for _, card in ipairs(list) do
            event(room, person.uid, "add " .. (card.name or card.number))
        end
        tell(room, nil, "room", id)
        return true
    end)
    room.adding = nil
    if not ok then
        error(value, 0)
    end
    return value, reason
end

local function takeOut(room, member)
    room.members[member.uid] = nil
    local person = People.ofUid(member.uid)
    if not muted(member) then
        badge(person, -member.unread)
    end
    Outbox.forget(member)
    Config.DatabaseDropMember(room.id, member.uid)
    push(member.uid, "gone", room.id, person and person.unread or 0)
end

function ASK.kick(person, id, uid)
    local room, why = lead(person, id)
    local member = room and room.members[uid]
    if not member or uid == person.uid then
        return false, why or "chat_gone"
    end
    takeOut(room, member)
    event(room, person.uid, "kick " .. (member.name or member.number))
    tell(room, nil, "room", id)
    return true
end

function ASK.admin(person, id, uid, on)
    local room, why = lead(person, id)
    local member = room and room.members[uid]
    if not member or uid == person.uid then
        return false, why or "chat_gone"
    end
    member.role = on == true and 1 or 0
    Config.DatabaseRole(id, uid, member.role)
    tell(room, nil, "room", id)
    return true
end

function ASK.leave(person, id)
    local room, me = enter(person, id)
    if not room or room.kind ~= Chat.GROUP then
        return false, "chat_gone"
    end
    event(room, person.uid, "leave " .. (me.name or me.number))
    takeOut(room, me)
    local heir, admins
    for uid, member in pairs(room.members) do
        admins = admins or member.role == 1
        heir = (not heir or uid < heir.uid) and member or heir
    end
    if not heir then
        --@ The outbox tries again by itself while the database is away
        Outbox.flush()
        while Outbox.waits(room) do
            Wait(500)
        end
        rooms[id] = nil
        Config.DatabaseDropRoom(id)
        Config.DatabaseDropPlans(id)
        Config.DatabaseDropBills(id)
        return person.unread or 0
    end
    if not admins then
        heir.role = 1
        Config.DatabaseRole(id, heir.uid, 1)
    end
    tell(room, nil, "room", id)
    return person.unread or 0
end

function ASK.block(person, number, on)
    number = Number.clean(number)
    local card = number and Config.DatabaseCards("number", { number })[1]
    if not card or card.uid == person.uid then
        return false, "number_none"
    end
    Config.DatabaseBlock(person.uid, card.uid, on == true)
    person.hidden = nil
    if on == true then
        Config.DatabaseUnfollow(person.uid, card.uid)
        PhoneCircle.forget(person.uid)
        PhoneCircle.forget(card.uid)
    end
    local pair = Chat.pair(person.uid, card.uid)
    for _, room in pairs(rooms) do
        if room.pair == pair then
            room.blocks[person.uid] = on == true or nil
        end
    end
    return true
end

function ASK.blocked(person)
    local out = {}
    for i, card in ipairs(Config.DatabaseBlocked(person.uid) or {}) do
        out[i] = { card.uid, card.number, card.name or false, card.picture or false }
    end
    return out
end

function ASK.report(person, id, message)
    local room, me = enter(person, id)
    if not room or not Chat.isId(message) then
        return false, "chat_gone"
    end
    Outbox.flush()
    local row = (Config.DatabaseMessagesOf(id, { message }, me.clear) or {})[1]
    if not row or row.sender == person.uid then
        return false, "chat_gone"
    end
    local from = room.members[row.sender] or (Config.DatabaseCards("uid", { row.sender }) or {})[1] or {}
    Config.FrameworkLog("Message reported", row.body, person.identifier, {
        { name = "Written by", value = ("%s, %s"):format(from.name or "?", from.number or "?") },
        { name = "Room", value = room.name or tostring(id) },
    }, { chat = id, message = message, sender = row.sender, number = from.number })
    RavenHooks.run("Reported", person.source, { chat = id, message = message, text = row.body, number = from.number })
    return true
end

--@ For the calendar and for money, which belong to rooms
Chats.enter, Chats.shape, Chats.between, Chats.post, Chats.event, Chats.push = enter, shape, between, post, event, push
Chats.ready = ready

--@ The room of a character and a service, made with the first request
---@return table|nil room
function Chats.deskRoom(uid, name)
    local pair = PhoneRequest.pair(name, uid)
    local id = Config.DatabaseFindRoom(pair) or Config.DatabaseMakeRoom({ id = Outbox.id(GetGameTimer()), kind = Chat.DESK, pair = pair, name = name }, { { uid = uid, role = 0 } })
    return id and load(id) or nil
end

--@ A room by its number, for a script that knows it may
Chats.load = load

---@return table<integer, table> members by uid, empty when the room is gone
function Chats.members(id)
    local room = load(id)
    return room and room.members or {}
end

--@ A message of a script. Its room has the name of who writes, nobody can answer there
---@param uid integer
---@param from string
---@return boolean sent
function Chats.write(uid, from, kind, body)
    if Outbox.full() then
        return false
    end
    local pair = ("~%s:%d"):format(from, uid)
    local id = Config.DatabaseFindRoom(pair) or Config.DatabaseMakeRoom({ id = Outbox.id(GetGameTimer()), kind = Chat.SERVICE, pair = pair, name = from }, { { uid = uid, role = 0 } })
    local room = id and load(id)
    if not room then
        return false
    end
    post(room, 0, kind, body)
    return true
end

--@ Somebody has a new number, name or picture
function Chats.changed(person)
    for _, room in pairs(rooms) do
        local member = room.members and room.members[person.uid]
        if member then
            member.number, member.name, member.picture = person.number, person.name or member.name, person.picture
        end
    end
end

function Chats.left(person)
    local now = os.time()
    for _, room in pairs(rooms) do
        local member = room.members and room.members[person.uid]
        if member then
            member.seen = now
        end
    end
    Config.DatabaseSeen(person.uid, now)
end

function Chats.wiped(person)
    for _, room in pairs(rooms) do
        local member = room.members and room.members[person.uid]
        if member then
            member.clear, member.read, member.unread = room.last, room.last, 0
        end
        if room.blocks then
            room.blocks[person.uid] = nil
        end
    end
    person.unread, person.missed = 0, 0
end

--@ Rooms nobody used for a while leave the memory
function Chats.tidy()
    local now = GetGameTimer()
    for id, room in pairs(rooms) do
        if not room.loading and now - room.used > IDLE_MS then
            local waits = Outbox.waits(room)
            for _, member in pairs(room.members) do
                waits = waits or Outbox.waits(member)
            end
            if not waits then
                rooms[id] = nil
            end
        end
    end
    strangers.tidy(now)
    groups.tidy(now)
    invites.tidy(now)
    same.tidy(now)
end

--@ What config.features.lua turns off is a request nobody knows
local PARTS <const> = {
    groups = { "group", "add", "admin" }, reactions = { "react" }, nicknames = { "nick" }, themes = { "theme" }, pins = { "pin" }, typing = { "typing" }, report = { "report" },
}
for name, list in pairs(PARTS) do
    if not Config.Features[name] then
        for i = 1, #list do
            ASK[list[i]] = nil
        end
    end
end

return Chats
