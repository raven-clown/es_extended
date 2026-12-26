load_module("raven_battleworld/tests/world.lua")
local W = _G.W

local PHASE, FIND

local function fresh(change, hooks)
    W.fresh()
    W.hooks = hooks
    W.boot(change)
    PHASE, FIND = BattleFlow.PHASE, BattleWire.FIND
end

local function calm()
    eq(W.errors, {}, "mistakes in threads")
end

local function quick(config)
    config.Points.least, config.Points.pair, config.Ranking.least, config.Ranking.keep = 1, 100, 1, 5
end

--@ A match of two gangs that side wins 2 : 0
---@return string code
local function played(side, options)
    local terms = { mode = 1, a = 1, b = 2, gangs = { 1, 2 }, rank = true, win = 3, draw = 1, lose = 0 }
    for key, value in pairs(options or {}) do
        terms[key] = value
    end
    local room, code = W.fight(2, terms)
    local first, second = side == 1 and 0 or 100, side == 1 and 100 or 0
    for round = 1, 2 do
        if round > 1 then
            W.till(code, PHASE.fight)
        end
        W.kill(first + 1, second + 1)
        W.kill(first + 1, second + 2)
        W.run(400)
        eq(room.flow.rounds[round] and room.flow.rounds[round].winner, side)
    end
    for _ = 1, 600 do
        if not BattleState.rooms[code] then
            break
        end
        W.run(100)
    end
    W.run(500)
    return code
end

local function gangs()
    W.gang(1, "Harbour")
    W.gang(2, "Ember")
    W.gang(3, "North")
end

local asked = 0
--@ What the page gets for a question
local function find(id, kind, a, b, c)
    asked = asked + 1
    W.client(id, "find", FIND[kind], asked, a, b, c)
    W.run(400)
    local answer = W.last("found", id)
    if answer and answer[2] == asked then
        return answer[3]
    end
end

local function open(id)
    W.client(id, "open")
    W.run(100)
end

local function past(data)
    local out = {}
    for i, row in ipairs(data.rows) do
        out[i] = BattleWire.past.unpack(row)
        out[i].a, out[i].b = BattleWire.side.unpack(out[i].a), BattleWire.side.unpack(out[i].b)
    end
    return out
end

test("periods are a few numbers, a season starts in January", function()
    fresh()
    local Boards = BattleBoards
    eq(Boards.written(20261226), { 20261226, 20261200, 0 })
    eq({ Boards.keys(1, 20261226, 3) }, { { 20261226 }, 20261226 })
    eq({ Boards.keys(2, 20261226, 3) }, { { 20261200 }, 20261201 })
    eq({ Boards.keys(3, 20261126, 3) }, { { 20261000, 20261100 }, 20261001 })
    eq({ Boards.keys(3, 20260226, 12) }, { { 20260100, 20260200 }, 20260101 })
    eq({ Boards.keys(4, 20261226, 3) }, { { 0 }, 0 })
end)

test("what the page sends as a filter is read again", function()
    fresh()
    local function known(name)
        return name == "wood"
    end
    local read = BattleBoards.read
    eq(read({ 1, 2, 3, 4 }, 5, known), { period = 1, mode = 2, arena = 3, sort = "rate" })
    eq(read({ 9, 9, 9, 9 }, 5, known), { period = 2, sort = "points" })
    eq(read({ 1.5, "x", {}, "wood" }, 5, known), { period = 2, sort = "wood" })
    eq(read("x", 5, known), { period = 2, sort = "points" })
    eq(read({ 1, 0, 0, "wool" }, 5, known), { period = 1, sort = "points" })
end)

test("a search is a code or a name", function()
    fresh()
    local search = BattleBoards.search
    eq({ search(" #a4k ") }, { "A4K", "#a4k" })
    eq({ search("Harbour") }, { nil, "harbour" })
    eq({ search("%_") }, { nil, "%_" })
    eq({ search("") }, {})
    eq({ search(("x"):rep(61)) }, {})
    eq({ search(5) }, {})
end)

test("never died counts as once, and averages are for a round", function()
    fresh()
    eq(BattleBoards.kda(7, 1, 0), 8.0)
    eq(BattleBoards.kda(7, 1, 3), 2.67)
    eq(BattleBoards.averages({ rounds = 4, kills = 6, damage = 402, assists = 2, revives = 1, deaths = 3, first = 1 }), { 1.5, 101, 0.5, 0.25, 0.25, 0.25 })
    eq(BattleBoards.averages({ rounds = 0, kills = 0, damage = 0, assists = 0, revives = 0, deaths = 0, first = 0 }), { 0.0, 0, 0.0, 0.0, 0, 0.0 })
    eq({ BattleBoards.streak({ 1, 1, 2 }) }, { 2, 1 })
    eq({ BattleBoards.streak({ 0, 1 }) }, { 0, 0 })
    eq({ BattleBoards.streak({}) }, { 0, 0 })
end)

