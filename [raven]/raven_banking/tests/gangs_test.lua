load_module("raven_banking/tests/world.lua")

--@ Accounts of gangs: who gets at them, bills that are paid from them, and what happens to the money when the gang is gone

local M, R, DOES, READS
local request = 0
local SARA <const>, OMAR <const>, MAY <const>, POLL <const>, KIM <const> = 1, 2, 3, 4, 5
local NAMES <const> = { "sara", "omar", "may", "poll", "kim" }
local ALL <const> = 5 * 110000
local DAY <const> = 86400

--@ The gang script. It has tables of its own, so it stays what it is when the bank starts again

local gangs, script = {}, { ready = true, bills = true }

local function info(gang)
    return { id = gang.id, type = gang.type, name = gang.name, leader = gang.leader }
end

local function gangOf(identifier, kind)
    for id = 1, 20 do
        local gang = gangs[id]
        if gang and not gang.gone and gang.members[identifier] and (not kind or gang.type == kind) then
            return gang
        end
    end
end

function script:isReady()
    return self.ready
end
function script:getTypes()
    return { { name = "gang" }, { name = "family" } }
end
function script:getInfo(id)
    local gang = gangs[id]
    return gang and not gang.gone and info(gang) or nil
end
function script:getGang(identifier, kind)
    local gang = gangOf(identifier, kind)
    local out = gang and info(gang)
    if out then
        out.rank = gang.members[identifier].rank
    end
    return out
end
function script:hasRightIn(identifier, id, right)
    local gang = gangs[id]
    local member = gang and not gang.gone and gang.members[identifier]
    return member ~= nil and member ~= false and (member.rank == 1 or member[right] == true)
