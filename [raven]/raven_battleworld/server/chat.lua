BattleChat = {}

--@ The chat of a match: one tab for the own side, one that goes to the council. And what players can do by themselves while nobody of the
--@ council has time

local Chat, Book, State, Sides, Match, Bodies, Records, Wire = BattleChat, BattleBook, BattleState, BattleSides, BattleMatch, BattleBodies, BattleRecords, BattleWire

local features <const>, settings <const> = Book.features, Book.settings
local rules <const> = settings.reports
local TO <const> = Wire.TO
--@ ms the list of the council counts, and in which both heads have to agree
local CREW <const>, AGREE <const> = 15000, 60000
local reports <const> = BattleReports.new({ remind = rules.remind * 1000, lines = 20, most = rules.most })

--@ { [playerId] = { GetGameTimer of the last line to the side, and to the council } }, and who of the council wants no reports
local last, deaf = {}, {}
--@ { [playerId] = identifier } of whoever took a report, the framework forgets them first
local takers = {}
local watching = false

---@param raw any
---@return string|nil
local function read(raw)
    if type(raw) ~= "string" or not utf8.len(raw) then
        return nil
    end
    local text = raw:gsub("%c", " "):match("^%s*(.-)%s*$")
    if text == "" then
        return nil
    end
    local stop = utf8.offset(text, rules.length + 1)
    return stop and text:sub(1, stop - 1) or text
end

--@ Everybody of the council who is on the server. Asked again after a while, not for every line
local crew, readAt, reading = {}, nil, nil

