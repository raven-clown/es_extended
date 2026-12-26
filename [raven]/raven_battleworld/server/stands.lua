BattleStands = {}

--@ Watching a match from outside. Nobody comes into its world: the match is written down and played on their own screen, later than it
--@ happened. After the end it goes on until everything was seen

local Stands, Book, State, Live, Buffs, Tape, Wire, Play = BattleStands, BattleBook, BattleState, BattleLive, BattleBuffs, BattleTape, BattleWire, BattlePlay

local features <const>, settings <const> = Book.features, Book.settings.spectate
--@ ms between two whole matches on the tape, between two looks whether somebody still may, and between two hits of one person that are shown
local WHOLE <const>, LOOK <const>, HITS <const> = 15000, 5000, 400
--@ ms one part of the ways is long
local PART <const> = 1000
--@ Bytes a second for how everybody looks
local LATENT <const> = 60000

--@ { [code] = { code, room, tape, viewer, people = byWho of the room, looks = { [place] = look }, seats = { [playerId] = true }, count,
--@   was = { [identifier] = true } of everybody who watched, middle, row, rowAt, phase } }
local shows, looping = {}, false
--@ { [playerId] = show }
local seats = {}

---@return table|nil show
function Stands.of(playerId)
    return seats[playerId]
end

--@ Whether a match can be watched at all
---@return boolean
function Stands.open(code)
    return shows[code] ~= nil
end

--@ Whoever watched a match knows too much to come into it
---@return boolean
function Stands.knows(code, identifier)
    return shows[code] ~= nil and shows[code].was[identifier] == true
end

--@ Whether somebody may watch. No exceptions, the council has its own way in
---@return boolean may, string|nil why
local function may(playerId, show)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "not_now"
    elseif show.people[player.identifier] then
        return false, "own_match"
    end
    if show.terms.mode ~= BattleRules.MODE.open then
        local who = Config.Gang.of(playerId)
        if who.unknown then
            return false, "not_now"
        elseif who.gangs[show.terms.a] or show.terms.b and who.gangs[show.terms.b] then
            return false, "own_match"
        end
    end
    return true
end

