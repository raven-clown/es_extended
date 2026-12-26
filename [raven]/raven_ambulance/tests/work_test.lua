load_module("raven_ambulance/tests/world.lua")

local DAY <const> = 86400
local NO_BILLS <const> = { raven_billing = "missing" }

local function start(state)
    W.fresh()
    W.written, W.billsAway, W.slow = nil, nil, nil
    W.character("anna", { cash = 5000 })
    W.character("doc", { job = "ambulance", items = { i_medkit = 9 } })
    W.character("dora", { job = "ambulance", items = { i_medkit = 9 } })
    for name, value in pairs(state or {}) do
        W.state[name] = value
    end
    W.boot(function() end)
    W.enter(1, "anna")
    W.enter(11, "doc", 1.0)
end

local function treat()
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
end

local function work(since, to)
    return W.call(W.out.getWork, since, to or os.time())
end

--@ A case of another day, straight into the table
local function old(id, row)
    local case = { id = id, how = 1, patient = "anna", patientName = "anna", medic = "doc", medicName = "doc", ended = 0, place = "", fee = 0, paid = 0, step = 0, bill = 0, counts = true, changed = 0 }
    for name, value in pairs(row) do
        case[name] = value
    end
    case.changed = row.changed or case.ended
    W.cases[id], W.crew[id] = case, row.crew or { { medic = "doc", name = "doc", role = 3, taken = 0, arrived = case.ended, counts = true } }
end

test("getWork says who did a case and what was paid for it", function()
    start(NO_BILLS)
    local from = os.time()
    treat()
    W.seconds(2)
    local case = W.case()
    eq(work(from), { { id = case.id, at = case.ended, paid = 1500, about = "anna", crew = { { member = "doc", name = "doc", counts = true } } } })
    eq({ work(0, from), work(os.time()) }, { {}, {} })
    eq(W.errors, {})
end)

test("getWork: the crew in its order, how long they took, and nobody who was not there or who treated themself", function()
    start()
    local ended = os.time() - DAY
    old(5, { ended = ended, medic = "dora", crew = {
        { medic = "dora", name = "Dora", role = 3, taken = 0, arrived = ended, counts = true },
        { medic = "dan", name = "Dan", role = 2, taken = ended - 100, arrived = 0 },
        { medic = "doc", name = "Doc", role = 1, taken = ended - 200, arrived = ended - 105, counts = false },
        { medic = "anna", name = "Anna", role = 3, taken = 0, arrived = ended, counts = true },
    } })
    --@ Written by 1.0.0, which did not know when somebody arrived
    old(6, { ended = ended + 1, crew = { { medic = "doc", name = "Doc", role = 3, taken = 0, arrived = 0, counts = true } } })
    old(7, { ended = ended + 2, patient = "doc" })
    eq(work(ended), {
        { id = 5, at = ended, paid = 0, about = "anna", crew = { { member = "doc", name = "Doc", counts = false, seconds = 95 }, { member = "dora", name = "Dora", counts = true } } },
        { id = 6, at = ended + 1, paid = 0, about = "anna", crew = { { member = "doc", name = "Doc", counts = true } } },
    })
end)