local function council()
    if reading then
        Citizen.Await(reading)
    elseif not readAt or GetGameTimer() - readAt >= CREW then
        reading = promise.new()
        local out = {}
        pcall(function()
            for i, playerId in ipairs(Config.FrameworkPlayers(true)) do
                if i % 100 == 0 then
                    Wait(0)
                end
                if Sides.council(playerId) then
                    out[#out + 1] = playerId
                end
            end
        end)
        crew, readAt = out, GetGameTimer()
        local done = reading
        reading = nil
        done:resolve(true)
    end
    return crew
end

--@ Those of them who may look after this match and do not fight somewhere. Whoever is in council mode reads everything
local function free(room)
    local out = {}
    for _, playerId in ipairs(council()) do
        if (not deaf[playerId] or BattleCouncil.of(playerId)) and not State.of(playerId) and Sides.decides(playerId, room) then
            out[#out + 1] = playerId
        end
    end
    return out
end

local function rowOf(report, playerId)
    local room, player = State.rooms[report.code], report.by and Config.FrameworkPlayer(playerId)
    local person = room and room.byWho[report.who]
    return Wire.report.pack({
        id = report.id, code = report.code, place = report.place, side = report.side, name = report.name, round = report.round, text = report.text, age = GetGameTimer() - report.made,
        by = report.by and report.by.name or nil, mine = player and report.by.who == player.identifier or nil, here = person and person.here or nil,
    })
end

--@ A report is new, or somebody took it
---@param ask boolean a card with a key to go there, for whoever is not in council mode
---@return integer reached
local function spread(report, ask)
    local room = State.rooms[report.code]
    local list = room and free(room) or {}
    for _, playerId in ipairs(list) do
        TriggerClientEvent("raven_battleworld:report", playerId, rowOf(report, playerId), ask and not BattleCouncil.of(playerId))
    end
    return #list
end

--@ Once in a while, only as long as somebody waits
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while #reports.all() > 0 do
            Wait(5000)
            for _, report in ipairs(reports.due(GetGameTimer())) do
                spread(report, true)
                Config.FrameworkLog("Report waits", ("%s, %s: %s"):format(report.code, report.name, report.text), report.who, nil, { code = report.code })
            end
        end
        watching = false
    end)
end

--@ One write at a time for each report, the last state wins
---@param state integer 1 open, 2 done
local function store(report, state)
    report.state = state
    if report.writing then
        report.again = true
        return
    end
    report.writing = true
    CreateThread(function()
        repeat
            report.again = false
            local lines = {}
            for i, line in ipairs(report.lines) do
                lines[i] = { line.from, line.name, line.text }
            end
            local ok, id = Records.try("a report could not be written", Config.DatabaseReport, {
                id = report.row, code = report.code, identifier = report.who, name = report.name, side = report.side, round = report.round, x = report.at.x, y = report.at.y, z = report.at.z,
                state = report.state, by = report.by and report.by.name or "", lines = lines, at = os.time(),
            })
            report.row = ok and id or report.row
        until not report.again
        report.writing = false
    end)
end

--@ Nobody looks at these any more, somebody else is asked
local function again(list)
    for _, report in ipairs(list) do
        store(report, 1)
        local room = State.rooms[report.code]
        local target = room and room.byWho[report.who]
        if target and target.here then
            TriggerClientEvent("raven_battleworld:taken", target.id, false)
        end
    end
    if #list > 0 then
        watch()
        CreateThread(function()
            for _, report in ipairs(list) do
                spread(report, true)
            end
        end)
    end
end

--@ Somebody does not look after a match any more
---@param who string identifier
---@param code string|nil only of this match
function Chat.release(who, code)
    again(reports.leave(who, GetGameTimer(), code))
end

--@ The player who has a report. Whoever may not decide about the match any more loses it
---@return integer|nil
local function holder(report, room)
    if not report.by then
        return nil
    end
    local playerId = Config.FrameworkByIdentifier(report.by.who)
    local may, why = false, nil
    if playerId and not State.of(playerId) then
        may, why = Sides.decides(playerId, room)
    end
    if may then
        return playerId
    elseif why ~= "not_now" and report.by then
        Chat.release(report.by.who, report.code)
    end
    return nil
end

---@param to integer one of Wire.TO
---@return boolean ok, string|nil why
function Chat.say(playerId, to, raw)
    local room, person = State.inside(playerId)
    local text, now = read(raw), GetGameTimer()
    if not room or not text or not (to == TO.side and features.chat or to == TO.council and features.reports) then
        return false, "not_now"
    end
    local mine = last[playerId] or {}
    if now - (mine[to] or -math.huge) < (to == TO.council and rules.every or rules.team) * 1000 then
        return false, "too_fast"
    end
    mine[to], last[playerId] = now, mine
    if to == TO.side then
        State.tell(room, person.side, "raven_battleworld:said", TO.side, person.place, text)
        return true
    end
    local at = Config.FrameworkPlace(playerId) or { x = 0.0, y = 0.0, z = 0.0 }
    local report, new = reports.write({ code = room.code, who = person.who, name = person.name, side = person.side, place = person.place, round = room.flow.round, at = at }, text, now)
    TriggerClientEvent("raven_battleworld:said", playerId, TO.council, person.place, text)
    store(report, 1)
    if new then
        Config.FrameworkLog("Report", ("%s, %s: %s"):format(room.code, person.name, text), playerId, {
            { name = "Round", value = tostring(room.flow.round) }, { name = "Place", value = ("%.1f, %.1f, %.1f"):format(at.x, at.y, at.z) },
        }, { code = room.code })
        TriggerEvent("raven_battleworld:reported", playerId, room.code, report.id, text)
        RavenHooks.run("Reported", playerId, State.brief(room), text)
        watch()
    end
    --@ Whoever took it reads it at once
    local by = holder(report, room)
    if by then
        TriggerClientEvent("raven_battleworld:answer", by, report.id, 0, person.name, text)
    elseif not report.by then
        local reached = spread(report, new)
        if person.id == playerId then
            TriggerClientEvent("raven_battleworld:asked", playerId, reached)
        end
    end
    return true
end

local function member(playerId)
    local player = Config.FrameworkPlayer(playerId)
    return player and { who = player.identifier, name = player.name() } or nil
end

--@ Everything that was written, for whoever took it
local function lines(playerId, report)
    local out = {}
    for i, line in ipairs(report.lines) do
        out[i] = { line.from, line.name, line.text }
    end
    TriggerClientEvent("raven_battleworld:lines", playerId, report.id, out)
end

--@ The first one who says so has it, and goes there
---@return boolean ok, string|nil why
function Chat.claim(playerId, id)
    local report = reports.get(id)
    local room = report and State.rooms[report.code]
    if not report or not room or not room.flow then
        return false, "no_report"
    end
    local may, why = Sides.decides(playerId, room)
    if not may then
        return false, why
    elseif State.of(playerId) then
        return false, "in_room"
    end
    local me, had = member(playerId), report.by ~= nil
    local ok
    ok, why = reports.claim(id, me)
    if not ok then
        return false, why
    end
    if features.watch and BattleCouncil.of(playerId) ~= room then
        ok, why = BattleCouncil.enter(playerId, report.code)
        if not ok then
            --@ Somebody else has to look at it
            if not had then
                report.by = nil
            end
            return false, why
        end
    end
    takers[playerId] = me.who
    lines(playerId, report)
    TriggerClientEvent("raven_battleworld:follow", playerId, report.place)
    if not had then
        store(report, 1)
        local target = room.byWho[report.who]
        if target and target.here then
            TriggerClientEvent("raven_battleworld:taken", target.id, me.name)
        end
        spread(report, false)
    end
    return true
end

---@return boolean ok, string|nil why
function Chat.answer(playerId, id, raw)
    local text, me, now = read(raw), member(playerId), GetGameTimer()
    if not text or not me then
        return false, "not_now"
    end
    local mine = last[playerId] or {}
    if now - (mine[TO.side] or -math.huge) < rules.team * 1000 then
        return false, "too_fast"
    end
    local report = reports.get(id)
    local room = report and State.rooms[report.code]
    if not report or not room then
        return false, "no_report"
    elseif report.by and report.by.who == me.who and holder(report, room) ~= playerId then
        return false, "no_right"
    end
    local ok, why = reports.reply(id, me, text)
    if not ok then
        return false, why
    end
    mine[TO.side], last[playerId] = now, mine
    local target = room and room.byWho[report.who]
    if target and target.here then
        TriggerClientEvent("raven_battleworld:said", target.id, TO.council, 0, text, me.name)
    end
    TriggerClientEvent("raven_battleworld:answer", playerId, id, 1, me.name, text)
    store(report, 1)
    return true
end

--@ Nobody has to look at it any more
---@return boolean ok, string|nil why
function Chat.done(playerId, id)
    local report, me = reports.get(id), member(playerId)
    if not report or not me or not report.by or report.by.who ~= me.who then
        return false, "no_report"
    end
    local room = State.rooms[report.code]
    if room and holder(report, room) ~= playerId then
        return false, "no_right"
    end
    reports.close(id)
    store(report, 2)
    local target = room and room.byWho[report.who]
    if target and target.here then
        TriggerClientEvent("raven_battleworld:taken", target.id, false)
    end
    for _, other in ipairs(room and free(room) or { playerId }) do
        TriggerClientEvent("raven_battleworld:report", other, { report.id }, false)
    end
    return true
end

--@ No reports for them, until they say otherwise
function Chat.deaf(playerId, on)
    if not Sides.council(playerId) then
        return false, "no_right"
    end
    deaf[playerId] = on == true or nil
    TriggerClientEvent("raven_battleworld:deaf", playerId, on == true)
    return true
end

---@return boolean
function Chat.isDeaf(playerId)
    return deaf[playerId] == true
end

--@ Everything that is open and that they may look at, for somebody who comes into council mode
function Chat.whole(playerId)
    if not features.reports then
        return
    end
    local rows = {}
    for _, report in ipairs(reports.all()) do
        local room = State.rooms[report.code]
        if room and Sides.decides(playerId, room) then
            rows[#rows + 1] = rowOf(report, playerId)
        end
    end
    TriggerClientEvent("raven_battleworld:reports", playerId, rows, deaf[playerId] == true)
end

---@return table[] { id, name, side, round, text, by }
function Chat.open(code)
    local out = {}
    for i, report in ipairs(reports.all(code)) do
        out[i] = { id = report.id, code = report.code, name = report.name, side = report.side, round = report.round, text = report.text, by = report.by and report.by.name or nil }
    end
    return out
end

--@ The match is over. What is open stays in the database with its code
function Chat.close(code)
    for _, report in ipairs(reports.all(code)) do
        reports.close(report.id)
        for _, playerId in ipairs(crew) do
            if Config.FrameworkPlayer(playerId) then
                TriggerClientEvent("raven_battleworld:report", playerId, { report.id }, false)
            end
        end
    end
end

--@ Stuck: back to the base, once in a match and not out of a fight
---@return boolean ok, string|nil why
function Chat.stuck(room, person)
    if not features.unstuck or not person.here or not person.alive or room.flow.paused then
        return false, "not_now"
    elseif person.unstuck then
        return false, "unstuck_used"
    elseif GetGameTimer() - (person.fought or -math.huge) < rules.calm * 1000 then
        return false, "unstuck_fight"
    end
    person.unstuck = true
    Bodies.toBase(room, person, State.index(room, person))
    TriggerClientEvent("raven_battleworld:unstuck", person.id)
    Records.log({ code = room.code, round = room.flow.round, kind = Wire.LOG.stuck, identifier = person.who, name = person.name })
    return true
end

--@ Whoever speaks for a side: the leader of the gang when they are here, otherwise the one who joined first
---@return table|nil person
function Chat.head(room, side)
    local first = nil
    for _, person in ipairs(State.present(room, side)) do
        first = first or person
        if person.leads then
            return person
        end
    end
    return first
end

--@ The page shows two more buttons to them
---@param all boolean|nil also when they are the same ones, for people who just came in
function Chat.heads(room, all)
    if not features.agree or not room.flow then
        return
    end
    local a, b = Chat.head(room, 1), Chat.head(room, 2)
    a, b = a and a.place or 0, b and b.place or 0
    local before = room.heads
    if all or not before or before[1] ~= a or before[2] ~= b then
        room.heads = { a, b }
        State.tell(room, nil, "raven_battleworld:heads", a, b)
    end
end

--@ Both heads want the same: a pause, or this round again
---@param what integer 1 a pause, 2 the round again
---@return boolean ok, string|nil why
function Chat.agree(room, person, what)
    local flow, now = room.flow, GetGameTimer()
    if not features.agree or what ~= 1 and what ~= 2 or flow.winner or flow.paused and (what == 1 or not room.truce) then
        return false, "not_now"
    elseif Chat.head(room, person.side) ~= person then
        return false, "not_head"
    end
    local wish = room.wish
    if wish and now - wish.at <= AGREE and wish.what == what and wish.side == person.side then
        return true
    elseif not wish or now - wish.at > AGREE or wish.what ~= what then
        room.wish = { what = what, side = person.side, at = now }
        State.tell(room, nil, "raven_battleworld:wish", what, person.side, AGREE)
        return true
    end
    room.wish = nil
    State.tell(room, nil, "raven_battleworld:wish", 0, 0, 0)
    local by = { identifier = person.who, name = person.name }
    if what == 1 then
        local ok, why = Match.pause(room, true, by)
        if ok then
            local mine = {}
            room.truce = mine
            SetTimeout(rules.pause * 1000, function()
                if State.rooms[room.code] == room and room.truce == mine and flow.paused and not flow.resumes then
                    Match.pause(room, false, by)
                end
            end)
        end
        return ok, why
    end
    local round = flow.round
    local ok, why = Match.alone(room, function()
        return Match.replay(room)
    end)
    if ok then
        Records.log({ code = room.code, round = round, kind = Wire.LOG.replay, identifier = person.who, name = person.name })
    end
    return ok, why
end

--@ They left the server. Whatever they had taken is free again
function Chat.leave(playerId)
    local identifier = takers[playerId]
    last[playerId], deaf[playerId], takers[playerId] = nil, nil, nil
    if not identifier then
        return
    end
    Chat.release(identifier)
end

return Chat
