BattleReplay = {}

--@ Writes down where everybody stands during a round, for the best moment that is shown again after the match

local Replay, Book, State, Play = BattleReplay, BattleBook, BattleState, BattlePlay

local settings <const> = Book.settings.memory.play

--@ Set for the time of one call, so no function is made every 200 ms
local present = nil

local function fill(out)
    local n = 0
    for _, person in ipairs(present) do
        local at = Config.FrameworkPlace(person.id)
        if at then
            out[n + 1], out[n + 2], out[n + 3], out[n + 4], out[n + 5] = person.place, at.x, at.y, at.z, at.h % 360 + (person.alive and 0 or Play.DOWN)
            n = n + 5
        end
    end
    return n
end

function Replay.begin(room)
    room.play = settings and Play.new(settings) or nil
end

function Replay.start(room)
    if room.play then
        room.play.start(room.flow.round)
    end
end

function Replay.step(room, now)
    if room.play then
        present = State.present(room)
        room.play.frame(now, fill)
        room.play.step(now)
    end
end

function Replay.kill(room, killer, victim, weapon, now)
    if room.play and killer then
        room.play.deed(now, killer.place, Play.KIND.kill, victim.place, weapon)
    end
end

function Replay.revive(room, by, target, now)
    if room.play then
        room.play.deed(now, by.place, Play.KIND.revive, target.place)
    end
end

--@ The round is over
---@param side integer
---@param out boolean the other side has nobody left
---@param standing table[] who of the side still stands
---@param size integer how many of them started
function Replay.finish(room, side, out, standing, size, now)
    if not room.play then
        return
    end
    local kills = room.tally.kills
    local last = out and kills[#kills] or nil
    local closer = last and last.round == room.flow.round and last.killer and room.byWho[last.killer] or nil
    closer = closer and closer.side == side and closer.place or nil
    room.play.finish(now, closer, size > 1 and #standing == 1 and standing[1].place or nil)
end

function Replay.takeBack(room, number)
    if room.play then
        room.play.takeBack(number)
    end
end

--@ The best moment as it travels. people = { { place, x, y, z, h, ... }, ... } in whole numbers from the middle
---@return table|nil { who, round, span, length, x, y, z, steps, people, deeds, clutch, again }
function Replay.best(room)
    local best = room.play and room.play.best()
    room.play = nil
    if not best or best.worth < settings.least then
        return nil
    end
    local way = best.ways[1]
    local middle = nil
    for i = 1, #way, 4 do
        middle = middle or way[i] and { x = way[i], y = way[i + 1], z = way[i + 2] } or nil
    end
    if middle and settings.again then
        middle = { x = math.floor(middle.x), y = math.floor(middle.y), z = math.floor(middle.z) }
    end
    if not middle then
        return nil
    end
    local people, deeds = {}, {}
    for i, place in ipairs(best.places) do
        people[i] = { place, settings.again and Play.pack(best.ways[i], middle) or nil }
    end
    for i, deed in ipairs(best.deeds) do
        deeds[i] = { deed.at, deed.kind, deed.place, deed.weapon }
    end
    return {
        who = best.who, round = best.round, span = best.span, length = best.length, x = middle.x, y = middle.y, z = middle.z, steps = settings.again and best.steps or nil, people = people, deeds = deeds,
        clutch = best.clutch, again = settings.again,
    }
end

return Replay
