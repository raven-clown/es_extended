PhoneRequests = {}

--@ Requests of players to a service. Everybody on duty there sees the same one, one of them takes it and has the way to it from then on.
--@ The messages are in the room of the caller, see server/chats.lua. The case of a job script is linked through Config.Cases

local Requests, Request, Chats, Chat, People, Use, Outbox, Notices = PhoneRequests, PhoneRequest, PhoneChats, PhoneChat, PhonePeople, PhoneUse, PhoneOutbox, PhoneWorkNotices
local R <const> = Config.Requests
local M <const> = Config.Messages
local on <const> = Config.Features.requests == true
local HOUR <const>, CALLED_MS <const>, FRESH <const> = 3600000, 30000, 300
local LIST <const> = 100
local STAFF_MS <const>, CARD_MS <const> = 5000, 1000
local NEVER <const> = 1 << 53
--@ What a push to the people on duty is about, the page has the same numbers
local ROW <const>, NEW <const>, MESSAGE <const>, TAKEN <const>, CLOSED <const> = 1, 2, 3, 4, 5
local SILENT <const> = PhoneWork.ALL
--@ Why a job script did not give somebody its case, see config/functions/config.cases.server.lua
local REFUSED <const> = { busy = "desk_busy", asked = "desk_asked" }

local services <const> = Request.services(Config.Services, function(text)
    Console.warning("config", "config.calls.lua: %s", text)
end)
local byName <const>, byNumber <const> = {}, {}
for i, service in ipairs(services) do
    service.index = i
    byName[service.name], byNumber[service.number] = service, service
end

--@ r = { id, chat, uid, service, state, taker, takerName, crew = { [uid] = name }, hidden, x, y, z, at, number, name, picture, last, unread, case }
--@ { [id] = r }, { [pair] = r } and { [service][number of a case] = { [r] = true } }
local open, mine, cases = {}, {}, {}
--@ { [id] = r } the database did not take the last change of, also closed ones
local unsaved = {}
--@ { [id] = r } closed a moment ago, r.till is the GetGameTimer until when whoever had it can call the caller back
local over = {}
local pace = PhoneQuota.new(R.pace.times, R.pace.within * 1000)
local hours = PhoneQuota.new(R.hour, HOUR)
--@ Characters who are making a request right now
local making = {}

local known, knownAt = {}, nil
--@ A service whose job the server does not have is nowhere on the phone
local function exists(service)
    local now = GetGameTimer()
    if not knownAt or now - knownAt > 60000 then
        known, knownAt = {}, now
    end
    if known[service.name] == nil then
        --@ A config from before has neither this function nor FrameworkWorks
        known[service.name] = not Config.FrameworkHasJobs or Config.FrameworkHasJobs(service.jobs)
    end
    return known[service.name]
end

local function works(playerId, jobs, duty)
    if Config.FrameworkWorks then
        return Config.FrameworkWorks(playerId, jobs, duty)
    end
    for _, id in ipairs(Config.FrameworkWorkers(jobs, duty)) do
        if id == playerId then
            return true
        end
    end
    return false
end

