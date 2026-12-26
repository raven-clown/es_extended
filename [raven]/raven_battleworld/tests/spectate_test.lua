load_module("raven_battleworld/tests/world.lua")
local W = _G.W

local PHASE, T
local DELAY <const> = 30

local function fresh(change, hooks)
    W.fresh()
    W.hooks = hooks
    W.boot(change)
    W.hooks = nil
    PHASE, T = BattleFlow.PHASE, BattleWire.TAPE
end

local function calm()
    eq(W.errors, {}, "mistakes in threads")
end

--@ Two gangs fight, 900 is of the council, 700 has nothing to do with any of them
local function begin(options)
    local terms = { need = 3, mode = 1, a = 1, b = 2 }
    for key, value in pairs(options or {}) do
        terms[key] = value
    end
    W.gang(1, "North")
    W.gang(2, "South")
    local code = W.room(2, terms)
    for _, id in ipairs({ 1, 2, 101, 102 }) do
        W.enter(id, "char" .. id, { gang = id > 100 and 2 or 1 })
        W.act(id, "join", code)
    end
    W.till(code, PHASE.base)
    W.enter(700, "visitor", { at = { 5.0, 6.0, 7.0 } })
    return code
end

--@ Rows of one kind somebody got, with their time of arrival
local function rows(id, code)
    local out = {}
    for _, message in ipairs(W.sent) do
        if message.to == id and (message.name == "raven_battleworld:tape" or message.name == "raven_battleworld:seat") then
            for _, row in ipairs(message.args[1]) do
                if row[2] == code then
                    out[#out + 1] = { row = row, at = message.at }
                end
            end
        end
    end
    return out
end

local function direct(id)
    local n = 0
    for _, message in ipairs(W.sent) do
        local name = message.name:match(":(%a+)$")
        n = n + (message.to == id and (T[name] or name == "enter") and 1 or 0)
    end
    return n
end

test("the tape plays everything later, and somebody new starts with the last whole match", function()
    fresh()
    local tape = BattleTape.new(1000, 5000)
    eq({ tape.wants(0), tape.left(0), tape.start(0) }, { true, 1000, nil })
    tape.whole(0, { { 0, 1, "all" } })
    eq({ tape.wants(4999), tape.wants(5000), tape.left(400) }, { false, true, 600 })
    tape.note(100, 4, "a")
    local way = tape.way(200, 13)
    way[3] = "filled later"
    tape.note(300, 4, "b", nil, 7)
    eq(tape.due(999), {})
    eq(tape.start(999), nil)
    eq(tape.due(1000), {})
    eq(tape.start(1000), { { 0, 1, "all" } })
    eq(tape.due(1250), { { 150, 4, "a" }, { 50, 13, "filled later" } })
    eq(tape.start(1250), { { 250, 1, "all" }, { 150, 4, "a" }, { 50, 13, "filled later" } })
    eq(tape.due(1300)[1][5], 7)
    --@ Old ways help nobody, everything else counts
    eq(tape.start(3500), { { 2500, 1, "all" }, { 2400, 4, "a" }, { 2200, 4, "b", nil, 7 } })
    tape.whole(5000, { { 0, 1, "again" } })
    eq(tape.size(), 5)
    eq(tape.due(6000), {})
    eq({ tape.size(), tape.start(6000)[1][3] }, { 1, "again" })
    tape.note(6100, 4, "c")
    tape.finish()
    tape.note(6200, 4, "never")
    eq(tape.done(), false)
    eq(#tape.due(7100), 1)
    eq(tape.done(), true)
end)

test("a way is smooth between its steps, does not fly across the map, and ends", function()
    fresh()
    local trail = BattleTape.trail()
    eq(trail.at(0), nil)
    trail.add(100, 0, 0, 10, 350, false)
    trail.add(300, 1, 0, 10, 10, false)
    trail.add(200, 50, 50, 50, 0, false)
    eq(trail.at(50), nil)
    local x, y, z, h, speed, down = trail.at(200)
    eq({ x, y, z, h, math.floor(speed + 0.5), down }, { 0.5, 0.0, 10.0, 0.0, 5, false })
    trail.add(500, 1, 0, 10, 10, true)
    trail.add(700, 90, 0, 10, 10, true)
    eq({ select(6, trail.at(400)), (trail.at(690)) }, { false, 1 })
    eq({ (trail.at(700)), (select(5, trail.at(700))) }, { 90, 0 })
    eq((trail.at(2100)), 90)
    eq(trail.at(2300), nil)
    --@ Somebody who was away for a while is not dragged over the ground
    trail.add(9000, 5, 0, 10, 10, false)
    eq({ (trail.at(5000)), (trail.at(9000)) }, { nil, 5 })
end)

test("nobody sees anything before the time is over, and then it is exactly that late", function()
    fresh()
    local code = begin()
    W.act(700, "sit", code)
    eq({ W.said(700), W.last("seat", 700) }, { "show_soon", nil })
    W.seconds(DELAY)
    W.act(700, "sit", code)
    local seat = W.last("seat", 700)
    eq({ seat[3], seat[1][1][2], BattleStands.of(700).code }, { DELAY, T.watch, code })
    W.till(code, PHASE.fight)
    W.players[1].coords = vector3(W.players[1].coords.x + 9, W.players[1].coords.y, W.players[1].coords.z)
    local killed = GetGameTimer()
    W.kill(1, 101)
    eq(#rows(700, T.kill), 0)
    W.seconds(DELAY - 1)
    eq(#rows(700, T.kill), 0)
    W.seconds(4)
    local kills = rows(700, T.kill)
    eq(#kills, 1)
    eq(kills[1].at - killed >= DELAY * 1000 and kills[1].at - killed <= DELAY * 1000 + 3000, true)
    --@ Nothing comes to them any other way, and nobody in the match gets the tape
    eq({ direct(700), W.count("tape", 1), W.count("seat", 1) }, { 0, 0, 0 })
    --@ Their body stays where it was, in the world everybody is in
    eq({ W.players[700].coords.x, W.players[700].bucket }, { 5.0, 0 })
    calm()
end)

test("whoever asks in the moment it begins is not left with half a seat", function()
    for steps = 2, 5 do
        fresh(function(config)
            config.Spectate.steps = steps
        end)
        local code = begin()
        for _ = 1, 4000 do
            W.act(700, "sit", code)
            W.run(10)
            if W.count("seat", 700) > 0 or #W.errors > 0 then
                break
            end
        end
        eq({ W.count("seat", 700), W.call(W.out.getSpectated, 700) }, { 1, code })
        calm()
    end
end)

test("a tape that breaks is let go, and the match goes on without it", function()
    fresh()
    local code = begin()
    local room, look = BattleState.rooms[code], Config.FrameworkVitals
    eq(room.tape ~= nil, true)
    local place = BattlePlay.DOWN
    BattlePlay.DOWN = nil
    for _, person in ipairs(room.people) do
        person.alive = false
    end
    W.seconds(1)
    BattlePlay.DOWN, Config.FrameworkVitals = place, look
    eq({ room.tape, #W.call(W.out.getSpectators, code), #W.console > 0 }, { nil, 0, true })
end)

test("the ways are where everybody was", function()
    fresh()
    local code = begin()
    W.till(code, PHASE.fight)
    W.seconds(DELAY + 2)
    W.act(700, "sit", code)
    W.sent = {}
    W.seconds(3)
    local middle, found = BattleStands.of(700).middle, rows(700, T.way)
    eq(#found >= 2, true)
    local row = found[1].row
    eq(#row - 2, 4)
    local frame = row[3]
    eq({ frame[1] < 300, (#frame - 1) % 5 }, { true, 0 })
    for i = 2, #frame, 5 do
        local person = BattleState.rooms[code].people[frame[i]]
        local at = W.players[person.id].coords
        if math.abs(middle.x + frame[i + 1] / 100 - at.x) > 60 then
            error("somebody is somewhere else")
        end
    end
    calm()
end)

test("whoever belongs to a side, is in the match or was in it does not watch", function()
    fresh()
    local code = begin({ need = 2 })
    W.enter(701, "member", { gang = 1 })
    W.enter(702, "other", { gang = 2 })
    W.enter(703, "boss", { gang = 1, admin = true })
    W.seconds(DELAY + 5)
    for _, id in ipairs({ 701, 702, 703 }) do
        W.act(id, "sit", code)
        eq({ id, W.said(id), W.count("seat", id) }, { id, "own_match", 0 })
    end
    W.act(1, "sit", code)
    eq(W.count("seat", 1), 0)
    --@ They left, and their gang as well
    W.act(1, "leave")
    W.seconds(2)
    W.players[1].gang = nil
    W.act(1, "sit", code)
    eq({ W.said(1), W.count("seat", 1) }, { "own_match", 0 })
    --@ Nobody can say it right now
    W.loading = true
    W.act(700, "sit", code)
    eq(W.count("seat", 700), 0)
    W.loading = false
    W.act(700, "sit", code)
    eq(W.count("seat", 700), 1)
    calm()
end)

test("what else keeps somebody out", function()
    fresh(function(config)
        config.Spectate.most = 1
    end, function(hooks)
        hooks.CanSpectate = function(playerId, match)
            eq({ match.scoreA, match.mode }, { nil, "gangs" })
            return playerId ~= 705, "too_far"
        end
    end)
    local code = begin()
    W.seconds(DELAY + 5)
    W.enter(701, "down", { health = 0 })
    W.act(701, "sit", code)
    eq(W.said(701), "is_down")
    W.enter(702, "driver")
    W.players[702].vehicle = 55
    W.act(702, "sit", code)
    eq(W.said(702), "in_vehicle")
    W.enter(705, "hooked")
    W.act(705, "sit", code)
    eq(W.said(705), "too_far")
    W.act(700, "sit", "AAAAA")
    eq(W.said(700), "no_show")
    W.act(700, "sit", code)
    W.act(700, "sit", code)
    eq(W.count("seat", 700), 1)
    W.enter(706, "late")
    W.act(706, "sit", code)
    eq(W.said(706), "stands_full")
    W.act(700, "rise")
    eq({ W.count("unseat", 700), BattleStands.of(700) }, { 1, nil })
    W.act(706, "sit", code)
    eq(W.count("seat", 706), 1)
    --@ Whoever is nobody any more
    W.client(9999, "do", BattleWire.DO.sit, code)
    W.client(706, "do", BattleWire.DO.sit, { code })
    calm()
end)

test("a room can turn it off, and the config for everybody", function()
    fresh()
    local code = begin({ spectate = false })
    W.seconds(DELAY + 5)
    W.act(700, "sit", code)
    eq({ W.said(700), BattleState.rooms[code].tape, BattleRooms.row(BattleState.rooms[code], 0)[34] }, { "no_show", nil, nil })
    fresh(function(config)
        config.Features.spectate = false
    end)
    code = begin({ spectate = true })
    eq({ BattleState.rooms[code].terms.spectate, BattleState.rooms[code].tape }, { false, nil })
    W.act(700, "sit", code)
    eq(W.said(700), "off")
    fresh(function(config)
        config.Spectate.usual = false
    end)
    code = begin()
    eq(BattleState.rooms[code].tape, nil)
    fresh()
    code = begin()
    eq(BattleWire.room.unpack(BattleRooms.row(BattleState.rooms[code], 0)).stands, true)
    calm()
end)

test("whoever joins a side, goes down or leaves the server does not watch on", function()
    fresh()
    local code = begin()
    W.seconds(DELAY + 5)
    for id = 701, 703 do
        W.enter(id, "watcher" .. id)
        W.act(id, "sit", code)
        eq(W.count("seat", id), 1)
    end
    W.players[701].gang = 1
    W.players[702].health = 0
    W.quit(703)
    W.seconds(6)
    eq({ W.count("unseat", 701), W.count("unseat", 702), BattleStands.of(703), BattleStands.viewers(code) }, { 1, 1, nil, {} })
    --@ The gangs start again. That says nothing
    W.act(700, "sit", code)
    W.loading = true
    W.seconds(12)
    W.loading = false
    eq(BattleStands.viewers(code), { 700 })
    calm()
end)

test("one thing at a time: a room, council mode or the stands", function()
    fresh()
    local code = begin()
    W.seconds(DELAY + 5)
    W.act(900, "sit", code)
    eq(W.count("seat", 900), 1)
    W.act(900, "watch", code)
    W.seconds(1)
    eq({ BattleStands.of(900), BattleCouncil.of(900) ~= nil }, { nil, true })
    W.act(900, "sit", code)
    eq({ W.said(900), W.count("seat", 900) }, { "in_room", 1 })
    --@ Another room takes them
    W.act(700, "sit", code)
    local open = W.call(W.out.createRoom, { mode = "open", size = 2, arena = 1 })
    W.act(700, "join", open, 1)
    eq({ BattleStands.of(700), BattleState.of(700).code, W.count("unseat", 700) }, { nil, open, 1 })
    calm()
end)

test("whoever watched a match does not come into it", function()
    fresh()
    for id = 1, 5 do
        W.enter(id, "char" .. id)
    end
    W.enter(700, "visitor")
    local code = W.room(3, { need = 5 })
    for id = 1, 4 do
        W.act(id, "join", code, id % 2 + 1)
    end
    W.act(900, "go", code)
    W.till(code, PHASE.base)
    W.seconds(DELAY + 5)
    W.act(700, "sit", code)
    W.act(700, "rise")
    W.act(700, "join", code, 1)
    eq({ W.said(700), BattleState.of(700) }, { "has_watched", nil })
    W.act(5, "join", code, 1)
    eq(BattleState.of(5).code, code)
    calm()
end)

test("whoever starts to watch while a hook thinks about it does not come into the match", function()
    fresh(nil, function(hooks)
        hooks.CanJoin = function(playerId)
            if playerId == 700 then
                Wait(500)
            end
            return true
        end
    end)
    for id = 1, 4 do
        W.enter(id, "char" .. id)
    end
    W.enter(700, "visitor")
    local code = W.room(3, { need = 5 })
    for id = 1, 4 do
        W.act(id, "join", code, id % 2 + 1)
    end
    W.act(900, "go", code)
    W.till(code, PHASE.base)
    W.seconds(DELAY + 5)
    W.act(700, "join", code, 1)
    W.act(700, "sit", code)
    eq(W.call(W.out.getSpectated, 700), code)
    W.run(1000)
    eq({ W.said(700), BattleState.of(700) }, { "has_watched", nil })
    calm()
end)

test("the end is seen as well, then everybody is let go and nothing is left", function()
    fresh()
    local code = begin({ need = 1 })
    W.seconds(DELAY + 5)
    W.act(700, "sit", code)
    W.till(code, PHASE.fight)
    W.kill(1, 101)
    W.kill(1, 102)
    for _ = 1, 400 do
        if not BattleState.rooms[code] then
            break
        end
        W.seconds(1)
    end
    eq({ BattleState.rooms[code], BattleStands.of(700) ~= nil, W.count("unseat", 700) }, { nil, true, 0 })
    W.seconds(DELAY - 5)
    eq(BattleStands.of(700) ~= nil, true)
    W.seconds(10)
    eq({ BattleStands.of(700), W.count("unseat", 700), BattleStands.open(code) }, { nil, 1, false })
    local final = rows(700, T.final)
    eq({ #final, final[1].row[3].winner, #final[1].row[3].people }, { 1, 1, 4 })
    --@ Whoever comes while it plays out sees the rest
    calm()
end)

test("a cancelled match plays out, and the resource can stop in the middle", function()
    fresh()
    local code = begin()
    W.seconds(DELAY + 5)
    W.act(700, "sit", code)
    W.call(W.out.cancelRoom, code)
    W.seconds(5)
    eq({ BattleState.rooms[code], BattleStands.of(700) ~= nil }, { nil, true })
    W.seconds(DELAY)
    eq(BattleStands.of(700), nil)
    fresh()
    code = begin()
    W.seconds(DELAY + 5)
    W.act(700, "sit", code)
    W.fire("onResourceStop", "raven_battleworld")
    eq(W.count("unseat", 700), 1)
    calm()
end)

test("somebody new knows the score, the numbers and who is down", function()
    fresh()
    local code = begin()
    W.till(code, PHASE.fight)
    W.kill(1, 101)
    W.seconds(DELAY + 3)
    W.act(700, "sit", code)
    local stats, watch = {}, W.last("seat", 700)[1][1][3]
    for _, row in ipairs(W.last("seat", 700)[1]) do
        for _, one in ipairs(row[2] == T.stats and row[3] or {}) do
            one = BattleWire.stats.unpack(one)
            stats[one.place] = one
        end
    end
    eq(stats[BattleState.rooms[code].byWho.char1.place].kills, 1)
    local out = 0
    for _, row in ipairs(watch.people) do
        out = out + (BattleWire.person.unpack(row).out and 1 or 0)
    end
    for _, one in ipairs(rows(700, T.kill)) do
        out = out + (one.row[3][2] and 1 or 0)
    end
    eq(out, 1)
    calm()
end)

test("everybody looks as they do, once and without what is as usual", function()
    fresh()
    local code = begin()
    W.seconds(DELAY + 5)
    W.act(700, "sit", code)
    local looks = W.last("looks", 700)[1]
    eq(#looks, 4)
    eq(looks[1][2], { sex = 1, mom = 0, helmet_1 = 0, torso_1 = 12 })
    for _, row in ipairs(W.last("seat", 700)[1]) do
        eq(row[2] ~= T.look, true)
    end
    calm()
end)

test("exports for other scripts", function()
    fresh()
    local code = begin()
    eq({ W.call(W.out.spectate, 700, code) }, { false, "show_soon" })
    W.seconds(DELAY + 5)
    eq({ W.call(W.out.spectate, 700, code) }, { true })
    eq({ W.call(W.out.getSpectated, 700), W.call(W.out.getSpectators, code) }, { code, { 700 } })
    eq(W.call(W.out.stopSpectating, 700), true)
    eq({ W.call(W.out.stopSpectating, 700) }, { false, "not_now" })
    eq(W.call(W.out.getSpectated, 700), nil)
    calm()
end)