end
function script:getOnline(id)
    local out = {}
    for playerId, live in pairs(W.players) do
        if gangs[id] and not gangs[id].gone and gangs[id].members[live.identifier] then
            out[#out + 1] = playerId
        end
    end
    table.sort(out)
    return out
end

local function tell(name, id, ...)
    W.fire("raven_gangsystem:" .. name, info(gangs[id]), ...)
    W.run(1500)
end

local function disband(id)
    gangs[id].gone = true
    for _, name in ipairs(NAMES) do
        if gangs[id].members[name] then
            W.fire("raven_gangsystem:left", info(gangs[id]), name, nil, "disbanded")
        end
    end
    tell("disbanded", id)
end

local function remove(id)
    local gang = info(gangs[id])
    gangs[id] = nil
    W.fire("raven_gangsystem:removed", gang)
    W.run(3000)
end

local function out(name, ...)
    return W.call(W.out[name], ...)
end

local function boot(change)
    W.boot(function(config)
        config.Features.gang = true
        exports.raven_gangsystem = script
        W.running.raven_gangsystem = true
        if change then
            change(config)
        end
    end)
    M, R, DOES, READS = BankMove, BankRights, BankWire.DOES, BankWire.READS
end

local function enter()
    for id, name in ipairs(NAMES) do
        W.enter(id, name)
    end
    W.run(1000)
    W.said, W.flags, W.logs = {}, {}, {}
end

--@ sara leads the Hawks, omar takes money out, may only looks and pays in, poll only pays bills. kim is in no gang
local function start(change)
    W.fresh()
    script.ready = true
    gangs = { [7] = { id = 7, type = "gang", name = "Hawks", leader = "sara", members = {
        sara = { rank = 1 },
        omar = { rank = 2, bank_see = true, bank_in = true, bank_out = true, bank_bill = true },
        may = { rank = 3, bank_see = true, bank_in = true },
        poll = { rank = 3, bank_bill = true },
    } } }
    for _, name in ipairs(NAMES) do
        W.character(name, 10000, 100000)
    end
    boot(change)
    enter()
end

local function again(change)
    boot(change)
    enter()
end

local function gangAccount()
    return out("getAccount", "gang:7")
end

--@ The rows of the gang in the table, closed ones too
---@return table|nil last, integer count
local function theirs()
    local last, count = nil, 0
    for _, row in ipairs(W.accounts) do
        if row.owner == "gang:7" then
            last, count = row, count + 1
        end
    end
    return last, count
end

local function filled(amount)
    assert(out("add", "gang:7", amount or 50000))
    return gangAccount().number
end

local function balance(number)
    return out("getBalance", number)
end

local function bank(playerId)
    return W.players[playerId].bank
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

local function move(playerId, action, ...)
    return send("raven_banking:move", playerId, assert(DOES[action], action), ...)
end

local function read(playerId, what, ...)
    return send("raven_banking:read", playerId, assert(READS[what], what), ...)
end

local function open(playerId)
    W.events["raven_banking:use"](playerId, 2, 1)
    W.run(300)
end

--@ The account of the gang in the window of a player, nil when it is not there
local function shown(playerId)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.to == playerId and (row.name == "raven_banking:show" or row.name == "raven_banking:accounts") then
            for _, account in ipairs(BankWire.accounts.unpackAll(row.args[row.name == "raven_banking:show" and 4 or 1])) do
                if BankAccounts.book.kinds[account.kind].gangs then
                    return account
                end
            end
            return nil
        end
    end
end

local function phone(playerId)
    for _, account in ipairs(out("getAccounts", playerId, { channel = "phone" })) do
        if account.kind == "gang" then
            return account
        end
    end
end

local function mask(...)
    return R.of({ ... })
end

local function clean(total)
    W.run(5000)
    eq(W.total() + W.fees(), total)
    eq(W.wrong(), {})
    eq(W.errors, {})
end

--@ Who gets at it

test("gang: off as it comes, and nothing asks for gangs then", function()
    W.fresh()
    gangs = {}
    W.character("sara", 0, 100)
    local asked = 0
    W.boot(function()
        W.running.raven_gangsystem = true
        exports.raven_gangsystem = setmetatable({}, { __index = function()
            asked = asked + 1
        end })
    end)
    W.enter(1, "sara")
    W.run(1000)
    open(1)
    eq({ asked, out("getAccount", "gang:7"), #out("getAccounts", 1, { channel = "phone" }) }, { 0, nil, 1 })
end)

test("gang: the first member who looks makes the account, and everybody sees what their rank may", function()
    start()
    eq(theirs(), nil)
    open(MAY)
    local account = shown(MAY)
    eq({ account.role, account.rights, account.balance, account.person }, { "gang", mask("see", "history", "deposit"), 0, "Hawks" })
    open(SARA)
    open(OMAR)
    open(KIM)
    eq(shown(SARA).rights, mask("see", "history", "deposit", "withdraw", "transfer", "settings"))
    eq(shown(OMAR).rights, mask("see", "history", "deposit", "withdraw", "transfer"))
    eq(shown(KIM), nil)
    eq(select(2, theirs()), 1, "one account, however many look")
    clean(ALL)
end)

test("gang: two who look at the same moment get the same account", function()
    start()
    for id = SARA, POLL do
        W.events["raven_banking:use"](id, 2, 1)
    end
    W.run(2000)
    eq(select(2, theirs()), 1)
    eq(shown(SARA).number, shown(OMAR).number)
end)

test("gang: money goes in and out by rank, and the server asks the gang each time", function()
    start()
    local number = filled()
    for id = SARA, KIM do
        open(id)
    end
    assert(move(MAY, "deposit", number, 500))
    eq({ move(MAY, "withdraw", number, 100) }, { false, "no_right", "error" })
    assert(move(OMAR, "withdraw", number, 1000))
    eq({ move(KIM, "deposit", number, 100) }, { false, "not_yours", "error" })
    eq({ move(POLL, "withdraw", number, 100) }, { false, "no_right", "error" })
    --@ The rank is taken away and nobody tells the bank
    gangs[7].members.omar.bank_out = nil
    eq({ move(OMAR, "withdraw", number, 1000) }, { false, "no_right", "error" })
    gangs[7].members.omar = nil
    eq({ move(OMAR, "deposit", number, 1000) }, { false, "not_yours", "error" })
    eq(balance(number), 49500)
    clean(ALL + 50000)
end)

test("gang: another rank and leaving show in an open window at once", function()
    start()
    local number = filled()
    open(OMAR)
    open(KIM)
    gangs[7].members.omar.bank_out = nil
    tell("changed", 7, { ranks = true })
    eq(shown(OMAR).rights, mask("see", "history", "deposit"))
    gangs[7].members.kim = { rank = 3, bank_see = true }
    tell("joined", 7, "kim", KIM)
    eq(shown(KIM).number, number)
    gangs[7].members.kim = nil
    tell("left", 7, "kim", KIM, "kicked")
    eq(shown(KIM), nil)
    clean(ALL + 50000)
end)

test("gang: whoever may only pay bills has no window for it, a phone hears about it", function()
    start()
    filled()
    open(POLL)
    eq(shown(POLL), nil)
    local account = phone(POLL)
    eq({ account.role, account.rights, account.bill, account.balance, account.label, account.person }, { "gang", {}, true, nil, "Hawks", "Hawks" })
    eq({ phone(MAY).bill, phone(SARA).bill, phone(KIM) }, { nil, true })
end)

test("gang: limits by rank, the closest one above counts", function()
    start(function(config)
        config.Accounts.gang.gangs.limits = { [1] = {}, [2] = { once = 1000, day = 1500 } }
    end)
    local number = filled()
    gangs[7].members.may.bank_out = true
    open(SARA)
    open(OMAR)
    open(MAY)
    eq({ shown(OMAR).once, shown(MAY).once, shown(SARA).once }, { 1000, 1000 })
    eq({ move(OMAR, "withdraw", number, 1001) }, { false, "most", "error", 1000 })
    assert(move(OMAR, "withdraw", number, 1000))
    eq({ move(OMAR, "withdraw", number, 501) }, { false, "day", "error", 500 })
    assert(move(MAY, "withdraw", number, 1000), "everybody has a day of their own")
    assert(move(SARA, "withdraw", number, 9000))
    clean(ALL + 50000)
end)

test("gang: only the types in the config, and somebody in two gangs has both", function()
    start(function(config)
        config.Accounts.gang.gangs.types = { "gang", "family" }
    end)
    gangs[9] = { id = 9, type = "family", name = "Berg", leader = "omar", members = { omar = { rank = 1 } } }
    gangs[11] = { id = 11, type = "club", name = "Riders", leader = "kim", members = { kim = { rank = 1 } } }
    local list = out("getAccounts", OMAR, { channel = "phone" })
    eq({ #list, list[2].label, list[3].label }, { 3, "Hawks", "Berg" })
    eq({ phone(KIM), out("getAccount", "gang:11") }, {})
    eq({ out("getAccount", "gang:99") }, {})
end)

test("gang: the name follows, and whoever may set it up changes the account", function()
    start()
    local number = filled()
    open(SARA)
    open(OMAR)
    assert(move(SARA, "settings", number, 2, "Main pot", 1000))
    eq({ move(OMAR, "settings", number, 2, "Mine", 0) }, { false, "no_right", "error" })
    gangs[7].name = "Night Hawks"
    tell("changed", 7, { name = { "Hawks", "Night Hawks" } })
    eq({ shown(OMAR).person, shown(OMAR).name }, { "Night Hawks", "Main pot" })
    W.said = {}
    assert(move(OMAR, "withdraw", number, 2000))
    eq({ #W.said, W.said[1].to, W.said[1].key }, { 1, SARA, "taken" }, "the leader hears about large amounts")
    eq(phone(SARA).label, "Night Hawks")
    clean(ALL + 50000)
end)

test("gang: nobody closes it, makes one or gets into it from the bank", function()
    start()
    local number = filled(100)
    open(SARA)
    eq({ move(SARA, "close", number) }, { false, "no_right", "error" })
    eq({ move(SARA, "open", BankAccounts.book.kind("gang").index, 1, "Second") }, { false, "refused", "error" })
    eq({ out("create", SARA, "gang", {}) }, { false, "no_access" })
    eq({ out("setMember", number, KIM, { rights = { "see" } }) }, { false, "no_access" })
    eq({ (read(SARA, "members", number)) }, { false })
    clean(ALL + 100)
end)

test("gang: without the gang script nobody gets at it, and nothing is lost", function()
    start()
    local number = filled()
    open(SARA)
    W.running.raven_gangsystem = nil
    eq({ move(SARA, "withdraw", number, 100) }, { false, "not_yours", "error" })
    eq({ phone(SARA), (out("can", SARA, number, "bill")) }, { nil, false })
    W.running.raven_gangsystem = true
    script.ready = false
    eq({ move(SARA, "withdraw", number, 100) }, { false, "not_yours", "error" }, "it still reads its gangs")
    script.ready = true
    assert(move(SARA, "withdraw", number, 100))
    script.getInfo, script.saved = function()
        error("broken")
    end, script.getInfo
    again()
    W.run(60000)
    eq(balance(number), 49900)
    script.getInfo, script.saved = script.saved, nil
    clean(ALL + 50000)
end)

--@ Bills

test("bill: the money is gone once, whoever asks again", function()
    start()
    local number = filled()
    local ok, id = out("payBill", OMAR, number, 3000, { ref = "bill:1", note = "Repair", channel = "phone" })
    eq({ ok, math.type(id) }, { true, "integer" })
    eq({ out("payBill", OMAR, number, 3000, { ref = "bill:1" }) }, { true, id })
    eq({ out("payBill", OMAR, "gang:7", 3000, { ref = "bill:1" }) }, { true, id })
    eq({ out("payBill", OMAR, number, 3001, { ref = "bill:1" }) }, { false, "ref_used" })
    eq({ out("payBill", SARA, number, 3000, { ref = "bill:1" }) }, { false, "ref_used" })
    eq({ out("payBill", OMAR, "main:omar", 3000, { ref = "bill:1" }) }, { false, "ref_used" })
    eq(balance(number), 47000)
    local row = out("getHistory", number)[1]
    eq({ row.kind, row.amount, row.note, row.who, row.channel }, { "bill", -3000, "Repair", "omar B.", "phone" })
    clean(ALL + 47000)
end)

test("bill: whoever may only pay bills can do that and nothing else", function()
    start()
    local number = filled()
    assert(out("payBill", POLL, number, 1000, { ref = "a" }))
    eq({ out("pay", POLL, number, "main:kim", 1000, { ref = "b" }) }, { false, "no_right" })
    eq({ out("payBill", MAY, number, 1000, { ref = "c" }) }, { false, "no_right" })
    eq({ out("payBill", KIM, number, 1000, { ref = "d" }) }, { false, "not_yours" })
    eq({ (out("can", POLL, number, "bill")), (out("can", POLL, number, "transfer")), (out("can", MAY, number, "bill")) }, { true, false, false })
    eq({ out("payBill", POLL, number, 60000, { ref = "e" }) }, { false, "ask_owner" }, "they do not see the balance")
    eq({ out("payBill", OMAR, number, 60000, { ref = "f" }) }, { false, "no_money" })
    eq(balance(number), 49000)
    clean(ALL + 49000)
end)

test("bill: out of the main account and the ones of others too, and never without a reference", function()
    start()
    assert(out("payBill", KIM, "main:kim", 400, { ref = "a" }))
    eq(bank(KIM), 99600)
    eq({ out("payBill", KIM, "main:sara", 400, { ref = "b" }) }, { false, "not_yours" })
    eq({ out("payBill", KIM, "main:kim", 400) }, { false, "ref_used" })
    for _, wrong in ipairs({ 0, -5, 1.5, "400", 0 / 0, math.huge }) do
        eq({ out("payBill", KIM, "main:kim", wrong, { ref = "c" }) }, { false, "bad_amount" })
    end
    eq({ out("payBill", 99, "main:kim", 400, { ref = "d" }) }, { false, "not_ready" })
    eq({ out("payBill", KIM, "nothing", 400, { ref = "e" }) }, { false, "bad_number" })
    W.players[KIM].dead = true
    eq({ out("payBill", KIM, "main:kim", 400, { ref = "f" }) }, { false, "dead" })
    clean(ALL - 400)
end)

test("bill: a frozen account, limits of the rank, and a rule of the server stop it", function()
    start(function(config)
        config.Accounts.gang.gangs.limits = { [2] = { once = 1000, day = 1500 } }
        W.hooks = function(hooks)
            local will = hooks.WillMove
            hooks.WillMove = function(playerId, action, account, amount, target)
                if action == "bill" and amount == 666 then
                    return false, "no_access"
                end
                return will(playerId, action, account, amount, target)
            end
        end
    end)
    W.hooks = nil
    local number = filled()
    eq({ out("payBill", OMAR, number, 1001, { ref = "a" }) }, { false, "most", 1000 })
    assert(out("payBill", OMAR, number, 1000, { ref = "b" }))
    eq({ out("payBill", OMAR, number, 501, { ref = "c" }) }, { false, "day", 500 })
    open(OMAR)
    eq({ move(OMAR, "withdraw", number, 501) }, { false, "day", "error", 500 }, "bills count for the day")
    assert(out("freeze", number, "Tax"))
    eq({ out("payBill", OMAR, number, 100, { ref = "d" }) }, { false, "frozen" })
    eq((out("can", OMAR, number, "bill")), false)
    assert(out("freeze", number, false))
    eq({ out("payBill", OMAR, number, 666, { ref = "g" }) }, { false, "no_access" })
    clean(ALL + 49000)
end)

test("bill: rights that are gone when it is their turn count", function()
    start()
    local number = filled()
    local held, answer = true, nil
    CreateThread(function()
        BankLocks.run({ "account:" .. gangAccount().id }, function()
            while held do
                Wait(50)
            end
        end)
    end)
    W.run(500)
    CreateThread(function()
        answer = table.pack(W.out.payBill(OMAR, number, 1000, { ref = "a" }))
    end)
    W.run(500)
    eq(answer, nil)
    gangs[7].members.omar.bank_bill = nil
    held = false
    W.run(2000)
    eq({ answer[1], answer[2] }, { false, "no_right" })
    eq(balance(number), 50000)
    clean(ALL + 50000)
end)

test("bill: the power goes at any moment, it is paid once", function()
    for _, account in ipairs({ "gang:7", "main:omar" }) do
        for at = 1, 60 do
            start()
            filled()
            W.saveAll()
            W.crashAt = W.steps + at
            out("payBill", OMAR, account, 3000, { ref = "bill" })
            W.run(3000)
            local down = W.down
            if not down then
                W.saveAll()
            end
            again()
            W.run(1000000)
            local ok = out("payBill", OMAR, account, 3000, { ref = "bill" })
            eq(ok, true, ("%s, step %d"):format(account, at))
            clean(ALL + 47000)
            if not down then
                break
            end
            assert(at < 60, "it never came through")
        end
    end
end)

test("bill: two people pay the same one at the same moment, one of them did", function()
    start()
    local number, answers = filled(), {}
    for i, playerId in ipairs({ SARA, OMAR }) do
        CreateThread(function()
            answers[i] = table.pack(W.out.payBill(playerId, number, 1000, { ref = "x" }))
        end)
    end
    W.run(5000)
    local first = answers[1][1] and 1 or 2
    eq({ answers[first][1], answers[3 - first][1], answers[3 - first][2] }, { true, false, "ref_used" })
    eq(balance(number), 49000)
    clean(ALL + 49000)
end)

test("bill: what needs a second person can not go out as a bill, in small parts neither", function()
    start(function(config)
        config.Features.approve = { from = 1000 }
        config.Accounts.agency.jobs.police.limits = nil
    end)
    W.hire(OMAR, "police", 4, true)
    W.run(2000)
    assert(out("add", "job:police", 50000))
    local number = out("getAccount", "job:police").number
    local before = balance(number)
    eq({ out("payBill", OMAR, number, 1000, { ref = "a" }) }, { false, "approval_transfer" })
    assert(out("payBill", OMAR, number, 600, { ref = "b" }))
    eq({ out("payBill", OMAR, number, 600, { ref = "c" }) }, { false, "approval_transfer" })
    eq({ out("payBill", OMAR, number, 600, { ref = "b" }) }, { true, (select(2, out("payBill", OMAR, number, 600, { ref = "b" }))) })
    eq(before - balance(number), 600)
    assert(out("payBill", OMAR, "main:omar", 5000, { ref = "d" }), "the own account asks nobody")
end)

--@ Transfers that repeat

local function repeating(config)
    config.Features.schedule = true
end

local function daily()
    local ok, id = out("addSchedule", OMAR, filled(), out("getAccount", "main:kim").number, 100, { every = "daily", channel = "phone" })
    assert(ok, tostring(id))
    return id
end

test("schedule: waits while the gangs are not known, and goes out once they are", function()
    start(repeating)
    local id = daily()
    eq(bank(KIM), 100100)
    W.saveAll()
    W.epoch = W.epoch + DAY
    script.ready = false
    again(repeating)
    W.run(600000)
    eq({ W.schedules[id].state, W.schedules[id].misses, bank(KIM) }, { BankOffice.ON, 0, 100100 })
    script.ready = true
    W.run(120000)
    eq({ W.schedules[id].state, bank(KIM) }, { BankOffice.ON, 100200 })

    for _, name in ipairs({ "getGang", "getInfo", "hasRightIn" }) do
        local saved, had = script[name], bank(KIM)
        script[name] = function()
            error("broken")
        end
        W.run(DAY * 1000 + 120000)
        eq(W.schedules[id].state, BankOffice.ON, name)
        script[name] = saved
        W.run(120000)
        eq(bank(KIM), had + 100, name)
    end
end)

test("schedule: rests while the gang is disbanded, and is there again when it is", function()
    start(repeating)
    local id = daily()
    disband(7)
    W.run(3 * DAY * 1000 + 120000)
    eq({ W.schedules[id].state, W.schedules[id].misses, bank(KIM) }, { BankOffice.ON, 0, 100100 })
    gangs[7].gone = nil
    tell("restored", 7)
    W.run(DAY * 1000 + 120000)
    eq({ W.schedules[id].state, bank(KIM) }, { BankOffice.ON, 100200 })
    --@ Somebody who may not do it any more is something else
    gangs[7].members.omar.bank_out = nil
    W.run(DAY * 1000 + 120000)
    eq({ W.schedules[id].state, bank(KIM) }, { BankOffice.STOPPED, 100200 })
end)

test("schedule: ends with the account when the gang is gone for good", function()
    start(repeating)
    local id = daily()
    disband(7)
    remove(7)
    W.run(2 * DAY * 1000)
    eq({ W.schedules[id].state, theirs().state, bank(KIM) }, { BankOffice.STOPPED, M.CLOSED, 100100 })
end)

test("schedule: stops when gangs are switched off for its channel, and is not looked at for ever", function()
    start(repeating)
    local id = daily()
    W.saveAll()
    again(function(config)
        repeating(config)
        config.Channels.phone.features = config.Channels.phone.features or {}
        config.Channels.phone.features.gang = false
    end)
    W.run(DAY * 1000 + 120000)
    eq({ W.schedules[id].state, bank(KIM) }, { BankOffice.STOPPED, 100100 })
end)

test("schedule: says once in the console that it waits for the gangs, and again when it happens again", function()
    start(repeating)
    daily()
    local lines, warning = {}, Console.warning
    Console.warning = function(part, text, ...)
        if part == "schedules" then
            lines[#lines + 1] = text:format(...)
        end
        return warning(part, text, ...)
    end
    for round = 1, 2 do
        script.ready = false
        W.run(2 * DAY * 1000)
        eq(#lines, round)
        script.ready = true
        W.run(DAY * 1000)
        eq(#lines, round)
    end
    Console.warning = warning
end)

test("schedule: savings for somebody else wait for the player while bills are asked for", function()
    local owes = true
    start(function(config)
        repeating(config)
        W.running.raven_billing = true
        exports.raven_billing = { isBlocked = function(_, _, act)
            return act == "savings" and owes, "Pay your bills first"
        end }
    end)
    local _, savings = out("create", OMAR, "personal", {})
    local _, other = out("create", OMAR, "personal", {})
    assert(out("add", savings, 5000))
    owes = false
    local ok, id = out("addSchedule", OMAR, savings, out("getAccount", "main:kim").number, 100, { every = "daily", channel = "phone" })
    assert(ok, tostring(id))
    assert(out("addSchedule", OMAR, savings, other, 100, { every = "daily", channel = "phone" }))
    eq({ balance(savings), bank(KIM) }, { 4800, 100100 })
    owes = true
    W.quit(OMAR)
    W.run(3 * DAY * 1000 + 120000)
    eq({ bank(KIM), W.schedules[id].state, W.schedules[id].misses }, { 100100, BankOffice.ON, 0 })
    eq(balance(other), 400, "what stays with the player goes on")
    W.enter(OMAR, "omar")
    W.run(120000)
    eq({ bank(KIM), W.schedules[id].misses }, { 100100, 1 })
    owes = false
    W.run(DAY * 1000 + 120000)
    eq(bank(KIM), 100200)
end)

local function billed(config)
    repeating(config)
    W.running.raven_billing = true
    exports.raven_billing = { isBlocked = function()
        return false
    end }
end

test("schedule: a date that is paid does not wait for the player to be written down as paid", function()
    for _, kind in ipairs({ "main", "personal" }) do
        start(billed)
        local number = kind == "main" and out("getAccount", "main:omar").number or select(2, out("create", OMAR, kind, {}))
        assert(out("add", number, 5000))
        local ok, id = out("addSchedule", OMAR, number, out("getAccount", "main:kim").number, 100, { every = "daily", channel = "phone" })
        assert(ok, tostring(id))
        local turn = Config.DatabaseTurnSchedule
        Config.DatabaseTurnSchedule = function()
            error("the database is away")
        end
        W.run(DAY * 1000 + 60000)
        eq(bank(KIM), 100200, kind)
        W.quit(OMAR)
        Config.DatabaseTurnSchedule = turn
        W.run(180000)
        assert(W.schedules[id].due > os.time(), kind .. " still has the paid date")
        eq(bank(KIM), 100200, kind)
        W.errors = {}
    end
end)

test("schedule: what is due at a start waits a moment for the other resources", function()
    start(billed)
    local _, savings = out("create", OMAR, "personal", {})
    assert(out("add", savings, 5000))
    assert(out("addSchedule", OMAR, savings, out("getAccount", "main:kim").number, 100, { every = "daily", channel = "phone" }))
    W.quit(OMAR)
    W.saveAll()
    W.epoch = W.epoch + DAY
    boot(function(config)
        repeating(config)
        W.running.raven_billing = nil
    end)
    W.run(10000)
    W.running.raven_billing = true
    W.run(180000)
    eq(balance(savings), 4900)
end)

test("hook: open bills hold back what leaves the main account, not bills and not other accounts", function()
    start(function()
        W.running.raven_billing = true
        exports.raven_billing = { isBlocked = function(_, playerId, act, amount)
            if act == "bank" and playerId == OMAR and amount > 100 then
                return true, "Pay your bills first"
            end
            return false
        end }
    end)
    local number = filled()
    local _, savings = out("create", OMAR, "personal", {})
    eq({ out("pay", OMAR, "main:omar", "main:kim", 500, {}) }, { false, "Pay your bills first" })
    assert(out("pay", OMAR, "main:omar", "main:kim", 100, {}))
    assert(out("pay", SARA, "main:sara", "main:kim", 500, {}))
    assert(out("pay", OMAR, "main:omar", savings, 500, {}), "an own account is not somebody else")
    assert(out("payBill", OMAR, "main:omar", 500, { ref = "a" }))
    assert(out("pay", OMAR, number, "main:kim", 500, {}), "the money of the gang is not theirs")
    exports.raven_billing.isBlocked = function()
        error("broken")
    end
    assert(out("pay", OMAR, "main:omar", "main:kim", 500, {}))
end)

test("hook: open bills hold back savings that go to somebody else, not what stays with the player", function()
    local owes = true
    start(function()
        W.running.raven_billing = true
        exports.raven_billing = { isBlocked = function(_, playerId, act)
            if act == "savings" and playerId == OMAR and owes then
                return true, "Pay your bills first"
            end
            return false
        end }
    end)
    local _, savings = out("create", OMAR, "personal", {})
    local _, other = out("create", OMAR, "personal", {})
    local _, saras = out("create", SARA, "personal", {})
    assert(out("add", savings, 5000))
    assert(out("add", saras, 5000))
    eq({ out("pay", OMAR, savings, "main:kim", 100, {}) }, { false, "Pay your bills first" })
    eq({ out("makeEnvelope", OMAR, savings, 100, { shares = 1 }) }, { false, "Pay your bills first" })
    assert(out("pay", OMAR, savings, other, 100, {}))
    assert(out("pay", OMAR, savings, "main:omar", 100, {}))
    assert(out("payBill", OMAR, savings, 100, { ref = "a" }))
    assert(out("pay", OMAR, filled(), "main:kim", 100, {}), "the money of the gang is not theirs")
    assert(out("pay", SARA, saras, "main:kim", 100, {}))
    owes = false
    assert(out("pay", OMAR, savings, "main:kim", 100, {}))
    eq(balance(savings), 4600)
end)

--@ When a gang is gone

test("gone: nothing is tried again and again when the money stays anyway", function()
    start(function(config)
        config.Accounts.gang.gangs.rest = false
    end)
    filled()
    disband(7)
    remove(7)
    local lines, warning, saved = 0, Console.warning, script.getInfo
    Console.warning = function(part)
        lines = lines + (part == "gangs" and 1 or 0)
    end
    script.getInfo = function()
        error("broken")
    end
    W.run(2 * DAY * 1000)
    Console.warning, script.getInfo = warning, saved
    assert(lines <= 3, lines .. " lines")
end)

test("gone: for good, but nobody could be asked in that moment: it is tried again after ten minutes", function()
    start()
    local number = filled()
    disband(7)
    local saved = script.getInfo
    script.getInfo = function()
        error("broken")
    end
    remove(7)
    W.run(11 * 60000)
    script.getInfo = saved
    eq(balance(number), 50000)
    W.run(11 * 60000)
    eq(theirs().state, M.CLOSED)
    clean(ALL + 50000)
end)

test("gone: the money waits while the gang can come back, and is there when it does", function()
    start()
    local number = filled()
    open(SARA)
    disband(7)
    eq({ shown(SARA), balance(number), phone(OMAR) }, { nil, 50000 })
    eq({ move(SARA, "withdraw", number, 100) }, { false, "not_yours", "error" })
    W.run(3 * DAY * 1000)
    eq({ balance(number), theirs().asked > 0 }, { 50000, true })
    gangs[7].gone = nil
    tell("restored", 7)
    eq({ shown(SARA).balance, theirs().asked }, { 50000, 0 })
    clean(ALL + 50000)
end)

test("gone: for good, the rest goes to whoever led it last", function()
    start()
    local number = filled()
    gangs[7].leader = "omar"
    tell("rankChanged", 7, "omar", OMAR, 1, false)
    disband(7)
    remove(7)
    eq({ bank(OMAR), bank(SARA), balance(number), theirs().state }, { 150000, 100000, nil, M.CLOSED })
    local row = out("getHistory", "main:omar")[1]
    eq({ row.kind, row.amount, row.person }, { "close", 50000, "Hawks" })
    clean(ALL + 50000)
end)

test("gone: the last leader is not here and gets it when they come back", function()
    start()
    filled()
    W.quit(SARA)
    disband(7)
    remove(7)
    eq(theirs().state, M.CLOSED)
    W.enter(SARA, "sara")
    W.run(5000)
    eq(bank(SARA), 150000)
    clean(ALL + 50000)
end)

test("gone: another account gets the rest, or nobody does", function()
    start(function(config)
        config.Accounts.gang.gangs.rest = "job:police"
    end)
    filled()
    local before = balance("job:police")
    disband(7)
    remove(7)
    eq({ balance("job:police") - before, bank(SARA) }, { 50000, 100000 })
    clean(ALL + 50000)

    start(function(config)
        config.Accounts.gang.gangs.rest = false
    end)
    local number = filled()
    disband(7)
    remove(7)
    W.run(40 * DAY * 1000)
    eq({ balance(number), theirs().state }, { 50000, M.OPEN })
end)

test("gone: a gang that disappeared while the bank was stopped is only gone after the days in the config", function()
    start()
    local number = filled()
    gangs[7] = nil
    again()
    W.run(5000)
    eq({ balance(number), theirs().asked > 0 }, { 50000, true })
    W.run(28 * DAY * 1000)
    eq(balance(number), 50000)
    W.run(4 * DAY * 1000)
    eq({ balance(number), bank(SARA) }, { nil, 150000 })
    clean(ALL + 50000)
end)

test("gone: not while it is frozen, and an empty one only closes", function()
    start()
    local number = filled()
    assert(out("freeze", number, "Tax"))
    disband(7)
    remove(7)
    eq(balance(number), 50000)
    assert(out("freeze", number, false))
    W.run(2 * DAY * 1000)
    eq({ balance(number), bank(SARA) }, { nil, 150000 })
    clean(ALL + 50000)

    start()
    gangAccount()
    disband(7)
    remove(7)
    eq({ theirs().state, bank(SARA) }, { M.CLOSED, 100000 })
end)

test("gone: a database that is away is asked again", function()
    start()
    filled()
    disband(7)
    W.failRate = 1
    remove(7)
    W.failRate = nil
    W.errors = {}
    eq(bank(SARA), 100000)
    W.run(3 * 600000)
    eq({ bank(SARA), theirs().state }, { 150000, M.CLOSED })
    clean(ALL + 50000)
end)

test("gone: money that could not leave is tried again after ten minutes, not the next day", function()
    start()
    filled()
    disband(7)
    local send = Config.DatabaseSend
    Config.DatabaseSend = function()
        return false
    end
    remove(7)
    Config.DatabaseSend = send
    eq({ bank(SARA), theirs().state }, { 100000, M.OPEN })
    W.run(11 * 60000)
    eq({ bank(SARA), theirs().state }, { 150000, M.CLOSED })
    clean(ALL + 50000)
end)

test("gone: a gang nobody can be asked about is not gone, however long that takes", function()
    for _, broken in ipairs({ "getInfo", "stopped" }) do
        start()
        local number, saved = filled(), script.getInfo
        if broken == "stopped" then
            W.running.raven_gangsystem = nil
        else
            script.getInfo = function()
                error("broken")
            end
        end
        W.run(40 * DAY * 1000)
        eq({ theirs().state, theirs().balance, theirs().asked, bank(SARA) }, { M.OPEN, 50000, 0, 100000 }, broken)
        script.getInfo, W.running.raven_gangsystem = saved, true
        eq(balance(number), 50000)
        W.errors = {}
        --@ Once it answers again, one that is really gone is seen
        gangs[7] = nil
        W.run(32 * DAY * 1000)
        eq({ theirs().state, bank(SARA) }, { M.CLOSED, 150000 }, broken)
        clean(ALL + 50000)
    end
end)

test("gone: what is left to write down after the payout does not hold it up", function()
    start()
    filled()
    disband(7)
    local id, forget = theirs().id, Config.DatabaseForget
    Config.DatabaseForget = function()
        error("the database is away", 0)
    end
    remove(7)
    Config.DatabaseForget = forget
    eq({ bank(SARA), theirs().state, W.deeds[#W.deeds].account, W.deeds[#W.deeds].kind }, { 150000, M.CLOSED, id, M.DEED.gone })
    W.errors = {}
    clean(ALL + 50000)
end)

test("gone: the power goes at any moment, the rest arrives once", function()
    local function short(config)
        config.Accounts.gang.gangs.days = 1
    end
    for at = 1, 80 do
        start(short)
        filled()
        disband(7)
        W.saveAll()
        W.crashAt = W.steps + at
        remove(7)
        local down = W.down
        again(short)
        W.run(2 * DAY * 1000)
        eq({ bank(SARA), theirs().state }, { 150000, M.CLOSED }, "step " .. at)
        clean(ALL + 50000)
        if not down then
            return
        end
    end
    error("it never came through")
end)

test("gone: money that arrives later goes the same way, and a paid bill is still paid", function()
    start()
    local number = filled()
    local _, bill = out("payBill", OMAR, "gang:7", 1000, { ref = "bill" })
    local ok = out("makeEnvelope", OMAR, number, 900, { shares = 3, ref = "gift" })
    disband(7)
    remove(7)
    eq({ out("payBill", OMAR, "gang:7", 1000, { ref = "bill" }) }, { true, bill })
    eq({ out("payBill", OMAR, number, 1000, { ref = "bill" }) }, { true, bill })
    W.run(3 * DAY * 1000)
    eq({ ok, bank(SARA) }, { true, 149000 }, "what nobody took out of the envelope came back to the last leader")
    clean(ALL + 49000)
end)
