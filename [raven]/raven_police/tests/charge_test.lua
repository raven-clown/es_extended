load_module("raven_police/tests/world.lua")
local W = _G.W

--@ Numbers in Config.Charges
local THEFT <const>, FLEE <const>, SPEEDING <const> = 4, 16, 31

local function scene(change)
    W.fresh()
    W.boot(change)
    W.officer(1, "cop", { name = "Kit Arden" })
    W.officer(3, "partner", { name = "Ben Sato", grade = 2, at = 3.0 })
    W.join(2, "thief", { at = 2.0, name = "Nora Vance", cash = 6000 })
    W.names = { thief = "Nora Vance", cop = "Kit Arden" }
end

local function clean()
    eq(W.errors, {})
end

---@param ask table
local function charge(officer, ask)
    ask.targets, ask.charges = ask.targets or "2", ask.charges or tostring(THEFT)
    W.said = {}
    return W.page(officer, ask, PoliceWire.PAGE.charge)
end

local function records()
    local out = {}
    for _, row in pairs(W.rows.records) do
        out[#out + 1] = row
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

test("a fine and jail: one record, one bill with its number in it, and the time starts", function()
    scene()
    eq(charge(1, { charges = THEFT .. "," .. FLEE, jail = true }).done, 1)
    W.seconds(1)
    local row = records()[1]
    eq({ #records(), row.who, row.name, row.by, row.byName, row.fine, row.minutes, row.place }, { 1, "thief", "Nora Vance", "cop", "Kit Arden", 12000, 25, "prison" })
    eq({ row.charges, row.step, row.bill, row.owed, row.paid }, { { "theft", "flee" }, 0, 1, 12000, 0 })
    eq({ #W.bills, W.bills[1].who, W.bills[1].agency, W.bills[1].amount, W.bills[1].lines[1] }, { 1, "thief", "police", 12000, { label = "Theft", amount = 10000 } })
    eq(W.out.isJailed(2), true)
    eq(W.players[2].cash, 6000)
    local event = W.events_of("charged")[1]
    eq({ event[1].id, event[1].charges, event[2], #W.events_of("jailed") }, { row.id, { "theft", "flee" }, 2, 1 })
    clean()
end)

test("only a fine leaves them where they are", function()
    scene()
    eq(charge(1, { charges = tostring(SPEEDING) }).done, 1)
    W.seconds(1)
    eq({ W.out.isJailed(2), #W.moves, W.bills[1].amount, records()[1].minutes, records()[1].place }, { false, 0, 2000, 0, "" })
    eq(charge(1, { charges = tostring(SPEEDING + 1), jail = true }), false)
    eq(W.told(1), "no_minutes")
    clean()
end)

test("several people get the same, whoever walked away does not", function()
    scene()
    W.join(4, "friend", { at = 4.0 })
    W.join(5, "gone", { at = 9.0 })
    local answer = charge(1, { targets = "2,4,5,2" })
    eq({ answer.done, answer.missed, #records() }, { 2, { 5, "too_far" }, 2 })
    eq(charge(1, { targets = "2,4,5,6,7,8" }), false)
    eq(W.told(1), "too_many")
    clean()
end)

test("whoever may not charge changes nothing, and somebody without the job is reported", function()
    scene()
    W.officer(4, "rookie", { grade = 1, at = 1.0 })
    eq({ charge(4, {}), W.told(4), #W.flags }, { false, "no_right", 0 })
    eq({ charge(2, { targets = "1" }), W.told(2), #W.flags }, { false, "no_right", 1 })
    W.setDuty(1, false)
    eq({ charge(1, {}), W.told(1) }, { false, "no_right" })
    W.setDuty(1, true)
    eq({ charge(1, { targets = "1" }), W.told(1) }, { false, "nobody" })
    W.go(1, 400)
    eq({ charge(1, {}), W.told(1), #W.flags }, { false, "too_far", 2 })
    W.go(1, 0)
    W.cuff(1)
    eq({ charge(1, {}), W.told(1) }, { false, "you_in_cuffs" })
    eq(#records(), 0)
    clean()
end)

test("other numbers only as far as the config lets a rank go", function()
    scene()
    eq({ charge(3, { fine = 9000 }), W.told(3) }, { false, "no_right" })
    for _, fine in ipairs({ 4999, 15001, -1, 0, 7000.5 }) do
        eq({ charge(1, { fine = fine }), W.told(1) }, { false, "bad_numbers" })
    end
    eq({ charge(1, { jail = true, minutes = 60 }), W.told(1) }, { false, "bad_numbers" })
    eq(charge(1, { fine = 5000, minutes = 20, jail = true }).done, 1)
    eq({ records()[1].fine, records()[1].minutes }, { 5000, 20 })
    clean()
end)

test("whatever a page sends, nothing breaks", function()
    scene()
    local bad = { "", "x", "4,x", ",", "0", "999", "4 4", ("4,"):rep(100), 4, true, false }
    for _, value in ipairs(bad) do
        eq(charge(1, { charges = value ~= false and value or nil, targets = value == false and "" or nil }), false)
    end
    for _, value in ipairs(bad) do
        eq(charge(1, { targets = value == false and "-2" or value }) and 1, nil or false)
    end
    eq(#records(), 0)
    clean()
end)

test("two officers at the same moment: one record, one bill, one sentence", function()
    scene()
    W.slow = 200
    for _, officer in ipairs({ 1, 3 }) do
        W.events["raven_police:page"](officer, 1, PoliceWire.PAGE.charge, { targets = "2", charges = tostring(THEFT), jail = true })
    end
    W.seconds(5)
    eq({ #records(), #W.bills, W.told(3), W.rows.jail.thief.total }, { 1, 1, "too_far", 900 })
    scene()
    for _, officer in ipairs({ 1, 3 }) do
        W.events["raven_police:page"](officer, 1, PoliceWire.PAGE.charge, { targets = "2", charges = tostring(THEFT) })
    end
    W.seconds(5)
    eq({ #records(), #W.bills, W.told(3) }, { 1, 1, "charged_already" })
    W.seconds(70)
    eq(charge(3, {}).done, 1)
    W.seconds(5)
    eq({ #records(), #W.bills }, { 2, 2 })
    clean()
end)

test("a hook that waits: who left in between is not charged, and it can say no", function()
    scene()
    Config.Hooks.WillCharge = function()
        Wait(3000)
        return true
    end
    W.events["raven_police:page"](1, 1, PoliceWire.PAGE.charge, { targets = "2", charges = tostring(THEFT), jail = true })
    W.seconds(1)
    W.go(2, 300)
    W.seconds(4)
    eq({ #records(), W.told(1) }, { 0, "too_far" })
    W.go(2, 2)
    Config.Hooks.WillCharge = function()
        return false
    end
    eq({ charge(1, {}), W.told(1) }, { false, "not_now" })
    clean()
end)

test("without a database they go to jail anyway, and everything is written once when it is back", function()
    scene()
    W.dead = true
    W.events["raven_police:page"](1, 1, PoliceWire.PAGE.charge, { targets = "2", charges = tostring(THEFT), jail = true })
    W.minutes(3)
    eq({ #records(), #W.bills, W.out.isJailed(2) }, { 0, 0, true })
    W.dead = nil
    W.minutes(2)
    eq({ #records(), #W.bills, records()[1].bill, W.rows.jail.thief.inside }, { 1, 1, 1, true })
    clean()
end)

test("raven_billing does not answer: the fine waits, and there is one bill in the end", function()
    for _, state in ipairs({ "throw", "database", "stopped" }) do
        scene()
        W.billFails = state ~= "stopped" and state or "throw"
        charge(1, {})
        if state == "stopped" then
            W.state.raven_billing = "stopped"
        end
        W.minutes(3)
        eq({ #W.bills, records()[1].step, W.players[2].cash }, { 0, 1, 6000 })
        W.billFails, W.state.raven_billing = nil, "started"
        W.minutes(2)
        eq({ #W.bills, records()[1].step, records()[1].bill }, { 1, 0, 1 })
        clean()
    end
end)

test("a raven_billing that is there but never started: cash is taken, like without it", function()
    scene(function()
        W.state.raven_billing = "stopped"
    end)
    charge(1, {})
    W.minutes(2)
    eq({ #W.bills, records()[1].step, records()[1].paid, W.players[2].cash }, { 0, 0, 6000, 0 })
    clean()
end)

test("a bill that nobody could write for a week is given up, and the console says so", function()
    scene()
    W.billFails = "throw"
    charge(1, {})
    W.minutes(8 * 1440)
    eq({ #W.bills, records()[1].step, records()[1].owed, #W.console > 0 }, { 0, 0, 0, true })
    clean()
end)

test("cash for a bank that never starts does not wait for ever, one that only restarts gets it", function()
    local function stopped()
        W.state.raven_billing, W.state.raven_banking = nil, "stopped"
    end
    scene(stopped)
    charge(1, {})
    W.minutes(60)
    eq({ records()[1].step, W.players[2].cash }, { 4, 0 })
    W.state.raven_banking = "started"
    W.minutes(2)
    eq(records()[1].step, 0)
    scene(stopped)
    charge(1, {})
    W.minutes(1500)
    eq({ records()[1].step, records()[1].paid, #W.players[2].marks, #W.console > 0 }, { 0, 6000, 0, true })
    clean()
end)

test("two payments close to each other: the newer one stays, also when the older one is written late", function()
    scene()
    charge(1, {})
    W.seconds(1)
    local real, count = Config.DatabaseBilled, 0
    Config.DatabaseBilled = function(...)
        count = count + 1
        if count == 1 then
            error("lock", 0)
        end
        return real(...)
    end
    W.pay(1, 4000)
    W.pay(1, 6000)
    W.minutes(2)
    eq({ W.bills[1].paid, records()[1].paid, records()[1].owed }, { 10000, 10000, 0 })
    clean()
end)

test("a crash at every step of a bill: there is always one record with one bill", function()
    for _, lost in ipairs({ false, true }) do
        for step = 1, 8 do
            scene()
            W.halt, W.lost = W.writes + step, lost
            W.events["raven_police:page"](1, 1, PoliceWire.PAGE.charge, { targets = "2", charges = tostring(THEFT), jail = true })
            W.seconds(10)
            W.crash()
            W.minutes(3)
            local list = records()
            eq(#list <= 1, true)
            eq(#W.bills, #list, "step " .. step)
            if list[1] then
                eq({ list[1].step, list[1].bill, list[1].owed, W.rows.jail.thief.inside }, { 0, 1, 10000, true }, "step " .. step)
            end
            clean()
        end
    end
end)

local function cashOnly(config)
    W.state.raven_billing = nil
    return config
end

test("without raven_billing as much cash as there is pays the fine, and goes to the police", function()
    scene(cashOnly)
    charge(1, {})
    W.seconds(5)
    eq({ W.players[2].cash, W.accounts["job:police"], records()[1].paid, records()[1].owed, records()[1].step }, { 0, 6000, 6000, 0, 0 })
    W.minutes(2)
    eq({ W.players[2].marks, W.accounts["job:police"] }, { {}, 6000 })
    clean()
end)

test("a crash at every step of cash: no money is lost and none is there twice", function()
    for _, lost in ipairs({ false, true }) do
        for step = 1, 12 do
            scene(cashOnly)
            W.halt, W.lost = W.writes + step, lost
            W.events["raven_police:page"](1, 1, PoliceWire.PAGE.charge, { targets = "2", charges = tostring(THEFT) })
            W.seconds(10)
            W.crash()
            W.minutes(4)
            W.join(2, "thief", { name = "Nora Vance" })
            W.minutes(3)
            local row = records()[1]
            eq(W.players[2].cash + W.accounts["job:police"], 6000, ("step %d, %s"):format(step, tostring(lost)))
            if row then
                eq({ row.step, row.paid, W.players[2].marks }, { 0, W.accounts["job:police"], {} }, "step " .. step)
            end
            clean()
        end
    end
end)

test("who leaves right after the cash was taken: it is taken once", function()
    scene(cashOnly)
    W.slow = 300
    W.events["raven_police:page"](1, 1, PoliceWire.PAGE.charge, { targets = "2", charges = tostring(THEFT) })
    while W.players[2].cash == 6000 do
        W.run(50)
    end
    W.leave(2)
    W.minutes(5)
    eq({ W.saved.thief.cash, W.accounts["job:police"], records()[1].step }, { 0, 6000, 0 })
    W.join(2, "thief")
    W.minutes(2)
    eq({ W.players[2].cash, W.players[2].marks }, { 0, {} })
    clean()
end)

test("the bank is away or has no such account: the cash waits, or is out of the game", function()
    scene(cashOnly)
    W.bankFails = "database"
    charge(1, {})
    W.minutes(3)
    eq({ W.players[2].cash, W.accounts["job:police"], records()[1].step }, { 0, 0, PoliceFees.TAKEN })
    W.bankFails = nil
    W.minutes(2)
    eq({ W.accounts["job:police"], records()[1].step }, { 6000, 0 })
    clean()
end)

test("what is paid of a bill reaches the record and the pay of raven_agency", function()
    scene()
    charge(1, {})
    W.seconds(1)
    W.pay(1, 4000)
    eq({ records()[1].paid, records()[1].owed }, { 4000, 6000 })
    W.minutes(20)
    local from = os.time()
    W.pay(1, 6000)
    W.minutes(1)
    local work = W.call(W.out.getWork, from, os.time())
    eq({ #work, work[1].id, work[1].paid, work[1].about, work[1].crew[1] }, { 1, records()[1].id, 10000, "thief", { member = "cop", name = "Kit Arden", counts = false } })
    W.cancel(1)
    eq({ records()[1].paid, records()[1].owed }, { 0, 0 })
    clean()
end)

test("a bill that was paid while raven_police did not run is read after the start", function()
    scene()
    charge(1, {})
    W.seconds(1)
    W.bills[1].paid, W.bills[1].owed, W.bills[1].state = 10000, 0, "paid"
    W.restart()
    W.minutes(1)
    eq({ records()[1].paid, records()[1].owed }, { 10000, 0 })
    clean()
end)

test("raven_billing can not read a bill after a start: the fine is still owed, and read again later", function()
    for _, why in ipairs({ "database", "not_ready" }) do
        scene()
        charge(1, {})
        W.seconds(1)
        W.billFails = why
        W.restart()
        W.minutes(1)
        eq({ records()[1].paid, records()[1].owed }, { 0, 10000 }, why)
        W.bills[1].paid, W.bills[1].owed, W.bills[1].state = 4000, 6000, "open"
        W.billFails = nil
        W.minutes(15)
        eq({ records()[1].paid, records()[1].owed }, { 4000, 6000 }, why)
        clean()
    end
end)

test("the own case is closed with the charge, somebody else's is not", function()
    scene()
    local id = W.out.addCase("steal", vector3(500.0, 0.0, 0.0))
    W.run(20)
    W.op(1, "take", id)
    eq(charge(3, { case = id }).done, 1)
    eq({ #W.out.getCases(), records()[1].case }, { 1, 0 })
    W.seconds(70)
    eq(charge(1, { case = id, jail = true }).done, 1)
    W.seconds(1)
    eq({ #W.out.getCases(), records()[2].case, W.rows.cases[id].result }, { 0, id, PoliceWire.END.caught })
    clean()
end)

test("only somebody in handcuffs when the config says so", function()
    scene(function(config)
        config.Charge.cuffed = true
    end)
    eq({ charge(1, {}), W.told(1) }, { false, "no_cuffs" })
    W.cuff(2)
    eq(charge(1, {}).done, 1)
    clean()
end)

test("the list of suspects is measured by the server and never has an identifier", function()
    scene()
    W.join(4, "far", { at = 50.0 })
    charge(1, {})
    W.seconds(1)
    W.cuff(2)
    local rows = W.page(1, { near = "1,2,4,99" }, PoliceWire.PAGE.suspects).rows
    eq(#rows, 1)
    eq(PoliceWire.suspect.unpack(rows[1]), { id = 2, name = "Nora Vance", cuffed = true, times = 1, owed = 10000 })
    eq(W.page(1, { near = "2; DROP" }, PoliceWire.PAGE.suspects).rows, {})
    clean()
end)

test("turned off: the server refuses it", function()
    scene(function(config)
        config.Features.charge = false
    end)
    eq({ charge(1, {}), W.told(1) }, { false, "not_now" })
    scene(function(config)
        config.Features.jail = false
    end)
    eq({ charge(1, { jail = true }), W.told(1) }, { false, "not_now" })
    eq(charge(1, {}).done, 1)
    eq({ W.out.jail(2, 10) }, { false, "the feature jail is off, or there is no place in Config.Prisons" })
    clean()
end)
