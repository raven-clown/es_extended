BattleLive = {}

--@ What players in a match see. Only changes are sent, and nobody gets numbers of the other side unless Config.Enemies says so

local Live, Book, State, Wire = BattleLive, BattleBook, BattleState, BattleWire

local features <const>, settings <const> = Book.features, Book.settings
local enemies <const> = settings.enemies

--@ Bytes a second
local LATENT <const> = 40000

--@ { [playerId] = { [place] = version } } of everybody who holds the key of the table
local lookers = {}

local function rowOf(person)
    return Wire.person.pack({ place = person.place, id = person.id, side = person.side, name = person.name, out = not person.alive or nil, gone = person.gone or nil, rate = person.rate or nil })
end

--@ Somebody came, left or changed
function Live.person(room, person)
    State.tell(room, nil, "raven_battleworld:people", { rowOf(person) })
end

--@ paused is 0, 1 or 2 while it counts down again
local function phaseOf(room, now)
    local flow = room.flow
    local last = flow.rounds[#flow.rounds]
    return {
        flow.phase, flow.left(now), flow.round, flow.score[1], flow.score[2], flow.paused and (flow.resumes and 2 or 1) or 0, flow.deciding(),
        last and last.winner or 0, last and last.how or 0, flow.winner or -1, flow.walkover, flow.resumes and flow.resumes - now or 0, last and last.seconds or 0,
    }
end

---@param person table|nil only for this one
function Live.phase(room, now, person)
    local message = phaseOf(room, now)
    if person then
        TriggerClientEvent("raven_battleworld:phase", person.id, message)
    else
        State.tell(room, nil, "raven_battleworld:phase", message)
    end
end

--@ A match as it stands, for somebody who sees it for the first time
local function whole(room, now, place, side)
    local terms, rows = room.terms, {}
    for i, other in ipairs(room.people) do
        rows[i] = rowOf(other)
    end
    return {
        code = room.code, place = place, side = side, arena = terms.arena, size = terms.size, need = terms.need, time = terms.time, locker = terms.locker, revives = terms.revives,
        weapons = terms.weapons, kit = terms.kit, limits = terms.limits, friendly = terms.friendly, a = Wire.side.pack(room.sides[1]), b = Wire.side.pack(room.sides[2]), people = rows,
        phase = phaseOf(room, now),
    }
end

--@ Everything somebody needs who comes in
function Live.enter(room, person, now)
    TriggerClientEvent("raven_battleworld:enter", person.id, whole(room, now, person.place, person.side))
    Live.whole(room, person)
end

--@ The same for council mode, which sees both sides
---@param viewer table { id, all = true }
function Live.watch(room, viewer, now)
    State.send(viewer, "raven_battleworld:watch", whole(room, now, 0, 1))
    Live.whole(room, viewer)
    if not viewer.note then
        lookers[viewer.id] = { all = true, hands = {} }
    end
    Live.stats(room, viewer)
end

--@ Whether somebody sees health, armour or buffs of a person
local function sees(viewer, person, what)
    return viewer.all or viewer.side == person.side or enemies[what]
end

--@ Health and armour of everybody they may see, for somebody who comes in
function Live.whole(room, viewer)
    local list = {}
    for _, person in ipairs(room.people) do
        if person.here then
            local health, armour = sees(viewer, person, "health"), sees(viewer, person, "armour")
            if health or armour then
                list[#list + 1] = Wire.vitals(person.place, health and person.health or 0, armour and person.armour or 0)
            end
        end
    end
    if #list > 0 then
        State.send(viewer, "raven_battleworld:live", list)
    end
end

--@ Health and armour that moved a step since the last time
function Live.vitals(room)
    local own, other = { {}, {} }, { {}, {} }
    for _, person in ipairs(room.people) do
        if person.here then
            local value = Wire.vitals(person.place, person.health, person.armour)
            if value ~= person.sent then
                person.sent = value
                local list = own[person.side]
                list[#list + 1] = value
                if enemies.health or enemies.armour then
                    list = other[person.side]
                    list[#list + 1] = Wire.vitals(person.place, enemies.health and person.health or 0, enemies.armour and person.armour or 0)
                end
            end
        end
    end
    for side = 1, 2 do
        if #own[side] > 0 then
            State.tell(room, side, "raven_battleworld:live", own[side])
        end
        if #other[side] > 0 then
            State.tell(room, 3 - side, "raven_battleworld:live", other[side])
        end
    end
    if (room.tape or room.viewers and next(room.viewers)) and #own[1] + #own[2] > 0 then
        local all = table.move(own[1], 1, #own[1], 1, {})
        State.show(room, "raven_battleworld:live", table.move(own[2], 1, #own[2], #all + 1, all))
    end
end

---@param kill table from the tally
---@param ring boolean the ring did it
function Live.kill(room, kill, ring)
    local killer, victim = kill.killer and room.byWho[kill.killer], room.byWho[kill.victim]
    local assists = {}
    for i, who in ipairs(kill.assists) do
        assists[i] = room.byWho[who].place
    end
    State.tell(room, nil, "raven_battleworld:kill", { killer and killer.place or 0, victim.place, kill.weapon or 0, ring, kill.head, #assists > 0 and assists or nil })
end

--@ Somebody stands again
---@param by table|nil
function Live.up(room, person, by)
    State.tell(room, nil, "raven_battleworld:upright", person.place, by and by.place or 0)
end

function Live.ready(room)
    local counts, all = { 0, 0 }, { 0, 0 }
    for _, person in ipairs(State.present(room)) do
        all[person.side] = all[person.side] + 1
        counts[person.side] = counts[person.side] + (person.ready and 1 or 0)
    end
    State.tell(room, nil, "raven_battleworld:ready", counts[1], all[1], counts[2], all[2])
end

--@ Codes of the weapons somebody is shown with
local function arms(room, person, own)
    local out = {}
    for code, one in pairs(room.tally.total(person.who).weapons) do
        if one.kills > 0 or (own or enemies.weapons) and one.rounds > 0 then
            out[#out + 1] = code
        end
    end
    table.sort(out)
    return #out > 0 and out or nil
end

local function statsOf(room, person, own)
    local total = room.tally.total(person.who)
    return Wire.stats.pack({
        place = person.place, kills = total.kills, deaths = total.deaths, assists = total.assists, revives = total.revives, damage = math.floor(total.damage + 0.5), arms = arms(room, person, own),
    })
end

---@param on boolean
function Live.look(playerId, on)
    if lookers[playerId] and lookers[playerId].all then
        return
    elseif on and features.table then
        if not lookers[playerId] then
            lookers[playerId] = {}
            local room, person = State.inside(playerId)
            if room then
                Live.stats(room, person)
            end
        end
    else
        lookers[playerId] = nil
    end
end

--@ What is in the hands, council mode shows it next to the names
local function hands(room, viewer, seen)
    local out = {}
    for _, person in ipairs(room.people) do
        local code = person.here and person.hand or 0
        if (seen[person.place] or 0) ~= code then
            seen[person.place] = code
            out[#out + 1] = Wire.hand(person.place, code)
        end
    end
    if #out > 0 then
        State.send(viewer, "raven_battleworld:hands", out)
    end
end

--@ The numbers that changed, for whoever looks at the table
---@param only table|nil one person or viewer
function Live.stats(room, only)
    local rows, viewers = { {}, {}, {} }, only and { only } or State.present(room)
    for _, viewer in pairs(not only and room.viewers or {}) do
        viewers[#viewers + 1] = viewer
    end
    if not only and room.tape then
        viewers[#viewers + 1] = room.tape
    end
    for _, viewer in ipairs(viewers) do
        --@ The tape remembers by itself what is on it
        local seen = viewer.note and viewer.seen or not viewer.note and lookers[viewer.id]
        if seen then
            local out = {}
            for _, person in ipairs(room.people) do
                if seen[person.place] ~= person.version then
                    seen[person.place] = person.version
                    local cache = rows[viewer.all and 3 or viewer.side]
                    cache[person.place] = cache[person.place] or statsOf(room, person, viewer.all or person.side == viewer.side)
                    out[#out + 1] = cache[person.place]
                end
            end
            if #out > 0 then
                State.send(viewer, "raven_battleworld:stats", out)
            end
            if viewer.all then
                hands(room, viewer, seen.hands)
            end
        end
    end
end

---@param finale table { people = persons in order, mvp, awards, points } see server/match.lua
function Live.finale(room, person)
    local finale, rows = room.finale, {}
    for i, who in ipairs(finale.order) do
        local other, total, award = room.byWho[who], room.tally.total(who), finale.awards[who]
        rows[i] = Wire.last.pack({
            place = other.place, id = other.id, side = other.side, name = other.name, kills = total.kills, deaths = total.deaths, assists = total.assists, revives = total.revives,
            damage = math.floor(total.damage + 0.5), arms = arms(room, other, true), mvp = who == finale.mvp or nil, award = award and award.award or nil, value = award and award.value or nil,
            points = finale.each[who] or 0, gone = other.gone or nil,
        })
    end
    local rounds = {}
    for i, round in ipairs(room.flow.rounds) do
        rounds[i] = { round.winner, round.how, round.seconds }
    end
    local worth, story = finale.worth, room.story
    State.send(person, "raven_battleworld:final", {
        winner = room.flow.winner, walkover = room.flow.walkover, a = room.flow.score[1], b = room.flow.score[2], people = rows, rounds = rounds, ranked = worth.ranked, pointsA = worth.a,
        pointsB = worth.b, story = worth.story > 0 and { story.name, story.scoreA, story.scoreB, worth.storyA, worth.storyB } or nil, seconds = finale.seconds,
        play = finale.play and finale.play.seconds or nil,
    })
end

--@ The best moment is a few kilobytes and has time until the big screens are over, so it does not go all at once
---@param play table from BattleReplay.best
function Live.play(room, play)
    for _, person in ipairs(State.present(room)) do
        TriggerLatentClientEvent("raven_battleworld:play", person.id, LATENT, play)
    end
end

function Live.leave(playerId)
    lookers[playerId] = nil
end

return Live
