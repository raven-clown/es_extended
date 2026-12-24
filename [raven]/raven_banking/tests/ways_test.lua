load_module("raven_banking/tests/world.lua")

--@ Paying from a phone, at a sign and with envelopes, and what other scripts hear about it

local M, E, DOES, READS
local request = 0
local SARA <const>, OMAR <const>, MAY <const>, POLL <const>, KIM <const> = 1, 2, 3, 4, 5
local NAMES <const> = { "sara", "omar", "may", "poll", "kim" }
local GARAGE <const> = { name = "garage", channel = "sign", label = "Garage", pays = "job:mechanic", points = vector3(50.0, 0.0, 0.0) }

local function out(name, ...)
    return W.call(W.out[name], ...)
end

local function boot(change)
    W.boot(function(config)
        config.Places[#config.Places + 1] = GARAGE
        if change then
            change(config)
        end
    end)
    M, E, DOES, READS = BankMove, BankEnvelope, BankWire.DOES, BankWire.READS
    for id, name in ipairs(NAMES) do
        W.enter(id, name)
    end
    W.run(1000)
    W.said, W.flags, W.heard, W.logs = {}, {}, {}, {}
end

local function start(change)
    W.fresh()
    for _, name in ipairs(NAMES) do
        W.character(name, 10000, 100000)
    end
    boot(change)
end

local function mainOf(name)
    return out("getAccount", "main:" .. name).number
end

local function bank(playerId)
    return W.players[playerId].bank
end

local function heard(name)
    local list = {}
    for _, row in ipairs(W.heard) do
        if row.name == (name or "raven_banking:changed") then
            list[#list + 1] = row.args[1]
        end
    end
    return list
end

local function said(playerId, key)
    for _, row in ipairs(W.said) do
        if row.to == playerId and row.key == key then
            return row
        end
    end
end

local function answerOf(number)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.name == "raven_banking:answer" and row.args[1] == number then
            return table.unpack(row.args, 2, row.args.n)
        end
    end
end

local function send(event, playerId, what, ...)
    request = request + 1
    W.events[event](playerId, request, what, ...)
    W.run(3000)
    return answerOf(request)
end

local function use(playerId, place)
    W.events["raven_banking:use"](playerId, place, 1)
    W.run(300)
end

--@ Nothing was made or lost, and every balance fits its history
local function clean(total)
    W.run(5000)
    eq(W.total() + W.fees(), total)
    eq(W.wrong(), {})
    eq(W.errors, {})
end

local ALL <const> = 5 * 110000

test("envelope: the parts add up, nobody gets nothing, and even ones are even", function()
    start()
    eq(E.split(10, 3), { 4, 3, 3 })
    eq(E.split(3, 3), { 1, 1, 1 })
    eq(E.split(7, 1, math.random), { 7 })
    for i = 1, 300 do
        local shares = i % 20 + 1
        local amount = shares + i * 3 % 400
        local sum, least = 0, math.huge
        for _, part in ipairs(E.split(amount, shares, math.random)) do
            sum, least = sum + part, math.min(least, part)
        end
        eq({ sum, least >= 1 }, { amount, true })
    end
end)

test("envelope: a season can go over new year", function()
    start()
    local function at(month, day)
        return os.time({ year = 2026, month = month, day = day, hour = 12 })
    end
    local winter, spring = { from = "12-24", to = "01-05" }, { from = "04-10", to = "04-16" }
    eq({ E.inSeason(winter, at(12, 24)), E.inSeason(winter, at(1, 5)), E.inSeason(winter, at(1, 6)), E.inSeason(winter, at(12, 23)) }, { true, true, false, false })
    eq({ E.inSeason(spring, at(4, 10)), E.inSeason(spring, at(4, 17)), E.inSeason(false, at(8, 1)) }, { true, false, true })
    eq({ E.dayOf("13-01"), E.dayOf("02-30"), E.dayOf(12) }, {})
end)

test("number: others only read the end of it", function()
    start()
    eq(BankNumber.masked(1234567890, "###-#-#####-#"), "xxx-x-x6789-0")
end)

test("info: what the config says about the channel", function()
    start()
    local info = out("getInfo")
    eq({ info.currency, info.note, info.transfer.most, info.history, info.features.slip, info.features.envelope.now }, { "$", 60, 100000, true, true, true })
    start(function(config)
        config.Features.envelope, config.Channels.phone.transfer = false, false
    end)
    info = out("getInfo", "phone")
    eq({ info.transfer, info.features.envelope }, { false, false })
    eq(out("getInfo", "sign").transfer, false, "a sign is nothing to pay from")
end)

test("lookup: a name, a fee, and wrong numbers count", function()
    start(function(config)
        config.Channels.phone.transfer = { most = 1000, fee = { flat = 5 } }
    end)
    local found = out("lookup", SARA, mainOf("omar"), { from = mainOf("sara"), amount = 100 })
    eq({ found.number, found.person, found.own, found.fee }, { mainOf("omar"), "omar B.", false, 5 })
    eq(out("lookup", SARA, "main:may").person, "may B.")
    eq(out("lookup", SARA, "main:sara").own, true)
    eq(out("lookup", SARA, { id = OMAR }).number, mainOf("omar"))
    eq({ out("lookup", SARA, "main:nobody") }, { false, "bad_number" })
    for _ = 1, 5 do
        eq({ out("lookup", SARA, 1234567890) }, { false, "bad_number" })
        eq({ out("lookup", SARA, { id = 99 }) }, { false, "bad_player" })
    end
    local ok, why, minutes = out("lookup", SARA, mainOf("omar"))
    eq({ ok, why, minutes }, { false, "wrong_numbers", 5 })
    eq({ out("lookup", 77, mainOf("omar")) }, { false, "not_ready" })
end)

test("pay: the money moves once, however often the reference comes", function()
    start()
    local ok, id, pending, _, line = out("pay", SARA, mainOf("sara"), "main:omar", 400, { note = "Lunch", ref = "a" })
    eq({ ok, pending }, { true })
    eq(line, out("getHistory", mainOf("sara"))[1].id)
    eq(out("getSlip", mainOf("sara"), line, SARA).amount, 400)
    eq({ bank(SARA), bank(OMAR) }, { 99600, 100400 })
    --@ The balance would not be enough any more, the answer is still the same
    W.players[SARA].bank = 10
    eq({ out("pay", SARA, mainOf("sara"), "main:omar", 400, { ref = "a" }) }, { true, id, nil, 0, line })
    W.players[SARA].bank = 99600
    eq(bank(OMAR), 100400)
    eq({ out("pay", OMAR, mainOf("omar"), "main:sara", 400, { ref = "a" }) }, { false, "ref_used" })
    local row = out("getHistory", mainOf("omar"))[1]
    eq({ row.kind, row.amount, row.person, row.channel, row.place, row.note }, { "transfer", 400, "sara B.", "phone", "Phone", "Lunch" })
    clean(ALL)
end)

test("pay: the same reference after a restart", function()
    start()
    local _, id, _, _, line = out("pay", SARA, mainOf("sara"), "main:omar", 400, { ref = "a" })
    W.run(3000)
    W.saveAll()
    boot()
    eq({ out("pay", SARA, mainOf("sara"), "main:omar", 400, { ref = "a" }) }, { true, id, nil, 0, line })
    eq({ bank(SARA), bank(OMAR) }, { 99600, 100400 })
    clean(ALL)
end)

test("pay: a reference only stands for the same payment", function()
    start()
    local mine = mainOf("sara")
    local _, other = out("create", SARA, "personal", {})
    eq((out("pay", SARA, mine, { id = OMAR }, 10, { ref = "a" })), true)
    eq({ out("pay", SARA, mine, "main:omar", 90000, { ref = "a" }) }, { false, "ref_used" })
    eq({ out("pay", SARA, mine, "main:may", 10, { ref = "a" }) }, { false, "ref_used" })
    eq({ out("pay", SARA, mine, { id = MAY }, 10, { ref = "a" }) }, { false, "ref_used" })
    eq({ out("pay", SARA, other, "main:omar", 10, { ref = "a" }) }, { false, "ref_used" })
    eq({ out("pay", SARA, mine, 12345, 10, { ref = "a" }) }, { false, "ref_used" })
    eq((out("pay", SARA, mine, tostring(mainOf("omar")), 10, { ref = "a" })), true)
    W.run(3000)
    W.quit(OMAR)
    W.run(1000)
    eq((out("pay", SARA, mine, { id = OMAR }, 10, { ref = "a" })), true, "nobody has the id any more, the payment stands")
    eq({ bank(SARA), bank(MAY) }, { 99990, 100000 })
end)

test("pay: money that arrived is never answered with no", function()
    for _, how in ipairs({ "before", "after" }) do
        start()
        local before = W.steps
        out("pay", SARA, mainOf("sara"), "main:omar", 400)
        for at = 1, W.steps - before do
            start()
            local mine = mainOf("sara")
            W.failAt, W.failHow = W.steps + at, how
            local ok = out("pay", SARA, mine, "main:omar", 400)
            eq({ ok, bank(SARA) }, ok and { true, 99600 } or { false, 100000 }, ("%s at %d"):format(how, at))
            W.run(1000000)
            clean(ALL)
        end
    end
end)

test("pay: the same reference after an error pays once", function()
    local function first(mine, name)
        if name == "pay" then
            return (out("pay", SARA, mine, "main:omar", 400, { ref = "a" }))
        end
        return (out("remove", mine, 400, { ref = "a" }))
    end
    for _, name in ipairs({ "pay", "remove" }) do
        for _, how in ipairs({ "before", "after" }) do
            start()
            local own = mainOf("sara")
            local before = W.steps
            first(own, name)
            for at = 1, W.steps - before do
                local where = ("%s, %s at %d"):format(name, how, at)
                start()
                local mine = mainOf("sara")
                W.failAt, W.failHow = W.steps + at, how
                local ok = first(mine, name)
                eq({ ok, bank(SARA) }, ok and { true, 99600 } or { false, 100000 }, where)
                W.failAt = nil
                eq({ first(mine, name), bank(SARA) }, { true, 99600 }, where)
                W.run(200000)
                eq({ first(mine, name), bank(SARA), W.unfinished() }, { true, 99600, 0 }, where)
            end
        end
    end
end)

--@ The payment is written, but the answer is lost before the money leaves
local function lose(run)
    local begin = Config.DatabaseBegin
    Config.DatabaseBegin = function(move)
        begin(move)
        error("the answer got lost", 0)
    end
    eq({ run() }, { false, "database" })
    Config.DatabaseBegin = begin
end

test("pay: a payment nobody can be sure about is not called paid", function()
    start()
    local mine = mainOf("sara")
    local function remove()
        return out("remove", mine, 400, { ref = "a" })
    end
    lose(remove)
    W.quit(SARA)
    W.run(1000)
    eq({ remove() }, { false, "database" })
    W.enter(SARA, "sara")
    W.run(5000)
    eq({ (remove()), bank(SARA) }, { true, 99600 })

    start()
    mine = mainOf("sara")
    lose(remove)
    W.boot()
    W.run(1000)
    eq({ remove() }, { false, "database" }, "after a crash, while they are not here")
    W.enter(SARA, "sara")
    W.run(5000)
    eq({ (remove()), bank(SARA) }, { true, 99600 })
end)

test("pay: the same reference while the bank takes the first try back", function()
    local ways = {
        function(mine)
            return out("pay", SARA, mine, "main:omar", 400, { ref = "a" })
        end,
        function(mine)
            return out("remove", mine, 400, { ref = "a" })
        end,
        function(mine)
            return out("makeEnvelope", SARA, mine, 400, { shares = 2, ref = "a" })
        end,
    }
    for i, way in ipairs(ways) do
        start()
        local mine = mainOf("sara")
        lose(function()
            return way(mine)
        end)
        local cancel = Config.DatabaseCancel
        Config.DatabaseCancel = function(id)
            Wait(8000)
            return cancel(id)
        end
        CreateThread(BankMoves.work)
        W.run(100)
        eq({ way(mine) }, { false, "database" }, "way " .. i)
        W.run(20000)
        Config.DatabaseCancel = cancel
        eq({ (way(mine)), bank(SARA) }, { true, 99600 }, "way " .. i)
        W.run(100000)
        eq(W.unfinished(), 0)
    end
end)

test("pay: money that waits for somebody arrives although the database was away when they came", function()
    start()
    W.quit(OMAR)
    W.run(1000)
    eq((out("pay", SARA, mainOf("sara"), "main:omar", 400)), true)
    W.run(3000)
    local ask = Config.DatabaseUnfinishedOf
    Config.DatabaseUnfinishedOf = function()
        error("the database is away", 0)
    end
    W.enter(OMAR, "omar")
    W.run(1000)
    Config.DatabaseUnfinishedOf = ask
    eq(bank(OMAR), 100000)
    W.run(120000)
    eq({ bank(OMAR), W.unfinished() }, { 100400, 0 })
end)

test("pay: a note that is no text is left out, and nobody is called a cheater", function()
    start()
    eq((out("pay", SARA, mainOf("sara"), "main:omar", 400, { note = 12 })), true)
    eq(W.flags, {})
end)

test("changed: an answer that got lost is told later", function()
    start()
    local before = W.steps
    out("pay", SARA, mainOf("sara"), "main:omar", 400)
    W.run(3000)
    for at = 1, W.steps - before do
        start()
        local mine = mainOf("sara")
        W.failAt, W.failHow = W.steps + at, "before"
        local ok = out("pay", SARA, mine, "main:omar", 400)
        W.run(1000000)
        local count = 0
        for _, change in ipairs(heard()) do
            count = count + 1
        end
        if ok and #W.errors == 0 then
            eq({ count, said(OMAR, "received") ~= nil }, { 2, true }, "at " .. at)
        end
        eq(count <= 2, true, "at " .. at)
        W.errors = {}
    end
end)

test("changed: the price of an account is a change too, and its slip has no fee on top", function()
    start()
    W.enterBank = nil
    W.players[SARA].coords = vector3(0.0, 0.0, 0.0)
    use(SARA, 2)
    local index
    for i, kind in ipairs(BankAccounts.book.kinds) do
        index = kind.name == "personal" and i or index
    end
    local price = BankAccounts.book.kinds[index].create.price.count
    eq((send("raven_banking:move", SARA, DOES.open, index, 1, "Mine")), true)
    W.run(3000)
    local change = heard()[1]
    eq({ #heard(), change.kind, change.amount, change.fee, change.after }, { 1, "open", -price, 0, 100000 - price })
    local slip = out("getSlip", mainOf("sara"), change.id, SARA)
    eq({ slip.amount, slip.fee }, { price, 0 })
end)

test("pay: rights, limits and what a script sends wrong", function()
    start()
    local mine, theirs = mainOf("sara"), mainOf("omar")
    eq({ out("pay", SARA, theirs, mine, 10) }, { false, "not_yours" })
    eq({ out("pay", SARA, mine, theirs, 100001) }, { false, "most", 100000 })
    eq({ out("pay", SARA, mine, mine, 10) }, { false, "same_account" })
    for _, amount in ipairs({ 0, -5, 1.5, "x" }) do
        eq({ out("pay", SARA, mine, theirs, amount) }, { false, "bad_amount" })
    end
    eq({ out("pay", SARA, mine, theirs, 10, { channel = "nowhere" }) }, { false, "not_here" })
    eq({ out("pay", SARA, mine, theirs, 10, { ref = "" }) }, { false, "ref_used" })
    W.players[SARA].dead = true
    eq({ out("pay", SARA, mine, theirs, 10) }, { false, "dead" })
    W.players[SARA].dead = nil
    eq({ #W.flags, bank(SARA), bank(OMAR) }, { 0, 100000, 100000 })
    clean(ALL)
end)

test("pay: the limit of the day holds over many payments", function()
    start(function(config)
        config.Channels.phone.transfer = { day = 1000 }
    end)
    eq((out("pay", SARA, mainOf("sara"), "main:omar", 700)), true)
    W.run(1000)
    eq({ out("pay", SARA, mainOf("sara"), "main:omar", 400) }, { false, "day", 300 })
    clean(ALL)
end)

test("pay: two at the same time do not run together", function()
    start()
    local mine, answers = mainOf("sara"), {}
    for i = 1, 2 do
        CreateThread(function()
            answers[i] = table.pack(W.out.pay(SARA, mine, "main:omar", 100, { ref = "b" .. i }))
        end)
    end
    W.run(4000)
    eq({ answers[1][1], answers[2][1], answers[2][2] }, { true, false, "busy" })
    eq(bank(OMAR), 100100)
end)

test("pay: a crash at any point loses nothing and pays once", function()
    start()
    local before = W.steps
    out("pay", SARA, mainOf("sara"), "main:omar", 400, { ref = "a" })
    W.run(3000)
    local steps = W.steps - before
    for at = 1, steps do
        start()
        local mine = mainOf("sara")
        W.crashAt = W.steps + at
        out("pay", SARA, mine, "main:omar", 400, { ref = "a" })
        W.run(3000)
        if not W.down then
            W.saveAll()
        end
        boot()
        W.run(1000000)
        eq((out("pay", SARA, mainOf("sara"), "main:omar", 400, { ref = "a" })), true, "at " .. at)
        W.run(5000)
        eq({ bank(SARA), bank(OMAR) }, { 99600, 100400 }, "at " .. at)
        clean(ALL)
    end
end)

test("accounts: a channel shows shared ones too, with what may be done", function()
    start()
    local _, number = out("create", SARA, "shared", { name = "Boat", color = "rose" })
    out("add", number, 5000)
    out("setMember", number, OMAR, { rights = { "deposit" } })
    eq(#out("getAccounts", OMAR), 1)
    local list = out("getAccounts", OMAR, { channel = "phone" })
    eq({ #list, list[2].number, list[2].balance, list[2].rights, list[2].role, list[2].color, list[2].person }, { 2, number, nil, { deposit = true }, "member", "#e06a96", "sara B." })
    eq({ out("getHistory", number, { player = MAY }) }, { false, "not_yours" })
    eq(#out("getHistory", number, { player = OMAR }), 0, "only what they did themselves")
    local rows = out("getHistory", number, { player = SARA })
    eq({ #rows, rows[1].amount, rows[1].after }, { 1, 5000, 5000 })
    eq({ out("pay", OMAR, number, "main:omar", 10) }, { false, "no_right" })
end)

test("changed: every side is told, and the message is left to whoever shows it", function()
    start()
    out("pay", SARA, mainOf("sara"), "main:omar", 400, { note = "Lunch" })
    W.run(3000)
    local list = heard()
    eq(#list, 2)
    eq({ list[1].identifier, list[1].amount, list[1].after, list[1].person, list[1].players }, { "sara", -400, 99600, "omar B.", { SARA } })
    eq({ list[2].identifier, list[2].amount, list[2].after, list[2].person, list[2].note }, { "omar", 400, 100400, "sara B.", "Lunch" })
    eq(said(OMAR, "received").args, { 400, "sara B." })
    eq(said(SARA, "received"), nil)
    W.said, W.cancels = {}, true
    out("pay", SARA, mainOf("sara"), "main:omar", 400)
    W.run(3000)
    eq(#W.said, 0)
end)

test("changed: what another script does to the main account is told without a message", function()
    start()
    W.framework()
    Config.FrameworkPlayer(SARA).give(false, 250, "Pay")
    W.run(1000)
    local list = heard()
    eq({ #list, list[1].amount, list[1].kind, list[1].note, list[1].identifier, #W.said }, { 1, 250, "script", "Pay", "sara", 0 })
end)

test("changed: money between two own accounts says so", function()
    start()
    local _, number = out("create", SARA, "personal", {})
    out("add", number, 500)
    W.run(1000)
    W.heard = {}
    eq((out("pay", SARA, number, "main:sara", 200)), true)
    eq((out("pay", OMAR, mainOf("omar"), "main:sara", 100)), true)
    W.run(3000)
    local own = {}
    for _, change in ipairs(heard()) do
        if change.identifier == "sara" and change.amount > 0 then
            own[#own + 1] = change.own
        end
    end
    eq(own, { true, false })
end)

test("changed: a handler that breaks does not touch the money", function()
    start()
    AddEventHandler("raven_banking:changed", function()
        error("broken")
    end)
    eq((out("pay", SARA, mainOf("sara"), "main:omar", 400)), true)
    clean(ALL)
end)

test("changed: only who may see a shared account is in the list", function()
    start()
    local _, number = out("create", SARA, "shared", {})
    out("setMember", number, OMAR, { rights = { "see" } })
    out("setMember", number, MAY, { rights = { "deposit" } })
    W.heard = {}
    out("add", number, 50)
    W.run(2000)
    eq(heard()[1].players, { SARA, OMAR })
    W.hire(POLL, "police", 4, true)
    W.hire(KIM, "police", 0, true)
    W.run(1000)
    W.heard = {}
    out("add", "job:police", 50)
    W.run(2000)
    eq({ heard()[1].players, heard()[1].identifier, heard()[1].owner }, { { POLL }, nil, "job:police" })
end)

test("slip: short names, no whole number and no balance", function()
    start()
    local _, number = out("create", SARA, "shared", { name = "Boat" })
    out("setMember", number, OMAR, { rights = { "deposit" } })
    out("pay", SARA, mainOf("sara"), number, 400, { note = "Fuel" })
    W.run(3000)
    local id = out("getHistory", mainOf("sara"))[1].id
    local slip = out("getSlip", mainOf("sara"), id, SARA)
    eq({ slip.id, slip.kind, slip.amount, slip.from.person, slip.note, slip.place, slip.after, slip.balance }, { id, "transfer", 400, "sara B.", "Fuel", "Phone" })
    eq(slip.from.number:sub(1, 7), "xxx-x-x")
    eq({ out("getSlip", mainOf("sara"), id, OMAR) }, { false, "not_yours" })
    eq({ out("getSlip", number, id, SARA) }, { false, "refused" }, "a row of another account")
    local other = out("getHistory", number)[1].id
    eq({ out("getSlip", number, other, OMAR) }, { false, "refused" }, "not theirs and no right to read it")
    eq(out("getSlip", number, other).to.number:sub(1, 7), "xxx-x-x")
    start(function(config)
        config.Features.slip = false
    end)
    eq({ out("getSlip", mainOf("sara"), 1, SARA) }, { false, "not_here" })
end)

test("sign: the key opens it, and the money only goes to the account of the sign", function()
    start()
    W.players[SARA].coords = vector3(50.0, 0.0, 0.0)
    use(SARA, 3)
    local show = W.sent[#W.sent]
    local shop = out("getAccount", "job:mechanic").number
    eq({ show.name, show.args[7] }, { "raven_banking:show", { shop, "Mechanic" } })
    eq((send("raven_banking:move", SARA, DOES.transfer, mainOf("sara"), 300, tostring(mainOf("omar")))), true)
    eq({ out("getBalance", shop), bank(OMAR), bank(SARA) }, { 300, 100000, 99700 })
    eq((send("raven_banking:move", SARA, DOES.withdraw, mainOf("sara"), 300)), false)
    eq((send("raven_banking:read", SARA, READS.history, mainOf("sara"))), false)
    clean(ALL)
end)

test("sign: an amount in the config is the only one it takes", function()
    start(function(config)
        config.Places[#config.Places].amount = 250
    end)
    GARAGE.amount = nil
    W.players[SARA].coords = vector3(50.0, 0.0, 0.0)
    eq({ out("pay", SARA, mainOf("sara"), nil, 100, { sign = true }) }, { false, "bad_amount" })
    eq((out("pay", SARA, mainOf("sara"), nil, 250, { sign = true })), true)
    eq(out("getBalance", "job:mechanic"), 250)
end)

test("sign: a phone scans it from close by, and the shop hears it", function()
    start()
    W.hire(OMAR, "mechanic", 0, true)
    W.hire(MAY, "mechanic", 0, true)
    W.players[SARA].coords = vector3(55.0, 0.0, 0.0)
    W.players[OMAR].coords = vector3(60.0, 0.0, 0.0)
    W.players[MAY].coords = vector3(500.0, 0.0, 0.0)
    W.run(1000)
    local sign = out("getSign", SARA)
    eq({ sign.place, sign.label, sign.person, sign.amount }, { "garage", "Garage", "Mechanic" })
    eq((out("pay", SARA, mainOf("sara"), nil, 300, { sign = true })), true)
    W.run(3000)
    eq(said(OMAR, "paid_here").args, { "sara B.", 300 })
    eq({ said(MAY, "paid_here"), said(SARA, "paid_here") }, {})
    eq(out("getHistory", "job:mechanic")[1].place, "Garage")
    W.players[SARA].coords = vector3(80.0, 0.0, 0.0)
    eq(out("getSign", SARA), nil)
    eq({ out("pay", SARA, mainOf("sara"), nil, 300, { sign = true }) }, { false, "too_far" })
end)

test("sign: a phone pays the sign it showed, not the one that is closer now", function()
    start(function(config)
        config.Places[#config.Places + 1] = { name = "clinic", channel = "sign", label = "Clinic", pays = "job:ambulance", points = vector3(62.0, 0.0, 0.0) }
    end)
    W.players[SARA].coords = vector3(55.0, 0.0, 0.0)
    local sign = out("getSign", SARA)
    eq(sign.place, "garage")
    W.players[SARA].coords = vector3(57.0, 0.0, 0.0)
    eq(out("lookup", SARA, nil, { sign = sign.place }).number, sign.number)
    eq((out("pay", SARA, mainOf("sara"), nil, 300, { sign = sign.place, ref = "s" })), true)
    eq({ out("getBalance", "job:mechanic"), out("getBalance", "job:ambulance") }, { 300, 0 })
    eq({ out("pay", SARA, mainOf("sara"), nil, 300, { sign = "clinic", ref = "s" }) }, { false, "ref_used" })
    W.players[SARA].coords = vector3(500.0, 0.0, 0.0)
    eq((out("pay", SARA, mainOf("sara"), nil, 300, { sign = sign.place, ref = "s" })), true)
    eq({ out("pay", SARA, mainOf("sara"), nil, 300, { sign = sign.place }) }, { false, "too_far" })
    eq({ out("pay", SARA, mainOf("sara"), nil, 300, { sign = "bank" }) }, { false, "too_far" })
    clean(ALL)
end)

test("sign: with a phone the rules of the sign hold, and the phone has to be on", function()
    start(function(config)
        local sign = {}
        for key, value in pairs(GARAGE) do
            sign[key] = value
        end
        sign.accounts, sign.transfer = { "main" }, { most = 500, fee = { flat = 5 } }
        config.Places[#config.Places] = sign
    end)
    local _, number = out("create", SARA, "personal", {})
    out("add", number, 5000)
    W.players[SARA].coords = vector3(55.0, 0.0, 0.0)
    eq({ out("pay", SARA, number, nil, 100, { sign = true }) }, { false, "not_yours" })
    eq({ out("pay", SARA, mainOf("sara"), nil, 501, { sign = true }) }, { false, "most", 500 })
    local shop = out("getAccount", "job:mechanic").number
    eq(out("lookup", SARA, nil, { sign = true, from = mainOf("sara"), amount = 100 }), { number = shop, person = "Mechanic", own = false, fee = 5 })
    local ok, _, _, fee = out("pay", SARA, mainOf("sara"), nil, 100, { sign = true })
    eq({ ok, fee, bank(SARA) }, { true, 5, 99895 })
    clean(ALL + 5000)
    start(function(config)
        config.Channels.phone.transfer = false
    end)
    W.players[SARA].coords = vector3(55.0, 0.0, 0.0)
    eq({ out("pay", SARA, mainOf("sara"), nil, 100, { sign = true }) }, { false, "not_here" })
end)

test("sign: off is off", function()
    start(function(config)
        config.Features.signs = false
    end)
    W.players[SARA].coords = vector3(50.0, 0.0, 0.0)
    W.sent = {}
    use(SARA, 3)
    eq({ #W.sent, out("getSign", SARA) }, { 0 })
end)

local function make(options, amount, from)
    return out("makeEnvelope", SARA, from or mainOf("sara"), amount or 1000, options or { shares = 3 })
end

test("envelope: first come first served, once for everybody", function()
    start()
    local ok, id = make({ shares = 3, wish = "Happy new year", design = "gold", ref = "e" })
    eq({ ok, bank(SARA) }, { true, 99000 })
    eq({ make({ shares = 3, ref = "e" }) }, { true, id, nil, 0 })
    eq(bank(SARA), 99000)
    eq({ out("openEnvelope", SARA, id) }, { false, "envelope_own" })
    eq({ out("openEnvelope", OMAR, id) }, { true, 334, false })
    eq({ out("openEnvelope", OMAR, id) }, { true, 334, true })
    local look = out("getEnvelope", id, OMAR)
    eq({ look.state, look.left, look.mine, look.own, look.wish, look.design, look.person }, { "open", 2, 334, false, "Happy new year", "gold", "sara B." })
    eq({ out("openEnvelope", MAY, id) }, { true, 333, false })
    eq({ out("openEnvelope", POLL, id) }, { true, 333, false })
    eq({ out("openEnvelope", KIM, id) }, { false, "envelope_empty" })
    eq({ out("openEnvelope", OMAR, id) }, { true, 334, true })
    W.run(3000)
    eq({ bank(OMAR), bank(MAY), bank(POLL), bank(KIM) }, { 100334, 100333, 100333, 100000 })
    eq({ out("getEnvelope", id, KIM).state, W.envelopes[id].state }, { "empty", E.DONE })
    local row = out("getHistory", mainOf("omar"))[1]
    eq({ row.kind, row.amount, row.person, row.number }, { "envelope", 334, "sara B." })
    row = out("getHistory", mainOf("sara"))[1]
    eq({ row.kind, row.amount, row.person, row.number }, { "envelope", -1000 })
    clean(ALL)
end)

test("envelope: everybody at once gets one part each", function()
    start()
    local _, id = make({ shares = 2, random = true })
    local got = {}
    for _, player in ipairs({ OMAR, MAY, POLL, OMAR, KIM, MAY }) do
        CreateThread(function()
            local row = { player, W.out.openEnvelope(player, id) }
            got[#got + 1] = row
        end)
    end
    W.run(8000)
    local parts = 0
    for _, row in ipairs(got) do
        parts = parts + (row[2] and row[4] == false and 1 or 0)
    end
    eq({ #got, parts }, { 6, 2 })
    clean(ALL)
end)

test("envelope: amounts of others stay hidden until a random one is over", function()
    start()
    local _, id = make({ shares = 2, random = true })
    out("openEnvelope", OMAR, id)
    local look = out("getEnvelope", id, MAY)
    eq({ #look.people, look.people[1].amount, look.people[1].best }, { 1 })
    out("openEnvelope", MAY, id)
    look = out("getEnvelope", id, MAY)
    eq(look.people[1].amount + look.people[2].amount, 1000)
    eq(look.people[1].best or look.people[2].best, true)
end)

test("envelope: what nobody took comes back", function()
    start()
    local _, id = make({ shares = 4 })
    out("openEnvelope", OMAR, id)
    W.run(24 * 3600 * 1000 + 120000)
    eq({ bank(SARA), bank(OMAR) }, { 99750, 100250 })
    eq(said(SARA, "envelope_back").args, { 750 })
    eq({ out("openEnvelope", MAY, id) }, { false, "envelope_over" })
    eq(out("getEnvelope", id).state, "over")
    eq(out("getHistory", mainOf("sara"))[1].kind, "refund")
    clean(ALL)
end)

test("envelope: it comes back to somebody who is not here, and to the main account when its own is closed", function()
    start()
    local _, number = out("create", SARA, "personal", {})
    out("transfer", mainOf("sara"), number, 1000)
    local _, id = make({ shares = 2 }, 1000, number)
    eq(out("getBalance", number), 0)
    eq((out("close", number)), true)
    W.run(1000)
    W.quit(SARA)
    W.run(24 * 3600 * 1000 + 120000)
    eq(W.envelopes[id].state, E.DONE)
    W.enter(SARA, "sara")
    W.run(5000)
    eq(bank(SARA), 100000)
    clean(ALL)
end)

test("envelope: money of a shared account that is closed goes to its owner, not to whoever sent it", function()
    start()
    local _, number = out("create", SARA, "shared", {})
    out("transfer", mainOf("sara"), number, 1000)
    out("setMember", number, OMAR, { rights = { "see", "transfer" } })
    local _, id = out("makeEnvelope", OMAR, number, 1000, { shares = 2 })
    eq((out("close", number)), true)
    W.run(24 * 3600 * 1000 + 120000)
    eq({ W.envelopes[id].state, bank(SARA), bank(OMAR) }, { E.DONE, 100000, 100000 })
    clean(ALL)
end)

test("envelope: money of a closed account of a job goes to the first account of the job", function()
    start()
    W.hire(POLL, "police", 4, true)
    W.run(1000)
    local second = W.call(function()
        local row = BankAccounts.add("job:police", "agency")
        return row.number
    end)
    out("add", second, 1000)
    local ok, id = out("makeEnvelope", POLL, second, 1000, { shares = 2 })
    eq(ok, true)
    eq((out("close", second)), true)
    W.run(24 * 3600 * 1000 + 120000)
    eq({ W.envelopes[id].state, out("getBalance", "job:police"), bank(POLL) }, { E.DONE, 1000, 100000 })
end)

test("envelope: it counts in the limit of the day like a transfer", function()
    start(function(config)
        config.Channels.phone.transfer = { day = 1000 }
    end)
    eq((make({ shares = 2 }, 600)), true)
    W.run(1000)
    eq({ make({ shares = 2 }, 600) }, { false, "day", 400 })
    eq({ out("pay", SARA, mainOf("sara"), "main:omar", 500) }, { false, "day", 400 })
    eq((out("pay", SARA, mainOf("sara"), "main:omar", 300)), true)
    W.run(1000)
    eq({ make({ shares = 2 }, 200) }, { false, "day", 100 })
    clean(ALL)
end)

test("envelope: a reference only stands for the same envelope", function()
    start()
    local ok, id = make({ shares = 1, ref = "e" }, 10)
    eq(ok, true)
    eq({ make({ shares = 5, ref = "e" }, 5000) }, { false, "ref_used" })
    eq({ make({ shares = 2, ref = "e" }, 10) }, { false, "ref_used" })
    eq({ out("makeEnvelope", OMAR, mainOf("omar"), 10, { shares = 1, ref = "e" }) }, { false, "ref_used" })
    eq({ make({ shares = 1, ref = "e" }, 10) }, { true, id, nil, 0 })
    eq(bank(SARA), 99990)
end)

test("envelope: the same reference after an error pays it once, and never answers no for one that is paid", function()
    for _, how in ipairs({ "before", "after" }) do
        start()
        local before = W.steps
        make({ shares = 2, ref = "e" })
        for at = 1, W.steps - before do
            local where = ("%s at %d"):format(how, at)
            start(function(config)
                config.Features.envelope = { most = 5000, shares = 5, day = 1 }
            end)
            local mine = mainOf("sara")
            W.failAt, W.failHow = W.steps + at, how
            local ok = out("makeEnvelope", SARA, mine, 1000, { shares = 2, ref = "e" })
            eq({ ok, bank(SARA) }, ok and { true, 99000 } or { false, 100000 }, where)
            W.failAt = nil
            local again, id = out("makeEnvelope", SARA, mine, 1000, { shares = 2, ref = "e" })
            eq({ again, bank(SARA) }, { true, 99000 }, where)
            W.run(200000)
            eq({ W.envelopes[id].state, bank(SARA) }, { E.OPEN, 99000 }, where)
            eq((out("openEnvelope", OMAR, id)), true, where)
            W.errors = {}
            clean(ALL)
        end
    end
end)

test("envelope: somebody who is saved slowly holds up nobody else", function()
    start()
    local _, id = make({ shares = 3 })
    W.run(3000)
    local save = Config.FrameworkSave
    Config.FrameworkSave = function(playerId)
        if playerId == SARA then
            Wait(10000)
        end
        return save(playerId)
    end
    CreateThread(function()
        W.out.makeEnvelope(SARA, BankAccounts.main("sara").number, 500, { shares = 2 })
    end)
    W.run(100)
    local began = GetGameTimer()
    eq((out("openEnvelope", OMAR, id)), true)
    eq(GetGameTimer() - began < 2000, true)
    W.run(60000)
    clean(ALL)
end)

test("envelope: what comes back is told to whoever sent it", function()
    start()
    local _, number = out("create", SARA, "shared", {})
    out("transfer", mainOf("sara"), number, 1000)
    out("setMember", number, OMAR, { rights = { "see", "transfer" } })
    eq((out("makeEnvelope", OMAR, number, 1000, { shares = 2 })), true)
    W.run(1000)
    W.heard, W.said = {}, {}
    W.run(24 * 3600 * 1000 + 120000)
    eq({ said(OMAR, "envelope_back").args, said(SARA, "envelope_back") }, { { 1000 } })
    eq({ out("getBalance", number), heard()[1].own }, { 1000, false })
end)

test("envelope: no kind of the config can have its name", function()
    start(function(config)
        config.Accounts.envelope = { prefix = "77", label = "Mine", create = { most = 3 } }
    end)
    make()
    eq(BankAccounts.book.kind("envelope"), nil)
    eq(#out("getAccounts", "envelope"), 0)
end)

test("envelope: whoever looks after a shared account hears about a large one", function()
    start()
    local _, number = out("create", SARA, "shared", { name = "Boat" })
    out("add", number, 5000)
    out("setMember", number, OMAR, { rights = { "see", "transfer" } })
    W.call(function()
        Config.DatabaseSettings(BankAccounts.find(number).id, "Boat", 1, 1000)
    end)
    eq((out("makeEnvelope", OMAR, number, 900, { shares = 2 })), true)
    W.run(1000)
    eq(said(SARA, "taken"), nil)
    eq((out("makeEnvelope", OMAR, number, 1500, { shares = 2 })), true)
    W.run(1000)
    eq(said(SARA, "taken").args, { "omar B.", 1500, "Boat" })
end)

test("envelope: what stops one from being made", function()
    start(function(config)
        config.Features.envelope = { most = 500, shares = 5, day = 2 }
    end)
    eq({ make({ shares = 3 }, 501) }, { false, "most", 500 })
    eq({ make({ shares = 6 }, 100) }, { false, "envelope_shares", 5 })
    eq({ make({ shares = 3 }, 2) }, { false, "envelope_shares", 5 })
    eq({ make({}, 100) }, { false, "envelope_shares", 5 })
    eq({ make({ shares = 2 }, 100, mainOf("omar")) }, { false, "not_yours" })
    eq((make({ shares = 2 }, 100)), true)
    eq((make({ shares = 2 }, 100)), true)
    eq({ make({ shares = 2 }, 100) }, { false, "envelope_day", 2 })
    eq({ out("openEnvelope", OMAR, 12345) }, { false, "envelope_gone" })
    W.players[OMAR].bank = 5
    eq({ out("makeEnvelope", OMAR, mainOf("omar"), 50, { shares = 2 }) }, { false, "no_money" })
    W.players[OMAR].bank = 100000
    local count = 0
    for _ in pairs(W.envelopes) do
        count = count + 1
    end
    eq(count, 2, "one nobody paid for is gone")
    clean(ALL)
    start(function(config)
        config.Features.envelope = { dates = { from = "04-01", to = "04-20" } }
    end)
    eq({ make() }, { false, "envelope_season" })
end)

test("envelope: turned off, the ones that are out still work", function()
    start()
    local _, id = make({ shares = 2 })
    W.run(3000)
    W.saveAll()
    boot(function(config)
        config.Features.envelope = false
    end)
    eq({ make() }, { false, "not_here" })
    eq({ out("openEnvelope", OMAR, id) }, { true, 500, false })
    W.run(24 * 3600 * 1000 + 120000)
    eq(bank(SARA), 99500)
    clean(ALL)
end)

local function trouble(kind)
    start()
    local first = W.steps
    local _, id = make({ shares = 2, ref = "e" })
    out("openEnvelope", OMAR, id)
    W.run(3000)
    for at = 1, W.steps - first do
        start()
        local mine = mainOf("sara")
        if kind == "crash" then
            W.crashAt = W.steps + at
        else
            W.failAt, W.failHow = W.steps + at, kind
        end
        local ok, made = out("makeEnvelope", SARA, mine, 1000, { shares = 2, ref = "e" })
        if ok and not W.down then
            out("openEnvelope", OMAR, made)
        end
        W.run(3000)
        if kind == "crash" then
            if not W.down then
                W.saveAll()
            end
            boot()
        end
        W.run(24 * 3600 * 1000 + 1000000)
        W.run(5000)
        for envelope, row in pairs(W.envelopes) do
            eq(row.state, E.DONE, ("%s at %d, envelope %d"):format(kind, at, envelope))
        end
        eq(W.total(), ALL, kind .. " at " .. at)
        eq(W.unfinished(), 0, kind .. " at " .. at)
        eq(bank(SARA) + bank(OMAR), 200000, kind .. " at " .. at)
        eq(W.wrong(), {})
    end
end

test("envelope: a crash at any point loses nothing", function()
    trouble("crash")
end)

test("envelope: a database that fails before or after a write loses nothing", function()
    trouble("before")
    trouble("after")
end)

test("held money: nobody gets at the account of the bank", function()
    start()
    make()
    local held
    for _, row in ipairs(W.accounts) do
        held = row.kind == E.KIND and row or held
    end
    eq(held.balance, 1000)
    eq(out("getAccount", held.number), nil)
    eq({ out("pay", SARA, held.number, "main:sara", 10) }, { false, "not_yours" })
    eq({ out("lookup", SARA, held.number) }, { false, "bad_number" })
    eq({ out("remove", held.number, 10) }, { false, "bad_number" })
    for _, change in ipairs(heard()) do
        eq(change.account ~= held.number, true)
    end
end)
