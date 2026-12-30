PhoneCalls = {}

--@ Calls. The server knows who is in which one and puts the voices together, a phone only shows what it is told

local Calls, Call, People, Outbox, Use, Requests, Notices = PhoneCalls, PhoneCall, PhonePeople, PhoneOutbox, PhoneUse, PhoneRequests, PhoneWorkNotices
local Number = PhoneNumber
local C <const> = Config.Calls
local MOST <const> = Config.Features.twoCalls and 2 or 1
local LOOK_MS <const> = 3000

--@ { [id] = call }, { [voice channel] = call } and { [uid] = { [id] = call } }
local calls, channels, busy = {}, {}, {}
--@ Calls nobody answered, for each pair: { count, till }
local pauses = {}
local watching = false

--@ Set by server/main.lua: the phone stays in the hand while somebody talks
function Calls.talks()
end

--@ Set by server/main.lua: something in a call of this player is different
function Calls.changed()
end

local function list(uid)
    local out = {}
    for _, call in pairs(busy[uid] or {}) do
        out[#out + 1] = call
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

local function legOf(person, id)
    local call = person and math.type(id) == "integer" and calls[id]
    local leg = call and call.legs[person.uid]
    return leg and call, leg
end

--@ What others see of somebody. A hidden number shows nothing at all, and who calls for a service only the number of that
local function card(leg, at)
    if leg.hidden or leg.as then
        return { -at, not leg.hidden and leg.as.number, false, false, leg.state, leg.muted == true }
    end
    local person = leg.person
    return { leg.uid, person.number, person.name or false, person.picture or false, leg.state, leg.muted == true }
end

---@param why string|nil Why a call is over, a key of config.locale.lua
local function show(person, why)
    if not person or People.known(person.source) ~= person then
        return
    end
    local out, quiet, deaf = {}, {}, nil
    local now = GetGameTimer()
    for i, call in ipairs(list(person.uid)) do
        local me = call.legs[person.uid]
        local people = {}
        if me.muted and me.state == Call.TALKING then
            deaf = {}
        end
        for uid, leg in pairs(call.legs) do
            --@ Everybody on duty hears it ring, but nobody has to know who else
            if uid ~= person.uid and (not call.service or leg.state ~= Call.RINGING) then
                people[#people + 1] = card(leg, #people + 1)
                if leg.state == Call.TALKING and me.state == Call.TALKING then
                    --@ The game of who is muted sends them nothing. The others turn the voice down as well, for the moment until then
                    if me.muted then
                        deaf[#deaf + 1] = leg.person.source
                    end
                    if leg.muted and not leg.hidden and not leg.as then
                        quiet[#quiet + 1] = leg.person.source
                    end
                end
            end
        end
        out[i] = {
            call.id, me.state, me.since and now - me.since or 0, people, me.muted == true, call.service and call.service.name or false, me.speaker == true,
            --@ What the player turned off for calls of their service
            call.service and me.state == Call.RINGING and Notices.bits(person, "call") or 0,
        }
    end
    TriggerClientEvent("raven_phone:calls", person.source, out, Use.code(why) or false, quiet, deaf)
    Calls.changed(person)
end

local function showAll(call)
    for _, leg in pairs(call.legs) do
        show(leg.person)
    end
end

--@ Puts a player into the channel of the call they talk in, or into none
local function tune(person)
    local channel
    for _, call in pairs(busy[person.uid] or {}) do
        if call.legs[person.uid].state == Call.TALKING then
            channel = call.channel
        end
    end
    if person.channel == channel then
        return
    end
    person.channel = channel
    --@ Who just left the game may be unknown to the voice resource already
    local ok, err
    if channel then
        ok, err = pcall(Config.VoiceStart, person.source, channel)
    else
        ok, err = pcall(Config.VoiceStop, person.source)
    end
    if not ok and People.known(person.source) == person then
        Console.error("calls", "the voice resource failed: %s", tostring(err))
    end
    Calls.talks(person, channel ~= nil)
end

local function drawChannel()
    while true do
        local channel = math.random(1000000, 2000000000)
        if not channels[channel] then
            return channel
        end
    end
end

local function onlyRings(uid)
    for _, call in pairs(busy[uid] or {}) do
        if call.legs[uid].state ~= Call.RINGING then
            return false
        end
    end
    return true
end

--@ Looks after everybody in a call: whoever loses the phone, dies or is cuffed is out of it
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while next(busy) do
            Wait(LOOK_MS)
            local uids = {}
            for uid in pairs(busy) do
                uids[#uids + 1] = uid
            end
            for _, uid in ipairs(uids) do
                local person = People.ofUid(uid)
                local why = not person and "gone" or Use.barred(person.source)
                --@ It rings at somebody who can not answer, but not without a phone
                if why == "gone" or why == "no_phone" or why and not onlyRings(uid) then
                    Calls.drop(uid, "call_lost")
                end
            end
        end
        watching = false
    end)
end

local function enter(call, person, state, other, hidden)
    local leg = Call.join(call, { uid = person.uid, person = person, state = state, other = other, hidden = hidden, out = state == Call.DIALING })
    busy[person.uid] = busy[person.uid] or {}
    busy[person.uid][call.id] = call
    watch()
    return leg
end

local function miss(person)
    if person.missed then
        person.missed = person.missed + 1
        TriggerClientEvent("raven_phone:push", person.source, "badge", "calls", person.missed)
    end
end

--@ Takes one person out of a call and writes the row for their list
local function part(call, leg, why, own)
    if call.legs[leg.uid] ~= leg then
        return
    end
    call.legs[leg.uid] = nil
    local mine = busy[leg.uid]
    if mine then
        mine[call.id] = nil
        if next(mine) == nil then
            busy[leg.uid] = nil
        end
    end
    if not leg.silent then
        local row = Call.row(call, leg, GetGameTimer(), own)
        Outbox.call(row)
        if row.state == Call.MISSED then
            miss(leg.person)
        end
    end
    tune(leg.person)
    show(leg.person, why)
end

--@ The other call goes on by itself when the one that was talked in is over
local function resume(person)
    local held
    for _, call in pairs(busy[person.uid] or {}) do
        local leg = call.legs[person.uid]
        if leg.state == Call.HELD then
            held = held == nil and call or false
        else
            return
        end
    end
    if held then
        held.legs[person.uid].state = Call.TALKING
        tune(person)
        showAll(held)
    end
end

--@ Nobody answered, once more
local function tired(call)
    if not call.key or call.service then
        return
    end
    local pause, now = pauses[call.key] or { count = 0 }, GetGameTimer()
    pause.count, pause.last = pause.count + 1, now
    if pause.count >= C.pause.tries then
        pause.till, pause.count = now + C.pause.seconds * 1000, 0
    end
    pauses[call.key] = pause
end

local function finish(call, why, own)
    if calls[call.id] ~= call then
        return
    end
    calls[call.id], channels[call.channel] = nil, nil
    if not call.started then
        tired(call)
    end
    local seconds, people = 0, {}
    for uid, leg in pairs(call.legs) do
        seconds = math.max(seconds, Call.seconds(leg, GetGameTimer()))
        people[#people + 1] = leg.person
        part(call, leg, uid ~= own and why or nil, uid == own)
    end
    for i = 1, #people do
        resume(people[i])
    end
    RavenHooks.run("CallEnded", call.id, seconds)
end

local function settle(call, why, own)
    if calls[call.id] ~= call then
        return
    end
    if Call.over(call) then
        finish(call, why, own)
    else
        showAll(call)
    end
end

--@ Everybody else the player talks to waits
local function holdOthers(person, except)
    for _, call in pairs(busy[person.uid] or {}) do
        local leg = call.legs[person.uid]
        if call ~= except and leg.state == Call.TALKING then
            leg.state = Call.HELD
            showAll(call)
        end
    end
end

local function pairKey(a, b)
    return ("%s:%s"):format(a, b)
end

local function open(from, hidden)
    local call = Call.new(Outbox.id(GetGameTimer()), drawChannel(), from.uid)
    calls[call.id], channels[call.channel] = call, call
    call.hidden = hidden
    return call
end

---@param hidden boolean|nil Whether who it rings at hid their number
local function rings(call, targets, number, hidden)
    local ends = C.ring * 1000
    for i = 1, #targets do
        enter(call, targets[i], Call.RINGING, call.hidden and "" or number, hidden).silent = call.service ~= nil or nil
    end
    showAll(call)
    SetTimeout(ends, function()
        if calls[call.id] ~= call then
            return
        end
        for _, leg in pairs(call.legs) do
            if leg.state == Call.RINGING then
                part(call, leg)
            end
        end
        settle(call, "call_no_answer")
    end)
end

--@ Somebody who can not be reached finds the call in their list later
local function missedBy(uid, person, number, hidden)
    Outbox.call({ owner = uid, id = Outbox.id(GetGameTimer()), number = hidden and "" or number, state = Call.MISSED, seconds = 0 })
    if person then
        miss(person)
    end
end

local function wentOut(person, number)
    Outbox.call({ owner = person.uid, id = Outbox.id(GetGameTimer()), number = number, state = Call.OUT, seconds = 0 })
end

local function workers(service, person)
    local out = {}
    for _, playerId in ipairs(Config.FrameworkWorkers(service.jobs, service.duty)) do
        local worker = playerId ~= person.source and People.known(playerId)
        if worker and worker.uid and not busy[worker.uid] and Use.carries(playerId) then
            out[#out + 1] = worker
        end
    end
    for _, worker in ipairs(out) do
        Notices.of(worker)
    end
    return out
end

--@ Whether somebody can start a call right now
---@param key string of pauses
---@param same fun(call: table, leg: table): boolean It rings because the other one calls at the same moment
---@return table|nil mine the calls they are in, string|nil why, table|nil call that only has to be answered
local function ready(person, key, same)
    local mine = list(person.uid)
    for _, call in ipairs(mine) do
        local leg = call.legs[person.uid]
        if leg.state == Call.RINGING and same(call, leg) then
            return nil, nil, call
        elseif leg.state < Call.TALKING then
            return nil, "call_wait"
        end
    end
    if #mine >= MOST then
        return nil, "call_two"
    end
    local pause = pauses[key]
    if pause and pause.till and GetGameTimer() < pause.till then
        return nil, "call_pause"
    end
    return mine
end

--@ Why it can not ring at somebody right now. They find the call in their list then
---@param person table who calls
---@param uid integer
---@param target table|nil nobody when they are not here
---@param to string the number in the list of who calls
---@param from string the number in the list of the other one
---@param hidden boolean|nil
---@return string|nil why
local function missed(person, uid, target, to, from, hidden)
    local why
    if not target or not Use.carries(target.source) then
        why = "call_off"
    else
        local theirs = list(uid)
        why = #theirs >= MOST and "call_busy" or nil
        for _, call in ipairs(theirs) do
            why = call.legs[uid].state < Call.TALKING and "call_busy" or why
        end
    end
    if why then
        wentOut(person, to)
        missedBy(uid, target, from, hidden)
    end
    return why
end

---@return integer|false id, string|nil why
local function dial(person, value, hidden)
    local number = Number.clean(value)
    if not number then
        return false, "number_bad"
    end
    if number == person.number then
        return false, "call_self"
    end
    hidden = hidden == true and C.hide
    local key = pairKey(person.uid, number)
    local mine, no, comes = ready(person, key, function(_, leg)
        return leg.other == number
    end)
    if comes then
        return Calls.ASK.answer(person, comes.id) and comes.id
    elseif not mine then
        return false, no
    end
    local allowed, why = RavenHooks.allow("WillCall", person.source, number)
    if not allowed then
        return false, why or "call_off"
    end

    --@ After every wait: the player may be gone, or has another call by now
    local function same()
        return People.known(person.source) == person and #list(person.uid) == #mine
    end
    if not same() then
        return false, "call_wait"
    end
    local service = Requests.callable(number)
    local targets
    if service then
        local request = Requests.called(person, service, hidden, workers(service, person))
        --@ Writing it down may have waited
        if not same() then
            return false, "call_wait"
        end
        targets = workers(service, person)
        TriggerEvent("raven_phone:serviceCalled", person.source, service.name, { number = person.number, hidden = hidden, rings = #targets, request = request, located = Config.Requests.locate == true })
        if #targets == 0 then
            wentOut(person, number)
            return false, "call_nobody"
        end
        --@ Without a request nobody could help or call back somebody who hides
        hidden = request ~= nil and hidden
    else
        local target = People.ofNumber(number)
        local uid = target and target.uid or (Config.DatabaseCards("number", { number })[1] or {}).uid
        if not uid then
            return false, "number_none"
        end
        local blocked, blocks = Config.DatabaseBlocks(uid, person.uid)
        if blocks then
            return false, "chat_blocks"
        end
        if blocked then
            wentOut(person, number)
            return false, "call_busy"
        end
        if not same() then
            return false, "call_wait"
        end
        local off = missed(person, uid, target and People.ofNumber(number) == target and target or nil, number, person.number, hidden)
        if off then
            return false, off
        end
        targets = { target }
    end

    holdOthers(person)
    local call = open(person, hidden)
    call.service = service
    call.key = key
    enter(call, person, Call.DIALING, number, hidden)
    tune(person)
    rings(call, targets, person.number)
    return call.id
end

--@ Whoever has a request calls the caller back. It rings in the name of the service, and who hid their number stays hidden
---@param r table of server/requests.lua
---@return integer|false id, string|nil why
local function back(person, r, hidden)
    local own = Config.Requests.back.number == true
    hidden = own and hidden == true and C.hide
    --@ Never the key of the number, the pause would tell whose it is
    local key = pairKey(person.uid, "request " .. r.uid)
    local mine, no, comes = ready(person, key, function(call)
        return call.from == r.uid
    end)
    if comes then
        return Calls.ASK.answer(person, comes.id) and comes.id
    elseif not mine then
        return false, no
    end
    local to, from = r.hidden and "" or r.number, own and person.number or r.service.number
    local allowed, why = RavenHooks.allow("WillCall", person.source, to, r.service.name)
    if not allowed then
        return false, why or "call_off"
    end
    --@ Whoever waits for help hears the service, also from somebody they blocked. After that, and under the own number, the block counts
    if (own or r.till) and Config.DatabaseBlocks(r.uid, person.uid) then
        wentOut(person, to)
        return false, "call_busy"
    end
    --@ The hook and the database may have waited
    local still, gone = Requests.held(person, r.id)
    if still ~= r then
        return false, gone
    elseif People.known(person.source) ~= person or #list(person.uid) ~= #mine then
        return false, "call_wait"
    end
    local target = People.ofUid(r.uid)
    local off = missed(person, r.uid, target, to, from, hidden)
    if off then
        return false, off
    end
    holdOthers(person)
    local call = open(person, hidden)
    call.key = key
    enter(call, person, Call.DIALING, to, hidden).as = not own and r.service or nil
    tune(person)
    rings(call, { target }, from, r.hidden)
    return call.id
end

--@ Each returns what the page gets, or false and why not
local ASK = {}
Calls.ASK = ASK

ASK.dial = dial

---@param id integer the number of a request
function ASK.back(person, id, hidden)
    local r, why = Requests.held(person, id)
    if not r then
        return false, why
    end
    return back(person, r, hidden)
end

--@ The same for a job script, which only knows its own case
function ASK.case(person, service, case, hidden)
    return ASK.back(person, Requests.ofCase(person, service, case), hidden)
end

function ASK.answer(person, id)
    local call, leg = legOf(person, id)
    if not call or leg.state ~= Call.RINGING then
        return false, "call_gone"
    end
    local now = GetGameTimer()
    holdOthers(person, call)
    leg.state, leg.since, leg.silent = Call.TALKING, now, nil
    if call.service then
        for _, one in pairs(call.legs) do
            if one.state == Call.RINGING then
                part(call, one)
            end
        end
    end
    local people = {}
    for _, one in pairs(call.legs) do
        if one.state == Call.DIALING then
            holdOthers(one.person, call)
            one.state, one.since = Call.TALKING, now
        end
        people[#people + 1] = one.person
    end
    call.started = true
    if call.key then
        pauses[call.key] = nil
    end
    for i = 1, #people do
        tune(people[i])
    end
    showAll(call)
    RavenHooks.run("CallStarted", call.id, call.legs[call.from] and call.legs[call.from].person.source, person.source)
    return true
end

--@ Leaves a call, takes back one that rings, or says no to it
function ASK.hang(person, id)
    local call, leg = legOf(person, id)
    if not call then
        return false, "call_gone"
    end
    local before = leg.state
    if before == Call.DIALING then
        finish(call, nil, person.uid)
        return true
    end
    part(call, leg, nil, true)
    settle(call, before == Call.RINGING and "call_refused" or "call_ended")
    resume(person)
    return true
end

function ASK.hold(person, id, on)
    local call, leg = legOf(person, id)
    if not call or not Call.INSIDE[leg.state] then
        return false, "call_gone"
    end
    if on == true then
        leg.state = Call.HELD
    else
        holdOthers(person, call)
        leg.state = Call.TALKING
    end
    tune(person)
    showAll(call)
    return true
end

function ASK.mute(person, id, on)
    local call, leg = legOf(person, id)
    if not call or not Call.INSIDE[leg.state] then
        return false, "call_gone"
    end
    leg.muted = on == true or nil
    showAll(call)
    return true
end

--@ People next to the player hear the others. See server/around.lua
function ASK.speaker(person, id, on)
    local call, leg = legOf(person, id)
    if not call or not Call.INSIDE[leg.state] or not C.speaker.enable then
        return false, "call_gone"
    end
    leg.speaker = on == true or nil
    show(person)
    return true
end

--@ Both calls of the player become one
function ASK.merge(person)
    local mine = list(person.uid)
    local first, second = mine[1], mine[2]
    if not second or not Call.INSIDE[first.legs[person.uid].state] or not Call.INSIDE[second.legs[person.uid].state] then
        return false, "call_gone"
    end
    local count = 1
    for _, call in ipairs({ first, second }) do
        count = count + Call.count(call) - 1
    end
    if count > C.people then
        return false, "call_full"
    end
    calls[second.id], channels[second.channel] = nil, nil
    local moved = {}
    for uid, leg in pairs(second.legs) do
        busy[uid][second.id] = nil
        local there = first.legs[uid]
        if there then
            --@ Who hid the number or turned the microphone off in one of them did so for both
            there.hidden = there.hidden or leg.hidden
            there.as = there.as or leg.as
            there.muted = there.muted or leg.muted
            there.speaker = there.speaker or leg.speaker
            if leg.state == Call.TALKING then
                there.state, there.since = Call.TALKING, there.since or leg.since
            end
            if uid ~= person.uid then
                moved[#moved + 1] = leg.person
            end
        else
            Call.join(first, leg)
            busy[uid][first.id] = first
            moved[#moved + 1] = leg.person
        end
    end
    first.legs[person.uid].state = Call.TALKING
    tune(person)
    for i = 1, #moved do
        tune(moved[i])
    end
    showAll(first)
    return true
end

if MOST < 2 then
    ASK.merge = nil
end

--@ What is going on, for a page that was not there
function ASK.now(person)
    show(person)
    return true
end

function ASK.list(person)
    Outbox.flush()
    local out = {}
    for _, c in ipairs(Config.DatabaseCalls(person.uid, C.history) or {}) do
        --@ The query of an older config.database.talk.lua also gives the calls that were taken out
        if c.state < Config.CallGone then
            out[#out + 1] = { c.id, c.number, c.state, c.seconds, c.name or false, c.picture or false }
        end
    end
    if (person.missed or 0) > 0 then
        person.missed = 0
        Config.DatabaseSeeCalls(person.uid)
        TriggerClientEvent("raven_phone:push", person.source, "badge", "calls", 0)
    end
    return out
end

function ASK.forget(person, id)
    if id and math.type(id) ~= "integer" then
        return false, "call_gone"
    end
    Outbox.flush()
    local drop = Config.Features.staffKeep and Config.DatabaseHideCalls or Config.DatabaseDropCall
    drop(person.uid, id or nil)
    return true
end

--@ Out of every call: gone, dead, or without a phone
---@param why string|nil
---@return boolean dropped
function Calls.drop(uid, why)
    local any = false
    for _, call in ipairs(list(uid)) do
        local leg = call.legs[uid]
        any = true
        if leg.state == Call.DIALING then
            finish(call, "call_ended", nil)
        else
            local ringing = leg.state == Call.RINGING
            part(call, leg, why)
            settle(call, ringing and "call_no_answer" or "call_lost")
        end
    end
    return any
end

function Calls.rings(person)
    for _, call in pairs(busy[person.uid] or {}) do
        if call.legs[person.uid].state == Call.RINGING then
            return true
        end
    end
    return false
end

--@ Whose voices come out of the phone of this player, or nil while the speaker is off
---@return integer[]|nil playerIds
function Calls.speaker(person)
    for _, call in pairs(busy[person.uid] or {}) do
        local me = call.legs[person.uid]
        if me.speaker and me.state == Call.TALKING then
            local out = {}
            for uid, leg in pairs(call.legs) do
                if uid ~= person.uid and leg.state == Call.TALKING and not leg.muted then
                    out[#out + 1] = leg.person.source
                end
            end
            table.sort(out)
            return out
        end
    end
end

function Calls.busy(person)
    return person ~= nil and person.uid ~= nil and busy[person.uid] ~= nil
end

function Calls.talking(person)
    return person ~= nil and person.channel ~= nil
end

function Calls.tidy()
    local now = GetGameTimer()
    for key, pause in pairs(pauses) do
        if now - pause.last > 600000 then
            pauses[key] = nil
        end
    end
end

--@ A player's game can ask the voice resource for any channel. Whoever is in one of ours without the call is taken out at once
Config.VoiceWatch(function(playerId, channel)
    local call = channels[channel]
    local person = People.known(playerId)
    if not call or person and person.channel == channel then
        return
    end
    Config.VoiceStop(playerId)
    if person and person.channel then
        Config.VoiceStart(playerId, person.channel)
    end
    --@ A config from before has no FrameworkFlag
    if not Config.FrameworkFlag or not Config.FrameworkFlag(playerId, "was in the voice channel of a call of others") then
        Console.cheat("calls", "%s (id %s) was taken out of a call they are not in", GetPlayerName(playerId) or "?", playerId)
    end
    Config.FrameworkLog("Listened in", ("id %s"):format(playerId), playerId, nil, { channel = channel })
end)

return Calls
