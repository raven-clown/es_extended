BattleState = {}

--@ Every room there is, and which one a player is in
--@
--@ room = { code, terms, state, sides = { side, side }, people = { [place] = person }, byWho = { [identifier] = person }, creator, made, till, counting, stopped,
--@   id, world, flow, tally, limits, story, finale, viewers = { [player id] = viewer } of council mode, tape = one viewer more, see server/stands.lua, invited = { [identifier or side] = true or count } }
--@ person = { place, id, who, name, side, here, waiting, gone, quit, alive, health, armour, hand, version, ready, votes, saved, ... }, id is nil while they are not on
--@   the server, here is true while the match has their body

local State, Book, Wire = BattleState, BattleBook, BattleWire

State.rooms = {}
local where = {}

---@return table|nil room, table|nil person
function State.of(playerId)
    local entry = where[playerId]
    if entry then
        return entry.room, entry.person
    end
end

--@ Only when the match has their body
function State.inside(playerId)
    local entry = where[playerId]
    if entry and entry.person.here then
        return entry.room, entry.person
    end
end

---@return table person
function State.add(room, playerId, identifier, name, side)
    local person = room.byWho[identifier]
    if not person then
        local place = #room.people + 1
        person = { place = place, who = identifier, version = 0, health = 0, armour = 0, buffs = {} }
        room.people[place], room.byWho[identifier] = person, person
    end
    person.id, person.name, person.side = playerId, name, side
    person.gone, person.quit, person.waiting, person.here, person.alive = false, false, false, false, false
    where[playerId] = { room = room, person = person }
    return person
end

--@ Their game is gone, or they left. The match keeps what they did
function State.drop(person)
    if person.id then
        where[person.id] = nil
    end
    person.id, person.here, person.alive, person.waiting, person.arms, person.lost = nil, false, false, false, nil, nil
end

--@ Somebody who left a room that did not start yet never was in it
function State.erase(room, person)
    State.drop(person)
    room.byWho[person.who] = nil
    table.remove(room.people, person.place)
    for place, other in ipairs(room.people) do
        other.place = place
    end
end

--@ Everybody whose body the match has
---@param side integer|nil only this one
---@return table[]
function State.present(room, side)
    local out = {}
    for _, person in ipairs(room.people) do
        if person.here and (not side or person.side == side) then
            out[#out + 1] = person
        end
    end
    return out
end

--@ People who take a place of a side, also the ones who come in with the next break
function State.count(room, side)
    local count = 0
    for _, person in ipairs(room.people) do
        if person.id and person.side == side then
            count = count + 1
        end
    end
    return count
end

---@return table[] of one side that still stands
function State.standing(room, side)
    local out = {}
    for _, person in ipairs(room.people) do
        if person.here and person.alive and person.side == side then
            out[#out + 1] = person
        end
    end
    return out
end

local function brief(side)
    return { id = side.id, name = side.name, tag = side.tag }
end

--@ A room for hooks, events and exports
---@return table { code, state, mode, arena, size, need, a, b, scoreA, scoreB, round }
function State.brief(room)
    local flow, terms = room.flow, room.terms
    return {
        code = room.code, state = room.state == Wire.STATE.running and "running" or "lobby", mode = BattleRules.MODES[terms.mode], arena = Book.arena(terms.arena), size = terms.size,
        need = terms.need, a = brief(room.sides[1]), b = brief(room.sides[2]), scoreA = flow and flow.score[1] or 0, scoreB = flow and flow.score[2] or 0, round = flow and flow.round or 0,
    }
end

--@ Without a side it also goes to whoever is in council mode there
---@param event string
---@param side integer|nil
function State.tell(room, side, event, ...)
    if not side then
        State.show(room, event, ...)
    end
    for _, person in ipairs(room.people) do
        if person.here and (not side or person.side == side) then
            TriggerClientEvent(event, person.id, ...)
        end
    end
end

--@ Only to whoever is in council mode there, and onto the tape for the people outside
function State.show(room, event, ...)
    for playerId in pairs(room.viewers or {}) do
        TriggerClientEvent(event, playerId, ...)
    end
    if room.tape then
        room.tape.note(event, ...)
    end
end

--@ To one person or viewer. The tape of server/stands.lua is one as well
---@param viewer table { id } or { note }
function State.send(viewer, event, ...)
    if viewer.note then
        viewer.note(event, ...)
    else
        TriggerClientEvent(event, viewer.id, ...)
    end
end

--@ The how-manieth of their side somebody is, for the place in a base
---@return integer
function State.index(room, person)
    for i, other in ipairs(State.present(room, person.side)) do
        if other == person then
            return i
        end
    end
    return 1
end

return State
