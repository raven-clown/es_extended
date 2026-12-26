--@ What other scripts on the server can use, see README

local State, Rooms, Match, Buffs, Council, Chat = BattleState, BattleRooms, BattleMatch, BattleBuffs, BattleCouncil, BattleChat

local function id(playerId)
    return math.tointeger(tonumber(playerId))
end

---@return boolean true while a match has them, not in a room that still waits
exports("isInMatch", function(playerId)
    return State.inside(id(playerId)) ~= nil
end)

---@param who number|string a player id, or the code of a room
---@return table|nil { code, state, mode, arena, size, need, a, b, scoreA, scoreB, round, side, alive, people }
exports("getRoom", function(who)
    local room, person = nil, nil
    if type(who) == "string" and not id(who) then
        room = State.rooms[BattleCode.read(who) or ""]
    else
        room, person = State.of(id(who))
    end
    if not room then
        return nil
    end
    local out = State.brief(room)
    out.side, out.alive, out.people = person and person.side, person and person.alive, {}
    for _, other in ipairs(room.people) do
        if other.id then
            out.people[#out.people + 1] = { id = other.id, side = other.side, alive = other.alive, inside = other.here }
        end
    end
    return out
end)

---@return table[] every room
exports("getRooms", function()
    local out = {}
    for i, room in ipairs(Rooms.all()) do
        out[i] = State.brief(room)
    end
    return out
end)

--@ The same options as the page: { mode, a, b, arena, size, need, time, field, base, final, weapons, locker, revives, auto, call, friendly, limits, password }.
--@ mode is "gangs", "citizens" or "open", arena a name of Config.Arenas, limits { [weapon name] = most }
---@param name string|nil who does it, for the history
---@return string|false code, string|nil why
exports("createRoom", function(options, name)
    if type(options) ~= "table" then
        return false, "bad_room"
    end
    local raw = {}
    for key, value in pairs(options) do
        raw[key] = value
    end
    for i, mode in ipairs(BattleRules.MODES) do
        raw.mode = raw.mode == mode and i or raw.mode
    end
    for i, arena in ipairs(BattleBook.settings.arenas) do
        raw.arena = raw.arena == arena.name and i or raw.arena
    end
    if type(raw.limits) == "table" then
        local limits = {}
        for i, weapon in ipairs(BattleBook.settings.weapons.list) do
            limits[i] = raw.limits[weapon.name]
        end
        raw.limits = limits
    end
    local code, why = Rooms.create(raw, { identifier = "", name = type(name) == "string" and name:sub(1, 100) or GetInvokingResource() or GetCurrentResourceName() })
    return code or false, why
end)

---@param side integer|nil only open rooms need it
---@return integer|false side, string|nil why
exports("joinRoom", function(playerId, code, side)
    local got, why = Rooms.join(id(playerId), code, side, nil, true)
    return got or false, why
end)

---@return boolean ok, string|nil why
exports("leaveRoom", function(playerId)
    return Rooms.leave(id(playerId), true)
end)

---@return boolean ok, string|nil why
exports("cancelRoom", function(code)
    local room = State.rooms[BattleCode.read(code) or ""]
    if not room then
        return false, "no_room"
    end
    return Rooms.cancel(room, { identifier = "", name = GetInvokingResource() or "" })
end)

---@param on boolean
---@return boolean ok, string|nil why
exports("pauseMatch", function(code, on)
    local room = State.rooms[BattleCode.read(code) or ""]
    if not room or not room.flow then
        return false, "no_room"
    end
    return Match.pause(room, on ~= false, { identifier = "", name = GetInvokingResource() or "" })
end)

--@ Council mode for somebody. They need the same rights as in the page
---@return boolean ok, string|nil why
exports("enterCouncil", function(playerId, code)
    return Council.enter(id(playerId), BattleCode.read(code))
end)

---@return boolean ok, string|nil why
exports("leaveCouncil", function(playerId)
    return Council.exit(id(playerId))
end)

---@return string|nil code of the match somebody watches in council mode
exports("getCouncil", function(playerId)
    local room = Council.of(id(playerId))
    return room and room.code or nil
end)

--@ What the council can put right in a match that runs. raise, spawn, arm, remove, swap and bring are about a person,
--@ time takes seconds, score "2:1", limits { [weapon name] = most }. remove, score, replay and cancel need a reason
---@param who number|string|nil a player id, or the identifier of somebody who was in the match
---@return boolean ok, string|nil why
exports("correct", function(code, name, who, value, reason)
    local room = State.rooms[BattleCode.read(code) or ""]
    if not room then
        return false, "no_room"
    end
    local place = nil
    for _, person in ipairs(room.people) do
        if who ~= nil and (person.who == who or person.id and person.id == id(who)) then
            place = person.place
        end
    end
    if name == "limits" and type(value) == "table" then
        local limits, now = {}, room.nextLimits or room.terms.limits
        for i, weapon in ipairs(BattleBook.settings.weapons.list) do
            limits[i] = value[weapon.name] or now[i]
        end
        value = limits
    end
    return Council.correct(room, name, place, value, reason, { identifier = "", name = GetInvokingResource() or GetCurrentResourceName() })
end)

--@ What players asked the council and nobody finished yet
---@param code string|nil only of this match
---@return table[] { id, code, name, side, round, text, by }
exports("getReports", function(code)
    return Chat.open(code and (BattleCode.read(code) or "") or nil)
end)

---@param name string from Config.Buffs
---@param seconds number|nil
---@return boolean ok, string|nil why
exports("setBuff", function(playerId, name, seconds)
    return Buffs.set(id(playerId), name, seconds)
end)

---@return boolean ok, string|nil why
exports("clearBuff", function(playerId, name)
    return Buffs.clear(id(playerId), name)
end)
