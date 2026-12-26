PoliceFees = {}

--@ The fine of a record on its way to a bill, or out of the pocket of who has to pay it. The record says how far it is, so a crash or a
--@ database that is away at any point only means that it goes on from there

local Fees, Marks = PoliceFees, RavenMarks

--@ The number is saved, only add new ones at the end
--@ DONE    nothing is left to do
--@ BILL    a bill has to be written
--@ CASH    cash has to be taken as soon as they are here
--@ TAKING  paid says how much, and nobody knows yet whether it left them
--@ TAKEN   it left them and has to go into the account
Fees.DONE, Fees.BILL, Fees.CASH, Fees.TAKING, Fees.TAKEN = 0, 1, 2, 3, 4

local book <const> = PoliceOfficers.book
local rule <const> = book.settings.charge
local EVERY <const> = 60
--@ Seconds after which a fine that never worked is given up
local GIVE_UP <const> = 7 * 86400
--@ Seconds after which cash does not wait any longer for a bank that does not run
local NO_BANK <const> = 86400
--@ Seconds in which the row of somebody who left can still be saved
local PATIENCE <const> = 120

local locks <const> = RavenLocks.new()
local wallet <const> = RavenWallet.new({ player = Config.FrameworkPlayerOf, save = Config.FrameworkSave, saved = Config.DatabaseMarks })

--@ { [record] = row } of everything that is not DONE
local open = {}

---@param fine integer
---@return integer step how a new fine starts
function Fees.first(fine)
    if fine <= 0 then
        return Fees.DONE
    end
    return Config.Bills.runs() and Fees.BILL or Fees.CASH
end

--@ An answer that got lost leaves the row in doubt: before anything else happens it is read again
---@param change table { bill, paid, owed }
local function step(row, to, change)
    change = change or {}
    local bill, paid, owed = change.bill or row.bill, change.paid or row.paid, change.owed or row.owed
    row.doubt = true
    if not Config.DatabaseFine(row.id, row.step, to, bill, paid, owed, os.time()) then
        return false
    end
    row.step, row.bill, row.paid, row.owed, row.doubt = to, bill, paid, owed, nil
    if to == Fees.DONE then
        open[row.id] = nil
    end
    return true
end

local function log(row, text, amount)
    Config.FrameworkLog("Fine", text, row.who, { { name = "Amount", value = amount }, { name = "Record", value = row.id } }, { amount = amount, record = row.id })
end

--@ The first charge names the money that is taken without a bill
local function reasonOf(row)
    local index = book.settings.chargeOf[row.charges[1]]
    return index and book.settings.charges[index].label or Config.Locale.fine
end

--@ A bill can change before its number is in the record, and while this resource does not run
---@return boolean answered
local function look(number, owed)
    local now = Config.Bills.look(number)
    if now and now.owed ~= owed then
        Fees.billed({ id = number, amount = now.paid + now.owed, paid = now.paid }, true)
    end
    return now ~= nil
end

local function bill(row)
    if not Config.Bills.here() then
        step(row, Fees.CASH)
        return
    end
    local lines = PoliceCharges.lines(book.settings.charges, book.settings.chargeOf, row.charges, row.fine)
    lines[1].label = lines[1].label ~= "" and lines[1].label or Config.Locale.fine
    local number, why = Config.Bills.write(row.who, lines, "charge:" .. row.id, rule.agency, rule.minutes)
    if number then
        if step(row, Fees.DONE, { bill = number }) then
            log(row, ("A bill was written for %s"):format(row.name), row.fine)
            look(number, row.owed)
        end
    elseif number == false then
        Console.warning("fines", "no bill for record %d: %s. Cash is taken instead", row.id, tostring(why))
        step(row, Fees.CASH)
    end
end

--@ Whether the money of a row that says TAKING left the player. nil while nobody can know
---@return boolean|nil
local function left(row)
    local player = Config.FrameworkPlayerOf(row.who)
    if player then
        return Marks.has(player.marks(), row.id)
    end
    if Config.FrameworkLeaving(row.who) or os.time() - (row.moved or 0) < PATIENCE then
        return nil
    end
    local marks = Config.DatabaseMarks(row.who)
    return marks ~= nil and Marks.has(marks, row.id)
end

local function take(row)
    local player = Config.FrameworkPlayerOf(row.who)
    if not player then
        return
    end
    local amount = math.min(row.fine, player.money(rule.cash))
    if amount <= 0 then
        step(row, Fees.DONE, { paid = 0, owed = 0 })
        return
    end
    if not step(row, Fees.TAKING, { paid = amount, owed = 0 }) then
        return
    end
    player = Config.FrameworkPlayerOf(row.who)
    if not player or not wallet.touch(player, { { rule.cash, -amount } }, row.id, reasonOf(row)) then
        step(row, Fees.CASH, { paid = 0, owed = row.fine })
        return
    end
    row.moved = os.time()
    Config.FrameworkNotify(player.source, "fine_cash", "info", amount)
end

