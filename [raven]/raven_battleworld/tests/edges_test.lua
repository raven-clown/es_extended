load_module("raven_battleworld/tests/world.lua")
local W = _G.W

--@ What happens between two moments: answers that come late, people who leave meanwhile, games that say the wrong thing

local ARENA <const> = { -1336.0, -3044.0, 13.0 }

local function fresh(change, hooks)
    W.fresh()
    W.hooks = hooks
    W.boot(change)
end

local function calm()
    eq(W.errors, {}, "mistakes in threads")
end

local function lines(name)
    local n = 0
    for _, row in ipairs(W.log) do
        n = n + (row.name == name and 1 or 0)
    end
    return n
end

test("the login after a crash does not undo the way home", function()
    fresh()
    W.fight(1)
    W.crash()
    W.lag = 300
    W.enter(1, "char1", { at = ARENA, login = 2000 })
    W.run(1500)
    eq(W.inside.char1 ~= nil, true, "the place is kept until they stand in the world")
    W.seconds(6)
    eq(W.players[1].coords.x, 101.0)
    eq(W.inside.char1, nil)
    calm()
end)

test("whoever leaves again before they were seen at home gets another try", function()
    fresh()
    W.fight(1)
    W.crash()
    W.enter(1, "char1", { at = ARENA, login = 2000 })
    W.seconds(1)
    W.quit(1)
    W.seconds(3)
    eq(W.inside.char1.x, 101.0)
    W.enter(1, "char1", { at = ARENA, login = 100 })
    W.seconds(5)
    eq(W.players[1].coords.x, 101.0)
    calm()
end)

test("coming back during a base keeps the first place", function()
    fresh()
    local room, code = W.fight(2, { base = 30 })
    W.kill(1, 101)
    W.kill(1, 102)
    W.till(code, BattleFlow.PHASE.base)
    W.seconds(1)
    W.quit(1)
    W.lag = 300
    W.enter(1, "char1", { at = ARENA })
    W.seconds(3)
    eq(room.byWho.char1.here, true)
    eq(W.inside.char1.x, 101.0)
    W.act(1, "leave")
    W.seconds(4)
    eq(W.players[1].coords.x, 101.0)
    eq(W.inside.char1, nil)
    calm()
end)

test("a late delete leaves the place of the next match alone", function()
    fresh()
    W.enter(1)
    local person = { id = 1, who = "char1" }
    eq(W.call(BattleBodies.take, { code = "AAAAA" }, { person }), true)
    W.dead = true
    BattleBodies.free(person)
    W.seconds(3)
    W.dead = nil
    eq(W.inside.char1.code, "AAAAA")
    eq(W.call(BattleBodies.take, { code = "BBBBB" }, { person }), true)
    W.seconds(30)
    eq(W.inside.char1.code, "BBBBB")
    calm()
end)

test("leaving while the places are written leaves no place behind", function()
    fresh()
    local code = W.room(1)
    W.enter(1)
    W.enter(101)
    W.act(1, "join", code, 1)
    W.act(101, "join", code, 2)
    W.slow = 800
    for _ = 1, 400 do
        W.run(50)
        if BattleState.rooms[code].flow then
            break
        end
    end
    W.run(100)
    W.act(1, "leave")
    W.slow = nil
    W.seconds(30)
    eq(W.inside, {})
    calm()
end)

test("a substitute is looked at again when it is their turn", function()
    local jail = false
    fresh(nil, function(hooks)
        hooks.CanJoin = function(id)
            return not (jail and id == 4), "not_now"
        end
    end)
    local room, code = W.fight(3)
    W.quit(1)
    W.quit(2)
    W.enter(4)
    W.enter(5)
    W.act(4, "join", code, 1)
    W.act(5, "join", code, 1)
    jail = true
    W.players[5].health, W.players[5].down = 0, true
    W.kill(101, 3)
    W.till(code, BattleFlow.PHASE.fight)
    eq(room.byWho.char4.here == true, false)
    eq(room.byWho.char5.here == true, false)
    eq(W.players[4].bucket, 0)
    eq(W.players[5].down, true)
    eq(W.said(5), "is_down")
    calm()
end)

