BattleRooms = {}

--@ Rooms before their match: who creates them, who joins, and when they start

local Rooms, Book, State, Sides, Match, Records = BattleRooms, BattleBook, BattleState, BattleSides, BattleMatch, BattleRecords
local Rules, Code, Wire = BattleRules, BattleCode, BattleWire

local features <const>, settings <const> = Book.features, Book.settings
local room_ <const> = settings.room

local changed = function() end
---@param run fun(room: table, gone: boolean) called when the list or the people of a room are different
function Rooms.whenChanged(run)
    changed = run
end

---@return table[] newest last
function Rooms.all()
    local out = {}
    for _, room in pairs(State.rooms) do
        out[#out + 1] = room
    end
    table.sort(out, function(a, b)
        return a.nr < b.nr
    end)
    return out
end

local numbers = 0

local function full(room)
    return State.count(room, 1) >= room.terms.size and State.count(room, 2) >= room.terms.size
end

local function enough(room)
    local least = Rules.enough(room.terms, room_.enough)
    return State.count(room, 1) >= least and State.count(room, 2) >= least
end

--@ The card with a key that asks somebody to join
local function card(room)
    return { room.code, room.terms.arena, room.terms.size, Wire.side.pack(room.sides[1]), Wire.side.pack(room.sides[2]), room_.ask }
end

--@ Everybody who may join gets one
local function ask(room)
    if not features.call or not room.terms.call then
        return
    end
    local terms, sides = room.terms, room.sides
    local message = card(room)
    local function send(playerId)
        if State.rooms[room.code] == room and room.state == Wire.STATE.lobby and not State.of(playerId) then
            TriggerClientEvent("raven_battleworld:ask", playerId, message)
        end
    end
    for _, playerId in ipairs(Sides.asked(terms, sides)) do
        send(playerId)
    end
    if terms.mode == Rules.MODE.citizens and features.call.citizens then
        CreateThread(function()
            Sides.citizens(send)
        end)
    end
end

--@ A match that runs has a place for somebody, also when it takes no substitutes
---@param who string|nil identifier of one person. Without it everybody of that side is asked, and one of them can come
---@return boolean asked
function Rooms.invite(room, side, who)
    room.invited = room.invited or {}
    local message = card(room)
    local function send(playerId)
        local player = Config.FrameworkPlayer(playerId)
        local before = player and room.byWho[player.identifier]
        if player and State.rooms[room.code] == room and not State.of(playerId) and not BattleCouncil.of(playerId) and not (before and before.banned) then
            TriggerClientEvent("raven_battleworld:ask", playerId, message)
        end
    end
    if who then
        local playerId = Config.FrameworkByIdentifier(who)
        if not playerId or State.of(playerId) then
            return false
        end
        room.invited[who] = true
        send(playerId)
        return true
    end
    room.invited[side] = (room.invited[side] or 0) + 1
    CreateThread(function()
        for _, playerId in ipairs(Sides.asked(room.terms, { room.sides[side] })) do
            send(playerId)
        end
        if side == 2 and room.terms.mode == Rules.MODE.citizens then
            Sides.citizens(send)
        end
    end)
    return true
end

---@return string|nil why there can not be one more room
local function crowded(creator)
    local own, all = 0, 0
    for _, room in pairs(State.rooms) do
        all = all + 1
        own = own + (creator.identifier ~= "" and room.creator.identifier == creator.identifier and 1 or 0)
    end
    return all >= room_.open and "rooms_full" or creator.id and own >= room_.each and "rooms_each" or nil
end

--@ name is nil for a script
---@param raw table see BattleRules.read
---@param creator table { identifier, name, id }
---@param plan table|nil { at, wait, remind } in seconds, a room of the schedule does not start before its time
---@return string|nil code, string|nil why
function Rooms.create(raw, creator, plan)
    if not Book.ready then
        return nil, "not_ready"
    end
    local terms, why = Rules.read(raw, settings, features)
    if not terms then
        return nil, why
    end
    if terms.mode ~= Rules.MODE.open and not Config.Gang.here() then
        return nil, "no_mode"
    end
    if creator.id and Rules.priced(terms, settings) then
        local neutral
        neutral, why = Sides.neutral(creator.id, terms)
        if not neutral then
            return nil, why == "own_match" and "own_points" or why
        end
    end
    why = crowded(creator)
    if why then
        return nil, why
    end
    local sides
    sides, why = Sides.make(terms)
    if not sides then
        return nil, why
    end
    local taken = {}
    local code
    for _ = 1, 5 do
        code = Code.new(math.random, function(one)
            return State.rooms[one] ~= nil or taken[one]
        end)
        local ok, known = Records.try("a code could not be looked up", Config.DatabaseCode, code)
        if not ok then
            return nil, "not_now"
        elseif not known and not State.rooms[code] then
            break
        end
        taken[code], code = true, nil
    end
    if not code then
        return nil, "not_now"
    end
    numbers = numbers + 1
    local room = {
        nr = numbers, code = code, terms = terms, sides = sides, state = Wire.STATE.lobby, people = {}, byWho = {}, creator = creator, made = GetGameTimer(),
        till = GetGameTimer() + room_.wait * 1000, limits = { leave = function() end },
        story = terms.story and Config.Gang.story(terms.a, terms.b) or nil,
    }
    local allowed
    allowed, why = RavenHooks.allow("WillCreate", creator.id, State.brief(room))
    if not allowed then
        return nil, why or "not_now"
    end
    --@ The database and the hook took a moment, others were asking meanwhile
    why = crowded(creator)
    if why or State.rooms[code] then
        return nil, why or "not_now"
    end
    if plan then
        room.planned, room.due, room.patience = plan.at, GetGameTimer() + math.max(0, plan.at - os.time()) * 1000, plan.wait * 1000
        room.till, room.remind = room.due, plan.remind and room.due - plan.remind * 1000 > GetGameTimer() and room.due - plan.remind * 1000 or nil
    end
    State.rooms[code] = room
    changed(room)
    RavenHooks.run("Created", creator.id, State.brief(room))
    Config.FrameworkLog("Room", ("%s : %s"):format(sides[1].name, sides[2].name), creator.id or creator.identifier, {
        { name = "Code", value = code }, { name = "Mode", value = Rules.MODES[terms.mode] }, { name = "Arena", value = Book.arena(terms.arena) }, { name = "Size", value = tostring(terms.size) },
    }, { code = code })
    ask(room)
    return code
end

local function gone(room)
    State.rooms[room.code] = nil
    changed(room, true)
end

Match.whenOver(gone)
Match.whenChanged(function(room)
    changed(room)
end)

--@ A room that did not start yet is closed
local function close(room, key)
    if State.rooms[room.code] ~= room then
        return
    end
    State.rooms[room.code] = nil
    for _, person in ipairs(room.people) do
        if person.id then
            Config.FrameworkNotify(person.id, key, "info")
            State.drop(person)
        end
    end
    changed(room, true)
end

---@param by table|nil { identifier, name }
---@return boolean done, string|nil why
function Rooms.cancel(room, by)
    if State.rooms[room.code] ~= room or room.starting then
        return false, "not_now"
    end
    if room.state == Wire.STATE.running then
        return Match.cancel(room, by)
    end
    close(room, "room_closed")
    return true
end

---@param wish integer|nil a side, open rooms need it
---@param password string|nil
---@param force boolean|nil a script says so: no password is asked
---@return integer|nil side, string|nil why
function Rooms.join(playerId, code, wish, password, force)
    local player = Config.FrameworkPlayer(playerId)
    code = Code.read(code) or ""
    local room = State.rooms[code]
    if not player or not Book.ready then
        return nil, "not_now"
    elseif not room then
        return nil, "no_room"
    elseif room.starting then
        return nil, "not_now"
    elseif State.of(playerId) or BattleCouncil.of(playerId) then
        return nil, "in_room"
    end
    local terms, before = room.terms, room.byWho[player.identifier]
    local invited = room.invited or {}
    local called = invited[player.identifier] == true
    if terms.password and not force and not called and password ~= terms.password then
        return nil, "wrong_password"
    end
    if before and before.id then
        return nil, "in_room"
    elseif before and before.banned then
        return nil, "was_removed"
    end
    local side, why = Sides.of(playerId, terms, before and before.side or wish)
    if room.state == Wire.STATE.running then
        local free = called or features.substitutes or before and features.back or side and (invited[side] or 0) > 0
        if room.decided or not free then
            return nil, "running"
        elseif BattleStands.knows(code, player.identifier) then
            return nil, "has_watched"
        end
    end
    if not side then
        return nil, why
    elseif before and before.side ~= side and room.state == Wire.STATE.running then
        return nil, "other_side"
    elseif State.count(room, side) >= terms.size then
        return nil, "side_full"
    end
    if room.creator.identifier == player.identifier and Rules.priced(terms, settings) and not Sides.above(playerId) then
        return nil, "own_points"
    end
    local allowed, state = nil, room.state
    allowed, why = RavenHooks.allow("CanJoin", playerId, State.brief(room), side)
    if not allowed then
        return nil, why or "not_now"
    end
    --@ Asking a hook or the gangs can take a moment
    if State.rooms[code] ~= room or room.state ~= state or room.starting or room.decided or State.of(playerId) or BattleCouncil.of(playerId) or State.count(room, side) >= terms.size then
        return nil, "not_now"
    elseif state == Wire.STATE.running and BattleStands.knows(code, player.identifier) then
        return nil, "has_watched"
    end
    local health = Config.FrameworkVitals(playerId)
    if health <= 0 then
        return nil, "is_down"
    end
    BattleStands.exit(playerId)
    local person = State.add(room, playerId, player.identifier, player.name(), side)
    if called then
        invited[player.identifier] = nil
    elseif (invited[side] or 0) > 0 then
        invited[side] = invited[side] - 1
    end
    if room.state == Wire.STATE.running then
        Match.welcome(room, person)
    elseif terms.auto and full(room) and not room.due and not room.counting and not room.stopped then
        room.counting = GetGameTimer() + room_.countdown * 1000
    end
    changed(room)
    if features.rates then
        CreateThread(function()
            person.rate = Records.rates({ person.who })[person.who]
            changed(room)
        end)
    end
    return side
end

---@param quit boolean they wanted to, otherwise their game is gone
function Rooms.leave(playerId, quit)
    local room, person = State.of(playerId)
    if not room then
        return false, "not_inside"
    end
    if room.flow then
        Match.leave(room, person, quit)
    else
        State.erase(room, person)
        room.counting, room.forced = nil, nil
        changed(room)
    end
    return true
end

--@ Whoever is not a member any more stays outside
---@return boolean sure false when nobody can say it right now
local function recheck(room)
    local people, sure = {}, true
    for i, person in ipairs(room.people) do
        people[i] = person
    end
    for _, person in ipairs(people) do
        local playerId = person.id
        if playerId then
            local fits, why = Sides.fits(room, playerId, person.side)
            if fits == nil then
                sure = false
            elseif not fits and person.id == playerId then
                Config.FrameworkNotify(playerId, why or "not_taken", "error")
                State.erase(room, person)
            end
        end
    end
    return sure
end

local function start(room)
    if room.starting then
        return
    end
    room.starting = true
    CreateThread(function()
        local one = recheck(room) and State.count(room, 1) > 0 and State.count(room, 2) > 0
        local ok = one and (room.forced or enough(room)) and Match.room() and Match.begin(room)
        room.starting = nil
        if State.rooms[room.code] ~= room or ok then
            return
        end
        room.counting, room.forced = nil, nil
        if not Match.room() then
            --@ Every world is taken, it waits for the next free one
            room.till, room.again = math.max(room.till, GetGameTimer() + 30000), GetGameTimer() + 30000
        end
        changed(room)
    end)
end

--@ The council stops the count, or lets it start now
---@param on boolean
function Rooms.count(room, on)
    if room.state ~= Wire.STATE.lobby or room.starting then
        return false, "not_now"
    end
    if on then
        if State.count(room, 1) == 0 or State.count(room, 2) == 0 then
            return false, "side_empty"
        end
        room.stopped, room.forced, room.counting = nil, true, GetGameTimer() + room_.countdown * 1000
    else
        room.stopped, room.counting, room.forced = true, nil, nil
    end
    changed(room)
    return true
end

local function step(room, now)
    if room.state ~= Wire.STATE.lobby or room.starting then
        return
    end
    if room.counting then
        if now >= room.counting then
            start(room)
        end
    elseif room.due then
        if room.remind and now >= room.remind then
            room.remind = nil
            ask(room)
        end
        if now >= room.due then
            room.due, room.late, room.till = nil, true, now + room.patience
            changed(room)
        end
    elseif room.late and room.terms.auto and not room.stopped and enough(room) and now >= (room.again or 0) then
        room.counting = now + room_.countdown * 1000
        changed(room)
    elseif now >= room.till then
        if room.terms.auto and not room.stopped and enough(room) then
            room.counting = now + room_.countdown * 1000
            changed(room)
        elseif State.count(room, 1) + State.count(room, 2) == 0 or not room.stopped then
            close(room, "room_empty")
        end
    elseif room.terms.auto and not room.stopped and full(room) then
        room.counting = now + room_.countdown * 1000
        changed(room)
    end
end

function Rooms.start()
    CreateThread(function()
        while true do
            local now = GetGameTimer()
            for _, room in ipairs(Rooms.all()) do
                step(room, now)
            end
            Wait(next(State.rooms) and 500 or 2000)
        end
    end)
end

--@ A player who came to the server: back into the match that still runs
function Rooms.back(playerId, identifier)
    if not features.back then
        return
    end
    for _, room in pairs(Match.running()) do
        local person = room.byWho[identifier]
        if person and person.gone and not person.quit and not room.decided and not State.of(playerId) then
            local side = Rooms.join(playerId, room.code, person.side, room.terms.password)
            if side then
                return
            end
        end
    end
end

---@param room table
---@param now integer
function Rooms.row(room, now)
    local terms, flow = room.terms, room.flow
    local lobby = room.state == Wire.STATE.lobby
    local a, b = State.count(room, 1), State.count(room, 2)
    return Wire.room.pack({
        code = room.code, state = room.state, mode = terms.mode, arena = terms.arena, size = terms.size, need = terms.need, a = Wire.side.pack(room.sides[1]), b = Wire.side.pack(room.sides[2]),
        countA = a, countB = b, scoreA = flow and flow.score[1] or 0, scoreB = flow and flow.score[2] or 0, round = flow and flow.round or 0, password = terms.password ~= nil or nil,
        left = lobby and math.max(0, (room.counting or room.till) - now) or nil, counting = lobby and (room.counting ~= nil or room.stopped and 2) or nil, time = terms.time, field = terms.field,
        base = terms.base, final = terms.final, weapons = terms.weapons, locker = terms.locker, revives = terms.revives, friendly = terms.friendly,
        story = room.story and { room.story.name, room.story.scoreA, room.story.scoreB } or nil, win = terms.win, draw = terms.draw, lose = terms.lose, rank = terms.rank,
        enough = Rules.enough(terms, room_.enough), paused = flow and flow.paused or nil, kit = terms.kit, planned = lobby and room.due and select(2, BattleCalendar.parts(room.planned)) or nil,
        stands = not lobby and BattleStands.open(room.code) or nil,
    })
end

return Rooms
