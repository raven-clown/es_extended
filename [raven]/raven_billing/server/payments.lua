BillPayments = {}

--@ Every change of money goes through here. It is written down before it moves, and whoever finds a payment that is not finished can
--@ tell what happened to it: the player carries its number in the row with their money, and the bank knows its reference.
--@ The rules are in shared/domain/marks.lua of raven_lib, the queries in config.database.lua

local Payments, M, Bill, Split, Dispute, People, Bank = BillPayments, RavenMarks, BillBill, BillSplit, BillDispute, BillPeople, BillBank

local PATIENCE <const> = math.max(60, tonumber(Config.Settle.giveUp) or 900)
local EVERY <const> = math.max(10, tonumber(Config.Settle.every) or 60)
--@ How often a payment is looked for that nobody knows was written
local LOOKS <const> = 3
--@ The money of a player can change while the payment is written, then it is counted again
local TRIES <const> = 3
local REASON <const> = "bill"

local last = 0
--@ Payments somebody works on right now
local running = {}
--@ Payments that could not be finished and are tried again: { [id] = times it was not found }
local later = {}
--@ When somebody left: { [uid] = os.time() }. Their row can still be saved for a while after that
local gone = {}
--@ Bills that may have a refund nobody could read yet
local owing = {}
--@ Payments that reached the bills, or will, and nobody was told so yet
local untold = {}
--@ Payments the bank was never asked about: only then is every no of it a sure one
local fresh = {}
--@ Payments that wait for the bank for long, and the console knows
local said = {}
--@ Money that comes back from an agency: { [id] = the bill before }, false while whoever asked for it still waits and tells it
local turning = {}

--@ Set by server/debtors.lua. Runs when a payment that was left behind is over, so the bills of the player have to be read again
Payments.changed = nil
--@ Set by server/collect.lua: told(payer, payment), a payment that was finished later
Payments.told = nil
--@ Set by server/cancel.lua: turned(bill, person, worked), the bill as it was before an agency gave money back later, or could not
Payments.turned = nil

local wallet = RavenWallet.new({
    player = function(identifier)
        return Config.FrameworkPlayerOf(identifier)
    end,
    save = function(playerId)
        Config.FrameworkSave(playerId)
    end,
    saved = function(identifier)
        return Config.DatabaseMarks(identifier)
    end,
})

local function stamp()
    last = M.stamp(last, os.time())
    return last
end

function Payments.start(from)
    last = math.max(last, from)
end

---@return boolean ok, table|nil payment
local function look(id)
    return pcall(Config.DatabasePayment, id)
end

--@ What the same reference did before. For anything else than the same bill of the same payer it can not be used again
---@param ref string|nil
---@param bill integer|nil nil is all of them
---@return boolean|nil ok nil when there was nothing, integer|string|nil what was paid or why
function Payments.before(ref, uid, bill)
    local payment = ref and Config.DatabasePaymentOf(ref)
    if not payment then
        return nil
    elseif payment.uid ~= uid or payment.bill ~= (bill or 0) then
        return false, "ref_used"
    elseif payment.state == M.DONE then
        return true, payment.money + payment.bank
    end
    return false, "pay_waits"
end

--@ Whether the payment is there and over. nil when nobody knows
local function isDone(id)
    local ok, now = look(id)
    if not ok then
        return nil
    end
    return now ~= nil and now.state == M.DONE
end

--@ Runs work on a payment nobody else touches meanwhile. An error leaves it to the worker
local function alone(id, work, ...)
    running[id] = true
    local result = table.pack(pcall(work, ...))
    running[id] = nil
    if not result[1] then
        later[id] = later[id] or 0
        Console.error("payments", "payment %d stopped, it is tried again: %s", id, tostring(result[2]))
        return nil, "database"
    end
    return table.unpack(result, 2, result.n)
end

local function undo(id)
    if not Config.DatabaseCancel(id) then
        later[id] = 0
    end
end

