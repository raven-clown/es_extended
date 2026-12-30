load_module("raven_police/tests/world.lua")
local W = _G.W

local function scene(change)
    W.fresh()
    W.boot(change)
    W.officer(1, "cop", { name = "Kit Arden" })
    W.officer(3, "partner", { name = "Ben Sato", grade = 0 })
    W.join(2, "shop", { at = 500.0, name = "Nora Vance" })
end

local function clean()
    eq(W.errors, {})
end

local function at(x, y)
    return vector3(x + 0.0, (y or 0) + 0.0, 0.0)
end

local function add(kind, x, options)
    local id, why = W.out.addCase(kind, at(x or 500), options)
    W.run(20)
    return id, why
end

--@ Officer 1 goes there and closes it
local function solve(id, result)
    W.op(1, "take", id)
    W.go(1, 500)
    W.seconds(2)
    W.op(1, "finish", id, PoliceWire.END[result or "caught"])
    W.run(100)
end

test("a new case reaches officers on duty and nobody else", function()
    scene()
    W.officer(4, "late")
    W.setDuty(4, false)
    local id = add("steal", 500, { title = "Car broken into" })
    local case = PoliceWire.alert.unpack(W.last("alert", 1)[1])
    eq({ case.id, case.n, case.kind, case.title, case.x }, { id, 1, 3, "Car broken into", 500 })
    eq({ W.count("alert", 3), W.count("alert", 2), W.count("alert", 4) }, { 1, 0, 0 })
    W.setDuty(4, true)
    eq(#W.last("open", 4)[1], 1)
    clean()
end)

test("a call to the police number becomes a case with who called, a hidden one without", function()
    scene()
    W.fire("raven_phone:serviceCalled", 2, "police", { number = "191" })
    W.run(50)
    local case = W.out.getCases()[1]
    eq({ case.kind, case.byName, case.by, case.coords.x }, { "call", "Nora Vance", "shop", 500.0 })
    W.fire("raven_phone:serviceCalled", 2, "ambulance", {})
    W.run(50)
    eq(#W.out.getCases(), 1)
    W.join(5, "ghost", { at = 900.0 })
    W.fire("raven_phone:serviceCalled", 5, "police", { hidden = true })
    W.run(50)
    eq(W.out.getCases()[2].byName, nil)
    clean()
end)

test("a request of the phone is one case, however often it asks, and the call for it makes no second one", function()
    scene()
    local ask = { ref = 77, playerId = 2, name = "Nora Vance", phone = "0812345678", coords = at(500), bucket = 0 }
    local id, crew, ends = W.out.openService("police", ask)
    W.fire("raven_phone:serviceCalled", 2, "police", { number = "191", request = 77 })
    W.run(50)
    eq({ #W.out.getCases(), crew, ends }, { 1, {}, { "caught", "fined", "nobody", "false" } })
    eq({ W.out.takeCase(3, id) }, { true })
    --@ The card came with the first one only
    eq({ select(2, W.out.openService("police", ask)) }, { { 3 }, ends })
    eq({ W.out.takeCase(3, id) }, { false, "on_it" })
    --@ Another request a moment later is a report of its own, the phone has its own limits
    ask.ref, ask.coords = 78, at(5000)
    eq(W.out.openService("police", ask) ~= id, true)
    eq({ W.out.openService("mechanic", { ref = 1, coords = at(1) }) }, { false, "no kind in Config.Kinds is for this service" })
    eq({ W.out.openService("police", {}) }, { false, "there is no ref" })
    clean()
end)

test("the phone hears who sees the card of a new case, so it does not say it again", function()
    scene()
    local ask = { ref = 77, playerId = 2, coords = at(500), bucket = 0 }
    local seen = select(4, W.out.openService("police", ask))
    table.sort(seen.players)
    local cards = {}
    for id = 1, 9 do
        if W.last("alert", id) then
            cards[#cards + 1] = id
        end
    end
    eq({ seen.key, seen.players }, { "case:call", cards })
    eq(#cards > 0, true)
    ask.ref = 78
    eq(select(4, W.out.openService("police", ask)), nil)
    clean()
end)

test("where the phone does not tell the place of a caller, a call to the number makes no case", function()
    scene()
    W.fire("raven_phone:serviceCalled", 2, "police", { number = "191", located = false })
    W.run(50)
    eq(#W.out.getCases(), 0)
    eq((W.out.openService("police", { ref = 77, playerId = 2, bucket = 0 })), false)
    eq(#W.out.getCases(), 0)
    clean()
end)

test("the window knows which case came from a request of the phone", function()
    scene()
    local id = add("call", 500, { by = 2 })
    W.op(1, "open")
    eq(PoliceWire.case.unpack(W.last("board", 1)[1].cases[1]).call, nil)
    eq((W.out.openService("police", { ref = 77, playerId = 2, coords = at(505), bucket = 0 })), id)
    W.seconds(3)
    eq(PoliceWire.case.unpack(W.last("board", 1)[1].cases[1]).call, true)
    clean()
end)

test("the phone takes, leaves and closes a case with the rights of the board", function()
    scene()
    local id = add("call")
    eq({ W.out.takeCase(2, id) }, { false, "no_right" })
    eq({ W.out.takeCase(1, id), W.events_of("caseTaken")[1][2] }, { true, 1 })
    eq({ W.out.leaveCase(1, id + 1) }, { false, "case_gone" })
    eq({ W.out.leaveCase(1, id), #W.out.getCases()[1].crew }, { true, 0 })
    W.out.takeCase(1, id)
    W.out.takeCase(3, id)
    eq({ W.out.finishCase(3, id, "caught") }, { false, "not_owner" })
    eq({ W.out.finishCase(1, id, "expired") }, { false, "not_now" })
    eq({ W.out.finishCase(1, id, "nobody") }, { true })
    eq({ W.out.finishCase(1, id, "nobody") }, { false, "case_gone" })
    eq(#W.flags, 0)
    clean()
end)

test("the same person can not fill the board, and the same thing is one case", function()
    scene()
    local first = add("call", 500, { by = 2 })
    eq({ add("call", 900, { by = 2 }) }, { false, "reported a moment ago" })
    eq(add("call", 520, { by = 3 }), first)
    eq(W.out.getCases()[1].count, 2)
    eq(W.count("alert", 1), 1)
    W.seconds(61)
    eq(add("call", 900, { by = 2 }) ~= first, true)
    clean()
end)

test("only so many cases, and nothing from another dimension or without a place", function()
    scene(function(config)
        config.Board.most = 2
    end)
    add("steal", 100)
    add("steal", 300)
    eq({ add("steal", 500) }, { false, "there are too many open cases" })
    eq({ add("rob", 500, { bucket = 4 }) }, { false, "not in the city" })
    eq({ add("bank", 500) }, { false, "there is no such kind in Config.Kinds" })
    for _, place in ipairs({ "here", 5, { x = 1 }, { x = 0 / 0, y = 1 }, { x = math.huge, y = 1 } }) do
        eq(W.out.addCase("rob", place), false)
    end
    eq(W.out.addCase("rob"), false)
    clean()
end)

test("the pin stays inside the blur, and the real place never leaves the server", function()
    scene(function(config)
        config.Kinds[2].blur = 50
        config.Features.board = { merge = false }
    end)
    for i = 1, 20 do
        add("rob", 500 + i)
    end
    for _, case in ipairs(W.out.getCases()) do
        eq(math.abs(case.coords.x - 510) <= 62 and math.abs(case.coords.y) <= 52, true)
    end
    clean()
end)

test("taking a case: a waypoint for the officer, the name for everybody else", function()
    scene()
    local id = add("steal")
    W.op(3, "take", id)
    eq(PoliceWire.alert.unpack(W.last("mine", 3)[1]).x, 500)
    eq(W.last("taken", 1), { id, "Ben Sato", n = 2 })
    eq(W.events_of("caseTaken")[1][2], 3)
    W.op(1, "take", id)
    eq(#W.out.getCases()[1].crew, 2)
    W.op(1, "take", id)
    eq(W.told(1), "on_it")
    clean()
end)

test("two officers who press at the same moment are both on it, in the order they came", function()
    scene()
    local id = add("steal")
    W.events["raven_police:op"](3, PoliceWire.OP.take, id)
    W.events["raven_police:op"](1, PoliceWire.OP.take, id)
    W.run(100)
    local crew = W.out.getCases()[1].crew
    eq({ crew[1].playerId, crew[2].playerId }, { 3, 1 })
    clean()
end)

test("only who took it first closes it, with a result the config has", function()
    scene()
    local id = add("steal")
    W.op(3, "take", id)
    W.op(1, "take", id)
    W.op(1, "finish", id, 1)
    eq({ W.told(1), #W.out.getCases() }, { "not_owner", 1 })
    W.op(3, "finish", id, PoliceWire.END.expired)
    eq({ #W.flags, #W.out.getCases() }, { 1, 1 })
    W.op(3, "finish", id, PoliceWire.END.caught)
    eq({ #W.out.getCases(), W.last("over", 1)[1] }, { 0, id })
    eq(W.rows.cases[id].crew[1].member, "partner")
    W.op(3, "finish", id, PoliceWire.END.caught)
    eq(W.told(3), "case_gone")
    clean()
end)

test("somebody without the job takes, closes and sees nothing", function()
    scene()
    local id = add("steal")
    for _, op in ipairs({ "open", "take", "finish" }) do
        W.op(2, op, id, 1)
        eq(W.told(2), "no_right")
    end
    eq({ #W.flags, #W.out.getCases(), W.count("board", 2) }, { 3, 1, 0 })
    eq(W.page(2), false)
    clean()
end)

test("leaving, going off duty or another job gives the case back", function()
    local ways = {
        function() W.op(3, "leave") end,
        function() W.setDuty(3, false) end,
        function() W.setJob(3, "taxi") end,
        function() W.leave(3) end,
    }
    for i, happens in ipairs(ways) do
        scene()
        local id = add("steal")
        W.op(3, "take", id)
        happens()
        eq(W.last("taken", 1), { id, false, n = 2 }, "way " .. i)
        eq(#W.out.getCases()[1].crew, 0)
        clean()
    end
end)

test("nobody goes: gone after five minutes and written down, but no work", function()
    scene()
    local id = add("steal")
    W.seconds(299)
    eq(#W.out.getCases(), 1)
    W.seconds(3)
    eq(#W.out.getCases(), 0)
    eq(W.rows.cases[id].result, PoliceWire.END.expired)
    eq(W.call(W.out.getWork, W.epoch, os.time()), {})
    clean()
end)

test("a case that was taken is closed after half an hour and nobody gets it counted", function()
    scene()
    local id = add("steal")
    W.op(1, "take", id)
    W.go(1, 500)
    W.minutes(31)
    eq({ W.rows.cases[id].result, W.rows.cases[id].crew[1].counts, W.told(1) }, { PoliceWire.END.late, false, "case_late" })
    clean()
end)

test("the pay counts who was there, with the seconds it took", function()
    scene()
    local id = add("steal")
    W.op(1, "take", id)
    W.op(3, "take", id)
    W.seconds(60)
    W.go(1, 480)
    W.seconds(5)
    W.op(1, "finish", id, PoliceWire.END.caught)
    W.seconds(2)
    local work = W.call(W.out.getWork, W.epoch, os.time())
    eq(#work, 1)
    eq({ work[1].id, work[1].paid, work[1].about }, { id, 0, "" })
    eq({ work[1].crew[1].member, work[1].crew[1].name, work[1].crew[1].counts }, { "cop", "Kit Arden", true })
    eq(work[1].crew[1].seconds >= 60 and work[1].crew[1].seconds <= 62, true)
    eq({ work[1].crew[2].member, work[1].crew[2].counts, work[1].crew[2].seconds }, { "partner", false })
    clean()
end)

test("a false report, a report of their own and a friend who reports again and again do not count", function()
    scene()
    local function counts(id)
        return W.rows.cases[id].crew[1].counts
    end
    local a = add("steal")
    solve(a, "false")
    eq(counts(a), false)
    local b = add("steal", 500, { by = 1 })
    solve(b)
    eq(counts(b), false)
    W.seconds(61)
    local c = add("steal", 500, { by = 2 })
    solve(c)
    eq(counts(c), true)
    W.seconds(61)
    local d = add("steal", 500, { by = 2 })
    solve(d)
    eq(counts(d), false)
    W.minutes(11)
    local e = add("steal", 500, { by = 2 })
    solve(e)
    eq(counts(e), true)
    clean()
end)

test("two spans next to each other have every case once", function()
    scene()
    for i = 1, 6 do
        solve((add("steal")))
        W.seconds(70 + i)
    end
    local all, seen = 0, {}
    for from = W.epoch, os.time() - 60, 60 do
        for _, row in ipairs(W.call(W.out.getWork, from, from + 60)) do
            all, seen[row.id] = all + 1, true
        end
    end
    eq(all, 6)
    eq({ W.call(W.out.getWork, W.epoch, os.time() + 60) }, { nil, "to is not over yet" })
    eq({ W.call(W.out.getWork, "x", 5) }, { nil, "since and to have to be moments" })
    clean()
end)

test("the database dies: a case is closed anyway, the pay waits, and nothing is lost", function()
    scene()
    local id = add("steal")
    W.dead = true
    solve(id)
    eq({ #W.out.getCases(), W.rows.cases[id] }, { 0 })
    eq({ W.call(W.out.getWork, W.epoch, os.time()) }, { nil, "database" })
    W.dead = nil
    W.seconds(10)
    eq(#W.call(W.out.getWork, W.epoch, os.time()), 1)
    eq(#W.events_of("caseClosed"), 1)
    clean()
end)

test("a database that is locked for minutes loses nothing", function()
    for _, how in ipairs({ "silent", "refuses" }) do
        scene()
        local write, writes = Config.DatabaseCase, Config.DatabaseWrites
        Config.DatabaseCase = function()
            Wait(how == "silent" and 20000 or 10)
            error(how == "silent" and Config.DatabaseSilence or "the server is read only", 0)
        end
        if how == "refuses" then
            Config.DatabaseWrites = function()
                error("the server is read only", 0)
            end
        end
        solve(add("steal"))
        W.minutes(5)
        eq({ W.call(W.out.getWork, W.epoch, os.time()) }, { nil, "database" }, how)
        Config.DatabaseCase, Config.DatabaseWrites = write, writes
        W.minutes(1)
        eq(#W.call(W.out.getWork, W.epoch, os.time()), 1, how)
        clean()
    end
end)

test("a line the database never takes does not hold up the others", function()
    scene()
    local write = Config.DatabaseCase
    local bad = add("steal")
    Config.DatabaseCase = function(case)
        if case.id == bad then
            error("a column is missing", 0)
        end
        write(case)
    end
    solve(bad)
    local good = add("rob", 2000)
    W.op(3, "take", good)
    W.op(3, "finish", good, PoliceWire.END.nobody)
    W.minutes(1)
    eq({ W.rows.cases[bad], W.rows.cases[good] ~= nil }, { nil, true })
    clean()
end)

test("no case can be reported before the ids are known, and an id is never used again", function()
    W.fresh()
    W.dead = true
    W.boot()
    eq({ add("steal") }, { false, "not ready" })
    eq({ W.call(W.out.getWork, W.epoch, os.time()) }, { nil, "database" })
    W.dead = nil
    W.seconds(10)
    W.officer(1, "cop")
    local first = add("steal")
    solve(first)
    W.epoch = W.epoch - 3600
    W.crash()
    W.epoch = W.epoch + 3600
    eq(add("steal") > first, true)
    clean()
end)

test("a script closes a case", function()
    scene()
    local id = add("steal")
    eq(W.out.closeCase(id), true)
    eq(W.out.closeCase(id), false)
    eq(W.out.closeCase("x"), false)
    W.run(50)
    eq(W.rows.cases[id].result, PoliceWire.END.script)
    clean()
end)

test("a hook keeps an officer away from a case, one that waits does not let them in twice", function()
    scene()
    W.hooks = function(hooks)
        hooks.WillTake = function(officer)
            Wait(300)
            return officer ~= 3, "Wait for your partner"
        end
    end
    W.boot()
    local id = add("steal")
    W.op(3, "take", id)
    W.run(500)
    eq(W.told(3), "Wait for your partner")
    W.op(1, "take", id)
    W.op(1, "take", id)
    W.run(500)
    eq({ #W.out.getCases()[1].crew, W.told(1) }, { 1, "on_it" })
    clean()
end)

test("countPolice counts officers on duty", function()
    scene()
    W.join(5, "mayor", { job = "council" })
    eq(W.out.countPolice(), 2)
    W.setDuty(3, false)
    eq(W.out.countPolice(), 1)
    W.leave(1)
    eq(W.out.countPolice(), 0)
    eq({ W.out.hasRight(3, "take"), W.out.hasRight(5, "card"), W.out.hasRight("x", "card") }, { false, true, false })
    clean()
end)

--@ The window

test("the window gets everything once, then only what changed", function()
    scene()
    local id = add("rob", 500, { by = 2, phone = "081 552", weapon = 99, note = "Two of them" })
    W.op(1, "open")
    local board = W.last("board", 1)[1]
    local case = PoliceWire.case.unpack(board.cases[1])
    eq({ board.full, case.id, case.by, case.phone, case.weapon, case.note }, { true, id, "Nora Vance", "081 552", 99, "Two of them" })
    eq({ #board.officers, #board.moves, table.unpack(board.me, 1, 4) }, { 2, 8, 1, true, true, true })
    local before = W.count("board", 1)
    W.seconds(6)
    eq(W.count("board", 1), before)
    W.op(3, "take", id)
    board = W.last("board", 1)[1]
    eq({ board.full, #board.cases, #board.officers, PoliceWire.case.unpack(board.cases[1]).crew, board.latest }, { nil, 1, 1, { 3 } })
    W.go(3, 40)
    W.seconds(3)
    eq(W.last("board", 1)[1].moves, { 3, 40, 0, 90 })
    clean()
end)

test("nothing is looked at while nobody has the window open", function()
    scene()
    add("steal")
    W.op(1, "open")
    W.op(1, "close")
    W.seconds(5)
    local count = #W.sent
    W.go(3, 90)
    W.seconds(30)
    eq(#W.sent, count)
    clean()
end)

test("the window closes for who goes off duty or gets handcuffs", function()
    scene()
    W.op(1, "open")
    W.setDuty(1, false)
    eq(W.last("board", 1)[1], false)
    W.op(3, "open")
    W.cuff(3)
    eq(W.last("board", 3)[1], false)
    W.op(3, "open")
    eq(W.told(3), "you_in_cuffs")
    clean()
end)

test("whoever goes down sees nothing more, also when their game says nothing", function()
    for _, says in ipairs({ true, false }) do
        scene()
        W.op(1, "open")
        W.players[1].down = true
        if says then
            W.op(1, "close")
        end
        W.seconds(3)
        local count = W.count("board", 1)
        for i = 1, 10 do
            W.go(3, i * 5)
            W.seconds(2)
        end
        eq(W.count("board", 1), count)
        W.op(1, "open")
        eq({ W.told(1), W.count("board", 1) }, { "you_dead", count })
        clean()
    end
end)

test("in handcuffs or down nobody takes or closes a case", function()
    scene()
    local id = add("steal")
    W.cuff(1)
    W.op(1, "take", id)
    eq({ W.told(1), W.out.getCases()[1].taken }, { "you_in_cuffs" })
    W.out.setCuffed(1, false)
    W.op(1, "take", id)
    W.cuff(1)
    W.op(1, "finish", id, PoliceWire.END.caught)
    eq({ W.told(1), #W.out.getCases() }, { "you_in_cuffs", 1 })
    W.players[3].down = true
    W.op(3, "take", id)
    eq({ W.told(3), #W.out.getCases()[1].crew }, { "you_dead", 1 })
    clean()
end)

test("whoever leaves a case hears that nobody goes there before it stops being theirs", function()
    scene()
    local id = add("steal")
    W.op(1, "take", id)
    W.sent = {}
    W.op(1, "leave")
    local names = {}
    for _, message in ipairs(W.sent) do
        names[#names + 1] = message.to == 1 and message.name or nil
    end
    eq(names, { "raven_police:taken", "raven_police:mine" })
    clean()
end)

test("closed cases show up below, never with an identifier in them", function()
    scene()
    W.op(3, "open")
    local id = add("steal", 500, { by = 2 })
    solve(id)
    W.seconds(1)
    local board = W.last("board", 3)[1]
    local row = PoliceWire.old.unpack(board.latest[1])
    eq({ row.id, row.result, row.crew, row.by }, { id, PoliceWire.END.caught, { "Kit Arden" }, "Nora Vance" })
    eq(type(row.who[1]), "number")
    clean()
end)

test("the history: by kind, by person, own cases, and page by page", function()
    scene(function(config)
        config.History.page = 20
        config.RateLimit.burst = 100
    end)
    for i = 1, 25 do
        solve((add(i % 5 == 0 and "rob" or "steal")))
        W.seconds(61)
    end
    W.op(3, "take", add("steal"))
    W.op(3, "finish", W.out.getCases()[1].id, 1)
    local page = W.page(1)
    eq({ #page.rows, page.more }, { 20, true })
    local last = PoliceWire.old.unpack(page.rows[20])
    local rest = W.page(1, { ended = last.at, id = last.id })
    eq({ #rest.rows, rest.more }, { 6, false })
    eq(#W.page(1, { kind = 2 }).rows, 5)
    local first = PoliceWire.old.unpack(page.rows[1])
    eq(first.crew, { "Ben Sato" })
    eq(#W.page(1, { who = first.who[1] }).rows, 1)
    eq(#W.page(1, { who = 999 }).rows, 0)
    eq(#W.page(1, { mine = true, kind = 2 }).rows, 5)
    eq(#W.page(1, { span = 1, kind = 2 }).rows, 5)
    clean()
end)

test("the history is for ranks that have the right, and strange questions break nothing", function()
    scene()
    eq({ W.page(3), W.told(3) }, { false, "no_right" })
    for _, options in ipairs({ { kind = "x" }, { kind = 1.5 }, { ended = "1; DROP", id = {} }, { span = 99, who = -1 }, { mine = "yes" } }) do
        eq(type(W.page(1, options)), "table")
    end
    eq(W.page(1, {}, 9), false)
    eq(W.page(1, "x"), false)
    W.dead = true
    eq({ W.page(1), W.told(1) }, { false, "no_data" })
    clean()
end)

test("scripts read the history with names of kinds and results", function()
    scene()
    solve((add("steal")))
    solve((add("rob")), "fined")
    W.run(100)
    local rows = W.call(W.out.getHistory, { result = "fined" })
    eq({ #rows, rows[1].kind, rows[1].result, rows[1].crew[1].name }, { 1, "rob", "fined", "Kit Arden" })
    eq(#W.call(W.out.getHistory, { officer = "cop" }), 2)
    eq(#W.call(W.out.getHistory, { result = "nonsense" }), 0)
    eq(#W.call(W.out.getHistory), 2)
    clean()
end)

test("no loop is left when every case is closed", function()
    scene()
    local before = W.threads()
    local id = add("steal")
    W.seconds(3)
    eq(W.threads(), before + 1)
    W.out.closeCase(id)
    W.seconds(3)
    eq(W.threads(), before)
    clean()
end)