test("a corrected result moves wins, points and the story by the difference", function()
    fresh()
    local match = { scoreA = 3, scoreB = 1, winner = 1, pointsA = 3, pointsB = 0, ranked = true, story = 7, storyA = 1, storyB = 0, worth = { 3, 1, 0 } }
    local change = BattleBoards.amend(match, 1, 3, 1)
    eq({ change.moreA, change.moreB, change.storyMoreA, change.storyMoreB, change.winner }, { -3, 3, -1, 1, 2 })
    eq({ change.wins, change.losses }, { { -1, 1 }, { 1, -1 } })
    change = BattleBoards.amend(match, 3, 2, 1)
    eq({ change.moreA, change.moreB, change.storyMoreA, change.wins }, { 0, 0, 0, { 0, 0 } })
    eq(BattleBoards.amend(match, 3, 1, 1), nil)
    match.ranked, match.story = false, 0
    change = BattleBoards.amend(match, 0, 3, 1)
    eq({ change.moreA, change.moreB, change.storyMoreB, change.wins }, { 0, 0, 0, { -1, 1 } })
    eq(BattleBoards.worth("5,2,1", {}), { 5, 2, 1 })
    eq(BattleBoards.worth("", { win = 3, draw = 1, lose = 0 }), { 3, 1, 0 })
    eq({ BattleBoards.ended(3, 3, 3), BattleBoards.ended(4, 1, 3), BattleBoards.ended(3, 2, 3), BattleBoards.ended(-1, 2, 3), BattleBoards.ended(1, 1, 3) }, { false, false, true, false, true })
end)