--@ The whole match as rows of the tape
local function whole(room, now)
    local rows = {}
    local viewer = { id = 0, all = true, seen = { all = true, hands = {} }, note = function(event, ...)
        local code = Wire.TAPED[event]
        if code then
            rows[#rows + 1] = { 0, code, ... }
        end
    end }
    Live.watch(room, viewer, now)
    Buffs.whole(room, viewer)
    if room.finale and room.flow.phase == BattleFlow.PHASE.final then
        Live.finale(room, viewer)
    end
    return rows
end

--@ Where everybody is, in centimeters from the middle of the arena
local function step(show, now)
    local at = now - show.rowAt
    if at >= PART then
        show.row, show.rowAt, at = show.tape.way(now, Wire.TAPE.way), now, 0
    end
    local frame, n, middle = { at }, 1, show.middle
    for _, person in ipairs(State.present(show.room)) do
        local place = Config.FrameworkPlace(person.id)
        if place then
            frame[n + 1], frame[n + 2], frame[n + 3] = person.place, math.floor((place.x - middle.x) * 100 + 0.5), math.floor((place.y - middle.y) * 100 + 0.5)
            frame[n + 4], frame[n + 5] = math.floor((place.z - middle.z) * 100 + 0.5), math.floor(place.h + 0.5) % 360 + (person.alive and 0 or Play.DOWN)
            n = n + 5
        end
    end
    show.row[#show.row + 1] = frame
end

local function forget(show)
    if shows[show.code] == show then
        shows[show.code] = nil
    end
    --@ Nobody would empty the tape of a match that still runs
    if show.room then
        show.room.tape = nil
    end
    local list = {}
    for playerId in pairs(show.seats) do
        list[#list + 1] = playerId
    end
    for _, playerId in ipairs(list) do
        Stands.exit(playerId)
    end
end

local function play(show, now)
    local room = show.room
    if room and room.flow then
        local phase = room.flow.phase * 1000 + room.flow.round
        if show.tape.wants(now) or phase ~= show.phase then
            show.phase = phase
            show.tape.whole(now, whole(room, now))
        end
        step(show, now)
    end
    local rows = show.tape.due(now)
    for _, row in ipairs(rows) do
        if row[2] == Wire.TAPE.look then
            show.looks[row[3]] = row[4]
        end
    end
    if #rows > 0 then
        for playerId in pairs(show.seats) do
            TriggerClientEvent("raven_battleworld:tape", playerId, rows, now - settings.delay)
        end
    end
    if show.tape.done() then
        forget(show)
    end
end

--@ Whoever joins one of the gangs or goes down does not watch on
local function look()
    local list = {}
    for playerId, show in pairs(seats) do
        list[#list + 1] = { playerId, show }
    end
    for _, one in ipairs(list) do
        local playerId = one[1]
        local ok, why = may(playerId, one[2])
        if ok and Config.FrameworkVitals(playerId) <= 0 then
            ok, why = false, "is_down"
        end
        if not ok and why ~= "not_now" and seats[playerId] == one[2] then
            Config.FrameworkNotify(playerId, why, "error")
            Stands.exit(playerId)
        end
    end
end

local function loop()
    if looping then
        return
    end
    looping = true
    CreateThread(function()
        local looked, busy = GetGameTimer(), false
        while next(shows) do
            local now = GetGameTimer()
            for _, show in pairs(shows) do
                local ok, why = pcall(play, show, now)
                if not ok then
                    Console.error("spectate", "%s: %s", show.code, tostring(why))
                    forget(show)
                end
            end
            if now - looked >= LOOK and next(seats) and not busy then
                looked, busy = now, true
                CreateThread(function()
                    pcall(look)
                    busy = false
                end)
            end
            Wait(1000 // settings.steps)
        end
        looping = false
    end)
end

--@ A match starts
function Stands.begin(room)
    if not features.spectate or not room.terms.spectate then
        return
    end
    --@ One with the same code can still be playing out
    if shows[room.code] then
        forget(shows[room.code])
    end
    local arena, now = Book.settings.arenas[room.terms.arena], GetGameTimer()
    local tape = Tape.new(settings.delay, WHOLE)
    local show = {
        code = room.code, room = room, terms = room.terms, tape = tape, people = room.byWho, looks = {}, seats = {}, count = 0, was = {}, hits = {},
        middle = { x = math.floor(arena.x), y = math.floor(arena.y), z = math.floor(arena.z) }, rowAt = now - PART,
    }
    room.tape = { id = 0, all = true, seen = { all = true, hands = {} }, note = function(event, ...)
        local code = Wire.TAPED[event]
        if code then
            tape.note(GetGameTimer(), code, ...)
        end
    end }
    shows[room.code] = show
    loop()
end

--@ Somebody is in the match now, this is how they look
function Stands.dress(room, person)
    local show = shows[room.code]
    if show and show.room == room then
        show.tape.note(GetGameTimer(), Wire.TAPE.look, person.place, Config.FrameworkLook(person.id))
    end
end

--@ Somebody hit somebody
function Stands.hit(room, person, now)
    local show = shows[room.code]
    if show and show.room == room and now - (show.hits[person.place] or -HITS) >= HITS then
        show.hits[person.place] = now
        show.tape.note(now, Wire.TAPE.hit, person.place)
    end
end

--@ The match is gone. What was not seen yet still is
function Stands.over(room)
    local show = shows[room.code]
    if show and show.room == room then
        show.room, room.tape = nil, nil
        show.tape.finish()
    end
end

---@return boolean ok, string|nil why, any ... for the text
function Stands.enter(playerId, code)
    local show = type(code) == "string" and shows[code]
    if not features.spectate then
        return false, "off"
    elseif not show then
        return false, "no_show"
    elseif seats[playerId] == show then
        return true
    end
    local function ready()
        if State.of(playerId) or BattleCouncil.of(playerId) then
            return false, "in_room"
        elseif shows[code] ~= show then
            return false, "no_show"
        elseif show.count >= settings.most then
            return false, "stands_full"
        elseif Config.FrameworkVitals(playerId) <= 0 then
            return false, "is_down"
        elseif Config.FrameworkSeated(playerId) then
            return false, "in_vehicle"
        end
        local left = show.tape.left(GetGameTimer())
        if left > 0 then
            return false, "show_soon", math.ceil(left / 1000)
        end
        return true
    end
    local ok, why, more = ready()
    if not ok then
        return false, why, more
    end
    ok, why = may(playerId, show)
    if not ok then
        return false, why
    end
    local brief = Stands.brief(show)
    ok, why = RavenHooks.allow("CanSpectate", playerId, brief)
    if not ok then
        return false, why or "not_now"
    end
    --@ The gangs and the hook took a moment
    ok, why, more = ready()
    local player = Config.FrameworkPlayer(playerId)
    if not ok or not player then
        return false, why or "not_now", more
    end
    Stands.exit(playerId)
    seats[playerId], show.seats[playerId], show.count, show.was[player.identifier] = show, true, show.count + 1, true
    Config.FrameworkExempt(playerId, -1, "camera")
    local looks, rows, now = {}, {}, GetGameTimer()
    for place, one in pairs(show.looks) do
        looks[#looks + 1] = { place, one }
    end
    for _, row in ipairs(show.tape.start(now)) do
        if row[2] ~= Wire.TAPE.look then
            rows[#rows + 1] = row
        end
    end
    TriggerClientEvent("raven_battleworld:seat", playerId, rows, { show.middle.x, show.middle.y, show.middle.z }, math.floor(settings.delay / 1000), now - settings.delay)
    TriggerLatentClientEvent("raven_battleworld:looks", playerId, LATENT, looks)
    TriggerEvent("raven_battleworld:spectator", playerId, code, true)
    RavenHooks.run("Spectating", playerId, brief, true)
    return true
end

---@param lost boolean|nil their game is gone
---@return boolean ok, string|nil why
function Stands.exit(playerId, lost)
    local show = seats[playerId]
    if not show then
        return false, "not_now"
    end
    seats[playerId], show.seats[playerId], show.count = nil, nil, show.count - 1
    Config.FrameworkExempt(playerId, 0, "camera")
    if not lost then
        --@ Their own camera needs a moment to be back
        Config.FrameworkExempt(playerId, 5000, "camera")
        TriggerClientEvent("raven_battleworld:unseat", playerId)
    end
    TriggerEvent("raven_battleworld:spectator", playerId, show.code, false)
    RavenHooks.run("Spectating", playerId, Stands.brief(show), false)
    return true
end

--@ For hooks. The score of now is not in it, whoever watches does not know it yet
---@return table { code, mode, arena, size, a, b }
function Stands.brief(show)
    local terms = show.terms
    return { code = show.code, mode = BattleRules.MODES[terms.mode], arena = Book.arena(terms.arena), size = terms.size, a = terms.a, b = terms.b }
end

---@return integer[]
function Stands.viewers(code)
    local out = {}
    for playerId in pairs(shows[code] and shows[code].seats or {}) do
        out[#out + 1] = playerId
    end
    table.sort(out)
    return out
end

function Stands.stop()
    for playerId in pairs(seats) do
        TriggerClientEvent("raven_battleworld:unseat", playerId)
        Config.FrameworkExempt(playerId, 0, "camera")
    end
end

return Stands