--@ The money left the player for sure, the bills get it
---@return boolean done
local function credit(id)
    Config.DatabaseTaken(id, os.time())
    return isDone(id) == true
end

--@ Puts what was paid on the bills in memory. What is not written yet counts as held, so nobody pays it again
local function apply(bills, parts, done)
    local byId = {}
    for _, bill in ipairs(bills) do
        byId[bill.id] = bill
    end
    for _, part in ipairs(parts) do
        local bill = byId[part.bill]
        if done then
            bill.paid = bill.paid + part.amount
        else
            bill.held = (bill.held or 0) + part.amount
        end
    end
end

--@ What was planned still fits: every place has enough, and what has to stay stays
local function fits(player, places, taken, keep)
    local all, out = 0, 0
    for _, name in ipairs(places) do
        all = all + math.max(0, player.money(name))
    end
    for _, entry in ipairs(taken) do
        if player.money(entry.name) < entry.amount then
            return false
        end
        out = out + entry.amount
    end
    return all - out >= keep
end

--@ Writes down what is going to be paid. When that is refused the bills are not what the memory says, or nobody knows, so they are
--@ read again
local function begin(owner, payment, parts)
    running[payment.id] = true
    if Config.DatabaseBegin(payment, parts) then
        return true
    end
    running[payment.id], later[payment.id] = nil, 0
    if Payments.changed then
        Payments.changed(owner)
    end
    return false
end

---@param places string[] Accounts of the framework, in this order
---@param options table { how, keep, exact = all of it or nothing, owner = who has the bills when it is not who pays, bill = the only one,
---@   ref = the same one can not be written twice }
---@return table|nil what { taken = { { name, amount } }, total, parts, done }, string|nil why
local function take(person, bills, sum, places, options)
    local keep = options.keep or 0
    for _ = 1, TRIES do
        local player = Config.FrameworkPlayerOf(person.identifier)
        if not player then
            return nil, "offline"
        end
        local list = {}
        for i, name in ipairs(places) do
            list[i] = { name = name, have = player.money(name) }
        end
        local taken, total = Split.take(list, math.min(sum, Split.total(bills)), keep)
        if total < 1 or options.exact and total < sum then
            return nil, "no_money"
        end
        local parts = Split.parts(bills, total)
        local id, own, changes = stamp(), {}, {}
        for i, entry in ipairs(taken) do
            own[entry.name], changes[i] = entry.amount, { entry.name, -entry.amount }
        end
        local payment = {
            id = id, kind = Bill.TAKE, state = M.BEGUN, uid = person.uid, how = options.how, money = own[Config.Money.cash] or 0, bank = own[Config.Money.main] or 0,
            bill = options.bill, ref = options.ref,
        }
        if not begin(options.owner or person, payment, parts) then
            return nil, "database"
        end
        local left = false
        local done = alone(id, function()
            player = Config.FrameworkPlayerOf(person.identifier)
            left = player ~= nil and fits(player, places, taken, keep) and wallet.touch(player, changes, id, REASON)
            if not left then
                undo(id)
                return false
            end
            if not wallet.saved(person.identifier, id) or not credit(id) then
                return false
            end
            wallet.unmark(person.identifier, id)
            return true
        end) == true
        if left then
            if not done then
                later[id], untold[id] = later[id] or 0, true
            end
            apply(bills, parts, done)
            return { taken = taken, total = total, parts = parts, done = done }
        elseif not player then
            return nil, "offline"
        end
    end
    return nil, "busy"
end