test("the history has what was played, for everybody, for a gang and for one person", function()
    fresh(quick)
    gangs()
    local first = played(1)
    local second = played(2)
    W.enter(500, "stranger", { gang = 3 })
    open(500)
    local data = find(500, "history", 1)
    local rows = past(data)
    eq({ #rows, rows[1].code, rows[2].code, data.more, data.matches }, { 2, second, first, false, 2 })
    eq({ rows[1].a.name, rows[1].b.name, rows[1].scoreA, rows[1].scoreB, rows[1].winner }, { "Harbour", "Ember", 0, 2, 2 })
    data = find(500, "history", 2)
    eq({ #data.rows, data.matches }, { 0, 0 })
    data = find(500, "history", 3)
    eq({ #data.rows, data.matches, data.wins }, { 0, 0, 0 })
    open(1)
    data = find(1, "history", 2)
    eq({ #data.rows, data.matches, data.wins, data.losses }, { 2, 2, 1, 1 })
    data = find(101, "history", 3)
    eq(data, nil)
    open(101)
    data = find(101, "history", 3)
    eq({ past(data)[1].side, data.wins, data.losses }, { 2, 1, 1 })
    calm()
end)

test("the history is searched by code and by name, and goes on where it stopped", function()
    fresh(function(config)
        quick(config)
        config.History.page = 5
    end)
    gangs()
    local code = played(1)
    --@ More of them, without playing
    for i = 1, 11 do
        local row = W.copy(W.matches[1])
        row.id, row.code, row.ended, row.a, row.nameA = #W.matches + 1, ("ZZ%03d"):format(i), row.ended + i, i % 2 == 0 and 3 or 1, "Old name"
        W.matches[row.id], W.people[row.id], W.arms[row.id], W.kills[row.id] = row, {}, {}, {}
    end
    open(1)
    local data = find(1, "history", 1)
    eq({ #data.rows, data.more }, { 5, true })
    local last = past(data)[5]
    data = find(1, "history", 1, nil, { last.ended, last.id })
    eq({ #data.rows, data.more, past(data)[1].code, data.next }, { 5, true, "ZZ006", true })
    last = past(data)[5]
    data = find(1, "history", 1, nil, { last.ended, last.id })
    eq({ #data.rows, data.more }, { 2, false })
    eq(past(find(1, "history", 1, code:sub(1, 4):lower()))[1].code, code)
    data = find(1, "history", 1, "nort")
    eq({ #data.rows, past(data)[1].a.name }, { 5, "North" })
    eq(#find(1, "history", 1, "nobody").rows, 0)
    eq(#find(1, "history", 1, "%").rows, 0)
    eq(#find(1, "history", 1, nil, { "x", "y" }).rows == 5, true)
    calm()
end)

test("a long name in Thai can be searched", function()
    fresh(quick)
    gangs()
    local name = ("กขคง"):rep(10)
    W.gang(1, name)
    local code = played(1)
    W.run(1000)
    open(101)
    eq(utf8.len(name), 40)
    local data = find(101, "history", 1, name)
    eq(data and past(data)[1].code, code)
    eq(W.flags, {})
    eq({ BattleBoards.search(("ก"):rep(41)) }, {})
    calm()
end)

test("one match has its rounds, its people with their weapons, and who made it", function()
    fresh(quick)
    gangs()
    local code = played(1)
    open(2)
    local data = find(2, "match", code)
    eq({ data.creator, #data.rounds, data.rounds[1][1], data.ranked, data.pointsA, data.pointsB, data.may }, { "council", 2, 1, true, 3, 0, nil })
    local first = BattleWire.played.unpack(data.people[1])
    eq({ first.name, first.kills, first.side, first.mvp }, { "char1", 4, 1, true })
    eq(first.arms, { { BattleLookup.weapon("WEAPON_KNIFE"), 4 } })
    eq(find(2, "match", "ZZZZZ"), false)
    eq(W.said(2), "no_match")
    eq(find(2, "match", { 1 }), false)
    calm()
end)

test("the council puts a result right: points, story, sums and everybody's numbers", function()
    fresh(quick)
    gangs()
    W.stories[1] = { id = 7, name = "Old debt", state = "running", a = { id = 1 }, b = { id = 2 }, scoreA = 4, scoreB = 2 }
    local code = played(1, { story = true })
    W.run(1000)
    eq({ W.points[1], W.points[2], W.scores[1] }, { 3, nil, 1 })
    open(900)
    eq(find(900, "match", code).may, true)
    eq(BattleRanking.sum and find(900, "players", { 4, 0, 0, 1 }) ~= nil, true)
    W.client(900, "amend", code, 1, 2, "the last round was won by hand")
    W.run(1500)
    eq(W.last("amended", 900), { code, true, n = 2 })
    eq({ W.points[1], W.points[2] }, { 0, 3 })
    --@ The story had 4 : 2 when it was asked
    eq({ W.scores[1], W.scores[2] }, { 3, 3 })
    local data = find(900, "match", code)
    eq({ data.fixes[1][1], data.fixes[1][2], data.fixes[1][3], data.fixes[1][4], data.fixes[1][5], data.fixes[1][6] }, { "council", "the last round was won by hand", 2, 0, 1, 2 })
    eq({ data.pointsA, data.pointsB, W.fixes[1].step }, { 0, 3, 0 })
    local board = find(900, "gangs", { 4 })
    eq({ BattleWire.gang.unpack(board.rows[1]).gang, BattleWire.gang.unpack(board.rows[1]).points }, { 2, 3 })
    local log = W.log[#W.log]
    eq({ log.kind, log.name, log.what }, { BattleWire.LOG.amend, "council", "1 : 2, the last round was won by hand" })
    calm()
end)

test("a result is only put right by somebody who may, with a reason, and to something possible", function()
    local refuse = false
    fresh(quick, function(hooks)
        hooks.WillAmend = function()
            return not refuse, "off"
        end
    end)
    gangs()
    local code = played(1)
    W.run(1000)
    local function try(id, a, b, reason, other)
        local before = W.count("notify", id)
        W.client(id, "amend", other or code, a, b, reason)
        W.run(600)
        return W.count("notify", id) > before and W.said(id) or "done"
    end
    eq(try(1, 0, 2, "I won"), "no_right")
    W.players[1].job = "council"
    eq(try(1, 0, 2, "I won"), "own_match")
    W.enter(700, "cousin", { job = "council", gang = 1 })
    eq(try(700, 0, 2, "we won"), "own_match")
    eq(try(900, 0, 2), "no_reason")
    eq(try(900, 0, 2, "   "), "no_reason")
    eq(try(900, 2, 2, "x"), "bad_score")
    eq(try(900, 3, 0, "x"), "bad_score")
    eq(try(900, -1, 0, "x"), "bad_score")
    eq(try(900, "a", {}, "x"), "bad_score")
    eq(try(900, 2, 0, "x"), "same_score")
    eq(try(900, 0, 2, "x", "ZZZZZ"), "no_match")
    refuse = true
    eq(try(900, 0, 2, "x"), "off")
    refuse = false
    eq({ #W.fixes, W.points[1] }, { 0, 3 })
    eq(try(900, 0, 2, "x"), "done")
    eq(#W.fixes, 1)
    calm()
end)

test("a corrected result is paid once, also through a crash and a lost answer", function()
    fresh(quick)
    gangs()
    local code = played(1)
    W.run(1000)
    W.refuse = true
    W.client(900, "amend", code, 0, 2, "wrong side")
    W.run(1000)
    eq({ W.points[1], W.fixes[1].step }, { 3, 1 })
    --@ Nobody corrects it again before that is settled
    W.client(900, "amend", code, 2, 0, "no")
    W.run(500)
    eq(W.said(900), "points_wait")
    W.crash()
    W.gang(1, "Harbour")
    W.refuse = false
    W.run(40000)
    eq({ W.points[1], W.points[2], W.fixes[1].step }, { 0, 3, 0 })
    W.crash()
    W.run(40000)
    eq({ W.points[1], W.points[2] }, { 0, 3 })
    W.enter(900, "council", { job = "council" })
    W.run(500)
    W.lost = 1
    local ok, why = W.call(W.out.amendMatch, code, 2, 0, "back again")
    --@ The reading was lost, nothing happened
    eq({ ok, why, #W.fixes }, { false, "not_now", 1 })
    ok = W.call(W.out.amendMatch, code, 2, 0, "back again")
    W.run(1000)
    eq({ ok, W.points[1], W.points[2] }, { true, 3, 0 })
    calm()
end)

test("a correction whose answer comes late counts once, and is paid without anybody asking again", function()
    fresh(quick)
    gangs()
    local code = played(1)
    W.run(1000)
    local real, held = Config.DatabaseAmend, {}
    --@ Still on its way when nobody waits for it any more
    Config.DatabaseAmend = function(...)
        held[#held + 1] = table.pack(...)
        error("the database did not answer", 0)
    end
    eq({ W.call(W.out.amendMatch, code, 0, 2, "x") }, { false, "not_now" })
    W.run(35000)
    eq({ W.call(W.out.amendMatch, code, 0, 2, "x") }, { false, "not_now" })
    Config.DatabaseAmend = real
    for _, one in ipairs(held) do
        W.call(function()
            real(table.unpack(one, 1, one.n))
        end)
    end
    W.run(60000)
    eq({ #W.fixes, W.fixes[1].step, W.points[1], W.points[2] }, { 1, 0, 0, 3 })
    W.errors = {}
end)

test("more corrections than one question answers are all paid", function()
    fresh(quick)
    gangs()
    local code = played(1)
    W.run(1000)
    for i = 1, 130 do
        W.fixes[i] = { id = i, match = 1, turn = i, code = code, step = 1, moreA = 0, moreB = 1, storyMoreA = 0, storyMoreB = 0 }
    end
    BattlePoints.mend()
    W.run(120000)
    eq({ W.points[2], W.fixes[130].step }, { 130, 0 })
    calm()
end)

test("what could not be taken from somebody is not given to them twice", function()
    fresh(quick)
    gangs()
    local code = played(1)
    W.run(1000)
    --@ A new month began, nearly nothing of it is on the board
    W.points[1] = 1
    eq(W.call(W.out.amendMatch, code, 0, 2, "x"), true)
    W.run(1000)
    eq({ W.points[1], W.points[2] }, { 0, 3 })
    eq(W.call(W.out.amendMatch, code, 2, 0, "x"), true)
    W.run(1000)
    eq({ W.points[1], W.points[2] }, { 1, 0 })
    eq(W.call(W.out.amendMatch, code, 0, 2, "x"), true)
    W.run(1000)
    eq(W.call(W.out.amendMatch, code, 2, 0, "x"), true)
    W.run(1000)
    eq({ W.points[1], W.points[2] }, { 1, 0 })
    calm()
end)

test("a corrected story never goes over what it needs, and a refusal is said", function()
    fresh(quick)
    gangs()
    W.stories[1] = { id = 7, name = "Old debt", state = "running", a = { id = 1 }, b = { id = 2 }, scoreA = 4, scoreB = 5, need = 5 }
    local code = played(1, { story = true })
    W.run(1000)
    W.stories[1].state = "ended"
    eq(W.call(W.out.amendMatch, code, 1, 2, "x"), true)
    W.run(1000)
    eq({ W.scores[1], W.scores[2], W.fixes[1].step }, { 3, 5, 0 })
    W.stories[1].need, W.stories[1].scoreA, W.stories[1].scoreB = 5, 5, 5
    Config.Gang.rescore = function()
        return true, "bad_score"
    end
    W.console = {}
    eq(W.call(W.out.amendMatch, code, 2, 1, "x"), true)
    W.run(1000)
    eq(#W.console, 1)
    calm()
end)

test("people without a gang get and lose the points of a corrected result too", function()
    fresh(quick)
    gangs()
    local code = played(1, { mode = 2, b = 0, gangs = { 1, nil } })
    W.run(1000)
    eq({ W.points[1], W.points.char101 }, { 3, nil })
    eq(W.call(W.out.amendMatch, code, 0, 2, "x"), true)
    W.run(1500)
    eq({ W.points[1], W.points.char101, W.points.char102 }, { 0, 3, 3 })
    calm()
end)

test("the ranking of players sorts, counts only people with enough matches, and asks the database once", function()
    fresh(function(config)
        quick(config)
        config.Ranking.least = 2
    end)
    gangs()
    played(1)
    open(1)
    eq(#find(1, "players", { 4, 0, 0, 1 }).rows, 0)
    played(1)
    W.run(6000)
    W.asked = 0
    local data = find(1, "players", { 4, 0, 0, 3 })
    open(2)
    open(101)
    find(2, "players", { 4, 0, 0, 3 })
    find(101, "players", { 4, 0, 0, 3 })
    eq(W.asked, 1)
    local first = BattleWire.ranked.unpack(data.rows[1])
    eq({ #data.rows, first.name, first.kills, first.gang, first.points, first.wins }, { 4, "char1", 8, 1, 6, 2 })
    eq(first.weapon, BattleLookup.weapon("WEAPON_KNIFE"))
    eq(#data.gangs, 2)
    eq(#find(1, "players", { 1, 3, 0, 1 }).rows, 0)
    calm()
end)

test("weapons: how many kills, and who kills most with them, everybody or the own gang", function()
    fresh(quick)
    gangs()
    played(1)
    played(2)
    open(1)
    local data = find(1, "weapons", { 4 })
    local knife = BattleLookup.weapon("WEAPON_KNIFE")
    eq({ data.rows[1], data.kills }, { { knife, 8, 2 }, 8 })
    data = find(1, "weapon", { 4 }, knife, 1)
    eq(#data.rows, 2)
    data = find(1, "weapon", { 4 }, knife, 2)
    local user = BattleWire.user.unpack(data.rows[1])
    eq({ #data.rows, user.name, user.kills, user.all, user.gang }, { 1, "char1", 4, 4, 1 })
    eq(find(1, "weapon", { 4 }, 9999, 1), false)
    eq(#find(1, "weapon", { 4 }, "WEAPON_NOTHING", 1).rows, 0)
    calm()
end)

test("the page of a person has everything about them", function()
    fresh(quick)
    gangs()
    played(1)
    played(1)
    local lost = played(2)
    open(2)
    local board = find(2, "players", { 4, 0, 0, 3 })
    local number = BattleWire.ranked.unpack(board.rows[1]).number
    local data = find(2, "person", number)
    eq({ data.name, data.sum[1], data.sum[2], data.sum[3], data.sum[4], data.people }, { "char1", 3, 2, 1, 8, 4 })
    eq(data.place, { 1, 4 })
    eq(data.streak, { 1, 2 })
    local point = BattleWire.point.unpack(data.line[1])
    eq({ #data.line, point.code, point.won, point.scoreA, point.scoreB, BattleWire.side.unpack(point.other).name }, { 3, lost, 2, 0, 2, "Ember" })
    eq({ data.foes.killed[3], data.foes.by[2], data.foes.round[1] }, { 4, "char101", 2 })
    eq(data.foes.weapon, { BattleLookup.weapon("WEAPON_KNIFE"), 2 })
    eq(BattleWire.arm.unpack(data.arms[1]).kills, 8)
    eq(find(2, "person", 0).name, "char2")
    eq(find(2, "person", 4444), false)
    calm()
end)

test("the place of everybody comes out of one question", function()
    fresh(quick)
    gangs()
    played(1)
    W.run(1000)
    W.placed = 0
    for _, id in ipairs({ 1, 2, 101, 102 }) do
        open(id)
        eq(find(id, "person", 0).place, { id < 100 and 1 or 3, 4 })
    end
    eq(W.placed, 1)
    calm()
end)

test("somebody who never fought has an empty page with their name", function()
    fresh(quick)
    W.enter(5, "fresh")
    open(5)
    local data = find(5, "person", 0)
    eq({ data.name, data.sum[1], data.place, #data.line, data.foes.killed, data.foes.round }, { "fresh", 0, false, 0, false, false })
    calm()
end)

test("a server can keep the pages of people to themselves", function()
    fresh(function(config)
        quick(config)
        config.Stats.open = "own"
    end)
    gangs()
    played(1)
    open(2)
    local number = BattleWire.ranked.unpack(find(2, "players", { 4, 0, 0, 3 }).rows[1]).number
    eq(find(2, "person", number), false)
    eq(W.said(2), "no_right")
    eq(find(2, "person", 0).name, "char2")
    open(900)
    eq(find(900, "person", number).name, "char1")
    calm()
end)

test("what is turned off is not answered", function()
    fresh(function(config)
        quick(config)
        config.Features.ranking = { gangs = true, players = false, weapons = false }
        config.Features.history = false
        config.Features.stats = false
    end)
    eq(BattleBook.features.results, false)
    W.enter(1, "a")
    open(1)
    eq({ find(1, "players", { 4 }), find(1, "weapons", { 4 }), find(1, "history", 1), find(1, "person", 0) }, { false, false, false, false })
    eq(#find(1, "gangs", { 4 }).rows, 0)
    eq(W.events["raven_battleworld:amend"], nil)
    calm()
end)

test("questions without the window, made up ones, and many at once", function()
    fresh(quick)
    W.enter(1, "a")
    eq(find(1, "history", 1), nil)
    open(1)
    W.client(1, "find", 99, 1)
    W.client(1, "find", "x", {})
    W.run(50)
    eq(#W.flags, 2)
    W.slow, W.asked = 300, 0
    for i = 1, 20 do
        W.client(1, "find", FIND.history, 1000 + i, 1)
    end
    W.run(3000)
    --@ The first and the newest one
    eq({ W.asked, W.last("found", 1)[2] }, { 2, 1020 })
    W.slow = nil
    calm()
end)

test("a database that fails says so and is asked again", function()
    fresh(quick)
    W.enter(1, "a")
    open(1)
    W.dead = true
    eq({ find(1, "gangs", { 4 }), W.said(1) }, { false, "not_now" })
    eq(find(1, "person", 0), false)
    W.dead = false
    eq(#find(1, "gangs", { 4 }).rows, 0)
    calm()
end)

test("points of other scripts: once for each ref, apart from the real ones, with the script", function()
    fresh(quick)
    gangs()
    played(1)
    W.invoker = "raven_event"
    local add = W.out.addPoints
    eq(W.call(add, 1, 5, "Won the race", "race-1"), true)
    eq({ W.call(add, 1, 5, "Won the race", "race-1") }, { true, "counted" })
    eq({ W.call(add, "char1", 5, "again", "race-1") }, { true, "counted" })
    eq(W.call(add, "char2", 50, "offline", 7), true)
    eq(W.call(W.out.removePoints, "char2", 20, "cheated", "x"), true)
    eq({ #W.extra, W.extra[1].by, W.extra[1].amount, W.extra[3].amount, W.extra[2].ref }, { 3, "raven_event", 5, -20, "7" })
    eq({ W.call(add, 1, 0) }, { false, "bad_amount" })
    eq({ W.call(add, 1, -5) }, { false, "bad_amount" })
    eq({ W.call(add, 1, 1.5) }, { false, "bad_amount" })
    eq({ W.call(add, 1, 1e12) }, { false, "bad_amount" })
    eq({ W.call(add, 777, 5) }, { false, "no_player" })
    eq({ W.call(add, 1, 5, "x", ("r"):rep(81)) }, { false, "bad_ref" })
    eq({ W.call(add, 1, 5, "x", {}) }, { false, "bad_ref" })
    W.run(6000)
    open(1)
    local rows = find(1, "players", { 4, 0, 0, 1 }).rows
    local first, second = BattleWire.ranked.unpack(rows[1]), BattleWire.ranked.unpack(rows[2])
    eq({ first.name, first.points, first.more, second.name, second.points, second.more }, { "char2", 3, 30, "char1", 3, 5 })
    --@ With a mode they do not count
    eq(BattleWire.ranked.unpack(find(1, "players", { 4, 1, 0, 1 }).rows[1]).more, nil)
    W.invoker = nil
    calm()
end)

test("an answer that got lost does not count points twice", function()
    fresh(quick)
    W.enter(1, "a")
    local add = W.out.addPoints
    --@ It is looked up, written and the answer is lost, then looked up again
    local write = Config.DatabaseExtra
    Config.DatabaseExtra = function(row)
        write(row)
        error("the answer got lost", 0)
    end
    eq(W.call(add, 1, 5, "x", "a"), true)
    Config.DatabaseExtra = write
    eq({ W.call(add, 1, 5, "x", "a") }, { true, "counted" })
    eq(#W.extra, 1)
    W.dead = true
    eq({ W.call(add, 1, 5, "x", "b") }, { false, "failed" })
    W.dead = false
    --@ Two at the same time
    local answers = {}
    for i = 1, 2 do
        CreateThread(function()
            answers[i] = add(1, 5, "x", "c")
        end)
    end
    W.run(200)
    eq({ answers, #W.extra }, { { true, true }, 2 })
    calm()
end)

test("a number a script registers is on the page and sorts the ranking", function()
    fresh(quick)
    gangs()
    played(1)
    W.invoker = "raven_mine"
    local register, add = W.out.registerStat, W.out.addStat
    eq({ W.call(add, 1, "ore", 5, "a") }, { false, "no_stat" })
    eq(W.call(register, "ore", "Ore in fights"), true)
    eq(W.call(register, "ore", "Ore"), true)
    eq({ W.call(register, "points", "x") }, { false, "bad_name" })
    eq({ W.call(register, "a b", "x") }, { false, "bad_name" })
    eq({ W.call(register, "x", "") }, { false, "bad_label" })
    W.invoker = "raven_other"
    eq({ W.call(register, "ore", "Mine now") }, { false, "taken" })
    W.invoker = "raven_mine"
    eq(W.call(add, 2, "ore", 12, "a"), true)
    eq(W.call(add, 2, "ore", -2, "b"), true)
    open(1)
    eq(W.last("window", 1)[1].more, { { "ore", "Ore" } })
    local data = find(1, "players", { 4, 0, 0, "ore" })
    local row = BattleWire.ranked.unpack(data.rows[1])
    eq({ #data.rows, row.name, row.value, row.more }, { 1, "char2", 10, nil })
    eq(find(1, "person", row.number).more, { { "Ore", 10 } })
    --@ The script stops, the page forgets the number and the table keeps it
    W.fire("onResourceStop", "raven_mine")
    eq(#BattleExtra.stats(), 0)
    eq(#W.extra, 2)
    W.invoker = nil
    calm()
end)

test("points of a gang go to raven_gangsystem", function()
    fresh(quick)
    gangs()
    eq(W.call(W.out.addGangPoints, 1, 10, "Zone", "z1"), true)
    eq(W.call(W.out.addGangPoints, 1, 10, "Zone", "z1"), true)
    eq(W.points[1], 10)
    eq(W.call(W.out.addGangPoints, 1, -4, "Zone", "z2"), true)
    eq(W.points[1], 6)
    W.state.raven_gangsystem = "missing"
    eq({ W.call(W.out.addGangPoints, 1, 10, "Zone", "z3") }, { false, "no_gang" })
    calm()
end)

test("exports read numbers, rankings and matches", function()
    fresh(quick)
    gangs()
    local code = played(1)
    local out = W.out
    local stats = W.call(out.getStats, 1)
    eq({ stats.matches, stats.kills, stats.kda, stats.rate, stats.points }, { 1, 4, 4.0, 100, 3 })
    eq(W.call(out.getStats, "char1", "month").kills, 4)
    eq({ W.call(out.getStats, 1, "week") }, {})
    eq({ W.call(out.getStats, 555) }, {})
    eq(W.call(out.getAverages, 1).kills, 2.0)
    eq({ W.call(out.getWeapon, 1, "WEAPON_KNIFE").kills, W.call(out.getWeapon, 1, "WEAPON_BAT").kills, #W.call(out.getWeapon, 1) }, { 4, 0, 1 })
    eq(W.call(out.getWeaponRanking, "WEAPON_KNIFE", "ever", 1)[1].identifier, "char1")
    eq({ W.call(out.getRanking, "gangs")[1].gang, W.call(out.getRanking, "kills", "day", 2)[1].identifier, #W.call(out.getRanking, "kills", "day", 2) }, { 1, "char1", 2 })
    eq({ W.call(out.getRanking, "money") }, {})
    local match = W.call(out.getMatch, code)
    eq({ match.a.name, match.scoreA, #match.people, match.rounds[1].winner, match.corrected }, { "Harbour", 2, 4, 1, false })
    eq({ W.call(out.getMatch, "nothing") }, {})
    local list = W.call(out.getMatches, 101, 5)
    eq({ #list, list[1].code, list[1].side, list[1].kills }, { 1, code, 2, 0 })
    calm()
end)

test("one line about the result, not for people who fight", function()
    fresh(quick)
    gangs()
    W.enter(50, "cousin", { gang = 1 })
    W.enter(51, "stranger")
    W.enter(52, "fighter", { gang = 1 })
    BattleState.add({ people = {}, byWho = {} }, 52, "fighter", "F", 1).here = true
    played(1)
    local function news(id)
        for _, message in ipairs(W.sent) do
            if message.name == "raven_battleworld:notify" and message.to == id then
                local text, _, key = RavenNotice.new(Config.Locale).read(table.unpack(message.args, 1, message.args.n))
                if key and key:match("^news") then
                    return text
                end
            end
        end
    end
    eq(news(50), "Harbour beat Ember 2 : 0, best player char1")
    eq({ news(51), news(52), news(1) }, {})
    calm()
end)

test("everybody can hear about it, or nobody", function()
    fresh(function(config)
        quick(config)
        config.Announce.to = "all"
    end)
    gangs()
    W.enter(51, "stranger")
    played(2)
    eq(W.said(51), "news_best")
    fresh(function(config)
        quick(config)
        config.Features.announce = false
    end)
    gangs()
    W.enter(50, "cousin", { gang = 1 })
    played(1)
    eq(W.count("notify", 50), 0)
    calm()
end)

test("the best moment: the most in a few seconds, with the way of everybody near", function()
    fresh(quick)
    gangs()
    local code = played(1)
    local play = W.last("play", 101)[1]
    eq({ play.who, #play.deeds, play.again }, { 1, 2, true })
    eq(#play.people >= 3, true)
    eq({ play.people[1][1], #play.people[1][2] }, { 1, #play.steps * 4 })
    eq(play.deeds[1][2], BattlePlay.KIND.kill)
    local steps, way = play.steps, play.people[1][2]
    local x = BattlePlay.at(steps, way, play, play.length)
    eq(type(x), "number")
    eq({ W.count("play", 101), W.count("play", 900) }, { 1, 0 })
    --@ The big screens last longer by it
    eq(W.last("final", 1)[1].play > 0, true)
    eq(#code, 5)
    calm()
end)

test("without the feature nobody's way is written down", function()
    fresh(function(config)
        quick(config)
        config.Features.play = false
    end)
    gangs()
    played(1)
    eq({ W.count("play"), W.last("final", 1)[1].play }, { 0 })
    calm()
end)

test("somebody who was down before the moment lies where they fell until they are helped up", function()
    fresh()
    local play = BattlePlay.new({ within = 8000, lead = 2500, tail = 1500, people = 10, near = 25 })
    play.start(1)
    for now = 0, 14000, 200 do
        if now == 12000 then
            play.deed(now, 1, 2, 2)
        end
        play.frame(now, function(out)
            out[1], out[2], out[3], out[4], out[5] = 1, 20.0, 0.0, 30.9, 10.0
            out[6], out[7], out[8], out[9], out[10] = 2, 40.0, 0.0, 30.2, now < 12000 and 90.0 + BattlePlay.DOWN or 90.0
            return 10
        end)
        play.step(now)
    end
    local best, middle = play.best(), { x = 20, y = 0, z = 30 }
    local way = BattlePlay.pack(best.ways[2], middle)
    local x, _, _, h, speed, down = BattlePlay.at(best.steps, way, middle, 0)
    eq({ best.places, x, h, speed, down }, { { 1, 2 }, 40.0, 90.0, 0.0, true })
    _, _, _, h, _, down = BattlePlay.at(best.steps, way, middle, best.length)
    eq({ h, down }, { 90.0, false })
end)

test("people who are down are written down too", function()
    fresh(quick)
    gangs()
    local room = W.fight(3, { mode = 1, a = 1, b = 2, gangs = { 1, 2 } })
    W.kill(1, 101)
    W.run(1000)
    W.kill(1, 102)
    W.run(1000)
    W.kill(1, 103)
    W.run(300)
    local best, seen = room.play.best(), false
    for i, place in ipairs(best.places) do
        for k = 4, #best.ways[i], 4 do
            seen = seen or place ~= best.who and best.ways[i][k] and best.ways[i][k] >= BattlePlay.DOWN
        end
    end
    eq(seen, true)
    calm()
end)

test("a round that is played again is not the best moment", function()
    fresh()
    local play = BattlePlay.new({ within = 8000, lead = 2000, tail = 1000, people = 5, near = 20 })
    local at = 0
    local function pass(ms)
        for _ = 1, ms // 200 do
            at = at + 200
            play.frame(at, function(out)
                out[1], out[2], out[3], out[4], out[5] = 1, at / 1000, 0.0, 0.0, 90.0
                out[6], out[7], out[8], out[9], out[10] = 2, 5.0, 0.0, 0.0, 0.0
                out[11], out[12], out[13], out[14], out[15] = 3, 500.0, 0.0, 0.0, 0.0
                return 15
            end)
            play.step(at)
        end
    end
    play.start(1)
    pass(5000)
    play.deed(at, 1, 1, 2, 4)
    pass(400)
    play.deed(at, 1, 1, 3, 4)
    pass(2000)
    local best = play.best()
    --@ Whoever was far away is in it because something was done to them
    eq({ best.who, best.worth, best.places, best.span }, { 1, 20, { 1, 2, 3 }, 400 })
    eq(best.length > 3000, true)
    play.takeBack(1)
    eq(play.best(), nil)
    play.start(1)
    pass(1000)
    play.deed(at, 2, 1, 1, 4)
    play.finish(at, 2, 2)
    eq({ play.best().who, play.best().clutch, play.best().worth }, { 2, true, 23 })
    play.start(2)
    pass(1000)
    play.deed(at, 1, 2, 2)
    pass(3000)
    eq(play.best().round, 1)
end)
