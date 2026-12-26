load_module("raven_battleworld/tests/world.lua")
local W = _G.W

--@ The tests start on 25 December 2026, a Friday, at 12:00
local DAY <const>, NOON <const> = 20261225, os.time({ year = 2026, month = 12, day = 25, hour = 12 })

local function fresh(change)
    W.fresh()
    W.epoch = NOON - GetGameTimer() // 1000
    W.boot(change)
    W.gang(1, "Harbour")
    W.gang(2, "Ember")
    W.enter(900, "council", { job = "council" })
    W.seconds(6)
end

local function calm()
    eq(W.errors, {}, "mistakes in threads")
end

local function plan(minute, more, who)
    local raw = { mode = 1, a = 1, b = 2, arena = 1, size = 2, day = DAY, minute = minute }
    for key, value in pairs(more or {}) do
        raw[key] = value
    end
    W.client(who or 900, "create", raw)
    W.run(300)
    local sent = W.last("planned", who or 900)
    return sent and sent[1]
end

local function rooms()
    local out = {}
    for _, room in pairs(BattleState.rooms) do
        out[#out + 1] = room
    end
    return out
end

local function all()
    return W.call(W.out.getSchedule)
end

local function till(minute)
    W.seconds(NOON + (minute - 720) * 60 - os.time())
end

test("days and times", function()
    fresh()
    local Calendar = BattleCalendar
    eq(Calendar.clock("21:30"), 1290)
    eq({ Calendar.clock("24:00") or false, Calendar.clock("9:5") or false, Calendar.clock(nil) or false, Calendar.clock("09:05") }, { false, false, false, 545 })
    eq({ Calendar.parts(Calendar.at(20261231, 1439)) }, { 20261231, 1439 })
    eq({ Calendar.at(20260230, 10) or false, Calendar.at(20261225, 1440) or false, Calendar.at("x", 1) or false, Calendar.at(20261225.5, 1) or false }, { false, false, false, false })
    local noon = Calendar.at(DAY, 720)
    eq({ Calendar.parts(Calendar.next({ minute = 720, days = false }, noon)) }, { DAY, 720 })
    eq({ Calendar.parts(Calendar.next({ minute = 719, days = false }, noon)) }, { 20261226, 719 })
    eq({ Calendar.parts(Calendar.next({ minute = 600, days = { [6] = true } }, noon)) }, { 20270101, 600 })
    eq({ Calendar.parts(Calendar.next({ minute = 600, days = { [1] = true, [2] = true } }, noon)) }, { 20261227, 600 })
end)

test("a planned match becomes a room, calls both sides, and starts at its time", function()
    fresh()
    eq(plan(780, { note = "  Big one  " }), true)
    W.enter(1, "char1", { gang = 1 })
    W.enter(2, "char2", { gang = 1 })
    W.enter(101, "char101", { gang = 2 })
    W.enter(102, "char102", { gang = 2 })
    till(769)
    eq(#rooms(), 0)
    till(771)
    local room = rooms()[1]
    eq({ room.terms.a, room.terms.b, room.terms.size }, { 1, 2, 2 })
    eq({ W.count("ask", 1), W.count("ask", 101) }, { 1, 1 })
    for id, side in pairs({ [1] = 1, [2] = 1, [101] = 2, [102] = 2 }) do
        eq(W.players[id] ~= nil, true)
        W.act(id, "join", room.code, side)
    end
    W.seconds(60)
    eq({ BattleState.count(room, 1), BattleState.count(room, 2), room.counting ~= nil }, { 2, 2, false })
    --@ It is not deleted while its room waits
    W.act(900, "unplan", 1)
    eq(W.said(900), "plan_open")
    till(779.5)
    eq(room.state, 1)
    till(781)
    eq(room.state, 2)
    W.seconds(6)
    eq({ #W.plans, #all() }, { 0, 0 })
    calm()
end)

test("too few people are waited for, and asked again before it starts", function()
    fresh()
    plan(780)
    W.enter(1, "char1", { gang = 1 })
    W.enter(101, "char101", { gang = 2 })
    till(771)
    local room = rooms()[1]
    W.act(1, "join", room.code, 1)
    till(779.5)
    eq({ W.count("ask", 1), W.count("ask", 101) }, { 1, 2 })
    till(785)
    eq(room.state, 1)
    W.act(101, "join", room.code, 2)
    W.seconds(13)
    eq(room.state, 1, "one of two is too few with 0.6")
    W.enter(2, "char2", { gang = 1 })
    W.enter(102, "char102", { gang = 2 })
    W.act(2, "join", room.code, 1)
    W.act(102, "join", room.code, 2)
    W.seconds(13)
    eq(room.state, 2)
    calm()
end)

test("nobody comes: the room closes and the match is gone", function()
    fresh()
    plan(780)
    till(781)
    eq(#rooms(), 1)
    till(791)
    eq({ #rooms(), #W.plans }, { 0, 0 })
    calm()
end)

test("the council can start it earlier", function()
    fresh()
    plan(780)
    till(771)
    local room = rooms()[1]
    W.enter(1, "char1", { gang = 1 })
    W.enter(101, "char101", { gang = 2 })
    W.act(1, "join", room.code, 1)
    W.act(101, "join", room.code, 2)
    W.act(900, "go", room.code)
    W.seconds(12)
    eq(room.state, 2)
    calm()
end)

test("what was planned comes back after a crash, and a room that waited opens once more", function()
    fresh()
    plan(780)
    eq(plan(900, { arena = 4, weapons = 2, limits = { 1, 2, 3 } }), true, W.said(900))
    till(772)
    eq(#rooms(), 1)
    W.crash()
    W.enter(900, "council", { job = "council" })
    W.seconds(7)
    eq(#rooms(), 1)
    local list = all()
    eq({ #list, list[2].arena, list[1].code ~= nil, list[2].code ~= nil }, { 2, "prison", true, false })
    --@ The server was off for too long
    W.epoch = W.epoch + 30 * 60
    W.crash()
    W.seconds(7)
    eq({ #rooms(), #all(), #W.plans }, { 0, 1, 1 })
    eq(W.console[#W.console]:find("was not opened", 1, true) ~= nil, true)
    till(891)
    local room = rooms()[1]
    eq({ room.terms.weapons, room.terms.limits[1], room.terms.limits[3], room.terms.arena }, { 2, 1, 3, 4 })
    calm()
end)

test("a database that fails for a while loses nothing", function()
    fresh()
    W.dead = true
    eq(plan(780), false)
    eq(W.said(900), "not_now")
    W.dead = nil
    eq({ plan(780), #W.plans }, { true, 1 })
    W.dead = true
    W.act(900, "unplan", 1)
    eq(#all(), 0)
    W.seconds(6)
    eq(#W.plans, 1)
    W.dead = nil
    W.seconds(6)
    eq(#W.plans, 0)
    till(781)
    eq(#rooms(), 0)
    --@ And one that can not be read at the start
    plan(800)
    W.dead = true
    W.crash()
    W.seconds(5)
    W.dead = nil
    W.seconds(20)
    eq({ #all(), #W.plans }, { 1, 1 })
end)

test("a match that could not be written is still planned", function()
    fresh()
    plan(780)
    for id, gang in pairs({ [1] = 1, [2] = 1, [101] = 2, [102] = 2 }) do
        W.enter(id, "char" .. id, { gang = gang })
    end
    till(771)
    local room, begin = rooms()[1], Config.DatabaseBegin
    for _, id in ipairs({ 1, 2, 101, 102 }) do
        W.act(id, "join", room.code)
    end
    Config.DatabaseBegin = function()
        Wait(12000)
        error("the database is away", 0)
    end
    till(781)
    eq({ #W.plans, #W.matches, room.flow }, { 1, 0, nil })
    Config.DatabaseBegin = begin
    W.seconds(60)
    eq({ #W.plans, #W.matches, room.flow ~= nil }, { 0, 1, true })
    calm()
end)

test("only the council plans, and not the past, too far or too much", function()
    fresh(function(config)
        config.Schedule.most = 2
    end)
    W.enter(1, "char1", { gang = 1 })
    W.client(1, "create", { mode = 3, arena = 1, day = DAY, minute = 780 })
    W.run(300)
    eq({ W.said(1), #W.plans }, { "no_right", 0 })
    W.act(1, "unplan", 1)
    eq(W.said(1), "no_right")
    for _, case in ipairs({ { 719, {}, "time_over" }, { 780, { day = 20270120 }, "time_far" }, { 780, { day = 20261232 }, "bad_time" }, { 780, { day = {} }, "bad_time" }, { "x", {}, "bad_time" }, { 780, { b = 1 }, "same_gang" }, { 780, { b = 77 }, "no_gang" }, { 780, { size = 99 }, "bad_room" } }) do
        eq({ plan(case[1], case[2]), W.said(900) }, { false, case[3] })
    end
    eq({ plan(780), plan(790), plan(800), W.said(900) }, { true, true, false, "plans_full" })
    calm()
end)

test("a gang in it does not decide about it", function()
    fresh()
    W.enter(901, "second", { job = "council", gang = 1 })
    W.enter(902, "third", { job = "council" })
    eq({ plan(780, { win = 9 }, 901), W.said(901) }, { false, "own_points" })
    eq(plan(780), true)
    W.act(901, "unplan", 1)
    eq({ W.said(901), #W.plans }, { "own_match", 1 })
    W.act(902, "unplan", 1)
    eq(#W.plans, 0)
    --@ What they planned themselves they can take back
    eq(plan(780, {}, 901), true)
    W.act(901, "unplan", W.plans[1].id)
    eq(#W.plans, 0)
    calm()
end)

test("the page: rows once for everybody, and again when something changed", function()
    fresh()
    plan(780, { note = "Match of the week" })
    W.enter(1, "char1", { gang = 1 })
    W.client(1, "open")
    W.client(900, "open")
    W.run(300)
    W.act(1, "plans")
    W.act(900, "plans")
    local rows, day, minute, may = table.unpack(W.last("plans", 1), 1, 4)
    local row = BattleWire.plan.unpack(rows[1])
    eq({ row.day, row.minute, row.note, row.arena, BattleWire.side.unpack(row.a).name, day, minute, may or false }, { DAY, 780, "Match of the week", 1, "Harbour", DAY, 720, false })
    eq(math.abs(row.left - 3590) < 15, true)
    eq(W.last("plans", 900)[4], { 1 })
    local before = W.count("plans", 1)
    plan(790)
    W.seconds(1)
    eq(W.count("plans", 1), before + 1)
    eq(#W.last("plans", 1)[1], 2)
    W.client(1, "shut")
    W.act(900, "unplan", 2)
    W.seconds(1)
    eq(W.count("plans", 1), before + 1)
    eq(#W.last("plans", 900)[1], 1)
    calm()
end)

test("matches of the config open by themselves, each time once", function()
    fresh(function(config)
        config.Schedule.every = {
            { at = "13:00", mode = "open", arena = "braddock", size = 3, note = "Every day" }, { at = "14:00", days = { "sun" }, mode = "gangs", a = 1, b = 2, arena = "airport" },
            { at = "25:00", mode = "open", arena = "airport" }, { at = "13:00", days = { "someday" }, mode = "open", arena = "airport" }, { at = "13:00", mode = "open", arena = "moon" },
        }
    end)
    eq(#W.console, 3)
    local list = all()
    eq({ #list, list[1].arena, list[1].every, list[1].id or false }, { 2, "braddock", true, false })
    till(771)
    eq({ #rooms(), rooms()[1].terms.size }, { 1, 3 })
    till(792)
    eq(#rooms(), 0)
    W.seconds(60)
    eq(#rooms(), 0)
    eq(os.date("%Y%m%d %H:%M", all()[1].at), "20261226 13:00")
    till(771 + 1440)
    eq(#rooms(), 1)
    eq(#W.plans, 0)
    calm()
end)

test("all places are taken: it is tried again until its time is over", function()
    fresh(function(config)
        config.Room.open = 1
    end)
    plan(780)
    till(769)
    local code = W.room(1)
    till(772)
    eq({ #rooms(), rooms()[1].code }, { 1, code })
    BattleRooms.cancel(BattleState.rooms[code])
    W.seconds(6)
    eq({ #rooms(), rooms()[1].planned ~= nil }, { 1, true })
end)

test("other scripts plan, read and delete", function()
    fresh()
    local at = os.time() + 7200
    local id = W.call(W.out.addSchedule, { mode = "gangs", a = 1, b = 2, arena = "prison", size = 5 }, at, "Event", "script")
    eq({ all()[1].id, all()[1].at, all()[1].note }, { id, at, "Event" })
    eq({ W.call(W.out.addSchedule, "x") }, { false, "bad_room" })
    eq({ W.call(W.out.addSchedule, { mode = "gangs", a = 1, b = 2, arena = "prison" }) }, { false, "bad_time" })
    eq({ W.call(W.out.removeSchedule, 99) }, { false, "no_plan" })
    eq({ W.call(W.out.removeSchedule, id), #all() }, { true, 0 })
end)

test("a hook refuses a time, and a switch turns all of it off", function()
    fresh()
    Config.Hooks.WillPlan = function()
        return false, "not_now"
    end
    eq({ plan(780), W.said(900) }, { false, "not_now" })
    fresh(function(config)
        config.Features.schedule = false
        config.Schedule.every = { { at = "13:00", mode = "open", arena = "airport" } }
    end)
    eq(plan(780), false)
    W.act(900, "plans")
    eq(W.count("plans", 900), 0)
    till(781)
    eq(#rooms(), 0)
    calm()
end)