--@ The same from another account of the player. The bank keeps the money safe, with the number of the payment as the reference
local function takeOther(person, bills, sum, account, options)
    local total = math.min(sum, Split.total(bills), math.max(0, account.balance))
    if total < 1 or options.exact and total < sum then
        return nil, "no_money"
    end
    local parts, id = Split.parts(bills, total), stamp()
    local number = tostring(account.number)
    local payment = {
        id = id, kind = Bill.ACCOUNT, state = M.BEGUN, uid = person.uid, how = options.how, bank = total, account = number, bill = options.bill, ref = options.ref,
    }
    if not begin(options.owner or person, payment, parts) then
        return nil, "database"
    end
    local answer, done = alone(id, function()
        local answer = Bank.change(number, -total, "pay:" .. id, options.note, false)
        if answer == false then
            undo(id)
        end
        return answer, answer == true and credit(id)
    end)
    if answer == false then
        return nil, "no_money"
    end
    --@ Without an answer nobody knows whether the account paid, the worker asks again
    if not done then
        later[id], untold[id] = later[id] or 0, true
    end
    apply(bills, parts, done)
    return { taken = { { name = "accounts", amount = total } }, total = total, parts = parts, done = done == true, unsure = answer == nil }
end

--@ Takes money of a player for bills. Whoever calls has the bills for themselves, see People.alone
---@param bills table[] in the order they are paid, paid and held change in them
---@param sum integer
---@param from string[]|table accounts of the framework, or one account of the bank { number, balance }
function Payments.take(person, bills, sum, from, options)
    if from.number then
        return takeOther(person, bills, sum, from, options)
    end
    return take(person, bills, sum, from, options)
end

--@ Gives a player what they are owed and writes it down
---@return boolean over
local function give(payment, person)
    local mark = M.given(payment.id)
    local player = Config.FrameworkPlayerOf(person.identifier)
    if player and not M.has(player.marks(), mark) then
        if not wallet.touch(player, { { Config.Money.main, payment.bank } }, mark, REASON .. " refund") then
            Console.error("payments", "%d could not be given to %s, it is tried again (payment %d)", payment.bank, person.identifier, payment.id)
            return false
        end
        Config.FrameworkNotify(player.source, "refunded", "success", payment.bank, payment.bill)
    end
    if not wallet.saved(person.identifier, mark) then
        return false
    end
    Config.DatabaseGiven(payment.id)
    if not isDone(payment.id) then
        return false
    end
    wallet.unmark(person.identifier, mark)
    return true
end

local steps = {}

--@ Whether the bank was asked about this payment before, or could have been
local function again(id)
    local first = fresh[id]
    fresh[id] = nil
    return not first
end

--@ The bank gives no answer, the payment waits. Somebody has to look after an hour, so it is said once
local function waits(payment)
    if not said[payment.id] and os.time() - M.at(payment.id) > 3600 then
        said[payment.id] = true
        Console.error("payments", "payment %d waits for the bank for more than an hour, account %s, %d", payment.id, payment.account, math.max(payment.bank, payment.money))
    end
    return false
end

--@ The money of a player, on its way out or back
---@return boolean over, boolean|nil worked for money on its way out: whether the bills got it
local function own(payment, person)
    local id = payment.id
    --@ Before their row is read, or it could be saved in between
    if Config.FrameworkLeaving(person.identifier) then
        gone[person.uid] = os.time()
        return false
    end
    local player = Config.FrameworkPlayerOf(person.identifier)
    local marks = player and player.marks() or Config.DatabaseMarks(person.identifier) or {}
    local since = math.max(M.at(id), gone[person.uid] or 0)
    local what = M.next(id, payment.state, { here = player ~= nil, marks = marks }, os.time() - since, PATIENCE)
    if what == "cancel" then
        return Config.DatabaseCancel(id)
    elseif what == "credit" then
        if not wallet.saved(person.identifier, id) or not credit(id) then
            return false
        end
        wallet.unmark(person.identifier, id)
        return true, true
    elseif what == "give" or what == "close" then
        return give(payment, person)
    end
    --@ A refund waits until they come, and that is where it is found again
    return payment.state == M.OWED
end

steps[Bill.TAKE], steps[Bill.REFUND] = own, own

steps[Bill.ACCOUNT] = function(payment)
    local answer = Bank.change(payment.account, -payment.bank, "pay:" .. payment.id, Config.Locale.pay_note, true)
    if answer == nil then
        return waits(payment)
    elseif not answer then
        return Config.DatabaseCancel(payment.id)
    end
    return credit(payment.id), true
