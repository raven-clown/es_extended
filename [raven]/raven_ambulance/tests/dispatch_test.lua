load_module("raven_ambulance/tests/world.lua")

local MINUTE <const> = 60
local check <const> = assert

--@ Everything of 1.1.0 is on. The medics stand at 100, 200 and 300 meters
local function start(change, hooks, medics)
    W.fresh()
    W.hooks = hooks
    for _, name in ipairs({ "anna", "ben", "cleo" }) do
        W.character(name, { cash = 5000 })
    end
    for _, name in ipairs({ "doc", "dora", "dan" }) do
        W.character(name, { job = "ambulance", items = { i_medkit = 20, i_saline = 20 }, grade = name == "dan" and 3 or 0 })
    end
    W.boot(function(config)
        for _, name in ipairs({ "dispatch", "zones", "history", "stats", "blacklist", "calm" }) do
            config.Features[name] = true
        end
        config.Dispatch.join = true
        if change then
            change(config)
        end
    end)
    W.enter(1, "anna")
    W.enter(2, "ben", 1000.0)
    W.enter(3, "cleo", 2000.0)
    for i, name in ipairs({ "doc", "dora", "dan" }) do
        if i <= (medics or 3) then
            W.enter(10 + i, name, 100.0 * i)
        end
    end
end

local function fine()
    eq({ W.errors, W.flags }, { {}, {} })
end

local function op(id, name, a, b)
    W.events["raven_ambulance:dispatch"](id, MedicWire.OP[name] or name, a, b)
    W.run(100)
end

--@ What the page would get
local function page(id, name, options)
    W.events["raven_ambulance:page"](id, 7, MedicWire.PAGE[name] or name, options or {})
    W.run(200)
    local answer = W.last("paged", id)
    if answer then
        return answer[2]
    end
end

local function call(id)
    W.kill(id)
    W.press(id, "call")
end

local function cases()
    return W.call(W.out.getCases)
end

--@ The card of a question or of the own case
local function card(kind, id)
    local args = W.last(kind, id)
    return args and args[1] and MedicWire.job.unpack(args[1]) or nil
end

local function asked()
    for id in pairs(W.players) do
        if card("offer", id) then
            return id
        end
    end
end

local function day(name)
    return W.days[MedicCrew.day(os.time()) .. " " .. name]
end

local function go(id, x)
    W.players[id].coords = vector3(x + 0.0, 0.0, 0.0)
end

test("the first in the queue is asked, then the next, and the last answer counts", function()
    start()
    call(1)
    eq(asked(), 11)
    eq({ card("offer", 11).name, card("offer", 11).count, card("offer", 11).seconds }, { "anna", 1, 15 })
    W.seconds(16)
    eq({ asked(), W.told(11) }, { 12, "turn_over" })
    op(12, "pass")
    eq(asked(), 13)
    op(13, "take", card("offer", 13).n)
    eq({ asked(), cases()[1].medics }, { nil, { 13 } })
    eq(card("job", 13).name, "anna")
    fine()
end)

test("only one medic ever gets a case", function()
    start()
    call(1)
    local n = card("offer", 11).n
    op(12, "take", n)
    eq({ cases()[1].medics, W.told(12) }, { {}, "case_asked" })
    op(11, "take", n)
    op(12, "take", n)
    eq({ cases()[1].medics, W.told(12) }, { { 11 }, "case_taken" })
    op(11, "take", n)
    eq({ cases()[1].medics, W.told(11) }, { { 11 }, "have_case" })
    fine()
end)

