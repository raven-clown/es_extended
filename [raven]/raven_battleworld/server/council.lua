BattleCouncil = {}

--@ Council mode: somebody of the council is in the world of a match without a body anybody can see or hit. And everything the council puts
--@ right while a match runs

local Council, Book, State, Sides, Bodies, Live, Match = BattleCouncil, BattleBook, BattleState, BattleSides, BattleBodies, BattleLive, BattleMatch
local Buffs, Records, Rules, Wire = BattleBuffs, BattleRecords, BattleRules, BattleWire

local features <const>, settings <const> = Book.features, Book.settings
--@ What the anti-cheat would say about somebody who flies around unseen
local EXEMPT <const> = { "movement", "invisible", "godmode", "camera", "abilities" }
--@ Letters of a reason
local REASON <const> = 80
--@ ms between two looks whether they still may
local LOOK <const> = 5000

--@ { [playerId] = room } of everybody in council mode, and of those on their way there
local watching, moving, looking = {}, {}, false

---@return table|nil room
function Council.of(playerId)
    return watching[playerId] or moving[playerId]
end

local function exempt(playerId, on)
    for _, check in ipairs(EXEMPT) do
        --@ Their own game needs a moment to be seen again
        Config.FrameworkExempt(playerId, on and -1 or 0, check)
        if not on then
            Config.FrameworkExempt(playerId, 8000, check)
        end
    end
end

