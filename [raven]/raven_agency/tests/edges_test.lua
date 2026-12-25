load_module("raven_agency/tests/world.lua")

--@ What happens while somebody waits for the database, and switches of the config in combinations nobody uses every day

local function start(change, hooks)
    W.fresh()
    W.hooks = hooks
    for grade, name in ipairs({ "cadet", "officer", "sergeant", "captain", "chief" }) do
        W.character(name, { job = "police", grade = grade - 1 })
    end
    W.character("anna")
    W.character("doc", { job = "ambulance", grade = 4 })
    W.boot(function(config)
        config.Features.idle = false
        config.Duty.cooldown = 0
        if change then
            change(config)
        end
    end)
    W.enter(1, "chief")
    W.enter(2, "captain")
    W.enter(3, "officer")
    W.enter(4, "anna")
    W.enter(5, "doc")
end

local function number(identifier)
    return AgencyPeople.number(identifier)
end

local function duty(id, on)
    W.events["raven_agency:duty"](id, on)
    W.run(50)
end

--@ Asks, lets something happen after so many ms, and answers what came in the end
local function during(id, name, options, ms, act)
    W.slow = 200
    W.events["raven_agency:ask"](id, 7, AgencyWire.ASK[name], options or {})
    W.run(ms)
    act()
    W.run(8000)
    W.slow = nil
    return W.last("answer", id)[2]
end

local function boards(id)
    local count = 0
    for _, message in ipairs(W.sent) do
        count = count + (message.name == "raven_agency:board" and message.to == id and 1 or 0)
    end
    return count
end

for _, name in ipairs({ "open", "members", "member", "log" }) do
    test("whoever is thrown out while " .. name .. " is read gets nothing", function()
        start()
        eq(during(2, name, { n = number("cadet") }, 50, function()
            W.setJob(2, "unemployed", 0)
        end), false)
    end)

    test("a chief of the medics gets nothing of the police that was asked for before, " .. name, function()
        start()
        eq(during(2, name, { n = number("cadet") }, 50, function()
            W.setJob(2, "ambulance", 4)
        end), false)
    end)
end

test("whoever loses their rank while the overview is read gets what the new rank may see", function()
    start()
    duty(3, true)
    for _, ms in ipairs({ 50, 150, 250, 350, 450 }) do
        W.setJob(2, "police", 3)
        W.seconds(20)
        W.sent = {}
        local page = during(2, "open", {}, ms, function()
            eq({ ms, W.last("answer", 2) }, { ms, nil })
            W.setJob(2, "police", 0)
        end)
        eq({ ms, page.money, page.hours.all, page.me[2] }, { ms, nil, false, 0 })
        for _, line in ipairs(AgencyWire.log.unpackAll(page.latest)) do
            eq(line.about, "captain")
        end
        W.events["raven_agency:close"](2)
    end
end)