end

steps[Bill.PAYOUT] = function(payment)
    local answer = Bank.change(payment.account, payment.money, "payout:" .. payment.id, Config.Locale.payout_note, again(payment.id))
    if answer == nil then
        return waits(payment)
    end
    if answer then
        return Config.DatabaseFinish(payment.id), true
    end
    return Config.DatabaseUnpay(payment.id)
end

--@ The agency gives money back for a bill that is being cancelled
steps[Bill.CLAW] = function(payment)
    local answer = Bank.change(payment.account, -payment.money, "claw:" .. payment.id, Config.Locale.claw_note, again(payment.id))
    if answer == nil then
        return waits(payment)
    end
    if not answer then
        return Config.DatabaseUnclaw(payment.id, payment.bill), false
    end
    local spread, bill = Payments.spread(payment.bill), Config.DatabaseBill(payment.bill)
    if not spread or not bill then
        return false
    end
    if bill.turn > 0 then
        return Payments.lower(bill, bill.turn, spread, nil, payment.id), true
    end
    return Payments.refund(bill, spread, nil, payment.id), true
end

--@ In the background, and again when the database does not answer
local function say(id, run, ...)
    local args = table.pack(...)
    CreateThread(function()
        local ok, problem
        for _ = 1, LOOKS do
            ok, problem = pcall(run, table.unpack(args, 1, args.n))
            if ok then
                return
            end
            Wait(EVERY * 1000)
        end
        Console.error("payments", "nobody could be told about payment %d: %s", id, tostring(problem))
    end)
end

--@ Scripts and hooks hear about a payment that reached the bills late, once
local function tell(person, payment)
    if not untold[payment.id] then
        return
    end
    untold[payment.id] = nil
    if payment.state ~= M.CANCELLED and Payments.told then
        say(payment.id, Payments.told, person, payment)
    end
end

--@ The same for money that came back from an agency
local function tellTurned(id, person, worked)
    local bill = turning[id]
    turning[id] = nil
    if bill and Payments.turned then
        say(id, Payments.turned, bill, person, worked)
    end
end

--@ Whose bills a payment is for, when it is not who paid
local function ownerOf(payment, person)
    if (payment.kind == Bill.TAKE or payment.kind == Bill.ACCOUNT) and payment.bill > 0 then
        local bill = Config.DatabaseBill(payment.bill)
        if bill and bill.uid ~= payment.uid then
            return People.of(bill.uid)
        end
    end
    return person
end

--@ Looks at a payment that is not finished and does the next step
---@return boolean|nil over, table|nil person whose bills it was about, boolean|nil worked, boolean|nil others the bills of somebody else than who paid
local function step(id)
    local ok, payment = look(id)
    if not ok then
        later[id] = later[id] or 0
        return
    end
    if not payment then
        later[id] = later[id] and later[id] < LOOKS and later[id] + 1 or nil
        if not later[id] then
            untold[id], fresh[id], turning[id] = nil, nil, nil
        end
        return
    end
    later[id] = nil
    local taking = payment.kind == Bill.TAKE or payment.kind == Bill.ACCOUNT
    if taking and payment.state == M.BEGUN then
        untold[id] = true
    end
    local uid = payment.uid
    if payment.kind == Bill.CLAW then
        local bill = Config.DatabaseBill(payment.bill)
        uid = bill and bill.uid or 0
        if payment.state == M.BEGUN and turning[id] == nil then
            turning[id] = bill
        end
    end
    local person = uid > 0 and People.of(uid) or nil
    if payment.state ~= M.BEGUN and payment.state ~= M.OWED then
        --@ Somebody else finished it, or nobody could read that it is finished
        if person and payment.kind == Bill.CLAW then
            Payments.due(payment.bill)
            tellTurned(id, person, payment.state == M.DONE)
        elseif person then
            wallet.unmark(person.identifier, id)
            wallet.unmark(person.identifier, M.given(id))
            tell(person, payment)
        end
        local owner = person and ownerOf(payment, person)
        return true, owner, nil, owner ~= person
    end
    if payment.kind ~= Bill.PAYOUT and not person then
        return
    end
    local over, worked = steps[payment.kind](payment, person)
    if not over then
        later[id] = 0
    elseif taking then
        payment.state = worked and M.DONE or M.CANCELLED
        tell(person, payment)
    elseif person then
        if worked then
            Payments.due(payment.bill)
        end
        tellTurned(id, person, worked == true)
    end
    local owner = over and person and ownerOf(payment, person) or person
    return over, owner, worked, owner ~= person