--@ Whoever loses the job or joins one of the gangs does not stay
local function look()
    if looking then
        return
    end
    looking = true
    CreateThread(function()
        while next(watching) do
            Wait(LOOK)
            local list = {}
            for playerId, room in pairs(watching) do
                list[#list + 1] = { playerId, room }
            end
            for _, one in ipairs(list) do
                local may, why = Sides.decides(one[1], one[2])
                if not may and why ~= "not_now" and watching[one[1]] == one[2] then
                    Config.FrameworkNotify(one[1], why, "error")
                    Council.exit(one[1])
                end
            end
        end
        looking = false
    end)
end

---@return boolean ok, string|nil why
function Council.enter(playerId, code)
    local room = type(code) == "string" and State.rooms[code]
    if not features.watch then
        return false, "not_now"
    elseif not room or not room.viewers then
        return false, "no_room"
    elseif State.of(playerId) then
        return false, "in_room"
    elseif moving[playerId] then
        return false, "not_now"
    end
    local may, why = Sides.decides(playerId, room)
    if not may then
        return false, why
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player or moving[playerId] then
        return false, "not_now"
    elseif Config.FrameworkVitals(playerId) <= 0 then
        return false, "is_down"
    end
    if watching[playerId] == room then
        return true
    end
    Council.exit(playerId)
    moving[playerId] = room
    local viewer = { id = playerId, who = player.identifier, name = player.name(), all = true }
    local taken = Bodies.take(room, { viewer })
    moving[playerId] = nil
    if not taken or not viewer.here then
        return false, "not_now"
    end
    --@ Writing their place down took a moment
    if State.rooms[code] ~= room or not room.viewers or State.of(playerId) then
        Bodies.free(viewer)
        return false, "no_room"
    end
    watching[playerId], room.viewers[playerId] = room, viewer
    exempt(playerId, true)
    Live.watch(room, viewer, GetGameTimer())
    Buffs.whole(room, viewer)
    local arena = settings.arenas[room.terms.arena]
    Config.FrameworkMove(playerId, room.world, { x = arena.x, y = arena.y, z = arena.z + settings.watch.height, h = 0.0 })
    BattleChat.whole(playerId)
    Records.log({ code = room.code, round = room.flow.round, kind = Wire.LOG.enter, identifier = viewer.who, name = viewer.name })
    Config.FrameworkLog("Council mode", ("%s came into %s"):format(viewer.name, room.code), playerId, nil, { code = room.code })
    TriggerEvent("raven_battleworld:council", playerId, room.code, true)
    RavenHooks.run("Watching", playerId, State.brief(room), true)
    look()
    return true
end

---@param lost boolean|nil their game is gone
---@return boolean ok, string|nil why
function Council.exit(playerId, lost)
    local room = watching[playerId]
    if not room then
        return false, "not_now"
    end
    local viewer = room.viewers[playerId]
    watching[playerId], room.viewers[playerId] = nil, nil
    Live.leave(playerId)
    if lost then
        --@ They can still be on the server with another character
        for _, check in ipairs(EXEMPT) do
            Config.FrameworkExempt(playerId, 0, check)
        end
        Bodies.lose(playerId)
    else
        TriggerClientEvent("raven_battleworld:unwatch", playerId)
        exempt(playerId, false)
        Bodies.free(viewer)
        BattleChat.release(viewer.who, room.code)
    end
    Records.log({ code = room.code, round = room.flow.round, kind = Wire.LOG.exit, identifier = viewer.who, name = viewer.name })
    Config.FrameworkLog("Council mode", ("%s left %s"):format(viewer.name, room.code), viewer.who, nil, { code = room.code })
    TriggerEvent("raven_battleworld:council", playerId, room.code, false)
    RavenHooks.run("Watching", playerId, State.brief(room), false)
    return true
end

--@ The match is gone, everybody who looks after it goes home
function Council.close(room)
    local list = {}
    for playerId in pairs(room.viewers or {}) do
        list[#list + 1] = playerId
    end
    for _, playerId in ipairs(list) do
        Council.exit(playerId)
    end
end

function Council.stop()
    for playerId in pairs(watching) do
        TriggerClientEvent("raven_battleworld:unwatch", playerId)
        exempt(playerId, false)
    end
end

--@ Everybody in the match and in council mode reads what was done
---@param key string text of config.locale.lua
local function told(room, key, ...)
    for _, person in ipairs(State.present(room)) do
        Config.FrameworkNotify(person.id, key, "info", ...)
    end
    for playerId in pairs(room.viewers or {}) do
        Config.FrameworkNotify(playerId, key, "info", ...)
    end
end

local function names(list)
    local out = {}
    for i, weapon in ipairs(list) do
        out[i] = weapon.name
    end
    return table.concat(out, ", ")
end

local function takeOut(room, person)
    person.banned = true
    Config.FrameworkNotify(person.id, "was_removed", "error")
    Match.leave(room, person, true)
end

--@ What can be put right. person: it is about one of them, reason: it has to say why. run answers ok, why it did not work, what the log
--@ says about it, and a number
local FIX <const> = {
    raise = { person = true, run = function(room, person)
        if not person.here or room.flow.phase ~= BattleFlow.PHASE.fight and not person.alive then
            return false, "not_now"
        end
        if not person.alive then
            Match.stand(room, person)
        end
        --@ Whoever got up has a body again a moment later
        local playerId, plate = person.id, person.plate or 0
        SetTimeout(1000, function()
            if person.id == playerId and person.here and person.alive then
                local _, armour = Config.FrameworkVitals(playerId)
                Config.FrameworkExempt(playerId, 5000, "vitals")
                TriggerClientEvent("raven_battleworld:fit", playerId, 100, math.max(plate, armour))
            end
        end)
        return true
    end },
    spawn = { person = true, run = function(room, person)
        if not person.here or not person.alive then
            return false, "not_now"
        end
        Bodies.toBase(room, person, State.index(room, person))
        return true
    end },
    arm = { person = true, run = function(_, person)
        if not person.here then
            return false, "not_now"
        end
        local lost = BattleFight.lost(person)
        if #lost == 0 then
            return false, "nothing_lost"
        end
        --@ Once for each time they were written down
        person.arms, person.lost = nil, nil
        for _, weapon in ipairs(lost) do
            Config.FrameworkArmsGive(person.id, weapon)
        end
        return true, nil, names(lost)
    end },
    remove = { person = true, reason = true, run = function(room, person)
        if room.decided then
            return false, "too_late"
        elseif not person.id then
            return false, "not_now"
        end
        takeOut(room, person)
        return true
    end },
    --@ Somebody who is gone already is not taken out
    swap = { person = true, reason = function(person)
        return person.id ~= nil
    end, run = function(room, person)
        if room.decided then
            return false, "too_late"
        end
        if person.id then
            takeOut(room, person)
        end
        BattleRooms.invite(room, person.side)
        return true
    end },
    bring = { person = true, run = function(room, person)
        if person.id or room.decided then
            return false, "not_now"
        end
        local banned = person.banned
        person.banned = nil
        if not BattleRooms.invite(room, person.side, person.who) then
            person.banned = banned
            return false, "not_here"
        end
        return true
    end },
    time = { run = function(room, _, value)
        local seconds = math.tointeger(tonumber(value))
        if not seconds or seconds == 0 or math.abs(seconds) > settings.correct.most then
            return false, "not_now"
        end
        local now = GetGameTimer()
        local added = room.flow.time(seconds * 1000, now)
        if not added or added == 0 then
            return false, "not_now"
        end
        Live.phase(room, now)
        Match.modes(room)
        added = math.floor(added / 1000 + 0.5)
        return true, nil, ("%+d"):format(added), added
    end },
    score = { reason = true, run = function(room, _, value)
        local a, b = tostring(value):match("^(%d%d?):(%d%d?)$")
        a, b = math.tointeger(tonumber(a)), math.tointeger(tonumber(b))
        if room.decided then
            return false, "too_late"
        elseif not a or not b or not room.flow.rate(a, b) then
            return false, "bad_score"
        end
        Live.phase(room, GetGameTimer())
        Match.touch(room)
        return true, nil, ("%d : %d"):format(a, b)
    end },
    replay = { reason = true, run = Match.replay },
    limits = { run = function(room, _, value)
        local limits = features.lock and type(value) == "table" and Rules.limits(value, settings)
        if not limits then
            return false, "bad_room"
        elseif room.decided then
            return false, "too_late"
        end
        room.nextLimits = limits
        return true
    end },
    cancel = { reason = true, quiet = true, run = function(room, _, _, reason, by)
        if not features.council then
            return false, "not_now"
        end
        return Match.cancel(room, by, reason)
    end },
}

---@param raw any
---@return string|nil
local function reasonOf(raw)
    if type(raw) ~= "string" or not utf8.len(raw) then
        return nil
    end
    local text = raw:gsub("%c", " "):match("^%s*(.-)%s*$")
    if text == "" then
        return nil
    end
    local stop = utf8.offset(text, REASON + 1)
    return stop and text:sub(1, stop - 1) or text
end

--@ Puts something right, whoever asks for it may
---@param name string of FIX
---@param target integer|nil place of a person
---@param by table { identifier, name, id }
---@return boolean ok, string|nil why
function Council.correct(room, name, target, value, reason, by)
    local fix = FIX[name]
    if not features.correct or not fix then
        return false, "not_now"
    elseif not room.flow then
        return false, "no_room"
    end
    reason = reasonOf(reason)
    local person = fix.person and room.people[math.tointeger(tonumber(target)) or 0] or nil
    if fix.person and not person then
        return false, "not_now"
    end
    local asks = fix.reason
    if type(asks) == "function" then
        asks = asks(person)
    end
    if asks and not reason then
        return false, "no_reason"
    end
    local round, playerId = room.flow.round, person and person.id or nil
    local ok, why, what, count = Match.alone(room, function()
        return fix.run(room, person, value, reason, by)
    end)
    if not ok then
        return false, why or "not_now"
    end
    if not fix.quiet then
        Records.log({
            code = room.code, round = round, kind = Wire.LOG[name], identifier = by.identifier, name = by.name, whom = person and person.name,
            what = what and reason and what .. ", " .. reason or what or reason, count = count,
        })
        told(room, "did_" .. name, person and person.name or what)
    end
    Config.FrameworkLog("Match corrected", ("%s, %s: %s"):format(room.code, by.name, name), by.id or by.identifier, {
        { name = "Player", value = person and person.name or "" }, { name = "Detail", value = what or "" }, { name = "Reason", value = reason or "" },
    }, { code = room.code, fix = name })
    TriggerEvent("raven_battleworld:corrected", room.code, name, by.name, playerId, reason)
    RavenHooks.run("Corrected", by.id, State.brief(room), name, playerId, reason)
    return true
end

--@ The same for a player
---@return boolean ok, string|nil why
function Council.fix(playerId, code, name, target, value, reason)
    local room = type(code) == "string" and State.rooms[code]
    if not room then
        return false, "no_room"
    end
    local may, why = Sides.decides(playerId, room)
    if not may then
        return false, why
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "not_now"
    end
    return Council.correct(room, name, target, value, reason, { identifier = player.identifier, name = player.name(), id = playerId })
end

return Council