test("nobody gets away from an officer into a match", function()
    fresh()
    W.state.raven_police = "started"
    local code = W.room(2, { auto = false })
    for id = 1, 4 do
        W.enter(id)
    end
    W.enter(101)
    W.cuffed[1], W.jailed[2] = true, true
    for id = 1, 2 do
        W.act(id, "join", code, 1)
        W.run(200)
    end
    eq({ W.said(1), W.said(2), #BattleState.rooms[code].people }, { "is_cuffed", "is_jailed", 0 })
    W.cuffed[1] = nil
    W.act(1, "join", code, 1)
    W.act(3, "join", code, 1)
    W.act(101, "join", code, 2)
    W.run(500)
    eq(#BattleState.rooms[code].people, 3)
    --@ Caught while the room waits
    W.cuffed[1] = true
    eq(BattleRooms.count(BattleState.rooms[code], true), true)
    W.till(code, BattleFlow.PHASE.base)
    eq({ W.said(1), BattleState.of(1), W.players[1].bucket, #BattleState.rooms[code].people }, { "is_cuffed", nil, 0, 2 })
    calm()
end)

test("a substitute in jail does not come in when it is their turn", function()
    fresh()
    W.state.raven_police = "started"
    local room, code = W.fight(3)
    W.quit(1)
    W.enter(4)
    W.act(4, "join", code, 1)
    W.run(200)
    W.jailed[4] = true
    W.kill(101, 2)
    W.kill(101, 3)
    W.till(code, BattleFlow.PHASE.fight)
    eq({ room.byWho.char4.here == true, W.players[4].bucket, W.said(4) }, { false, 0, "is_jailed" })
    calm()
end)

test("without raven_police, with an old one or with the switch off nobody is kept out", function()
    local function joins()
        local code = W.room(2)
        W.enter(1)
        W.cuffed[1], W.jailed[1] = true, true
        W.act(1, "join", code, 1)
        W.run(300)
        return BattleState.of(1) ~= nil
    end
    fresh()
    eq(joins(), true)
    fresh(function(config)
        config.Features.custody = false
    end)
    W.state.raven_police = "started"
    eq(joins(), true)
    --@ 1.0.0 knows handcuffs but no jail
    local police = exports.raven_police
    local jailed = police.isJailed
    fresh()
    W.state.raven_police, police.isJailed = "started", nil
    local free, code = nil, W.room(2)
    W.enter(1)
    W.act(1, "join", code, 1)
    W.run(300)
    free = BattleState.of(1) ~= nil
    police.isJailed = jailed
    eq(free, true)
    calm()
end)

test("a substitute who changed gang does not fight for the old one", function()
    fresh()
    W.gang(1, "North")
    W.gang(2, "South")
    local room, code = W.fight(2, { mode = 1, a = 1, b = 2, gangs = { 1, 2 } })
    W.quit(1)
    W.enter(3, "char3", { gang = 1 })
    W.act(3, "join", code, 1)
    W.players[3].gang = 2
    W.kill(101, 2)
    W.till(code, BattleFlow.PHASE.fight)
    eq(room.byWho.char3.here == true, false)
    calm()
end)

test("a decided match can not be cancelled while the database is asked", function()
    fresh()
    W.gang(1, "North")
    W.gang(2, "South")
    local _, code = W.fight(3, { mode = 1, a = 1, b = 2, need = 1, gangs = { 1, 2 } })
    W.kill(1, 101)
    W.kill(1, 102)
    W.slow = 1500
    W.kill(1, 103)
    W.fix(900, code, "cancel", nil, nil, "Too slow")
    W.seconds(3)
    eq(W.said(900), "too_late")
    W.slow = nil
    W.seconds(20)
    eq(W.matches[1].state, 2)
    eq(W.points[1], 3)
    calm()
end)

test("one question that fails does not cost the points", function()
    fresh()
    W.gang(1, "North")
    W.gang(2, "South")
    W.fight(3, { mode = 1, a = 1, b = 2, need = 1, gangs = { 1, 2 } })
    Config.DatabasePair = function()
        error("the database is away", 0)
    end
    W.kill(1, 101)
    W.kill(1, 102)
    W.kill(1, 103)
    W.seconds(20)
    eq(W.matches[1].ranked, true)
    eq(W.points[1], 3)
    calm()
end)

test("without the medics somebody who dies in a break stands again", function()
    W.fresh()
    W.state.raven_ambulance = nil
    W.boot()
    local room, code = W.fight(2)
    W.kill(1, 101)
    W.kill(1, 102)
    W.fall(W.players[1])
    W.seconds(5)
    eq(W.players[1].health, 200)
    W.till(code, BattleFlow.PHASE.fight)
    W.seconds(3)
    eq(room.byWho.char1.alive, true)
    eq(room.tally.total("char1").deaths, 0)
    calm()
end)

test("invented weapons do not count, and nobody fills the log alone", function()
    fresh()
    local room = W.fight(1, { weapons = 2, limits = {} })
    for i = 1, 100 do
        W.client(1, "hand", 100000 + i)
        W.run(300)
    end
    eq(room.tally.total("char1").weapons, {})
    --@ One the server really sees does
    W.arm(1, "WEAPON_SOMETHING_ELSE")
    W.run(600)
    eq(next(room.tally.total("char1").weapons) ~= nil, true)
    fresh()
    W.fight(1)
    for i = 1, 100 do
        W.client(1, "hand", joaat(i % 2 == 0 and "WEAPON_GOLFCLUB" or "WEAPON_ASSAULTRIFLE"))
        W.run(300)
    end
    eq(lines("char1"), 2)
    calm()
end)

test("saying another weapon again and again does not hide the hand", function()
    fresh()
    W.fight(2, { limits = { 1 } })
    W.arm(1, "WEAPON_WRENCH")
    W.run(400)
    W.players[2].stubborn = true
    W.players[2].hand = joaat("WEAPON_WRENCH")
    local before, landed = W.count("hand", 2), 0
    for _ = 1, 20 do
        W.client(2, "hand", joaat("WEAPON_BAT"))
        landed = landed + (W.hit(2, 101, 0, "WEAPON_BAT") and 1 or 0)
        W.run(400)
    end
    eq(W.count("hand", 2) > before, true)
    --@ Believed for as long as the server may need to see a new weapon, and not again
    eq(landed <= 4, true)
    calm()
end)

test("a hit with the fists counts as what the server sees in the hand", function()
    fresh()
    local room = W.fight(2, { limits = { 1 } })
    W.arm(1, "WEAPON_WRENCH")
    W.run(400)
    W.players[2].stubborn = true
    W.players[2].hand = joaat("WEAPON_WRENCH")
    W.run(400)
    --@ Believed for as long as the server may need to see the empty hand, and not again
    for _ = 1, 8 do
        W.hit(2, 101, 0, "WEAPON_UNARMED")
        W.run(400)
    end
    for _ = 1, 10 do
        eq(W.hit(2, 101, 0, "WEAPON_UNARMED"), false)
        W.run(400)
    end
    --@ The one who may hold it is not refused, it is their wrench that hits
    for _ = 1, 10 do
        eq(W.hit(1, 101, 5, "WEAPON_UNARMED"), true)
        W.run(400)
    end
    local arms = room.tally.total("char1").weapons
    eq(arms[1].damage > 0, true)
    calm()
end)

test("fists hit right after a weapon was put away", function()
    fresh()
    W.fight(1)
    for _ = 1, 3 do
        W.arm(1, "WEAPON_WRENCH")
        W.seconds(3)
        W.arm(1, "WEAPON_UNARMED")
        eq(W.hit(1, 101, 5, "WEAPON_UNARMED"), true)
        W.seconds(3)
        eq(W.hit(1, 101, 5, "WEAPON_UNARMED"), true)
    end
    calm()
end)

test("a weapon that was raised just now hits at once", function()
    fresh()
    W.fight(1)
    W.arm(1, "WEAPON_KNIFE")
    eq(W.hit(1, 101, 10, "WEAPON_KNIFE"), true)
    W.run(1000)
    W.arm(1, "WEAPON_BAT")
    eq(W.hit(1, 101, 10, "WEAPON_BAT"), true)
    calm()
end)

test("a knife does not reach across the arena", function()
    fresh()
    W.fight(1)
    W.arm(1, "WEAPON_KNIFE")
    W.run(400)
    W.apart = true
    local at = W.players[101].coords
    W.players[1].coords = vector3(at.x + 60.0, at.y, at.z)
    eq(W.hit(1, 101, 10, "WEAPON_KNIFE"), false)
    W.players[1].coords = vector3(at.x + 3.0, at.y, at.z)
    eq(W.hit(1, 101, 10, "WEAPON_KNIFE"), true)
    calm()
end)

test("nobody of the council decides about the match they fight in", function()
    fresh()
    local code = W.room(1)
    W.enter(1, "char1", { job = "council" })
    W.enter(101)
    W.act(1, "join", code, 1)
    W.act(101, "join", code, 2)
    W.till(code, BattleFlow.PHASE.fight)
    local room = BattleState.rooms[code]
    W.act(1, "pause", code)
    eq(room.flow.paused, false)
    eq(W.said(1), "own_match")
    W.act(1, "cancel", code)
    eq(BattleState.rooms[code], room)
    W.players[1].admin = true
    W.act(1, "pause", code)
    eq(room.flow.paused, true)
    calm()
end)

test("leaving the match does not make somebody of the council neutral", function()
    fresh()
    local code = W.room(2)
    for _, id in ipairs({ 1, 2, 101, 102 }) do
        W.enter(id, "char" .. id, id == 1 and { job = "council" } or nil)
        W.act(id, "join", code, id > 100 and 2 or 1)
    end
    W.till(code, BattleFlow.PHASE.fight)
    local room = BattleState.rooms[code]
    W.act(1, "leave")
    W.seconds(2)
    W.act(1, "pause", code)
    eq(room.flow.paused, false)
    eq(W.said(1), "own_match")
    W.fix(1, code, "cancel", nil, nil, "We lose")
    eq(BattleState.rooms[code], room)
    W.fix(900, code, "cancel", nil, nil, "They cheat")
    eq(BattleState.rooms[code], nil)
    calm()
end)

test("somebody of the council does not decide about the start of a match for points they are in", function()
    fresh()
    W.gang(1, "North")
    local code = W.room(2, { mode = 2, a = 1, rank = true })
    local room = BattleState.rooms[code]
    W.enter(1, "char1", { gang = 1 })
    W.enter(101, "char101", { job = "council" })
    W.act(1, "join", code)
    W.act(101, "join", code)
    eq(BattleState.count(room, 2), 1)
    W.act(101, "go", code)
    eq(room.counting, nil)
    eq(W.said(101), "own_match")
    W.act(101, "cancel", code)
    eq(BattleState.rooms[code], room)
    W.act(900, "go", code)
    eq(room.counting ~= nil, true)
    calm()
end)

test("nobody of the council makes the match of their own gang worth more", function()
    fresh()
    W.gang(1, "North")
    W.gang(2, "South")
    W.enter(900, "council", { job = "council", gang = 1 })
    local terms = { mode = 1, a = 1, b = 2, arena = 1, size = 5, call = false, win = 20 }
    W.client(900, "create", terms)
    W.run(100)
    eq(next(BattleState.rooms), nil)
    eq(W.said(900), "own_points")
    terms.win = nil
    W.client(900, "create", terms)
    W.run(100)
    eq(next(BattleState.rooms) ~= nil, true)
    W.enter(901, "other", { job = "council" })
    terms.win = 20
    W.client(901, "create", terms)
    W.run(100)
    eq(#BattleRooms.all(), 2)
    calm()
end)

test("whoever made a match worth more does not fight in it", function()
    fresh()
    W.gang(1, "North")
    W.enter(900, "council", { job = "council" })
    W.client(900, "create", { mode = 2, a = 1, arena = 1, size = 5, call = false, win = 20 })
    W.run(100)
    local code = W.last("created", 900)[1]
    local room = BattleState.rooms[code]
    W.act(900, "join", code)
    eq(BattleState.count(room, 2), 0)
    eq(W.said(900), "own_points")
    W.enter(101, "char101")
    W.act(101, "join", code)
    eq(BattleState.count(room, 2), 1)
    W.players[900].admin = true
    W.act(900, "join", code)
    eq(BattleState.count(room, 2), 2)
    calm()
end)

test("while the gangs do not answer nobody is taken for a citizen", function()
    fresh()
    W.gang(1, "North")
    W.gang(2, "South")
    local code = W.room(2, { mode = 2, a = 1 })
    W.enter(1, "char1", { gang = 2 })
    W.state.raven_gangsystem = "stopped"
    W.act(1, "join", code, 2)
    eq(W.said(1), "not_now")
    W.state.raven_gangsystem, W.loading = "started", true
    W.act(1, "join", code, 2)
    eq(W.said(1), "not_now")
    W.loading = nil
    W.act(1, "join", code, 2)
    eq(W.said(1), "no_gang_only")
    calm()
end)

test("a paused end that everybody left is over", function()
    fresh()
    local room, code = W.fight(1, { need = 1 })
    W.kill(1, 101)
    W.till(code, BattleFlow.PHASE.final)
    W.act(900, "pause", code)
    eq(room.flow.paused, true)
    W.act(1, "leave")
    W.act(101, "leave")
    W.seconds(2)
    eq(BattleState.rooms[code], nil)
    eq(W.matches[1].state, 2)
    calm()
end)

test("the locker is shut on the way out", function()
    fresh()
    local room, code = W.fight(1, { locker = 2, base = 30 })
    W.kill(1, 101)
    W.till(code, BattleFlow.PHASE.base)
    W.seconds(5)
    local base = BattleBook.settings.arenas[room.terms.arena].bases[1]
    W.players[1].coords = vector3(base.x, base.y, base.z)
    W.act(1, "locker", 1)
    eq(W.vaults[1], "personal")
    W.act(1, "leave")
    eq(W.vaults[1], nil)
    calm()
end)

test("two who come in during the same base both get in", function()
    fresh()
    local room, code = W.fight(3, { base = 40 })
    W.act(1, "leave")
    W.act(2, "leave")
    W.kill(101, 3)
    W.till(code, BattleFlow.PHASE.base)
    W.seconds(1)
    W.enter(4)
    W.enter(5)
    W.slow = 300
    W.client(4, "do", BattleWire.DO.join, code, 1)
    W.client(5, "do", BattleWire.DO.join, code, 1)
    W.seconds(4)
    W.slow = nil
    eq(room.flow.phase, BattleFlow.PHASE.base)
    eq(room.byWho.char4.here, true)
    eq(room.byWho.char5.here, true)
    calm()
end)

test("whoever is down reads how long the round still is", function()
    fresh()
    local _, code = W.fight(1)
    W.run(300)
    eq(W.players[1].mode.ends > 290, true)
    W.act(900, "pause", code)
    eq(W.players[1].mode.ends, nil)
    W.act(900, "resume", code)
    W.seconds(5)
    eq(W.players[1].mode.ends > 280, true)
    calm()
end)

test("rooms that are asked for at the same moment are counted", function()
    fresh()
    W.enter(900, "council", { job = "council" })
    for _ = 1, 8 do
        W.client(900, "create", { mode = 3, arena = 1, size = 1, need = 2, time = 300, field = 10, base = 10, final = 10, call = false })
    end
    W.seconds(1)
    local count = 0
    for _ in pairs(BattleState.rooms) do
        count = count + 1
    end
    eq(count, BattleBook.settings.room.each)
    calm()
end)

test("start now is forgotten when somebody leaves", function()
    fresh()
    local code = W.room(5)
    W.enter(1)
    W.enter(101)
    W.act(1, "join", code, 1)
    W.act(101, "join", code, 2)
    W.act(900, "go", code)
    local room = BattleState.rooms[code]
    eq(room.forced, true)
    W.act(1, "leave")
    eq(room.forced, nil)
    calm()
end)