--@ The places in Config.Services a phone shows
---@return integer[]
function Requests.services()
    local out = {}
    for i, service in ipairs(services) do
        if exists(service) then
            out[#out + 1] = i
        end
    end
    return out
end

--@ { [place in the config] = { at, ids } } of the first two who are on duty, one of them may be who asks
local staff = {}

--@ The places in Config.Services where somebody is on duty right now, without how many or who
---@return integer[]|false
function Requests.staffed(person)
    if Config.ServiceStatus == false then
        return false
    end
    local out, now = {}, GetGameTimer()
    for _, i in ipairs(Requests.services()) do
        local one = staff[i]
        if not one or now - one.at > STAFF_MS then
            local ids = Config.FrameworkWorkers(services[i].jobs, services[i].duty)
            one = { at = now, ids = { ids[1], ids[2] } }
            staff[i] = one
        end
        if one.ids[1] and (one.ids[1] ~= person.source or one.ids[2]) then
            out[#out + 1] = i
        end
    end
    return out
end

---@return table|nil service that can be called
function Requests.callable(number)
    local service = byNumber[number]
    return service and service.call and exists(service) and service or nil
end

local function writable(service)
    return on and service ~= nil and service.write and exists(service)
end

local function serves(person, service)
    return works(person.source, service.jobs, service.duty)
end

function Notices.may(person)
    for _, service in ipairs(services) do
        if works(person.source, service.jobs, false) then
            return true
        end
    end
    return false
end

local function nameOf(person)
    return person.name or Config.FrameworkName(person.source) or person.number
end

--@ Goes there, alone or with the ones of the case
local function holds(r, uid)
    return uid ~= nil and (r.taker == uid or r.crew[uid] ~= nil)
end

local function spot(playerId)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return nil
    end
    return GetEntityCoords(ped), GetPlayerRoutingBucket(playerId)
end

--@ What other scripts get of a request
function Requests.public(r)
    local caller, taker = People.ofUid(r.uid), r.taker and People.ofUid(r.taker)
    return {
        id = r.id, service = r.service.name, state = r.state == Request.WAITING and "waiting" or r.state == Request.TAKEN and "taken" or "closed", playerId = caller and caller.source or nil,
        name = not r.hidden and r.name or nil, number = not r.hidden and r.number or nil, coords = r.x and vector3(r.x, r.y, r.z) or nil, taker = taker and taker.source or nil, at = r.at,
    }
end

--@ How a request stands for the own page. A place without the way there for whoever did not take it
local function row(r, person)
    local holder = holds(r, person.uid)
    local x, y = r.x, r.y
    if x and not holder then
        x, y = Request.round(x, y, R.blur)
    end
    local last = r.last
    return {
        r.id, r.service.index, r.state, r.taker or 0, r.takerName or false, not r.hidden and (r.name or r.number) or false, not r.hidden and r.number or false, not r.hidden and r.picture or false, x or false, y or false,
        last and last.id or r.id, last and last.kind or false, last and Request.preview(last.kind, last.body, holder, R.blur) or false, last and last.from or 0, r.taker == person.uid and r.unread or 0, holder,
        r.uid == person.uid, r.ends or false,
    }
end

--@ Everybody on duty there with a phone
local function hearers(service)
    local out = {}
    for _, playerId in ipairs(Config.FrameworkWorkers(service.jobs, service.duty)) do
        local person = People.known(playerId)
        if person and Use.carries(playerId) then
            out[#out + 1] = person
        end
    end
    for _, person in ipairs(out) do
        --@ Whoever heard of one has to hear when it is not for them any more
        person.desks = person.desks or "?"
        Notices.of(person)
    end
    return out
end

---@param make fun(person: table): any ... what is sent to one of them
local function tell(r, make)
    for _, person in ipairs(hearers(r.service)) do
        --@ Reading what they chose may have waited
        if People.known(person.source) == person then
            TriggerClientEvent("raven_phone:push", person.source, "desk", make(person))
        end
    end
end

--@ The whole row. key is what somebody can turn off in the work notifications, nil makes no sound
local function show(r, code, key, except)
    tell(r, function(person)
        return code, row(r, person), key and person ~= except and person.uid ~= r.uid and Notices.bits(person, key) or SILENT
    end)
end

--@ The whole state is written every time, one write after the other
local function save(r)
    r.unsaved = true
    if r.saving then
        return
    end
    r.saving = true
    CreateThread(function()
        while r.unsaved do
            r.unsaved, unsaved[r.id] = nil, nil
            local ok, err = pcall(Config.DatabaseSaveRequest, r)
            if not ok then
                Console.error("requests", "request %d could not be saved: %s", r.id, tostring(err))
                unsaved[r.id] = r
                break
            end
        end
        r.saving = nil
    end)
end

---@return integer|nil message
local function event(r, what, name)
    local room = Chats.load(r.chat)
    return room and Chats.post(room, 0, Chat.EVENT, Request.event(what, R.names and name or nil), nil, not Request.LOUD[what]) or nil
end

local function keep(r)
    open[r.id], mine[Request.pair(r.service.name, r.uid)] = r, r
end

--@ The case of the job script

local function unlink(r)
    local list = cases[r.service.name]
    if r.case and list and list[r.case] then
        list[r.case][r] = nil
        if next(list[r.case]) == nil then
            list[r.case] = nil
        end
    end
    r.case, r.ends = nil, nil
end

---@return table[] requests of one case, or all of a service without a number
local function linked(service, case)
    local out = {}
    for _, r in pairs(open) do
        if r.service.name == service and r.case and (case == nil or r.case == case) then
            out[#out + 1] = r
        end
    end
    return out
end

--@ Somebody goes there from now on
local function settle(r, person)
    r.crew[person.uid] = nil
    r.state, r.taker, r.takerName, r.unread = Request.TAKEN, person.uid, nameOf(person), 0
    save(r)
    event(r, "taken", r.takerName)
    tell(r, function(other)
        --@ The others of the case stay on it
        if holds(r, other.uid) then
            return ROW, row(r, other), SILENT
        end
        return TAKEN, r.id, r.taker, r.takerName
    end)
    local public = Requests.public(r)
    TriggerEvent("raven_phone:requestTaken", public, person.source)
    RavenHooks.run("RequestTaken", person.source, public)
end

local turn = 0

--@ A case somebody goes to, maybe not as the first one
local function joined(r, playerId)
    local person = People.known(playerId) and People.get(playerId)
    if not person or open[r.id] ~= r or r.taker == person.uid then
        return
    end
    if r.state == Request.WAITING then
        return settle(r, person)
    end
    turn = turn + 1
    r.crew[person.uid] = r.crew[person.uid] or turn
    TriggerClientEvent("raven_phone:push", playerId, "desk", ROW, row(r, person), SILENT)
end

---@return boolean linked
local function link(r)
    local way = Config.Cases[r.service.name]
    while r.linking do
        Wait(20)
    end
    if r.case or not way or open[r.id] ~= r then
        return r.case ~= nil
    end
    r.linking = true
    local caller = People.ofUid(r.uid)
    --@ Only a place the caller gave, never the one they stand at. A job script makes no case without one
    local ok, case, crew, ends, seen = pcall(way.open, {
        ref = r.id, playerId = caller and caller.source or nil, name = not r.hidden and r.name or nil, phone = not r.hidden and r.number or nil, coords = r.x and vector3(r.x, r.y, r.z) or nil,
        bucket = caller and GetPlayerRoutingBucket(caller.source) or 0,
    })
    r.linking = nil
    if not ok then
        Console.error("requests", "the case for request %d could not be opened: %s", r.id, tostring(case))
        return false
    end
    case = math.tointeger(tonumber(case))
    if not case or open[r.id] ~= r then
        return false
    end
    r.case, r.ends, r.seen = case, type(ends) == "table" and #ends > 0 and ends or nil, type(seen) == "table" and seen or nil
    local list = cases[r.service.name] or {}
    cases[r.service.name] = list
    list[case] = list[case] or {}
    list[case][r] = true
    --@ It was reported before and somebody goes there already
    for _, playerId in ipairs(type(crew) == "table" and crew or {}) do
        joined(r, playerId)
    end
    return true
end

--@ A case for a request that had none, also when somebody goes there already
local function attach(r)
    local taker = r.taker and People.ofUid(r.taker)
    if link(r) and taker and r.taker == taker.uid then
        Config.Cases[r.service.name].take(r.case, taker.source)
    end
end

--@ Nobody goes there any more
local function back(r)
    local before = r.taker
    r.state, r.taker, r.takerName, r.unread, r.crew = Request.WAITING, nil, nil, 0, {}
    save(r)
    event(r, "back")
    show(r, NEW, "new", People.ofUid(before))
    TriggerEvent("raven_phone:requestBack", Requests.public(r))
end

--@ One of them does not go there any more. The next one of the case has it then
local function drop(r, uid)
    if open[r.id] ~= r or not holds(r, uid) then
        return
    end
    if r.crew[uid] then
        r.crew[uid] = nil
    else
        local heir
        for other, place in pairs(r.crew) do
            if People.ofUid(other) and (not heir or place < r.crew[heir]) then
                heir = other
            end
        end
        if not heir then
            return back(r)
        end
        return settle(r, People.ofUid(heir))
    end
    local person = People.ofUid(uid)
    if person and serves(person, r.service) then
        TriggerClientEvent("raven_phone:push", person.source, "desk", ROW, row(r, person), SILENT)
    end
end

--@ The request whose caller somebody can call: an open one they go to, or one they had until a moment ago
---@return table|nil r, string|nil why
function Requests.held(person, id)
    local B <const> = R.back
    if not on or not B.enable then
        return nil, "desk_refused"
    end
    local r = math.type(id) == "integer" and (open[id] or over[id]) or nil
    if not r or not serves(person, r.service) or r.till and (GetGameTimer() >= r.till or not holds(r, person.uid)) then
        return nil, "desk_gone"
    elseif not holds(r, person.uid) then
        return nil, "desk_not_yours"
    elseif r.uid == person.uid then
        return nil, "desk_own"
    elseif r.hidden and not B.hidden then
        return nil, "desk_hides"
    end
    return r
end

--@ How long somebody can still call the caller of a closed request
---@return integer|nil seconds
local function later(r, person)
    return r.till and Requests.held(person, r.id) == r and (r.till - GetGameTimer()) // 1000 or nil
end

---@param person table|nil who did it on the phone
---@param gone boolean|nil the caller wants to hear nothing more
local function finish(r, person, gone)
    if open[r.id] ~= r then
        return
    end
    unlink(r)
    open[r.id], mine[Request.pair(r.service.name, r.uid)] = nil, nil
    r.state, r.closed = Request.CLOSED, os.time()
    if R.back.enable and R.back.after > 0 and r.taker and not gone then
        over[r.id], r.till = r, GetGameTimer() + math.floor(R.back.after * 60000)
    end
    save(r)
    event(r, "closed")
    tell(r, function(other)
        return CLOSED, r.id, later(r, other)
    end)
    local public = Requests.public(r)
    TriggerEvent("raven_phone:requestClosed", public, person and person.source or nil)
    RavenHooks.run("RequestClosed", person and person.source or 0, public)
end

--@ Takes back one that was only just written down: whoever makes it was gone before their first message
local function withdraw(r)
    if open[r.id] ~= r then
        return
    end
    open[r.id], mine[Request.pair(r.service.name, r.uid)] = nil, nil
    r.state, r.closed = Request.CLOSED, os.time()
    save(r)
    tell(r, function()
        return CLOSED, r.id
    end)
end

--@ The request of a player, a new one when none is open. text is nil for a call
---@return table|nil r, string|nil why, boolean|nil fresh
local function obtain(person, service, hidden, kind, text)
    while making[person.uid] do
        Wait(10)
    end
    local pair = Request.pair(service.name, person.uid)
    if mine[pair] then
        return mine[pair]
    end
    local now, own, there = GetGameTimer(), 0, 0
    for _, r in pairs(open) do
        own = own + (r.uid == person.uid and 1 or 0)
        there = there + (r.service == service and 1 or 0)
    end
    if own >= R.open then
        return nil, "desk_many"
    elseif hours.full(person.uid, now) then
        return nil, "desk_often"
    elseif there >= R.most then
        return nil, "desk_full"
    end
    making[person.uid] = true
    local ok, r, why = pcall(function()
        local allowed, no = RavenHooks.allow("WillRequest", person.source, { service = service.name, kind = kind, text = text, call = text == nil })
        if not allowed then
            return nil, no or "chat_bad"
        end
        local room = Chats.deskRoom(person.uid, service.name)
        if not room or People.known(person.source) ~= person then
            return nil, "failed"
        end
        local at = R.locate and spot(person.source)
        local r = {
            id = Outbox.id(GetGameTimer()), chat = room.id, uid = person.uid, service = service, state = Request.WAITING, crew = {}, hidden = hidden == true or nil, at = os.time(), number = person.number,
            name = nameOf(person), picture = person.picture, unread = 0,
        }
        if at then
            r.x, r.y, r.z = at.x + 0.0, at.y + 0.0, at.z + 0.0
        end
        if not Config.DatabaseAddRequest({ id = r.id, chat = r.chat, uid = r.uid, service = service.name, hidden = r.hidden, x = r.x, y = r.y, z = r.z }) then
            return nil, "failed"
        end
        hours.add(person.uid, now)
        keep(r)
        return r
    end)
    making[person.uid] = nil
    if not ok then
        error(r, 0)
    end
    return r, why, r ~= nil
end

--@ Everything after the first message or call of a request
---@param rung table|nil { [player id] = true } whose phone rings because of it
local function announce(r, person, rung)
    local list, anybody = hearers(r.service), false
    for _, other in ipairs(list) do
        anybody = anybody or other ~= person
    end
    if not anybody then
        event(r, "nobody")
    end
    local public = Requests.public(r)
    TriggerEvent("raven_phone:requestOpened", public)
    RavenHooks.run("Requested", person.source, public)
    local asked = false
    CreateThread(function()
        link(r)
        asked = true
    end)
    CreateThread(function()
        --@ Whoever sees the card of the case hears of it there. A job script that hangs keeps nobody waiting
        local till = GetGameTimer() + CARD_MS
        while not asked and GetGameTimer() < till do
            Wait(10)
        end
        if open[r.id] ~= r then
            return
        end
        local cards, key = {}, r.seen and r.seen.key
        for _, playerId in ipairs(r.seen and type(r.seen.players) == "table" and r.seen.players or {}) do
            cards[playerId] = true
        end
        for _, other in ipairs(list) do
            if People.known(other.source) == other and serves(other, r.service) then
                local bits = other.uid ~= r.uid and r.state == Request.WAITING and Notices.bits(other, "new") or SILENT
                --@ The phone that rings says it already
                if rung and rung[other.source] and Notices.bits(other, "call") & PhoneWork.OFF == 0 or cards[other.source] and Notices.bits(other, key) & (PhoneWork.OFF | PhoneWork.HIDDEN) == 0 then
                    bits = SILENT
                end
                TriggerClientEvent("raven_phone:push", other.source, "desk", NEW, row(r, other), bits)
            end
        end
    end)
end

--@ A new message for the people on duty. writer is who wrote it for the service, nil for the caller
local function spread(r, id, kind, body, writer)
    r.last = { id = id, kind = kind, body = body, from = writer and writer.uid or 0 }
    if not writer and r.taker then
        r.unread = math.min(r.unread + 1, 999)
    end
    tell(r, function(person)
        local text, less = Request.preview(kind, body, holds(r, person.uid), R.blur)
        local key = holds(r, person.uid) and "mine" or "others"
        --@ Nobody has it yet, so it is still news for all of them
        if r.state == Request.WAITING then
            key = "new"
        end
        return MESSAGE, r.id, id, kind, text, writer and writer.uid or 0, person ~= writer and person.uid ~= r.uid and Notices.bits(person, key) or SILENT, less, writer and nameOf(writer) or false,
            r.taker == person.uid and r.unread or 0
    end)
end

--@ A message of a player to a service, for server/chats.lua. body was checked there, count() counts it as sent
function Chats.toDesk(person, name, kind, body, count)
    local service = byName[name]
    if not writable(service) or kind == Chat.CARD then
        return false, kind == Chat.CARD and "chat_bad" or "chat_service"
    end
    local now = GetGameTimer()
    if pace.full(person.uid, now) then
        return false, "desk_slow"
    end
    local at
    if kind == Chat.PLACE then
        --@ Where the server sees them, whatever the phone says
        at = spot(person.source)
        if not at then
            return false, "failed"
        end
        body = ("%.1f %.1f"):format(at.x, at.y)
    end
    pace.add(person.uid, now)
    local allowed, no = RavenHooks.allow("WillSend", person.source, { kind = kind, text = body, group = false, service = service.name })
    if not allowed then
        return false, no or "chat_bad"
    end
    local r, why, fresh = obtain(person, service, false, kind, body)
    if not r then
        return false, why
    end
    local room = Chats.load(r.chat)
    if not room or open[r.id] ~= r or People.known(person.source) ~= person then
        if fresh then
            withdraw(r)
        end
        return false, "failed"
    end
    count()
    local id = Chats.post(room, person.uid, kind, body)
    local seen, first = at ~= nil, at ~= nil and r.x == nil
    if at then
        r.x, r.y, r.z = at.x + 0.0, at.y + 0.0, at.z + 0.0
    end
    if r.hidden then
        r.hidden, seen = nil, true
    end
    if seen then
        save(r)
    end
    if fresh then
        r.last = { id = id, kind = kind, body = body, from = 0 }
        announce(r, person)
    else
        if seen then
            show(r, ROW)
        end
        spread(r, id, kind, body)
        if first then
            CreateThread(function()
                attach(r)
            end)
        end
    end
    RavenHooks.run("Sent", person.source, { chat = r.chat, id = id, kind = kind, text = body })
    return { r.chat, id, body, false }
end

--@ Somebody calls a service. It is the same request when they wrote before, or write later
---@param targets table[] whose phones ring
---@return integer|nil id
function Requests.called(person, service, hidden, targets)
    if not writable(service) or not R.calls then
        return nil
    end
    local r, _, fresh = obtain(person, service, hidden)
    if not r or open[r.id] ~= r then
        return nil
    end
    --@ It has their name already, one word about the call here would tell whose it is
    if hidden and not r.hidden then
        return r.id
    end
    local now = GetGameTimer()
    if not r.calledAt or now - r.calledAt > CALLED_MS then
        r.calledAt = now
        local id = event(r, "called")
        if id then
            r.last = { id = id, kind = Chat.EVENT, body = Request.event("called"), from = 0 }
        end
        if not fresh then
            show(r, ROW)
        end
    end
    if fresh then
        local rung = {}
        for _, target in ipairs(targets) do
            rung[target.source] = true
        end
        announce(r, person, rung)
    end
    return r.id
end

function Chats.desk(number)
    local service = byNumber[number]
    return writable(service) and service or nil
end

--@ For the chat of the caller: the number of the service, how it stands, and who goes there when names are shown
function Chats.deskState(room, person)
    local service = byName[room.name]
    local r = service and mine[Request.pair(service.name, person.uid)]
    return { service and service.index or false, r and r.state or false, r and R.names and r.takerName or false, writable(service) }
end

--@ For the people on duty. Each returns what the page gets, or false and why not

local ASK = {}
Requests.ASK = ASK

---@return table|nil r
local function look(person, id)
    local r = math.type(id) == "integer" and open[id] or nil
    return r and serves(person, r.service) and r or nil
end

local function rows(person)
    local list, out, there = {}, {}, {}
    for _, r in pairs(open) do
        if there[r.service] == nil then
            there[r.service] = serves(person, r.service)
        end
        if there[r.service] then
            list[#list + 1] = r
        end
    end
    table.sort(list, function(a, b)
        local first, second = holds(a, person.uid), holds(b, person.uid)
        if first ~= second then
            return first
        end
        return a.id > b.id
    end)
    for i = 1, math.min(#list, LIST) do
        out[i] = row(list[i], person)
    end
    return out
end

local function places(person)
    local out = {}
    for i, service in ipairs(services) do
        if writable(service) and serves(person, service) then
            out[#out + 1] = i
        end
    end
    return out
end

--@ The closed ones they can still call about, the newest first
local function done(person)
    local out = {}
    for _, r in pairs(over) do
        local seconds = later(r, person)
        if seconds then
            out[#out + 1] = { row(r, person), seconds }
        end
    end
    table.sort(out, function(a, b)
        return a[1][1] > b[1][1]
    end)
    return out
end

function ASK.list(person)
    local list = places(person)
    person.desks = table.concat(list, " ")
    return { list, rows(person), done(person) }
end

--@ The request behind a case of a job script, the newest when several people called about it
---@return integer|nil id
function Requests.ofCase(person, service, case)
    local id
    for _, r in ipairs(on and type(service) == "string" and math.type(case) == "integer" and linked(service, case) or {}) do
        if holds(r, person.uid) and (not id or r.id > id) then
            id = r.id
        end
    end
    return id
end

---@return table|nil list nil for somebody who is not on duty anywhere
function Requests.shown(person)
    local list = on and ASK.list(person)
    return list and #list[1] > 0 and list or nil
end

--@ before: the oldest message the page has
function ASK.open(person, id, before)
    local r = look(person, id)
    if not r then
        return false, "desk_gone"
    end
    Outbox.flush()
    before = Chat.isId(before) and before or NEVER
    local found = Config.DatabaseRequestTalk(r.chat, r.id, before, M.page)
    --@ It may be over, or taken by now
    if open[r.id] ~= r or not serves(person, r.service) then
        return false, "desk_gone"
    end
    local holder, out = holds(r, person.uid), {}
    for i, m in ipairs(found) do
        out[i] = {
            math.tointeger(m.id), m.kind == Chat.EVENT and -1 or m.sender ~= 0 and 0 or m.writer or -1, m.kind, Request.body(m.kind, m.body, holder, R.blur), m.name or false, m.picture or false,
        }
    end
    if r.taker == person.uid then
        r.unread = 0
    end
    return { row(r, person), out, #found >= M.page }
end

function ASK.read(person, id)
    local r = look(person, id)
    if r and r.taker == person.uid then
        r.unread = 0
    end
    return true
end

--@ One after the other, who comes second hears that somebody has it
function ASK.take(person, id)
    local r = look(person, id)
    if not r then
        return false, "desk_gone"
    elseif r.uid == person.uid then
        return false, "desk_own"
    elseif r.busy or r.state ~= Request.WAITING then
        return false, "desk_taken"
    end
    r.busy = true
    local ok, done, why = pcall(function()
        local allowed, no = RavenHooks.allow("WillTakeRequest", person.source, Requests.public(r))
        if not allowed then
            return false, no or "desk_refused"
        end
        local way = Config.Cases[r.service.name]
        for _ = 1, way and 2 or 0 do
            if not link(r) then
                break
            end
            --@ Somebody took the case over there while it was looked up
            if r.state ~= Request.WAITING then
                return holds(r, person.uid), "desk_taken"
            end
            local took, refused = way.take(r.case, person.source)
            if took then
                break
            elseif refused ~= "gone" then
                return false, r.state ~= Request.WAITING and "desk_taken" or REFUSED[refused] or "desk_refused"
            end
            unlink(r)
        end
        return true
    end)
    r.busy = nil
    if not ok then
        error(done, 0)
    elseif not done then
        return false, why
    end
    if look(person, id) ~= r or People.known(person.source) ~= person then
        if r.case then
            Config.Cases[r.service.name].leave(r.case, person.source)
        end
        return false, "desk_gone"
    end
    if r.state == Request.WAITING then
        settle(r, person)
    end
    if not holds(r, person.uid) then
        return false, "desk_taken"
    end
    return row(r, person)
end

function ASK.give(person, id)
    local r = look(person, id)
    if not r or not holds(r, person.uid) then
        return false, r and "desk_not_yours" or "desk_gone"
    end
    if r.case then
        Config.Cases[r.service.name].leave(r.case, person.source)
    end
    drop(r, person.uid)
    return true
end

--@ how is the place in ends of the case, for a job script that wants to know how it ended
function ASK.close(person, id, how)
    local r = look(person, id)
    if not r or r.taker ~= person.uid then
        return false, r and "desk_not_yours" or "desk_gone"
    end
    local way = Config.Cases[r.service.name]
    if r.case and #linked(r.service.name, r.case) == 1 then
        local ending = r.ends and r.ends[math.type(how) == "integer" and how or 0]
        if r.ends and not ending then
            return false, "desk_refused"
        end
        local done, why = way.close(r.case, person.source, ending)
        if not done and why ~= "gone" then
            return false, "desk_refused"
        end
    end
    finish(r, person)
    return true
end

function ASK.say(person, id, kind, body)
    local clean, count = Chats.ready(person, kind, body)
    if not clean then
        return false, count
    end
    local r = look(person, id)
    if not r or not holds(r, person.uid) then
        return false, r and "desk_not_yours" or "desk_gone"
    end
    local allowed, why = RavenHooks.allow("WillSend", person.source, { chat = r.chat, kind = kind, text = clean, group = false, service = r.service.name })
    if not allowed then
        return false, why or "chat_bad"
    end
    local room = Chats.load(r.chat)
    if not room or look(person, id) ~= r or not holds(r, person.uid) then
        return false, "desk_gone"
    end
    count()
    local message = Chats.post(room, 0, kind, clean, nil, false, R.names and nameOf(person) or nil)
    spread(r, message, kind, clean, person)
    --@ It is sent already, without this only the name of the writer is missing later
    local saved, err = pcall(Config.DatabaseRequestWriter, r.chat, message, person.uid)
    if not saved then
        Console.error("requests", "who wrote message %d could not be saved: %s", message, tostring(err))
    end
    RavenHooks.run("Sent", person.source, { chat = r.chat, id = message, kind = kind, text = clean })
    return { message, clean }
end

if not on then
    Requests.ASK, ASK = {}, {}
end
for what, run in pairs(Notices.ASK) do
    Requests.ASK[what] = run
end

--@ The job of a player, or whether they are on duty, may be another one
function Requests.duty(playerId)
    local person = on and People.known(playerId)
    if not person then
        return
    end
    local list = places(person)
    local now = table.concat(list, " ")
    for _, r in pairs(open) do
        if holds(r, person.uid) and not serves(person, r.service) then
            CreateThread(function()
                drop(r, person.uid)
            end)
        end
    end
    if (person.desks or "") == now then
        return
    end
    person.desks = now
    TriggerClientEvent("raven_phone:push", playerId, "desks", list, rows(person), done(person))
    if #list > 0 then
        --@ Read before the first request comes, not while everybody waits for it
        CreateThread(function()
            Notices.of(person)
        end)
    end
end

--@ Out of the game. Their own requests wait on, somebody may still be on the way
function Requests.gone(person)
    for _, r in pairs(open) do
        if holds(r, person.uid) then
            CreateThread(function()
                drop(r, person.uid)
            end)
        end
    end
end

--@ A new number, name or picture
function Requests.changed(person)
    for _, list in ipairs({ open, over }) do
        for _, r in pairs(list) do
            if r.uid == person.uid then
                r.number, r.name, r.picture = person.number, nameOf(person), person.picture
            end
        end
    end
end

--@ An empty phone waits for nobody
function Requests.wiped(person)
    local list = {}
    for _, r in pairs(open) do
        if r.uid == person.uid then
            list[#list + 1] = r
        end
    end
    for _, r in ipairs(list) do
        finish(r, nil, true)
    end
    for id, r in pairs(over) do
        if r.uid == person.uid then
            over[id] = nil
        end
    end
end

function Requests.tidy()
    local now = GetGameTimer()
    pace.tidy(now)
    hours.tidy(now)
    for id, r in pairs(over) do
        if now >= r.till then
            over[id] = nil
        end
    end
    local list = {}
    for _, r in pairs(open) do
        list[#list + 1] = r
    end
    local again = {}
    for _, r in pairs(unsaved) do
        again[#again + 1] = r
    end
    for _, r in ipairs(again) do
        save(r)
    end
    for _, r in ipairs(list) do
        local uid = r.taker
        local person = uid and People.ofUid(uid)
        --@ A job script looks after its cases itself
        if uid and (not person or not serves(person, r.service) or not r.case and Use.barred(person.source)) then
            if r.case and person then
                Config.Cases[r.service.name].leave(r.case, person.source)
            end
            drop(r, uid)
        end
    end
end

--@ Deletes what is older than the config allows, a few at a time
function Requests.clean()
    if not on or R.keep <= 0 then
        return
    end
    local before = Chat.idOf(os.time() - R.keep * 86400)
    local list = {}
    for id, r in pairs(open) do
        if id < before then
            list[#list + 1] = r
        end
    end
    for _, r in ipairs(list) do
        finish(r)
    end
    Outbox.flush()
    for _, what in ipairs({ "messages", "writers", "requests" }) do
        while (tonumber(Config.DatabaseCleanRequests(what, before, 1000)) or 0) >= 1000 do
            Wait(250)
        end
    end
end

--@ Cases for requests that are open while a job script starts. One that waits for long has no case any more, it gets one when somebody takes it
local function relink(name)
    local way, now = Config.Cases[name], os.time()
    for _, r in pairs(way and open or {}) do
        if r.service.name == name and not r.case and (r.state == Request.TAKEN or now - r.at < FRESH) then
            CreateThread(function()
                attach(r)
            end)
        end
    end
end

local WATCH <const> = {
    taken = function(service, case, playerId)
        for _, r in ipairs(linked(service, case)) do
            joined(r, playerId)
        end
    end,
    left = function(service, case, playerId)
        local person = People.known(playerId)
        for _, r in ipairs(person and person.uid and linked(service, case) or {}) do
            drop(r, person.uid)
        end
    end,
    closed = function(service, case)
        for _, r in ipairs(linked(service, case)) do
            finish(r)
        end
    end,
    expired = function(service, case)
        for _, r in ipairs(linked(service, case)) do
            unlink(r)
        end
    end,
    stopped = function(service)
        for _, r in ipairs(linked(service)) do
            unlink(r)
        end
    end,
    ready = function(service)
        for _, r in ipairs(linked(service)) do
            unlink(r)
        end
        relink(service)
    end,
}

--@ The requests that were open before
function Requests.start()
    if not on then
        return
    end
    for _, one in ipairs(Config.DatabaseRequests()) do
        local service = byName[one.service]
        if service then
            local r = {
                id = math.tointeger(one.id), chat = math.tointeger(one.chat), uid = one.uid, service = service, state = one.state, taker = one.taker > 0 and one.taker or nil, takerName = one.taker > 0 and one.takerName or nil,
                crew = {}, hidden = one.hidden == 1 or one.hidden == true or nil, x = one.x, y = one.y, z = one.z, at = Chat.secondsOf(math.tointeger(one.id)), number = one.number, name = one.name, picture = one.picture, unread = 0,
            }
            if one.message then
                r.last = { id = math.tointeger(one.message), kind = one.kind, body = one.body, from = one.sender ~= 0 and 0 or 1 }
            end
            keep(r)
        end
    end
    Config.CasesWatch(function(service, what, case, playerId)
        CreateThread(function()
            WATCH[what](service, case, playerId)
        end)
    end)
    CreateThread(function()
        --@ Until the phones of everybody here are known
        Wait(2000)
        for name in pairs(Config.Cases) do
            relink(name)
        end
    end)
end

---@return table[]
function Requests.all(service)
    local out = {}
    for _, r in pairs(open) do
        if not service or r.service.name == service then
            out[#out + 1] = Requests.public(r)
        end
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

---@return boolean closed
function Requests.finish(id)
    local r = open[math.tointeger(tonumber(id))]
    if r then
        finish(r)
    end
    return r ~= nil
end

function Requests.numberOf(name)
    return byName[name] and byName[name].number
end

function Requests.enabled()
    return on
end

return Requests
