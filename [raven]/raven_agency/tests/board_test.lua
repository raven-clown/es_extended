load_module("raven_agency/tests/world.lua")

local function start(change)
    W.fresh()
    W.character("kit", { job = "police", grade = 1, name = "Kit Arden" })
    W.character("mara", { job = "police", grade = 4, name = "Mara Holt" })
    W.character("tess", { job = "police", grade = 0, name = "Tess Orman" })
    W.character("anna", { name = "Anna Reed" })
    W.boot(function(config)
        config.Features.idle = false
        config.Duty.cooldown = 0
        if change then
            change(config)
        end
    end)
    W.enter(1, "kit")
    W.enter(2, "mara")
end

local function fine()
    eq({ W.errors, W.flags, W.console }, { {}, {}, {} })
end

local function duty(id, on)
    W.events["raven_agency:duty"](id, on)
    W.run(50)
end

local function rows(list)
    local out = {}
    for _, row in ipairs(AgencyWire.member.unpackAll(list)) do
        out[row.name] = row
    end
    return out
end

local function names(list)
    local out = {}
    for name in pairs(rows(list or {})) do
        out[#out + 1] = name
    end
    table.sort(out)
    return out
end

--@ What the open windows got since the last look
local seen = 0
local function news(id)
    local out = {}
    for i = seen + 1, #W.sent do
        if W.sent[i].name == "raven_agency:board" and W.sent[i].to == id then
            out[#out + 1] = W.sent[i].args[1]
        end
    end
    return out
end

test("the overview of somebody who may see everything", function()
    start()
    duty(1, true)
    W.seconds(7200)
    local page = W.ask(2, "open")
    eq({ page.count, page.money, page.hours.all, #page.hours.days, #page.hours.sums, names(page.crew) }, { 3, 1284500, true, 8, 7, { "Kit Arden" } })
    eq({ page.setup.label, #page.setup.grades, page.setup.duty, page.setup.most }, { "Police", 5, true, 60 })
    eq({ page.me[2], page.me[3], page.me[4] }, { 4, 127, 2 })
    eq(#page.latest, 1)
    eq(rows(page.crew)["Kit Arden"].since, W.shifts[1].started)
    eq(W.asked, { { 2, "job:police", "see" } })
    eq(W.ask(2, "open", { have = page.setup.mark }).setup, nil)
    fine()
end)

test("a low rank sees the window, but no money, no hours of others and only their own history", function()
    start()
    duty(1, true)
    duty(2, true)
    W.seconds(600)
    duty(1, false)
    duty(2, false)
    local page = W.ask(1, "open")
    eq({ page.money, page.hours.all, page.hours.sums[7] <= 601, #page.latest, #W.asked }, { nil, false, true, 2, 0 })
    local list = rows(W.ask(1, "members").rows)
    eq({ list["Mara Holt"].week, list["Kit Arden"].week ~= nil }, { nil, true })
    for _, row in ipairs(AgencyWire.log.unpackAll(W.ask(1, "log").rows)) do
        eq(row.about, "Kit Arden")
    end
    local number = AgencyPeople.number("mara")
    eq(W.ask(1, "member", { n = number }).total, nil)
    eq(W.ask(2, "member", { n = number }).total >= 600, true)
    eq({ W.ask(1, "bank"), W.told(1), W.opened }, { false, "no_right", nil })
    eq(W.ask(2, "bank"), {})
    eq(W.opened, 2)
end)

test("the members with their hours of this week, their number and when they were here last", function()
    start()
    duty(1, true)
    W.seconds(3600)
    duty(1, false)
    duty(1, true)
    local page = W.ask(2, "members")
    local list = rows(page.rows)
    eq(names(page.rows), { "Kit Arden", "Mara Holt", "Tess Orman" })
    assert(math.abs(list["Kit Arden"].week - 3600) <= 1)
    eq({ list["Kit Arden"].phone, list["Kit Arden"].id, list["Tess Orman"].id, list["Tess Orman"].last, list["Tess Orman"].week }, { "081 55203", 1, 0, nil, 0 })
    fine()
end)

test("a slow phone does not hold up the page, and its numbers come the next time", function()
    start()
    W.phoneMs = 2000
    local page = W.ask(2, "members", {}, 9000)
    local with = 0
    for _, row in pairs(rows(page.rows)) do
        with = with + (row.phone and 1 or 0)
    end
    eq(with, 1)
    W.phoneMs = nil
    for _, row in pairs(rows(W.ask(2, "members").rows)) do
        eq(row.phone ~= nil, true)
    end
    W.state.raven_phone = "stopped"
    eq(rows(W.ask(2, "members").rows)["Kit Arden"].phone, nil)
end)

test("many windows ask the database once", function()
    start()
    W.enter(3, "tess")
    local reads, read = 0, Config.DatabaseMembers
    Config.DatabaseMembers = function(...)
        reads = reads + 1
        return read(...)
    end
    for i = 1, 30 do
        W.events["raven_agency:ask"](i % 3 + 1, i, AgencyWire.ASK.members, {})
    end
    W.run(1000)
    eq(reads, 1)
end)

test("an open window gets only what changed, all of a moment together", function()
    start()
    W.ask(2, "open")
    seen = #W.sent
    duty(1, true)
    W.run(300)
    local got = news(2)
    eq(#got, 1)
    eq({ names(got[1].rows), #got[1].lines, got[1].count, got[1].me, got[1].gone }, { { "Kit Arden" }, 1, nil, nil, nil })
    seen = #W.sent
    W.seconds(100)
    eq(news(2), {}, "time goes on by itself")
    duty(1, false)
    W.run(300)
    got = news(2)
    eq({ #got, rows(got[1].rows)["Kit Arden"].since, rows(got[1].rows)["Kit Arden"].last }, { 1, 0, W.shifts[1].ended })
    seen = #W.sent
    W.events["raven_agency:close"](2)
    W.run(20)
    duty(1, true)
    W.run(300)
    eq(news(2), {})
    fine()
end)

test("whoever is thrown out, or gets a job elsewhere, disappears and has their window closed", function()
    start()
    W.ask(2, "open")
    W.ask(1, "open")
    seen = #W.sent
    W.ask(2, "kick", { n = AgencyPeople.number("kit"), reason = "asleep" })
    W.run(300)
    eq(news(1), { false })
    local got = news(2)
    eq({ got[1].gone, got[1].count }, { { AgencyPeople.number("kit") }, 2 })
    eq(W.ask(1, "members"), false)
end)

test("a new rank changes what somebody may do while the window is open", function()
    start()
    W.ask(1, "open")
    seen = #W.sent
    W.ask(2, "rank", { n = AgencyPeople.number("kit"), grade = 3 })
    W.run(300)
    local got = news(1)
    eq({ #got, got[1].me[2], got[1].me[3] }, { 1, 3, 127 })
end)

test("nobody gets news of another agency, or lines that are not theirs", function()
    start()
    W.character("doc", { job = "ambulance", grade = 4, name = "Doc" })
    W.enter(5, "doc", 500.0)
    W.ask(5, "open")
    W.ask(1, "open")
    seen = #W.sent
    duty(2, true)
    W.run(300)
    eq(news(5), {})
    eq(news(1)[1].lines, nil)
    eq(names(news(1)[1].rows), { "Mara Holt" })
end)

test("the history is a page at a time, filtered, and never older than its days", function()
    start()
    for _ = 1, 30 do
        duty(1, true)
        duty(1, false)
    end
    W.ask(2, "rank", { n = AgencyPeople.number("kit"), grade = 2 })
    local first = W.ask(2, "log", {})
    eq({ #first.rows, first.more }, { 40, true })
    local last = AgencyWire.log.unpack(first.rows[40])
    local second = W.ask(2, "log", { before = last.id })
    eq({ #second.rows, second.more }, { 21, false })
    local people = AgencyWire.log.unpackAll(W.ask(2, "log", { filter = AgencyWire.FILTER.people }).rows)
    eq({ #people, people[1].by, people[1].about }, { 1, "Mara Holt", "Kit Arden" })
    W.seconds(91 * 86400)
    eq(#W.ask(2, "log", {}).rows, 0)
end)

test("the page names nobody by their identifier", function()
    start()
    duty(1, true)
    W.ask(2, "rank", { n = AgencyPeople.number("kit"), grade = 2 })
    W.ask(2, "open")
    W.ask(2, "members")
    W.ask(2, "log")
    local function look(value)
        if type(value) == "table" then
            for _, entry in pairs(value) do
                look(entry)
            end
        else
            assert(value ~= "kit" and value ~= "mara" and value ~= "tess", "an identifier was sent")
        end
    end
    for _, message in ipairs(W.sent) do
        look(message.args)
    end
end)

test("the history asked right after something happened has it", function()
    start()
    duty(1, true)
    W.slow = 300
    eq(W.call(W.out.kick, "kit", { by = 2, reason = "Never here" }), true)
    local line = (W.call(W.out.getHistory, "police", { member = "kit" }) or {})[1] or {}
    eq({ line.kind, line.by, line.reason }, { "kicked", "mara", "Never here" })
    duty(2, true)
    duty(2, false)
    eq({ W.call(W.out.setRank, "tess", 1, { by = 2 }) }, { true })
    local _, changed = W.call(AgencyHistory.dates, "police", "tess")
    eq(changed ~= nil, true)
    W.slow = nil
end)

test("a database that is away: the overview opens with what is known, the lists say that they failed", function()
    start()
    duty(1, true)
    W.run(100)
    W.dead = true
    local page = W.ask(2, "open", {}, 20000)
    eq({ page.count, page.hours.sums, page.latest, names(page.crew) }, { nil, nil, nil, { "Kit Arden" } })
    eq({ W.ask(2, "members", {}, 20000), W.told(2) }, { false, "no_data" })
    eq(W.ask(2, "log"), false)
    eq(W.errors, {})
end)

test("without the bank its card is gone", function()
    start()
    W.state.raven_banking = "missing"
    eq({ W.ask(2, "open").money, W.ask(2, "bank"), W.told(2) }, { nil, false, "no_bank" })
    W.state.raven_banking, W.noAccount = "started", true
    eq(W.ask(2, "open").money, nil)
    W.noAccount = nil
    fine()
end)

test("somebody who is thrown out while the page is read does not get it", function()
    start()
    W.slow = 200
    W.events["raven_agency:ask"](1, 7, AgencyWire.ASK.open, {})
    W.run(100)
    W.setJob(1, "unemployed", 0)
    W.run(5000)
    eq({ W.last("answer", 1)[2], W.told(1) }, { false, "not_now" })
    duty(2, true)
    W.run(500)
    eq(W.last("board", 1), nil)
end)

test("new jobs in the framework close the windows, and the new ranks are used", function()
    start()
    local page = W.ask(2, "open")
    W.jobs.police[5] = "Commissioner"
    W.fire("esx:jobsRefreshed")
    W.run(300)
    eq(W.last("board", 2)[1], false)
    eq(#W.ask(2, "open", { have = page.setup.mark }).setup.grades, 6)
end)

test("the clients learn which agencies have duty", function()
    start()
    eq(GlobalState.raven_agency, { police = true, ambulance = true })
    W.duty.council = true
    W.fire("esx:jobsRefreshed")
    W.run(50)
    eq(GlobalState.raven_agency.council, true)
end)