end

--@ Goes on with a payment that was left behind. Does nothing while somebody works on it
---@return boolean|nil over, boolean|nil worked for a payout and a claw: whether the bank did it
function Payments.settle(id, quiet)
    if running[id] then
        return
    end
    local over, person, worked, others = alone(id, step, id)
    if over and person and (not quiet or others) and Payments.changed then
        Payments.changed(person)
    end
    return over, worked
end

--@ Brings on what waits for players who are here. Nobody waits for the bank meanwhile, their bills are read again when it answered
---@param rows table[] of Config.DatabaseUnfinishedOf
---@param quiet boolean Their bills are read right after this
local function bring(rows, quiet)
    for _, row in ipairs(rows) do
        if row.kind == Bill.ACCOUNT then
            CreateThread(function()
                Payments.settle(row.id)
            end)
        else
            Payments.settle(row.id, quiet or row.kind == Bill.REFUND)
        end
    end
end

--@ What somebody still has to get, right now when they are here
---@param quiet boolean|nil Their bills are read right after this
function Payments.owed(person, quiet)
    if Config.FrameworkPlayerOf(person.identifier) then
        bring(Config.DatabaseUnfinishedOf({ person.identifier }), quiet == true)
    end
end

--@ Everybody who gets something back for a bill, in the background and until it could be read
---@param bill integer
function Payments.due(bill)
    owing[bill] = true
    CreateThread(function()
        local ok, problem = pcall(function()
            for _, uid in ipairs(Config.DatabaseOwed(bill)) do
                local person = People.of(uid)
                if person then
                    Payments.owed(person)
                end
            end
        end)
        if ok then
            owing[bill] = nil
        else
            Console.error("payments", "the refund for bill %d waits: %s", bill, tostring(problem))
        end
    end)
end

--@ Sends what waited long enough to the account of an agency
---@return integer|nil amount
function Payments.payout(agency, account, before)
    local id = stamp()
    running[id] = true
    if not Config.DatabasePayout({ id = id, account = account }, agency, before) then
        running[id], later[id] = nil, 0
        return nil
    end
    running[id] = nil
    local ok, payment = look(id)
    if not ok then
        later[id] = 0
        return nil
    elseif not payment then
        return 0
    end
    fresh[id] = true
    local over, worked = Payments.settle(id)
    return over and worked and payment.money or nil
end

--@ Where the money of a bill is. Read this before the bill: a payment that is finished in between is on both then
---@return table|nil spread { parts = { { payment, uid = who paid, amount, out = the agency has it }, ... }, held = what waits here, out, account },
---@   nil while some of it is on its way
function Payments.spread(id)
    local spread = { parts = {}, held = 0, out = 0, account = nil }
    for i, part in ipairs(Config.DatabaseParts(id)) do
        if part.state == M.BEGUN or part.payout == M.BEGUN then
            return nil
        end
        local out = part.payout == M.DONE
        spread.parts[i] = { payment = part.payment, uid = part.uid, amount = part.amount, out = out }
        if out then
            spread.out, spread.account = spread.out + part.amount, part.account
        elseif part.released == Bill.HELD then
            spread.held = spread.held + part.amount
        end
    end
    return spread
end