test("a rank that is written long after everybody stopped waiting is still told and written down", function()
    start()
    W.late = 30000
    eq(W.ask(1, "rank", { n = number("cadet"), grade = 2 }, 25000), false)
    eq({ W.told(1), #W.told_all("rankChanged") }, { "not_now", 0 })
    W.run(30000)
    eq({ W.users.cadet.grade, #W.told_all("rankChanged"), W.log[1] and W.log[1].by, W.log[2] }, { 2, 1, "chief", nil })
    eq(#W.call(W.out.getMembers, "police"), 5)
end)

test("a write that was found by reading again is told once, also when its answer comes in the end", function()
    start()
    W.late = 19000
    eq(W.ask(1, "rank", { n = number("cadet"), grade = 2 }, 60000) ~= false, true)
    eq({ W.users.cadet.grade, #W.told_all("rankChanged") }, { 2, 1 })
end)

test("without the window the server answers nothing of it, and scripts still work", function()
    start(function(config)
        config.Features.window = false
    end)
    for _, name in ipairs({ "open", "members", "member", "log", "near", "bank", "invite", "rank", "kick", "quit", "duty" }) do
        eq({ name, W.ask(1, name, { n = number("cadet"), id = 4, grade = 1, reason = "because", on = true }) }, { name, false })
    end
    eq({ W.players[1].job, W.players[1].onDuty, W.users.cadet.grade, W.opened }, { "police", false, 0, nil })
    eq({ W.call(W.out.setRank, "cadet", 1) }, { true })
end)

test("a job for whoever leaves that does not exist is named, and Config.Home is used", function()
    start(function(config)
        config.Agencies.police.leave = { job = "civilian", grade = 0 }
    end)
    eq({ #W.console, W.console[1]:find("civilian", 1, true) ~= nil }, { 1, true })
    eq({ W.call(W.out.kick, "officer", { by = 1, reason = "because" }) }, { true })
    eq({ W.call(W.out.kick, "cadet", { by = 1, reason = "because" }) }, { true })
    eq({ W.players[3].job, W.users.cadet.job }, { "unemployed", "unemployed" })
end)

test("a script can make somebody leave while the feature is off", function()
    start(function(config)
        config.Features.quit = false
    end)
    eq(W.ask(3, "quit"), false)
    eq({ W.call(W.out.quit, 3) }, { true })
end)

test("only who the client saw close by is looked at, and only when they really are", function()
    start()
    W.players[5].coords = vector3(900.0, 0.0, 0.0)
    for i = 100, 600 do
        W.players[i] = { source = i, identifier = "x" .. i, job = "unemployed", grade = 0, name = "x", coords = vector3(900.0, 0.0, 0.0), items = {}, meta = {} }
    end
    local real, asked = GetPlayerPed, 0
    GetPlayerPed = function(id)
        asked = asked + 1
        return real(id)
    end
    local all = { "4", "4", "5", "1", "x", "-3", "9999" }
    for i = 100, 200 do
        all[#all + 1] = tostring(i)
    end
    local rows = W.ask(1, "near", { ids = table.concat(all, ","):sub(1, 200) }).rows
    GetPlayerPed = real
    eq(rows, { { 4, "anna" } })
    eq(asked <= 40, true)
    eq({ W.ask(1, "near", {}).rows, W.ask(1, "near", { ids = { 4 } }).rows, W.errors }, { {}, {}, {} })
end)

test("all options of a feature off is the feature off", function()
    start(function(config)
        config.Features.invite = { near = false, id = false }
        config.Features.duty = { points = false, button = false }
        config.Agencies.police.anywhere = true
    end)
    eq({ W.ask(1, "invite", { id = 4 }), W.told(4) }, { false, nil })
    eq({ W.events["raven_agency:duty"] == nil, W.ask(3, "duty", { on = true }), W.players[3].onDuty }, { true, false, false })
    eq({ W.call(W.out.setDuty, 3, true) }, { true })
end)

test("the job of nobody closes no window, a job of ours closes them", function()
    start()
    W.ask(1, "open")
    W.fire("esx:jobRefreshed", "taxi")
    W.run(200)
    eq(boards(1), 0)
    W.fire("esx:jobRefreshed", "police")
    W.run(200)
    eq(W.last("board", 1)[1], false)
end)

test("a shift that ends while the overview or the members are read is in what they say", function()
    for _, name in ipairs({ "open", "members" }) do
        for ms = 50, 1650, 200 do
            start()
            duty(3, true)
            W.seconds(3600)
            local page = during(1, name, {}, ms, function()
                duty(3, false)
            end)
            if name == "open" then
                eq({ ms, page.hours.sums[7] >= 3600 or #page.crew == 1 }, { ms, true })
            else
                for _, row in ipairs(AgencyWire.member.unpackAll(page.rows)) do
                    eq({ ms, row.name ~= "officer" or row.week >= 3600 or row.from > 0 }, { ms, true })
                end
            end
        end
    end
end)

test("items are taken back after the feature was turned off", function()
    local gear = true
    start(function(config)
        config.Features.gear = gear
        config.Agencies.police.gear = { "armband" }
    end)
    duty(3, true)
    eq(W.players[3].items.armband, 1)
    gear = false
    W.restart()
    W.run(500)
    eq({ W.players[3].items.armband, W.players[3].meta.gear }, { 0, nil })
end)

test("somebody who goes down while they are asked can still answer", function()
    start()
    W.start(W.out.invite, nil, 4, { agency = "police" })
    W.run(100)
    W.players[4].down = true
    W.events["raven_agency:reply"](4, true)
    W.run(300)
    eq(W.players[4].job, "police")
end)

test("nobody says yes before the question was asked", function()
    start(nil, function(hooks)
        function hooks.WillInvite()
            Wait(500)
            return false, "not_now"
        end
    end)
    local job = W.start(W.out.invite, nil, 4, { agency = "police" })
    W.run(100)
    W.events["raven_agency:reply"](4, true)
    W.run(3000)
    eq({ job.out[1], W.players[4].job, W.told(4) }, { false, "unemployed", "no_invite" })
end)

test("a phone that does not answer is asked again soon, and the page never waits long for it", function()
    start()
    W.phoneMs = 60000
    W.events["raven_agency:ask"](1, 7, AgencyWire.ASK.members, {})
    W.run(4000)
    eq(W.last("answer", 1)[2].rows ~= nil, true)
    W.phoneMs = 0
    W.seconds(40)
    for _, row in ipairs(AgencyWire.member.unpackAll(W.ask(1, "members").rows)) do
        eq({ row.name, type(row.phone) }, { row.name, "string" })
    end
end)

test("the window is told whether there is a phone", function()
    start()
    eq(W.ask(1, "open").phone, true)
    W.state.raven_phone = "stopped"
    eq(W.ask(1, "open").phone, nil)
end)

test("items nobody knows are named at the start", function()
    start(function(config)
        config.Features.gear = true
        config.Agencies.police.gear = { "armband", "armbnad" }
    end)
    eq({ #W.console, W.console[1]:find("armbnad", 1, true) ~= nil }, { 1, true })
end)
