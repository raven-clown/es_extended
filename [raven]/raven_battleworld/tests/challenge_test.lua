load_module("raven_battleworld/tests/world.lua")
local W = _G.W

--@ 1 leads the gang Harbour, 101 leads Ember, 201 leads North. 2 and 102 are only members
local function fresh(change, hooks)
    W.fresh()
    W.hooks = hooks
    W.boot(function(config)
        config.Features.challenge = true
        if change then
            change(config)
        end
    end)
    W.hooks = nil
    W.gang(1, "Harbour")
    W.gang(2, "Ember")
    W.gang(3, "North")
    for id, gang in pairs({ [1] = 1, [2] = 1, [101] = 2, [102] = 2, [201] = 3 }) do
        W.enter(id, "char" .. id, { gang = gang, leader = id % 100 == 1 })
    end
end

local function calm()
    eq(W.errors, {}, "mistakes in threads")
end

---@return boolean whether the page was told that it went out
local function send(id, other, more)
    local raw = { challenge = true, a = W.players[id].gang, b = other, arena = 1, size = 2, need = 2, call = true }
    for key, value in pairs(more or {}) do
        raw[key] = value
    end
    W.client(id, "create", raw)
    W.run(300)
    return W.last("challenged", id)[1]
end

local function open()
    return W.call(W.out.getChallenges)
end