--@ The payments that give a bill back to whoever paid it
---@param from table[] { uid, amount }
---@return table[]|nil refunds { id, uid, sum }, one with nothing in it when nobody gets anything
local function refunds(bill, from, sum)
    local out = Split.back(from, bill.uid, sum)
    if not out then
        Console.error("payments", "bill %d has more payments than what was paid on it, it stays as it is", bill.id)
        return nil
    end
    if #out == 0 then
        out[1] = { uid = bill.uid, sum = 0 }
    end
    for _, entry in ipairs(out) do
        entry.id = stamp()
    end
    return out
end

--@ The bill costs less, and what was paid too much is owed to whoever paid it, see Payments.due
---@param spread table of Payments.spread
---@param why table|nil { judge, text }, nil when it is written already
---@param claw integer|nil the payment that got the money back from the agency
---@return boolean ok
function Payments.lower(bill, to, spread, why, claw)
    local sum = math.max(0, bill.paid - to)
    local cuts = Dispute.cuts(spread.parts, sum)
    local back = cuts and refunds(bill, cuts, sum)
    return back ~= nil and Config.DatabaseLower(bill, to, back, cuts, spread.held, claw, why, os.time())
end

--@ Gets money back from an agency for a bill. When it worked the bill is over, or costs less when why.to says so, and the player is
--@ owed the difference
---@param why table { judge, text, to }
---@return boolean|nil ok nil when nobody knows yet, then Payments.turned comes
function Payments.claw(bill, money, spread, why)
    local id, before = stamp(), { judge = why.judge, why = why.text, turn = why.to or 0 }
    for key, value in pairs(bill) do
        if before[key] == nil then
            before[key] = value
        end
    end
    running[id] = true
    local written = Config.DatabaseClaw({ id = id, money = money, account = spread.account }, bill, spread.held, why)
    running[id] = nil
    if not written then
        later[id], turning[id] = 0, before
        return nil
    end
    fresh[id], turning[id] = true, false
    local over, worked = Payments.settle(id, true)
    if not over then
        turning[id] = before
        return nil
    end
    return worked == true
end

--@ The bill is over and what was paid on it is owed to whoever paid it, see Payments.due
---@return boolean ok
function Payments.refund(bill, spread, why, claw)
    local back = refunds(bill, spread.parts, bill.paid)
    return back ~= nil and Config.DatabaseRefund(bill, back, spread.held, claw, why, os.time())
end

function Payments.left(person)
    gone[person.uid] = os.time()
end

--@ Players came: finishes what waits for them and takes away marks nobody needs any more
---@param players table[] of Config.FrameworkPlayer
function Payments.join(players)
    local identifiers, marks = {}, {}
    for i, player in ipairs(players) do
        identifiers[i] = player.identifier
        --@ In this order. A mark that is there now has its payment in the table already
        marks[player.identifier] = player.marks()
    end
    local needed, rows = {}, Config.DatabaseUnfinishedOf(identifiers)
    for _, row in ipairs(rows) do
        needed[row.id] = true
    end
    bring(rows, true)
    for identifier, list in pairs(marks) do
        for _, mark in ipairs(list) do
            local id = math.abs(mark)
            if running[id] then
                later[id] = later[id] or 0
            elseif not needed[id] then
                wallet.unmark(identifier, mark)
            end
        end
    end
end

--@ Everything that was left behind
function Payments.work()
    for uid, at in pairs(gone) do
        if os.time() - at > PATIENCE then
            gone[uid] = nil
        end
    end
    local ids, seen = Config.DatabaseUnfinished(M.from(os.time() - 30), 200), {}
    for _, id in ipairs(ids) do
        seen[id] = true
    end
    for id in pairs(later) do
        if not seen[id] then
            ids[#ids + 1] = id
        end
    end
    for _, id in ipairs(ids) do
        Payments.settle(id)
    end
    for bill in pairs(owing) do
        Payments.due(bill)
    end
    return #ids
end

function Payments.run()
    CreateThread(function()
        while true do
            local ok, problem = pcall(Payments.work)
            if not ok then
                Console.error("payments", "unfinished payments could not be read, they are tried again: %s", tostring(problem))
            end
            Wait(EVERY * 1000)
        end
    end)
end

return Payments