local function store(row)
    if rule.account then
        local ok = Config.Bank.add(rule.account, row.paid, "charge:" .. row.id, reasonOf(row))
        if ok == nil and (Config.Bank.runs() or os.time() - row.at < NO_BANK) then
            return
        elseif not ok then
            Console.warning("fines", "%d of record %d did not go into %s, there is no such account or no bank", row.paid, row.id, rule.account)
        end
    end
    if step(row, Fees.DONE) then
        wallet.unmark(row.who, row.id)
        log(row, ("%s paid with cash"):format(row.name), row.paid)
    end
end

---@return boolean open false when nothing is left to do
local function again(row)
    local now = Config.DatabaseFineOf(row.id)
    if not now or now.step == Fees.DONE then
        open[row.id] = nil
        wallet.unmark(row.who, row.id)
        return false
    end
    row.step, row.bill, row.paid, row.owed, row.doubt = now.step, now.bill, now.paid, now.owed, nil
    return true
end

--@ Goes as far with a fine as it can right now
local function run(row)
    if row.doubt and not again(row) then
        return
    end
    if (row.step == Fees.BILL or row.step == Fees.CASH) and os.time() - row.at > GIVE_UP then
        local was = row.step
        if step(row, Fees.DONE, { paid = 0, owed = 0 }) and was == Fees.BILL then
            Console.warning("fines", "the fine of record %d over %d is given up, raven_billing never wrote its bill", row.id, row.fine)
        end
        return
    end
    if row.step == Fees.BILL then
        bill(row)
    end
    if row.step == Fees.CASH then
        take(row)
    end
    if row.step == Fees.TAKING then
        local gone = left(row)
        if gone == false then
            step(row, Fees.CASH, { paid = 0, owed = row.fine })
        elseif gone and wallet.saved(row.who, row.id) then
            step(row, Fees.TAKEN)
        end
    end
    if row.step == Fees.TAKEN then
        store(row)
    end
end

local function settle(row)
    locks.run({ row.who }, function()
        if open[row.id] ~= row then
            return
        end
        local ok, err = pcall(run, row)
        if not ok then
            Console.error("fines", "the fine of record %d waits: %s", row.id, tostring(err))
        end
    end)
end

--@ The record is written, from now on its fine goes its way
---@param row table a record of server/records.lua
function Fees.add(row)
    if row.step == Fees.DONE then
        return
    end
    local fine = { id = row.id, who = row.who, name = row.name, at = row.at, charges = row.charges, fine = row.fine, step = row.step, bill = 0, paid = 0, owed = row.owed }
    open[row.id] = fine
    CreateThread(function()
        settle(fine)
    end)
end

--@ Somebody is here again: what they still owe goes on, and marks of fines that are long done are taken away
function Fees.join(identifier)
    for _, row in pairs(open) do
        if row.who == identifier then
            CreateThread(function()
                settle(row)
            end)
        end
    end
    local player = Config.FrameworkPlayerOf(identifier)
    for _, mark in ipairs(player and player.marks() or {}) do
        if not open[mark] then
            wallet.unmark(identifier, mark)
        end
    end
end

--@ { [bill] = { paid, owed } } what still has to be written down, only the newest of each bill
local news, writing = {}, {}

local function writeNews(number)
    local tries = 0
    while news[number] do
        local entry = news[number]
        local ok, err = pcall(Config.DatabaseBilled, number, entry.paid, entry.owed, os.time())
        if ok and news[number] == entry then
            news[number] = nil
        elseif not ok then
            tries = tries + 1
            if tries >= 5 then
                news[number] = nil
                Console.warning("fines", "what was paid of bill %d could not be written down: %s", number, tostring(err))
            else
                Wait(5000)
            end
        end
    end
    writing[number] = nil
end

--@ What was paid of a bill and what is still owed. It moves no money
---@param bill table { id, amount, paid }
---@param stands boolean false when it was cancelled
function Fees.billed(bill, stands)
    local number = math.tointeger(tonumber(bill.id))
    if not number then
        return
    end
    local amount, paid = 0, 0
    if stands then
        amount, paid = math.max(0, math.floor(tonumber(bill.amount) or 0)), math.max(0, math.floor(tonumber(bill.paid) or 0))
    end
    news[number] = { paid = paid, owed = math.max(0, amount - paid) }
    if not writing[number] then
        writing[number] = true
        CreateThread(function()
            writeNews(number)
        end)
    end
end

--@ Every bill that was open when this resource went down, a few at a time
local function catchUp()
    local after, tries = 0, 0
    while Config.Bills.here() and tries < 60 do
        local ok, rows = pcall(Config.DatabaseUnpaid, after, 100)
        if not ok then
            rows, tries = {}, tries + 1
            Wait(5000)
        elseif #rows == 0 then
            return
        end
        for _, row in ipairs(rows) do
            if look(row.bill, row.owed) then
                after = row.id
                Wait(20)
            else
                tries = tries + 1
                Wait(5000)
                break
            end
        end
    end
end

--@ After a start: everything that was under way
function Fees.start()
    for _, row in ipairs(Config.DatabaseFinesOpen()) do
        open[row.id] = open[row.id] or row
    end
    CreateThread(catchUp)
    CreateThread(function()
        while true do
            local rows = {}
            for _, row in pairs(open) do
                rows[#rows + 1] = row
            end
            for _, row in ipairs(rows) do
                settle(row)
            end
            Wait(EVERY * 1000)
        end
    end)
end

return Fees