test("getWork has a case again when what was paid for it changed", function()
    start()
    treat()
    W.seconds(5)
    local first = os.time()
    eq(work(0, first)[1].paid, 0)
    W.seconds(100)
    eq(work(first), {})
    W.bill(1, 900)
    W.seconds(2)
    local second = os.time()
    eq({ work(first, second)[1].paid, #work(second) }, { 900, 0 })
    W.bill(1, 0, "cancelled")
    W.seconds(2)
    eq({ #work(second), work(second)[1].paid, work(0)[1].id }, { 1, 0, W.case().id })
end)

test("getWork does not take moments that make no sense or are not over", function()
    start()
    eq({ work("x") }, { nil, "since and to have to be moments" })
    eq({ work(0, os.time() + 5) }, { nil, "to is not over yet" })
end)

local function unsure(run)
    local done, rows, why
    CreateThread(function()
        rows, why = W.out.getWork(0, os.time())
        done = true
    end)
    W.seconds(run or 40)
    return done, rows, why
end

test("getWork is not sure while a case or a payment is on its way into the table", function()
    start()
    W.kill(1)
    W.dead = true
    W.treat(11, "revive", 1, 1, 8)
    eq({ unsure() }, { true, nil, "database" })
    W.dead = nil
    W.seconds(20)
    eq(#work(0), 1)
    --@ The answer of a fee got lost: nobody knows whether the table has it
    start(NO_BILLS)
    W.kill(1)
    W.run(500)
    local from = W.steps
    W.treat(11, "revive", 1, 1, 12)
    local steps, seen = W.steps - from, 0
    for at = 1, steps do
        start(NO_BILLS)
        W.kill(1)
        W.run(500)
        W.failAt, W.failHow = W.steps + at, "after"
        W.treat(11, "revive", 1, 1, 12)
        local _, rows = unsure(12)
        seen = seen + (rows == nil and 1 or 0)
        W.seconds(200)
        eq(work(0)[1].paid, 1500, "step " .. at)
    end
    assert(seen > 0, "it was always sure")
end)

test("cash that did not leave the patient for sure is not paid yet", function()
    start()
    local ended = os.time() - 5
    old(5, { ended = ended, fee = 1500, paid = 1500, step = MedicFees.TAKING })
    eq(work(ended)[1].paid, 0)
end)

test("asking span by span finds every payment, whenever it was written", function()
    start()
    treat()
    W.seconds(5)
    local since, known = 0, {}
    for paid = 100, 1500, 100 do
        W.failAt, W.failHow = paid % 300 == 0 and W.steps + 1 or nil, paid % 600 == 0 and "after" or "before"
        W.bill(1, paid)
        W.run(paid % 700)
        local to = os.time()
        local rows = work(since, to)
        for _, row in ipairs(rows or {}) do
            known[row.id] = row.paid
        end
        since = rows and to or since
    end
    W.seconds(20)
    for _, row in ipairs(work(since)) do
        known[row.id] = row.paid
    end
    eq(known, { [W.case().id] = 1500 })
end)

test("what was paid is written down as soon as the database is back, the last word counts", function()
    start()
    treat()
    W.seconds(5)
    W.dead = true
    W.bill(1, 500)
    W.seconds(3)
    W.bill(1, 1500)
    W.seconds(300)
    W.dead = nil
    W.seconds(10)
    eq({ W.case().paid, W.kvp }, { 1500, {} })
    W.dead = true
    W.bill(1, 0, "cancelled")
    W.seconds(300)
    W.dead = nil
    W.seconds(10)
    eq({ W.case().fee, W.case().paid }, { 0, 0 })
    eq(W.errors, {})
end)

test("what could not be written down before a crash is caught up after it", function()
    for _, state in ipairs({ "paid", "cancelled" }) do
        start()
        old(5, { ended = os.time() - 40 * DAY, fee = 700, paid = 700, bill = 1 })
        old(6, { ended = os.time() - 40 * DAY, fee = 700, paid = 0, bill = 2 })
        W.bills = { { agency = "ambulance", amount = 700, paid = 700, state = "paid" }, { agency = "ambulance", amount = 700, paid = 0, state = "open" } }
        W.dead = true
        W.bill(1, state == "paid" and 300 or 0, state)
        W.bill(2, 700, "paid")
        W.seconds(60)
        W.crash()
        W.seconds(30)
        eq({ W.cases[5].paid, W.cases[6].paid, W.kvp }, { state == "paid" and 300 or 0, 700, {} }, state)
        eq(#work(os.time() - 60), 2, state)
        eq(W.errors, {}, state)
    end
end)

test("a payment nobody heard of is found after a start", function()
    start()
    treat()
    W.seconds(5)
    W.bill(1, 1500, "paid", true)
    W.billsAway = true
    W.restart(5)
    W.seconds(100)
    eq(W.case().paid, 0)
    W.billsAway = nil
    W.seconds(100)
    eq(W.case().paid, 1500)
    local asked = W.asked
    W.seconds(600)
    eq(W.asked, asked, "it does not stop asking")
    --@ A bill that is not there any more changes nothing
    W.bills[1] = nil
    W.restart(5)
    W.seconds(100)
    eq({ W.case().paid, W.errors }, { 1500, {} })
end)

test("a bill that is paid before its number is in the case", function()
    start()
    W.written = function(number)
        W.bill(number, 1500, "paid")
    end
    treat()
    W.seconds(20)
    eq({ W.case().paid, W.case().fee, W.case().step }, { 1500, 1500, 0 })
end)

--@ Asks span after span like a script that pays wages, answers what it heard of each case
local function listen(every)
    local known, since = {}, 0
    CreateThread(function()
        while true do
            local to = os.time()
            local rows = W.out.getWork(since, to)
            for _, row in ipairs(rows or {}) do
                known[row.id] = row.paid
            end
            since = rows and to or since
            Wait(every)
        end
    end)
    return known
end

test("a payment that was written long after everybody stopped waiting for it is still heard of", function()
    for every = 1000, 20000, 1000 do
        start(NO_BILLS)
        W.kill(1)
        --@ Reading works and writing hangs until the lock is gone, the writes go on afterwards in their order
        local free, line = os.time() + 100, 0
        local function hanging(name)
            local real = Config[name]
            Config[name] = function(id, from, to, ...)
                if os.time() >= free or name == "DatabaseFee" and to ~= MedicFees.DONE then
                    return real(id, from, to, ...)
                end
                line = line + 1
                local place, rest = line, table.pack(...)
                CreateThread(function()
                    while os.time() < free do
                        Wait(100)
                    end
                    Wait(place * 10)
                    real(id, from, to, table.unpack(rest, 1, rest.n))
                end)
                Wait(20000)
                error("no answer", 0)
            end
        end
        hanging("DatabaseFee")
        hanging("DatabaseTouch")
        local known = listen(every)
        W.treat(11, "revive", 1, 1, 12)
        W.seconds(400)
        eq({ W.case().paid, known[W.case().id] }, { 1500, 1500 }, "asked every " .. every)
    end
end)

test("getWork waits for a payment that is being written, and a newer one wins", function()
    start()
    treat()
    W.seconds(5)
    local real = Config.DatabaseBill
    Config.DatabaseBill = function(...)
        Wait(3000)
        real(...)
    end
    W.bill(1, 500)
    W.seconds(1)
    W.bill(1, 1500)
    local rows
    CreateThread(function()
        rows = W.out.getWork(0, os.time())
    end)
    W.seconds(1)
    eq(rows, nil)
    W.seconds(10)
    eq({ rows[1].paid > 0, W.case().paid }, { true, 1500 })
end)

test("an event is newer than the answer that raven_billing is still giving", function()
    start()
    treat()
    W.seconds(5)
    W.bill(1, 500, "open", true)
    W.slow = 3000
    W.restart(1)
    W.seconds(2)
    W.bill(1, 1500, "paid")
    W.seconds(100)
    eq(W.case().paid, 1500)
end)

test("a cancelled bill stays at nothing when a payment is told late", function()
    start()
    treat()
    W.seconds(5)
    W.bill(1, 1500, "paid")
    W.seconds(5)
    W.bill(1, 1500, "cancelled")
    W.seconds(5)
    W.fire("raven_billing:paid", { id = 1, agency = "ambulance", amount = 1500, paid = 1500, state = "cancelled" }, 1500)
    W.seconds(5)
    eq({ W.case().fee, W.case().paid }, { 0, 0 })
end)

test("a dispute that makes a bill cheaper", function()
    start()
    treat()
    W.seconds(5)
    W.bill(1, 1500, "paid")
    W.seconds(5)
    W.fire("raven_billing:judged", { id = 1, agency = "ambulance", amount = 500, paid = 500, state = "paid" }, "lower", "", 1000)
    W.seconds(5)
    eq({ W.case().fee, W.case().paid }, { 500, 500 })
    W.fire("raven_billing:judged", { id = 1, agency = "ambulance", amount = 500, paid = 500, state = "cancelled" }, "cancel", "", 500)
    W.seconds(5)
    eq({ W.case().fee, W.case().paid }, { 0, 0 })
end)

test("a crash while the first try is still waiting for the database", function()
    start()
    old(5, { ended = os.time() - 40 * DAY, fee = 700, paid = 700, bill = 1 })
    W.bills = { { agency = "ambulance", amount = 700, paid = 700, state = "paid" } }
    Config.DatabaseBill = function()
        Wait(20000)
        error("no answer", 0)
    end
    W.bill(1, 700, "cancelled")
    W.seconds(5)
    W.crash()
    W.seconds(30)
    eq({ W.cases[5].paid, W.kvp }, { 0, {} })
end)

test("a bill that is paid at once, whatever answer of the database gets lost", function()
    local function paid(at, how)
        start()
        W.written = function(number)
            W.bill(number, 1500, "paid")
        end
        W.kill(1)
        W.run(500)
        local from = W.steps
        W.failAt, W.failHow = at and from + at, how
        W.treat(11, "revive", 1, 1, 12)
        return W.steps - from
    end
    for at = 1, paid() do
        for _, how in ipairs({ "before", "after" }) do
            paid(at, how)
            W.seconds(200)
            eq({ W.case().paid, W.case().step }, { 1500, 0 }, how .. " " .. at)
        end
    end
end)

test("the clock is put back after somebody asked", function()
    start()
    treat()
    W.seconds(5)
    local since = os.time()
    eq(#work(0, since), 1)
    W.epoch = W.epoch - 30
    W.bill(1, 900)
    W.kill(1)
    W.treat(11, "revive", 1, 1, 8)
    W.seconds(60)
    local rows = work(since)
    W.epoch = W.epoch + 30
    eq({ #rows, rows[1].paid }, { 2, 900 })
end)

test("raven_billing that is added later is asked too", function()
    start(NO_BILLS)
    W.state.raven_billing = "started"
    W.billsAway = true
    W.written = function(number)
        W.bill(number, 1500, "paid", true)
    end
    treat()
    W.seconds(10)
    W.billsAway = nil
    W.seconds(100)
    eq(W.case().paid, 1500)
end)

test("many bills after a start are asked for one after the other", function()
    start()
    for i = 1, 450 do
        W.bills[i] = { agency = "ambulance", amount = 100, paid = 100, state = "paid" }
        old(i, { ended = os.time() - 60, fee = 100, bill = i })
    end
    W.restart(1)
    W.asked = 0
    W.seconds(2)
    assert(W.asked < 100, "too many at once: " .. W.asked)
    W.seconds(60)
    for i = 1, 450 do
        eq(W.cases[i].paid, 100, i)
    end
end)
