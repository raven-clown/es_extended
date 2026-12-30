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
        W.character(name, { job = "ambulance", items = { med_kit = 20, med_saline = 20 }, grade = name == "dan" and 3 or 0 })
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
        config.History.page = 20
    end)
    W.players[1].identifier, W.players[1].name = "char1:anna", "anna"
    go(11, 1)
    for _ = 1, 20 do
        W.kill(1)
        W.treat(11, "revive", 1, 0)
        W.seconds(5)
    end
    call(2)
    W.seconds(4 * MINUTE)
    W.press(2, "giveup")
    W.seconds(5)
    local all = page(11, "history", {})
    eq({ #all.rows, all.more }, { 20, true })
    local last = MedicWire.old.unpack(all.rows[20])
    local rest = page(11, "history", { ended = last.at, id = last.id })
    eq({ #rest.rows, rest.more }, { 1, false })
    local seen = {}
    for _, list in ipairs({ all.rows, rest.rows }) do
        for _, row in ipairs(list) do
            seen[row[1]] = true
            for _, value in pairs(row) do
                check(value ~= "char1:anna", "an identifier")
            end
        end
    end
    eq(W.size(seen), 21)
    eq({ #page(12, "history", { mine = true }).rows, #page(11, "history", { mine = true }).rows }, { 0, 20 })
    eq({ #page(11, "history", { failed = true }).rows, #page(11, "history", { zone = 1 }).rows, #page(11, "history", { zone = 2, failed = true }).rows }, { 1, 0, 1 })
    local one = MedicWire.old.unpack(page(11, "history", { mine = true, span = 1 }).rows[1])
    eq({ one.medic, one.fee, one.zone, type(one.who) }, { "doc", 1500, 2, "number" })
    eq(#page(12, "history", { medic = MedicWire.sum.unpack(page(12, "stats", {}).rows[1]).who }).rows, 20)
    eq(#W.call(W.out.getHistory, { patient = "char1:anna", limit = 500 }), 20)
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
    eq(#page(13, "mark", { case = 2, reason = ("ก"):rep(60) }).rows, 2)
    eq({ utf8.len(W.marked.ben.reason), #W.flags }, { 60, 0 })
    eq(W.call(MedicBlacklist.add, nil, "ben", "ben", ("ก"):rep(200)), true)
    eq(utf8.len(W.marked.ben.reason), 60)
    W.crash()
    W.enter(13, "dan", 300.0)
    local list = page(13, "blacklist", {})
    eq({ #list.rows, list.may }, { 2, true })
    eq(#page(13, "unmark", { who = MedicWire.mark.unpack(list.rows[1]).who }).rows, 1)
    eq(W.size(W.marked), 1)
end)

test("a name on the blacklist comes from the server, and nobody takes themself off", function()
    start()
    W.players[1].name = "Anna Page"
    go(11, 1)
    W.kill(1)
    W.treat(11, "revive", 1, 0)
    W.seconds(5)
    local row = MedicWire.old.unpack(page(12, "history").rows[1])
    page(13, "mark", { who = row.who, reason = "x", name = "Somebody else" })
    eq(W.marked.anna.name, "Anna Page")
    W.call(MedicBlacklist.add, nil, "dan", "Dan", "x")
    for _, entry in ipairs(page(13, "blacklist").rows) do
        page(13, "unmark", { who = MedicWire.mark.unpack(entry).who })
    end
    eq({ W.told(13), W.marked.anna == nil, W.marked.dan ~= nil }, { "not_self", true, true })
end)

test("a script that ends the case when the medics arrive does not stop the watching", function()
    start()
    AddEventHandler("raven_ambulance:arrived", function(medicId, id)
        W.out.closeCase(id, medicId)
    end)
    W.call(W.out.addCase, { name = "Fire", coords = { x = 0, y = 0, z = 0 } })
    op(11, "take", 1)
    op(11, "more")
    op(12, "take", 1)
    go(11, 1)
    go(12, 1)
    W.seconds(3)
    eq({ #cases(), W.console, W.errors }, { 0, {}, {} })
    call(1)
    op(13, "send", 2, 13)
    W.seconds(185)
    eq(W.told(13), "case_stalled")
end)

test("a mistake while looking is said once and does not stop the watching", function()
    start()
    call(1)
    local old = Config.FrameworkNotify
    Config.FrameworkNotify = function()
        error("broken", 0)
    end
    W.seconds(40)
    Config.FrameworkNotify = old
    eq(#W.console, 1)
    W.seconds(40)
    check(asked(), "nobody is asked any more")
end)

test("the question goes away when the medic takes or gets another case", function()
    start(nil, nil, 1)
    call(1)
    call(2)
    eq(card("offer", 11).name, "anna")
    op(11, "take", 2)
    eq({ card("job", 11).name, card("offer", 11) }, { "ben" })
    fine()
end)

test("a call nobody of the queue can be asked for is loud for everybody, once", function()
    start(function(config)
        config.Dispatch.join = false
    end)
    op(11, "enter")
    W.kill(11)
    call(1)
    W.seconds(5)
    eq({ card("offer", 11), W.last("call", 12)[7] }, {})
    local said = W.count("call", 12)
    W.seconds(20)
    eq(W.count("call", 12), said)
    start(nil, nil, 1)
    call(1)
    eq(W.last("call", 11)[7], true)
    op(11, "pass")
    W.seconds(2)
    eq(W.last("call", 11)[7], nil)
    fine()
end)

test("many calls nobody can be asked for go out a few at a time, and all of them do", function()
    --@ Each on their own, and all in one place as one job where nobody in the queue is left to ask
    for _, near in ipairs({ 0, 50 }) do
        start(function(config)
            config.Dispatch.near = near
        end, nil, 1)
        for i = 1, 40 do
            W.character("many" .. i)
            W.enter(100 + i, "many" .. i, 100.0 + i)
            W.kill(100 + i)
        end
        local function loud()
            local n = 0
            for _, message in ipairs(W.sent) do
                n = n + (message.name == "raven_ambulance:call" and message.to == 11 and not message.args[7] and 1 or 0)
            end
            return n
        end
        local before, most = 0, 0
        for i = 1, 40 do
            W.events["raven_ambulance:ask"](100 + i, MedicWire.ASK.call)
        end
        W.run(100)
        op(11, "pass")
        for step = 1, 100 do
            --@ More looks than the usual ones
            if step % 2 == 0 then
                op(11, "zone", 1)
                op(11, "leave")
                op(11, "enter")
            else
                W.run(300)
            end
            local now = loud()
            most, before = math.max(most, now - before), now
        end
        eq({ near, most <= 10, before, W.errors }, { near, true, 40, {} })
    end
end)

test("one more medic is asked for in a message when nobody of the queue can be asked", function()
    start(function(config)
        config.Dispatch.join = false
    end)
    op(12, "enter")
    call(1)
    op(12, "take", 1)
    op(12, "more")
    W.seconds(2)
    eq({ W.told(11), W.told(13) }, { "more_wanted", "more_wanted" })
    fine()
end)

test("in another world nobody is asked, takes a case or keeps it, and the patient sees no meters", function()
    start()
    W.players[1].bucket = 7
    call(1)
    W.seconds(3)
    eq({ asked(), W.last("call", 12)[7] }, {})
    op(11, "take", 1)
    eq({ cases()[1].medics, W.told(11) }, { {}, "too_far" })
    start()
    call(1)
    op(11, "take", 1)
    W.players[11].bucket = 9
    W.seconds(3)
    eq(W.last("line", 1), { MedicWire.LINE.coming, "doc", false, n = 3 })
    for i = 1, 10 do
        go(11, 3000 + i * 20)
        W.seconds(20)
    end
    eq({ cases()[1].medics, W.told(11) }, { {}, "case_stalled" })
    fine()
end)

test("at the second patient of a job a medic has arrived too", function()
    start(function(config)
        config.Wait.few = 2000
    end)
    go(2, 40)
    call(1)
    call(2)
    op(11, "take", 1)
    go(11, 41)
    W.seconds(200)
    eq({ #cases(), cases()[1].medics }, { 1, { 11 } })
    fine()
end)

test("a helper gets the same patient again soon only once too", function()
    start()
    go(11, 1)
    go(12, 2)
    for _, medic in ipairs({ 11, 12 }) do
        call(1)
        local n = MedicDispatch.sorted()[1].n
        op(13, "send", n, 11)
        op(13, "send", n, 12)
        W.seconds(3)
        W.treat(medic, "revive", 1, 0)
        W.seconds(20)
    end
    eq({ day("doc").cases, day("dora").cases, W.size(W.cases) }, { 1, 1, 2 })
    fine()
end)

test("a group is paid by zone", function()
    start()
    W.players[1].coords, W.players[11].coords = vector3(200.0, 5500.0, 0.0), vector3(200.0, 5500.0, 0.0)
    W.kill(1)
    W.treat(11, "group")
    eq({ W.case().fee, W.case().zone }, { 3500, "hard" })
    fine()
end)

test("the number on the card is the one of who is shown", function()
    local before = exports.raven_phone
    exports.raven_phone = {
        getNumber = function(_, who)
            return "nr-" .. who
        end,
        formatNumber = function(_, number)
            return number
        end,
    }
    start()
    W.state.raven_phone = "started"
    go(2, 5)
    call(1)
    call(2)
    W.seconds(1)
    W.call(W.out.revive, 1)
    W.seconds(2)
    local patient = MedicDispatch.sorted()[1].patients[1]
    eq({ patient.name, patient.phone }, { "ben", "nr-ben" })
    W.state.raven_phone, exports.raven_phone = nil, before
end)

test("after a restart the cases of today and the place in line are the same", function()
    start(function(config)
        config.Dispatch.pick = "manual"
    end)
    go(11, 1)
    go(12, 2)
    call(1)
    op(13, "send", 1, 11)
    op(13, "send", 1, 12)
    W.seconds(3)
    W.treat(11, "revive", 1, 0)
    call(2)
    W.seconds(50)
    call(3)
    W.seconds(50)
    local before, called = MedicRecords.today(), { cases()[1].called, cases()[2].called }
    eq(before, 1)
    W.restart(2)
    W.seconds(2)
    eq({ (MedicRecords.today()), cases()[1].called, cases()[2].called, MedicDispatch.sorted()[1].patients[1].name }, { before, called[1], called[2], "ben" })
    fine()
end)

test("countCases: who was there, who treated, from and to, and it waits for the table", function()
    start()
    call(1)
    op(11, "take", 1)
    op(11, "more")
    op(12, "take", 1)
    go(11, 1)
    go(12, 2)
    W.seconds(5)
    local from = os.time()
    W.treat(12, "revive", 1, 0)
    local ended = W.case().ended
    eq(W.call(W.out.countCases, from, ended + 1), { { medic = "doc", name = "doc", cases = 1, treated = 0 }, { medic = "dora", name = "dora", cases = 1, treated = 1 } })
    eq(W.call(W.out.countCases, from, ended + 1, "dora"), { { medic = "dora", name = "dora", cases = 1, treated = 1 } })
    eq({ #W.call(W.out.countCases, ended, ended + 1), #W.call(W.out.countCases, from, ended), #W.call(W.out.countCases, ended + 1, ended + 9) }, { 2, 0, 0 })
    eq({ W.call(W.out.countCases, "x", 5) }, { nil, "from and to have to be moments" })
    W.seconds(20)
    W.kill(1)
    W.treat(12, "revive", 1, 0)
    eq(W.call(W.out.countCases, from, os.time() + 1, "dora")[1].cases, 1)
    W.kill(2)
    go(12, 1000)
    W.dead = true
    W.treat(12, "revive", 2, 0)
    local rows, why
    CreateThread(function()
        rows, why = W.out.countCases(from, os.time() + 1, "dora")
    end)
    W.seconds(5)
    eq({ rows, why }, {})
    W.dead = nil
    W.seconds(20)
    eq({ rows and rows[1].cases, why }, { 2 })
end)

test("countCases says so when a case can not be written", function()
    start()
    go(11, 1)
    W.kill(1)
    W.dead = true
    W.treat(11, "revive", 1, 0)
    local done, rows, why
    CreateThread(function()
        rows, why = W.out.countCases(0, os.time() + 1)
        done = true
    end)
    W.seconds(40)
    eq({ done, rows, why }, { true, nil, "database" })
end)

test("old rows are deleted until none are left", function()
    W.piles, W.cleaned = 4, 0
    start()
    W.piles = 4
    W.seconds(20)
    check((W.cleaned or 0) >= 4, "stopped after " .. tostring(W.cleaned))
end)

test("names of scripts are cut between letters, and calm without the dispatch is said", function()
    start()
    W.call(W.out.addCase, { name = ("ก"):rep(80), coords = { x = 0, y = 0, z = 0 } })
    eq(utf8.len(cases()[1].patients[1].name), 60)
    start(function(config)
        config.Features.dispatch = false
    end)
    check(table.concat(W.console, "\n"):find("calm", 1, true), "nothing was said")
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

local function ask(ref, playerId, more)
    local request = { ref = ref, playerId = playerId, name = "Anna Moss", phone = "0811111111", coords = vector3(50.0, 0.0, 0.0), bucket = 0 }
    for key, value in pairs(more or {}) do
        request[key] = value or nil
    end
    local id, crew = W.call(W.out.openService, request)
    W.run(100)
    return id, crew
end

local function ring(id, more)
    local called = { number = "0811111111" }
    for key, value in pairs(more or {}) do
        called[key] = value
    end
    W.fire("raven_phone:serviceCalled", id, "ambulance", called)
    W.run(100)
end

test("a call to the number of the medics is a case, the same caller again is the same one", function()
    start()
    ring(1)
    ring(1)
    eq({ #cases(), cases()[1].patients[1].name, asked(), card("offer", 11).service, card("offer", 11).left }, { 1, "anna", 11, true, nil })
    ring(2, { hidden = true })
    eq({ #cases(), cases()[2].patients[1].name, cases()[2].patients[1].identifier }, { 2, "", nil })
    W.fire("raven_phone:serviceCalled", 3, "police", {})
    W.run(100)
    eq(#cases(), 2)
    fine()
end)

test("without a place there is no case, unless they asked for help themselves already", function()
    start()
    ring(1, { located = false })
    eq({ #cases(), ask(5, 1, { coords = false }) }, { 0, false, "coords is no place" })
    W.kill(2)
    eq({ (ask(6, 2, { coords = false })), #cases() }, { false, 0 })
    call(2)
    eq({ (ask(6, 2, { coords = false })), #cases() }, { cases()[1].id, 1 })
    fine()
end)

test("the window knows which case came from a request of the phone, by its number", function()
    start()
    local function row()
        W.seconds(4)
        return MedicWire.case.unpack(W.last("board", 11)[1].cases[1])
    end
    ring(1)
    op(11, "open")
    eq(row().call, nil)
    local id = ask(5, 1)
    eq(row().call, id)
    fine()
end)

test("a message and a call about the same thing are one case", function()
    start()
    local id = ask(5, 1)
    ring(1, { request = 5 })
    eq({ ask(5, 1) }, { id, {} })
    eq(#cases(), 1)
    eq(W.call(W.out.acceptCase, 11, id), true)
    eq({ W.call(W.out.acceptCase, 11, id) }, { false, "on_it" })
    eq({ ask(5, 1) }, { id, { 11 } })
    fine()
end)

test("somebody who is down and called has one case, whichever they did first", function()
    start()
    call(1)
    local own = cases()[1].id
    eq({ ask(5, 1), #cases() }, { own, 1 })
    --@ Down, but never pressed the button: writing is the same as pressing it
    W.kill(2)
    local second = ask(6, 2)
    eq({ #cases(), W.out.getDown(2).called > 0, W.out.getDown(2).id }, { 2, true, second })
    --@ Written first, down later
    local third = ask(7, 3)
    call(3)
    eq({ #cases(), #cases()[3].patients, cases()[3].patients[2].id }, { 3, 2, third })
    eq({ ask(7, 3), #cases() }, { third, 3 })
    W.call(W.out.revive, 3)
    W.run(300)
    eq(#cases(), 2)
    eq(({ W.event("closed") })[1].id, third)
    eq(W.call(W.out.closeCase, own, 11), false)
    fine()
end)

test("a call nobody helped with does not say that somebody did", function()
    start()
    local function ends(id)
        for _, one in ipairs({ W.event("closed") }) do
            if one.id == id then
                return one.how
            end
        end
    end
    local first, second = ask(5, 1), ask(6, 2)
    W.kill(1)
    call(1)
    W.kill(2)
    call(2)
    W.call(W.out.revive, 1)
    W.run(300)
    eq(ends(first), "nobody")
    W.quit(2)
    W.run(300)
    eq(ends(second), "nobody")
    fine()
end)

test("a caller who was helped is over in the window and on the phone, and counts once for a medic who was there", function()
    start()
    local id = ask(5, 1)
    op(11, "take", card("offer", 11).n)
    eq({ W.call(W.out.leaveCase, 11, 1), W.call(W.out.leaveCase, 11, id), #cases()[1].medics }, { false, true, 0 })
    --@ Given back, so the others are asked first
    eq({ W.call(W.out.acceptCase, 11, id) }, { false, "case_asked" })
    op(12, "pass")
    op(13, "pass")
    W.call(W.out.acceptCase, 11, id)
    eq(cases()[1].medics, { 11 })
    go(11, 50)
    W.seconds(3)
    op(11, "release")
    eq({ #cases(), W.case().how, W.case().medic, day("doc").cases }, { 0, MedicWire.END.helped, "doc", 1 })
    --@ The phone closes it without anybody having been there
    local again = ask(6, 2)
    W.call(W.out.closeCase, again, 12)
    W.run(100)
    eq({ #cases(), day("dora") and day("dora").cases or 0 }, { 0, 0 })
    fine()
end)

test("nobody takes a case of their own, and one nobody takes goes away", function()
    start(function(config)
        config.Calls.phone.minutes = 1
    end, nil, 1)
    local id = ask(5, 11)
    eq({ asked(), W.call(W.out.acceptCase, 11, id) }, { nil, false, "not_self" })
    W.seconds(63)
    eq({ #cases(), W.case().how }, { 0, MedicWire.END.nobody })
    fine()
end)

test("without the dispatch or its part for calls there is no case", function()
    start(function(config)
        config.Features.dispatch = { service = false }
    end)
    ring(1)
    eq({ #cases(), ask(5, 1) }, { 0, false, "the feature dispatch is off" })
    eq(W.call(W.out.openService, "x"), false)
    fine()
end)

test("the queue goes past a medic who turned its question off, at once and until they want it again", function()
    start()
    W.state.raven_phone = "started"
    W.work = { [11] = { bits = 1, quiet = 0 }, [12] = { bits = 0, quiet = os.time() + 60 } }
    W.fire("raven_phone:workChanged", 11)
    W.fire("raven_phone:workChanged", 12)
    W.run(100)
    call(1)
    eq(asked(), 13)
    --@ The break of the second one is over by itself
    W.seconds(62)
    op(13, "pass")
    op(12, "enter")
    call(2)
    eq(card("offer", 12) ~= nil, true)
    W.work = nil
    --@ All of the queue have it off: everybody hears of a call
    start()
    W.state.raven_phone = "started"
    W.work = { [11] = { bits = 1, quiet = 0 }, [12] = { bits = 1, quiet = 0 }, [13] = { bits = 1, quiet = 0 } }
    for id = 11, 13 do
        W.fire("raven_phone:workChanged", id)
    end
    W.run(100)
    call(1)
    eq({ asked(), W.last("call", 11)[7] }, { nil, nil })
    W.fire("onResourceStop", "raven_phone")
    W.seconds(1)
    eq(asked(), 11)
    W.work = nil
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