local function rooms()
    local out = {}
    for _, room in pairs(BattleState.rooms) do
        out[#out + 1] = room
    end
    return out
end

test("a leader challenges, the other leader accepts, and both gangs are called into the room", function()
    fresh()
    W.client(101, "open")
    W.run(100)
    eq({ W.last("window", 101)[1].leads, W.last("window", 101)[1].challenges }, { { 2 }, {} })
    eq(send(1, 2), true)
    eq({ W.said(101), W.count("notify", 102), W.count("notify", 2) }, { "challenged", 0, 0 })
    local row = BattleWire.challenge.unpack(W.last("challenges", 101)[1][1])
    eq({ row.id, row.size, row.need, row.mine }, { 1, 2, 2, nil })
    eq(#rooms(), 0, "no room before the answer")
    W.act(101, "accept", 1)
    W.run(200)
    local room = rooms()[1]
    eq({ room.terms.a, room.terms.b, room.terms.rank, room.terms.auto, room.creator.identifier }, { 1, 2, false, true, "char1" })
    eq({ W.said(1), W.count("ask", 2), W.count("ask", 102), #open(), W.last("challenges", 101)[1] }, { "challenge_accepted", 1, 1, 0, {} })
    for _, id in ipairs({ 1, 2, 101, 102 }) do
        W.act(id, "join", room.code)
    end
    W.seconds(15)
    eq(room.state, BattleWire.STATE.running, "starts without the council")
    calm()
end)

test("it is refused without the switch, and for whoever does not lead", function()
    fresh(function(config)
        config.Features.challenge = false
    end)
    W.client(1, "open")
    W.run(100)
    eq({ W.last("window", 1)[1].leads, send(1, 2), W.said(1) }, { nil, false, "off" })
    W.act(1, "gangs")
    eq(W.count("gangs", 1), 0)
    fresh()
    eq({ send(2, 2), W.said(2) }, { false, "not_leader" })
    eq({ send(1, 2, { a = 3 }), W.said(1) }, { false, "not_leader" })
    eq({ send(1, 1), W.said(1) }, { false, "same_gang" })
    eq({ send(1, 77), W.said(1) }, { false, "no_gang" })
    eq({ send(1, 2, { size = 500 }), W.said(1) }, { false, "bad_room" })
    W.act(1, "gangs")
    W.act(2, "gangs")
    eq({ W.count("gangs", 1), W.count("gangs", 2), W.said(2) }, { 1, 0, "no_right" })
    eq(#open(), 0)
    calm()
end)

test("only a leader of the challenged gang answers, only the challenger takes it back", function()
    fresh()
    send(1, 2)
    for _, id in ipairs({ 1, 2, 102, 201 }) do
        W.act(id, "accept", 1)
        W.act(id, "decline", 1)
        eq(W.said(id), "not_leader")
    end
    W.act(101, "withdraw", 1)
    eq({ W.said(101), #open(), #rooms() }, { "not_leader", 1, 0 })
    W.act(101, "accept", 7)
    eq(W.said(101), "no_challenge")
    W.act(101, "accept", "x")
    W.act(1, "withdraw", 1)
    eq(#open(), 0)
    W.act(101, "accept", 1)
    eq({ W.said(101), #rooms() }, { "no_challenge", 0 })
    calm()
end)

test("a gang has one at a time, and waits before the next one", function()
    fresh()
    send(1, 2)
    eq({ send(1, 3), W.said(1) }, { false, "gang_busy" })
    eq({ send(201, 2), W.said(201) }, { false, "other_busy" })
    W.act(101, "decline", 1)
    eq({ W.said(1), #open() }, { "challenge_declined", 0 })
    eq({ send(1, 3), W.said(1) }, { false, "challenge_wait" })
    eq(send(201, 2), true)
    W.act(201, "withdraw", 2)
    W.seconds(300)
    eq(send(1, 3), true)
    calm()
end)

test("it is over after its time, and nobody can accept it then", function()
    fresh(function(config)
        config.Challenge.answer = 2
    end)
    send(1, 2)
    W.seconds(118)
    eq(#open(), 1)
    W.seconds(3)
    eq({ #open(), W.said(1) }, { 0, "challenge_over" })
    W.act(101, "accept", 1)
    eq({ W.said(101), #rooms() }, { "no_challenge", 0 })
    calm()
end)

test("somebody of the other gang has to be here to answer", function()
    fresh()
    W.quit(101)
    eq({ send(1, 2), W.said(1) }, { false, "no_leader" })
    calm()
end)

test("whoever lost the right since then has no challenge any more", function()
    fresh()
    send(1, 2)
    W.players[1].leader = false
    W.act(101, "accept", 1)
    eq({ W.said(101), #open(), #rooms() }, { "no_challenge", 0, 0 })
    --@ Gone from the server is fine, the gang stands for it
    W.players[1].leader = true
    W.seconds(301)
    send(1, 2)
    W.quit(1)
    W.act(101, "accept", 2)
    W.run(200)
    eq(#rooms(), 1)
    calm()
end)

test("a gang that got into a room meanwhile can not accept", function()
    fresh()
    send(1, 2)
    W.enter(900, "council", { job = "council" })
    W.client(900, "create", { mode = 1, a = 2, b = 3, arena = 1, size = 2 })
    W.run(200)
    W.act(101, "accept", 1)
    eq({ W.said(101), #rooms(), #open() }, { "gang_busy", 1, 1 })
    calm()
end)

test("two leaders who accept at once open one room", function()
    fresh()
    W.enter(103, "char103", { gang = 2, leader = true })
    send(1, 2)
    W.slow = 200
    W.client(101, "do", BattleWire.DO.accept, 1)
    W.client(103, "do", BattleWire.DO.accept, 1)
    W.run(1000)
    W.slow = nil
    eq({ #rooms(), #open(), W.said(103) }, { 1, 0, "no_challenge" })
    calm()
end)

test("a gang resource that takes a moment opens one room, and nothing after it was taken back", function()
    local gangs = exports.raven_gangsystem
    local quick = gangs.getGang
    local function slow()
        gangs.getGang = quick
        fresh()
        W.enter(102, "char102", { gang = 2, leader = true })
        send(1, 2)
        gangs.getGang = function(...)
            local out = table.pack(quick(...))
            Wait(20)
            return table.unpack(out, 1, out.n)
        end
    end
    slow()
    W.act(101, "accept", 1)
    W.act(102, "accept", 1)
    W.seconds(2)
    gangs.getGang = quick
    eq({ #rooms(), #open() }, { 1, 0 })
    slow()
    W.act(101, "accept", 1)
    W.act(1, "withdraw", 1)
    W.seconds(2)
    gangs.getGang = quick
    eq({ #rooms(), #open(), W.said(101) }, { 0, 0, "no_challenge" })
    calm()
end)

test("a mistake while the room is made does not block both gangs", function()
    fresh()
    send(1, 2)
    local create = BattleRooms.create
    BattleRooms.create = function()
        error("broken")
    end
    W.act(101, "accept", 1)
    W.run(200)
    BattleRooms.create = create
    eq({ W.said(101), #rooms(), #open() }, { "not_now", 0, 1 })
    W.act(101, "accept", 1)
    W.run(200)
    eq({ #rooms(), #open() }, { 1, 0 })
    calm()
end)

test("when the room can not be opened the challenge stays, until its time is over", function()
    fresh()
    send(1, 2)
    W.dead = true
    W.act(101, "accept", 1)
    W.run(300)
    eq({ #rooms(), #open() }, { 0, 1 })
    W.dead = false
    W.act(101, "accept", 1)
    W.run(300)
    eq({ #rooms(), #open() }, { 1, 0 })
    calm()
end)

test("points and stories count only when the config says so, and never with other numbers", function()
    fresh()
    send(1, 2, { rank = true, story = true, win = 99 })
    W.act(101, "accept", 1)
    W.run(200)
    local terms = rooms()[1].terms
    eq({ terms.rank, terms.story, terms.win }, { false, false, BattleBook.settings.points.modes[1].win })
    fresh(function(config)
        config.Challenge.rank = true
    end)
    send(1, 2, { rank = true, win = 99, password = "x", auto = false })
    W.act(101, "accept", 1)
    W.run(200)
    terms = rooms()[1].terms
    eq({ terms.rank, terms.win, terms.password, terms.auto }, { true, BattleBook.settings.points.modes[1].win, nil, true })
    calm()
end)

test("a leader makes limits tighter and never looser, and the others see that rules were changed", function()
    fresh()
    local function seen()
        return BattleWire.challenge.unpack(W.last("challenges", 101)[1][1]).own
    end
    W.client(101, "open")
    local list = BattleBook.settings.weapons.list
    local limits, want, main = {}, {}, BattleBook.settings.weapons.main
    for i in ipairs(list) do
        limits[i] = -1
    end
    eq(send(1, 2, { limits = limits }), true)
    for i in ipairs(list) do
        want[i] = list[main(i)].most or -1
    end
    eq(seen(), nil, "the limits of the config")
    W.act(101, "accept", 1)
    W.run(200)
    eq(rooms()[1].terms.limits, want)
    calm()

    fresh()
    W.client(101, "open")
    for i, weapon in ipairs(list) do
        limits[i] = weapon.most and 0 or 1
        want[i] = list[main(i)].most and 0 or 1
    end
    eq(send(1, 2, { limits = limits }), true)
    eq(seen(), true)
    W.act(101, "accept", 1)
    W.run(200)
    eq(rooms()[1].terms.limits, want)
    calm()
    fresh()
    W.client(101, "open")
    eq(send(1, 2, { friendly = not BattleBook.settings.room.friendly }), true)
    eq(seen(), true)
end)

test("hooks refuse, exports do what the window does", function()
    fresh(nil, function(hooks)
        hooks.WillChallenge = function(playerId, challenge)
            Wait(100)
            return challenge.b ~= 3, "not_now"
        end
    end)
    eq({ send(1, 3), W.said(1), #open() }, { false, "not_now", 0 })
    local id = W.call(W.out.sendChallenge, 1, { b = 2, arena = "soldier", size = 5 })
    local list = W.call(W.out.getChallenges, 2)
    eq({ list[1].id, list[1].arena, list[1].size, list[1].by, #W.call(W.out.getChallenges, 3) }, { id, "soldier", 5, "char1", 0 })
    eq(W.call(W.out.declineChallenge, 101, id), true)
    eq(W.call(W.out.acceptChallenge, 101, id), false)
    calm()
end)
