load_module("raven_ambulance/tests/world.lua")

local function start(cash, state, change)
    W.fresh()
    W.character("anna", { cash = cash or 5000 })
    W.character("doc", { job = "ambulance", items = { i_medkit = 9 } })
    for name, value in pairs(state or {}) do
        W.state[name] = value
    end
    W.boot(change or function() end)
    W.enter(1, "anna")
    W.enter(11, "doc", 1.0)
end

local NO_BILLS = { raven_billing = "missing" }

local function cash()
    local live = W.players[1]
    return live and live.money.money or W.users.anna.money.money
end

local function bank()
    return W.bank["job:ambulance"] or 0
end

test("without raven_billing cash is taken and goes to the hospital", function()
    start(5000, NO_BILLS)
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
    eq({ cash(), bank(), W.case().paid, W.case().step, W.players[1].marks }, { 3500, 1500, 1500, 0, {} })
    eq({ W.errors, W.told(1) }, { {}, "fee_cash" })
end)

test("somebody with less pays what they have, and nobody goes below zero", function()
    start(400, NO_BILLS)
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
    eq({ cash(), bank(), W.case().paid, W.case().fee }, { 0, 400, 400, 1500 })
    start(0, NO_BILLS)
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
    eq({ cash(), bank(), W.case().step }, { 0, 0, 0 })
end)

test("without a bank the cash is gone, and account = false does that on purpose", function()
    start(5000, { raven_billing = "missing", raven_banking = "missing" })
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
    eq({ cash(), bank(), W.case().step }, { 3500, 0, 0 })
end)

test("a bill that is refused for good becomes cash", function()
    start()
    W.noAgency = true
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
    W.noAgency = nil
    eq({ #W.bills, cash(), bank() }, { 0, 3500, 1500 })
end)

test("a bill waits for raven_billing to be back", function()
    start(5000, { raven_billing = "stopped" })
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
    eq({ #W.bills, cash(), W.case().step }, { 0, 5000, 1 })
    W.state.raven_billing = "started"
    W.seconds(70)
    eq({ #W.bills, W.case().step }, { 1, 0 })
end)

test("what is paid of a bill is written into the case", function()
    start()
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
    W.fire("raven_billing:paid", { id = 1, agency = "ambulance", amount = 1500, paid = 900 }, 900)
    W.run(100)
    eq({ W.case().fee, W.case().paid }, { 1500, 900 })
    W.fire("raven_billing:cancelled", { id = 1, agency = "police", amount = 1500, paid = 900 }, "", 900)
    W.run(100)
    eq(W.case().fee, 1500)
    W.fire("raven_billing:cancelled", { id = 1, agency = "ambulance", amount = 1500, paid = 900 }, "", 900)
    W.run(100)
    eq({ W.case().fee, W.case().paid }, { 0, 0 })
end)

--@ Runs a revive to its end and tells how many database steps the fee took
local function measure(state)
    start(5000, state)
    W.kill(1)
    W.run(500)
    local from = W.steps
    W.treat(11, "revive", 1, 1, 12)
    return W.steps - from
end

local function after(where)
    local case = W.case()
    if not case then
        eq({ W.size(W.downs), cash(), bank(), #W.bills }, { 1, 5000, 0, 0 }, where)
        return
    end
    eq({ case.step, W.size(W.downs) }, { 0, 0 }, where)
    if #W.bills > 0 then
        eq({ #W.bills, cash(), bank(), case.bill }, { 1, 5000, 0, 1 }, where)
    else
        eq({ cash(), bank(), case.paid, W.players[1].marks }, { 3500, 1500, 1500, {} }, where)
    end
end

for name, state in pairs({ bill = {}, cash = NO_BILLS }) do
    test(("a crash at any step of a fee by %s neither loses nor doubles it"):format(name), function()
        local steps = measure(state)
        eq(steps >= 6, true, "steps " .. steps)
        for at = 1, steps do
            start(5000, state)
            W.kill(1)
            W.run(500)
            W.crashAt = W.steps + at
            W.treat(11, "revive", 1, 1, 12)
            W.crash()
            W.seconds(1)
            W.enter(1, "anna").fresh = true
            W.seconds(140)
            after("step " .. at)
            eq(W.errors, {}, "step " .. at)
        end
    end)

    test(("a database that fails at any step of a fee by %s only delays it"):format(name), function()
        local steps = measure(state)
        for _, how in ipairs({ "before", "after" }) do
            for at = 1, steps do
                start(5000, state)
                W.kill(1)
                W.run(500)
                W.failAt, W.failHow = W.steps + at, how
                W.treat(11, "revive", 1, 1, 12)
                W.seconds(260)
                after(how .. " step " .. at)
                eq(W.errors, {}, how .. " step " .. at)
            end
        end
    end)
end

local function desk()
    start(5000, {}, function(config)
        config.Features.desk = true
        config.Desk.points = { { coords = vec3(0, 0, 0) } }
    end)
    W.duty(11, false)
    W.players[1].health = 120
    W.run(500)
    return W.steps
end

test("the desk helps whoever paid and nobody else, with a crash or a failing database at any step", function()
    local from = desk()
    W.events["raven_ambulance:desk"](1)
    W.seconds(12)
    local steps = W.steps - from
    eq({ steps >= 5, cash(), bank() }, { true, 4300, 700 }, "steps " .. steps)
    for at = 1, steps do
        W.crashAt = desk() + at
        W.events["raven_ambulance:desk"](1)
        W.seconds(12)
        W.crash()
        W.seconds(1)
        W.enter(1, "anna")
        W.seconds(140)
        local case = W.case()
        --@ The power took the health they got too, the money has to be right
        eq({ cash() + bank(), case and case.step or 0, case and case.paid or 0, W.players[1].marks }, { 5000, 0, bank(), {} }, "crash " .. at)
        eq(W.errors, {}, "crash " .. at)
        for _, how in ipairs({ "before", "after" }) do
            W.failAt, W.failHow = desk() + at, how
            W.events["raven_ambulance:desk"](1)
            W.seconds(260)
            eq({ W.players[1].health, cash(), bank(), W.case().step }, { 200, 4300, 700, 0 }, how .. " " .. at)
        end
    end
end)

test("somebody who leaves while cash is taken pays once", function()
    local steps = measure(NO_BILLS)
    for at = 1, steps do
        start(5000, NO_BILLS)
        W.kill(1)
        W.run(500)
        local stop = W.steps + at
        W.treat(11, "revive", 1, 1, 5.2)
        while W.steps < stop and #W.sent < 1000 do
            W.run(1)
            if GetGameTimer() % 5000 == 0 then
                break
            end
        end
        W.quit(1)
        W.seconds(200)
        W.enter(1, "anna")
        W.seconds(130)
        eq({ cash() + bank(), cash() == 5000 or cash() == 3500, W.case() and W.case().step or 0 }, { 5000, true, 0 }, "step " .. at)
        eq(W.errors, {}, "step " .. at)
    end
end)