test("two medics who take a case in the same moment while a hook waits", function()
    start(function(config)
        config.Dispatch.pick = "manual"
    end, function(hooks)
        hooks.WillTake = function()
            Wait(200)
            return true
        end
    end)
    call(1)
    local n = 1
    for _, id in ipairs({ 11, 12 }) do
        CreateThread(function()
            W.events["raven_ambulance:dispatch"](id, MedicWire.OP.take, n)
        end)
    end
    W.seconds(1)
    eq({ #cases()[1].medics, W.told(12) }, { 1, "case_taken" })
    fine()
end)

test("somebody who is no medic, down or the patient takes nothing", function()
    start()
    call(1)
    op(2, "take", 1)
    eq({ #W.flags, cases()[1].medics }, { 1, {} })
    op(1, "open")
    eq(#W.flags, 1)
    call(12)
    op(12, "take", 1)
    eq(cases()[1].medics, {})
    W.duty(13, false)
    op(13, "take", 1)
    eq({ cases()[1].medics, W.told(13) }, { {}, "not_medic" })
    op(11, "wrong")
    op(11, 99)
    op(11, "take", "x")
    op(11, "take", {})
    op(11, "take", -5)
    eq({ #W.flags, W.errors }, { 3, {} })
end)

test("a medic who is down is not asked, and does not take themself", function()
    start(function(config)
        config.Dispatch.pick = "manual"
    end)
    call(11)
    eq(cases()[1].patients[1].playerId, 11)
    op(11, "take", 1)
    eq(cases()[1].medics, {})
    call(1)
    op(12, "take", 2)
    eq(cases()[2].medics, { 12 })
    fine()
end)

test("nearest asks who is closest, and zone who looks after it", function()
    start(function(config)
        config.Dispatch.pick = "nearest"
    end)
    go(11, 900)
    call(1)
    eq(asked(), 12)
    start(function(config)
        config.Dispatch.pick = "zone"
    end)
    op(13, "zone", 2)
    op(12, "zone", 3)
    call(1)
    eq(asked(), 13)
    op(13, "pass")
    eq(asked(), 11)
    fine()
end)

test("the same medic is not asked for the same case again at once", function()
    start(nil, nil, 1)
    call(1)
    op(11, "pass")
    W.seconds(20)
    eq(asked(), nil)
    W.seconds(11)
    eq(asked(), 11)
    fine()
end)

test("the longest waiting case comes first, and one medic is asked for one", function()
    start(nil, nil, 1)
    call(1)
    call(2)
    eq(card("offer", 11).name, "anna")
    op(11, "take", 1)
    eq(asked(), nil)
    fine()
end)

test("out of turn only when the config lets them", function()
    start(function(config)
        config.Dispatch.list = false
    end, nil, 1)
    call(1)
    op(11, "pass")
    op(11, "take", 1)
    eq({ cases()[1].medics, W.told(11) }, { {}, "not_turn" })
    fine()
end)

test("a medic who stands still loses the case to the next one", function()
    start()
    call(1)
    op(11, "take", 1)
    W.seconds(100)
    go(11, 150)
    W.seconds(100)
    eq(cases()[1].medics, { 11 })
    W.seconds(90)
    eq({ cases()[1].medics, W.told(11), asked() }, { {}, "case_stalled", 12 })
    local line = W.last("line", 1)
    eq(line[1], MedicWire.LINE.again)
    fine()
end)

test("at the patient nobody loses the case", function()
    start()
    call(1)
    op(11, "take", 1)
    go(11, 5)
    W.seconds(400)
    eq(cases()[1].medics, { 11 })
    fine()
end)

test("a medic who goes down, off duty or away gives the case back", function()
    for _, how in ipairs({ "down", "duty", "quit", "release" }) do
        start()
        call(1)
        op(11, "take", 1)
        if how == "down" then
            W.kill(11)
        elseif how == "duty" then
            W.duty(11, false)
        elseif how == "quit" then
            W.quit(11)
        else
            op(11, "release")
        end
        W.seconds(1)
        eq({ how, cases()[1].medics, asked() }, { how, {}, 12 })
        eq({ select(3, W.event("released")) }, { ({ down = "down", duty = "left", quit = "left", release = "gave_up" })[how] })
        fine()
    end
end)

test("a medic who is asked and leaves is not asked any more", function()
    start()
    call(1)
    W.quit(11)
    W.seconds(1)
    eq(asked(), 12)
    W.duty(12, false)
    W.seconds(1)
    eq(asked(), 13)
    op(13, "leave")
    eq(asked(), nil)
    eq(W.last("offer", 13)[1], false)
    fine()
end)

test("people close to each other are one job, far ones and other worlds are not", function()
    start()
    go(2, 30)
    call(1)
    call(2)
    eq({ #cases(), #cases()[1].patients }, { 1, 2 })
    call(3)
    eq(#cases(), 2)
    start()
    go(2, 30)
    W.players[2].bucket = 5
    call(1)
    call(2)
    eq(#cases(), 2)
    fine()
end)

test("a job with two patients is over with the last one", function()
    start()
    go(2, 2)
    call(1)
    call(2)
    op(11, "take", 1)
    go(11, 1)
    W.seconds(3)
    W.treat(11, "revive", 1, 0)
    eq({ #cases(), #cases()[1].patients, card("job", 11).count }, { 1, 1, 1 })
    W.treat(11, "revive", 2, 0)
    eq({ #cases(), W.last("job", 11)[1] }, { 0, false })
    eq(day("doc").cases, 2)
    fine()
end)

test("after a case the medic is the last in the queue, and keeps the place when somebody else was faster", function()
    start()
    call(1)
    op(11, "take", 1)
    go(11, 1)
    W.seconds(5)
    W.treat(11, "revive", 1, 0)
    eq(W.last("queue", 11)[1], 3)
    call(2)
    eq(asked(), 12)
    op(12, "take", 2)
    W.call(W.out.revive, 2)
    W.run(100)
    eq({ W.last("queue", 12)[1], W.told(12) }, { 1, "case_over" })
    fine()
end)

test("a medic who was not in the queue is not put into it", function()
    start(function(config)
        config.Dispatch.join = false
    end)
    call(1)
    eq(asked(), nil)
    op(11, "take", 1)
    go(11, 1)
    W.seconds(5)
    W.treat(11, "revive", 1, 0)
    eq(W.last("queue", 11), nil)
    fine()
end)

test("one more medic, up to the most, and only by who is there", function()
    start(function(config)
        config.Dispatch.most = 2
    end)
    call(1)
    op(12, "more")
    eq(W.told(12), "not_now")
    op(11, "take", 1)
    op(11, "more")
    eq({ asked(), cases()[1].want }, { 12, 2 })
    eq(card("offer", 12).helper, true)
    op(11, "more")
    eq(W.told(11), "more_asked")
    op(12, "take", 1)
    eq(cases()[1].medics, { 11, 12 })
    op(12, "more")
    eq(W.told(12), "more_full")
    fine()
end)

test("leaders send medics and turn the queue off, others do not", function()
    start()
    call(1)
    op(11, "send", 1, 12)
    eq({ cases()[1].medics, W.told(11) }, { {}, "no_right" })
    op(11, "auto", false)
    eq(asked(), 11)
    op(13, "send", 1, 12)
    eq({ cases()[1].medics, W.told(12), asked() }, { { 12 }, "case_sent", nil })
    op(13, "send", 1, 11)
    eq(cases()[1].medics, { 12, 11 })
    op(13, "send", 1, 2)
    eq({ #cases()[1].medics, W.told(13) }, { 2, "not_now" })
    call(2)
    op(13, "send", 2, 11)
    eq(W.told(13), "they_have_case")
    op(13, "auto", false)
    eq(asked(), nil)
    fine()
end)

test("a call is loud for everybody only when nobody of the queue is asked", function()
    start(function(config)
        config.Dispatch.join = false
    end)
    call(1)
    eq(W.last("call", 11)[7], nil)
    start()
    call(1)
    eq(W.last("call", 11)[7], true)
    fine()
end)

test("the patient sees the place in line and who is coming", function()
    start(function(config)
        config.Dispatch.pick = "manual"
    end)
    call(1)
    call(2)
    eq(W.last("line", 2), { MedicWire.LINE.place, 2, n = 2 })
    op(11, "take", 1)
    eq(W.last("line", 1), { MedicWire.LINE.coming, "doc", 100, n = 3 })
    eq(W.last("line", 2)[2], 1)
    go(11, 52)
    W.seconds(3)
    eq(W.last("line", 1)[3], 50)
    fine()
end)

test("a case is written with who went, when and where", function()
    start()
    call(1)
    W.seconds(5)
    op(11, "take", 1)
    op(11, "more")
    op(12, "take", 1)
    W.seconds(20)
    go(11, 1)
    W.seconds(40)
    W.treat(11, "revive", 1, 0)
    local case = W.case()
    eq({ case.zone, case.fee, case.arrived - case.taken >= 20, case.arrived - case.taken <= 23 }, { "city", 1500, true, true })
    eq({ W.crew[case.id][1].role, W.crew[case.id][2].medic, W.crew[case.id][2].role, W.crew[case.id][2].arrived }, { MedicCrew.TOOK, "dora", MedicCrew.HELPED, 0 })
    eq({ day("doc").cases, day("doc").fees, day("doc").arrivals, day("dora") and day("dora").cases or 0 }, { 1, 1500, 1, 0 })
    fine()
end)

test("a helper who was there gets the case too, without the fee", function()
    start()
    call(1)
    op(11, "take", 1)
    op(11, "more")
    op(12, "take", 1)
    go(11, 1)
    go(12, 2)
    W.seconds(5)
    W.treat(12, "revive", 1, 0)
    local case = W.case()
    eq({ case.medic, #W.crew[case.id], day("doc").cases, day("doc").fees, day("dora").cases, day("dora").fees }, { "dora", 2, 1, 0, 1, 1500 })
    fine()
end)

test("the same patient again soon is written down but not counted", function()
    start(nil, nil, 1)
    go(11, 1)
    for _ = 1, 3 do
        W.kill(1)
        W.treat(11, "revive", 1, 0)
        W.seconds(20)
    end
    eq({ W.size(W.cases), day("doc").cases, day("doc").fees }, { 3, 1, 4500 })
    fine()
end)

test("a crash at any step counts a case once in the numbers of the medic", function()
    start()
    call(1)
    op(11, "take", 1)
    go(11, 1)
    W.seconds(5)
    local before = W.steps
    W.treat(11, "revive", 1, 0)
    local steps = W.steps - before
    check(steps > 0, "nothing was written")
    for _, how in ipairs({ "crash", "before", "after" }) do
        for at = 1, steps do
            start()
            call(1)
            op(11, "take", 1)
            go(11, 1)
            W.seconds(5)
            if how == "crash" then
                W.crashAt = W.steps + at
            else
                W.failAt, W.failHow = W.steps + at, how
            end
            W.treat(11, "revive", 1, 0, 30)
            if W.down then
                W.crash()
            end
            local written = 0
            for _, case in pairs(W.cases) do
                written = written + (case.medic == "doc" and 1 or 0)
            end
            local row = day("doc")
            eq({ how, at, row and row.cases or 0, row and row.fees or 0 }, { how, at, written, written * 1500 })
        end
    end
end)

test("the price of the zone is the one of the server, and only marked prices can be chosen", function()
    start()
    go(11, 1)
    W.kill(1)
    W.treat(11, "revive", 1, 3)
    eq({ W.isDead(1), #W.flags }, { true, 1 })
    local shady
    for i, price in ipairs(MedicMedics.book.settings.prices) do
        shady = price.always and i or shady
    end
    W.treat(11, "revive", 1, shady)
    eq({ W.isDead(1), W.case().fee }, { false, MedicMedics.book.settings.prices[shady].price })
end)

test("time on duty counts, but not while standing around", function()
    start(nil, nil, 1)
    for i = 1, 10 do
        go(11, 100 + i * 10)
        W.seconds(MINUTE)
    end
    local moved = day("doc").duty
    check(moved >= 9 * MINUTE and moved <= 10 * MINUTE, "duty is " .. moved)
    W.seconds(60 * MINUTE)
    check(day("doc").duty <= moved + 11 * MINUTE, "standing around counted: " .. day("doc").duty)
    fine()
end)

test("time on duty goes on after a restart and after leaving, and nothing counts twice", function()
    start(nil, nil, 1)
    local x = 100
    local function walk(minutes)
        for _ = 1, minutes do
            x = x + 10
            go(11, x)
            W.seconds(MINUTE)
        end
    end
    walk(5)
    local first = day("doc").duty
    W.restart(5)
    walk(5)
    W.quit(11)
    W.enter(11, "doc", x)
    walk(5)
    local all = day("doc").duty
    check(all >= first + 8 * MINUTE and all <= 15 * MINUTE + 30, "duty is " .. all)
    fine()
end)

test("cases that were not taken are counted for the medic", function()
    start()
    call(1)
    op(11, "pass")
    W.seconds(16)
    W.seconds(2 * MINUTE)
    check(day("doc").skips >= 1 and day("dora").skips >= 1, "skips are missing")
    fine()
end)

test("history: all, mine, failed, zones, pages, and no identifier", function()
    start(function(config)
        config.History.page = 10
    end)
    W.players[1].identifier, W.players[1].name = "char1:anna", "anna"
    go(11, 1)
    for _ = 1, 12 do
        W.kill(1)
        W.treat(11, "revive", 1, 0)
        W.seconds(5)
    end
    call(2)
    W.seconds(4 * MINUTE)
    W.press(2, "giveup")
    W.seconds(5)
    local all = page(11, "history", {})
    eq({ #all.rows, all.more }, { 10, true })
    local last = MedicWire.old.unpack(all.rows[10])
    local rest = page(11, "history", { ended = last.at, id = last.id })
    eq({ #rest.rows, rest.more }, { 3, false })
    local seen = {}
    for _, list in ipairs({ all.rows, rest.rows }) do
        for _, row in ipairs(list) do
            seen[row[1]] = true
            for _, value in pairs(row) do
                check(value ~= "char1:anna", "an identifier")
            end
        end
    end
    eq(W.size(seen), 13)
    eq({ #page(12, "history", { mine = true }).rows, #page(11, "history", { mine = true }).rows }, { 0, 10 })
    eq({ #page(11, "history", { failed = true }).rows, #page(11, "history", { zone = 1 }).rows, #page(11, "history", { zone = 2, failed = true }).rows }, { 1, 0, 1 })
    local one = MedicWire.old.unpack(page(11, "history", { mine = true, span = 1 }).rows[1])
    eq({ one.medic, one.fee, one.zone, type(one.who) }, { "doc", 1500, 2, "number" })
    eq(#page(12, "history", { medic = MedicWire.sum.unpack(page(12, "stats", {}).rows[1]).who }).rows, 10)
    eq(#W.call(W.out.getHistory, { patient = "char1:anna", limit = 500 }), 12)
    fine()
end)

test("pages are for medics, and wrong questions do no harm", function()
    start()
    eq(page(1, "history", {}), false)
    eq(page(11, 99, {}), false)
    eq(page(11, "history", "x"), false)
    check(page(11, "history", { zone = {}, span = "x", ended = "a", id = {}, medic = -4 }), "the page is missing")
    eq(W.errors, {})
end)

test("a page while the database is away says so and does not break", function()
    start()
    W.dead = true
    eq(page(11, "history", {}), false)
    W.dead = nil
    check(page(11, "history", {}), "the page is missing")
    fine()
end)

test("the numbers of the medics", function()
    start()
    call(1)
    op(11, "take", 1)
    go(11, 1)
    W.seconds(10)
    W.treat(11, "revive", 1, 0)
    local rows = page(12, "stats", { span = 1 }).rows
    local first = MedicWire.sum.unpack(rows[1])
    eq({ first.name, first.cases, first.fees }, { "doc", 1, 1500 })
    local stats = W.call(W.out.getMedicStats, 11)
    eq({ stats.cases, stats.fees }, { 1, 1500 })
    fine()
end)

test("the blacklist: only leaders, with a reason, by id, case or old case", function()
    start()
    eq(page(11, "mark", { id = 1, reason = "hits medics" }), false)
    eq(W.told(11), "no_right")
    eq(page(13, "mark", { id = 1, reason = "  " }), false)
    eq(W.told(13), "no_reason")
    eq(page(13, "mark", { id = 77, reason = "x" }), false)
    eq(W.told(13), "no_player")
    eq(page(13, "mark", { id = 13, reason = "x" }), false)
    eq(#page(13, "mark", { id = 1, reason = "hits medics" }).rows, 1)
    call(1)
    eq(card("offer", 11).marked, true)
    call(2)
    eq(#page(13, "mark", { case = 2, reason = ("ก"):rep(200) }).rows, 2)
    eq(utf8.len(W.marked.ben.reason), 60)
    W.crash()
    W.enter(13, "dan", 300.0)
    local list = page(13, "blacklist", {})
    eq({ #list.rows, list.may }, { 2, true })
    eq(#page(13, "unmark", { who = MedicWire.mark.unpack(list.rows[1]).who }).rows, 1)
    eq(W.size(W.marked), 1)
end)

test("who gives up again and again while a medic comes can not call for a while", function()
    start(function(config)
        config.Calm.count = 2
        config.Dispatch.pick = "manual"
        config.Dispatch.stall = 3600
    end)
    local n = 0
    local function tease(taken)
        call(1)
        n = n + 1
        if taken then
            op(11, "take", n)
        end
        W.seconds(4 * MINUTE)
        W.press(1, "giveup")
        W.seconds(5)
        eq(W.isDead(1), false)
    end
    tease(false)
    tease(true)
    tease(true)
    call(1)
    eq({ #cases(), W.told(1), W.value(1) }, { 0, "call_paused", 30 })
    W.seconds(31 * MINUTE)
    W.press(1, "call")
    eq(#cases(), 1)
    fine()
end)

test("scripts add and close cases", function()
    start()
    eq(W.call(W.out.addCase, { name = "x" }), false)
    local id = W.call(W.out.addCase, { name = "Fire", note = "Fire at the bank", coords = { x = 50, y = 0, z = 0 } })
    eq({ asked(), card("offer", 11).note }, { 11, "Fire at the bank" })
    eq(W.call(W.out.acceptCase, 11, id), true)
    eq(W.call(W.out.closeCase, id, 11), true)
    eq({ #cases(), W.case().medic, day("doc").cases }, { 0, "doc", 1 })
    eq(W.call(W.out.closeCase, id, 11), false)
    W.call(W.out.addCase, { name = "Fire", coords = { x = 50, y = 0, z = 0 }, seconds = 30 })
    W.seconds(40)
    eq({ #cases(), W.case().how }, { 0, MedicWire.END.expired })
    fine()
end)

test("the window: everything once, then only what changed, and nothing to who closed it", function()
    start()
    op(11, "open")
    local all = W.last("board", 11)[1]
    eq({ all.full, #all.medics, #all.cases, all.me }, { true, 3, 0, { 11, false, false } })
    local before = W.count("board", 11)
    W.seconds(10)
    eq(W.count("board", 11), before)
    call(1)
    W.seconds(3)
    local change = W.last("board", 11)[1]
    eq(change.full, nil)
    local seen = 0
    for i = 1, #W.sent do
        local message = W.sent[i]
        if message.name == "raven_ambulance:board" and message.args[1] and not message.args[1].full and message.args[1].cases then
            seen = seen + #message.args[1].cases
        end
    end
    check(seen >= 1 and seen <= 3, "the case was sent " .. seen .. " times")
    eq(W.count("board", 12), 0)
    op(11, "close")
    before = W.count("board", 11)
    go(12, 500)
    W.seconds(5)
    eq(W.count("board", 11), before)
    fine()
end)

test("the window closes when the medic goes down or off duty", function()
    start()
    op(11, "open")
    W.kill(11)
    eq(W.last("board", 11)[1], false)
    op(12, "open")
    W.duty(12, false)
    eq(W.last("board", 12)[1], false)
    fine()
end)

test("a restart keeps who called, and the medics are asked again", function()
    start()
    call(1)
    op(11, "take", 1)
    W.restart(2)
    W.seconds(5)
    eq({ #cases(), W.isDead(1) }, { 1, true })
    check(asked(), "nobody was asked")
    fine()
end)

test("without the features nothing of it is there", function()
    W.fresh()
    W.hooks = nil
    W.character("anna")
    W.character("doc", { job = "ambulance" })
    W.boot()
    W.enter(1, "anna")
    W.enter(11, "doc", 1.0)
    eq({ W.events["raven_ambulance:dispatch"], W.events["raven_ambulance:page"] }, {})
    call(1)
    eq({ W.count("offer"), W.count("board"), W.count("line"), W.count("queue"), cases() }, { 0, 0, 0, 0, {} })
    W.seconds(5 * MINUTE)
    eq({ W.size(W.days), W.errors }, { 0, {} })
end)
