MedicFees = {}

--@ What a treatment costs, on its way from the case to a bill or out of the pocket of the patient. The case says how far it is, so a crash
--@ or a database that is away at any point only means that it goes on from there

local Fees, Marks = MedicFees, RavenMarks

--@ The number is saved, only add new ones at the end
--@ DONE    nothing is left to do
--@ BILL    a bill has to be written
--@ CASH    cash has to be taken as soon as the patient is here
--@ TAKING  paid says how much, and nobody knows yet whether it left them
--@ TAKEN   it left them and has to go into the account
Fees.DONE, Fees.BILL, Fees.CASH, Fees.TAKING, Fees.TAKEN = 0, 1, 2, 3, 4

local money <const> = MedicMedics.book.settings.money
local EVERY <const> = math.max(10, tonumber((Config.Settle or {}).every) or 60)
local GIVE_UP <const> = math.max(1, tonumber((Config.Settle or {}).days) or 7) * 86400
--@ Seconds in which the row of somebody who left can still be saved
local PATIENCE <const> = 120

local locks <const> = RavenLocks.new()
local wallet <const> = RavenWallet.new({ player = Config.FrameworkPlayerOf, save = Config.FrameworkSave, saved = Config.DatabaseMarks })

--@ { [case] = row } of everything that is not DONE
local open = {}

--@ How a new fee starts
---@param fee integer
---@return integer step
function Fees.first(fee)
    if fee <= 0 then
        return Fees.DONE
    end
    return Config.Bills.here() and Fees.BILL or Fees.CASH
end

local function close(row)
    open[row.id] = nil
    if row.over then
        row.over()
    end
end

--@ The latest moment somebody asked up to
local heard = 0

--@ The time for everything that is written down. Never older than what was answered already, also when the clock of the machine is put back
---@return integer
function Fees.moment()
    return math.max(os.time(), heard)
end

---@param to integer os.time
function Fees.heard(to)
    heard = math.max(heard, to)
end

--@ An answer that got lost leaves the row in doubt: before anything else happens it is read again
local function step(row, to, paid, bill)
    paid, bill = paid or row.paid or 0, bill or row.bill or 0
    row.doubt = Fees.moment()
    if not Config.DatabaseFee(row.id, row.step, to, paid, bill, row.doubt) then
        return false
    end
    row.step, row.paid, row.bill, row.doubt = to, paid, bill, nil
    if to == Fees.DONE then
        close(row)
    end
    return true
end

--@ What a bill costs and what was paid of it, on its way into the case. raven_billing says it once. What could not be written is tried again,
--@ and the numbers of those bills are kept outside of the database, so a restart looks at them again
local RETRY <const>, PACE <const>, PAGE <const> = 5000, 50, 200
local KEPT <const> = "bill:"

--@ { [bill] = { fee, paid } } not in the table yet, { [bill] = true } kept, { [bill] = { fee, paid } } raven_billing did not answer
local told, kept, unknown = {}, {}, {}
--@ { [bill] = token } raven_billing is asked right now. An event in the meantime is newer than the answer
local asked = {}
local writing, broken, flight = false, false, nil

local function keep(number)
    if not kept[number] then
        kept[number] = true
        SetResourceKvp(KEPT .. number, "1")
    end
end

local function forget(number)
    if kept[number] then
        kept[number] = nil
        DeleteResourceKvp(KEPT .. number)
    end
end

local function write()
    while next(told) do
        local numbers = {}
        for number in pairs(told) do
            numbers[#numbers + 1] = number
        end
        for _, number in ipairs(numbers) do
            local sums = told[number]
            flight = Fees.moment()
            local ok, err = pcall(Config.DatabaseBill, number, sums.fee, sums.paid, flight)
            flight = nil
            if ok then
                broken = false
                if told[number] == sums then
                    told[number] = nil
                    forget(number)
                end
            else
                if not broken then
                    broken = true
                    Console.warning("fees", "what was paid of bill %d could not be written down, it is tried again: %s", number, tostring(err))
                end
                Wait(RETRY)
            end
        end
    end
    writing = false
end

local function tell(number, fee, paid)
    told[number] = { fee = fee, paid = paid }
    keep(number)
    if not writing then
        writing = true
        CreateThread(write)
    end
end

--@ Asks raven_billing about a bill and writes down what is different
---@param was table { fee, paid } what the case says, empty when that is not known
local function look(number, was)
    local token = {}
    asked[number], unknown[number] = token, nil
    local bill = Config.Bills.of(number)
    if asked[number] ~= token then
        return
    end
    asked[number] = nil
    if bill == nil then
        unknown[number] = was
    elseif bill and (bill.fee ~= was.fee or bill.paid ~= was.paid) then
        tell(number, bill.fee, bill.paid)
    elseif not told[number] then
        forget(number)
    end
end

--@ A bill may have been paid before the case knew its number
local function early(number, fee)
    CreateThread(function()
        look(number, { fee = fee, paid = 0 })
    end)
end

--@ After a start: the bills that were kept, those of the last days and everything that is not paid. Afterwards only what had no answer
local function catchUp()
    local handle = StartFindKvp(KEPT)
    local key = FindKvp(handle)
    while key do
        local number = math.tointeger(tonumber(key:sub(#KEPT + 1)))
        if number then
            kept[number], unknown[number] = true, unknown[number] or {}
        end
        key = FindKvp(handle)
    end
    EndFindKvp(handle)
    local after, since, more = 0, os.time() - GIVE_UP, true
    while true do
        --@ It may be added while the server runs
        while not Config.Bills.here() do
            Wait(EVERY * 1000)
        end
        local list = {}
        for number, was in pairs(unknown) do
            list[#list + 1] = { bill = number, was = was }
        end
        for _, entry in ipairs(list) do
            --@ An event since then said it already
            if unknown[entry.bill] == entry.was then
                look(entry.bill, entry.was)
                Wait(PACE)
            end
        end
        while more do
            local ok, rows = pcall(Config.DatabaseBills, after, since, PAGE)
            if not ok then
                break
            end
            for _, row in ipairs(rows) do
                after = row.id
                look(row.bill, row)
                Wait(PACE)
            end
            more = #rows == PAGE
        end
        Wait(EVERY * 1000)
    end
end

--@ Whether everything that was written before a moment is in the table for sure. Waits a little for what is on its way
---@param before integer os.time
---@return boolean
function Fees.written(before)
    for _ = 1, 100 do
        local sure = not flight or flight >= before
        for _, row in pairs(open) do
            sure = sure and (not row.doubt or row.doubt >= before)
        end
        if sure then
            return true
        end
        Wait(100)
    end
    return false
end

local function reasonOf(row)
    return row.place ~= "" and row.place or Config.Locale["fee_" .. (MedicWire.ENDS[row.how] or "medic")] or Config.Locale.fee_medic
end

local function log(row, text, amount)
    Config.FrameworkLog("Fee", text, row.patient, { { name = "Amount", value = amount }, { name = "Case", value = row.id } }, { amount = amount, case = row.id })
end

local function bill(row)
    if not Config.Bills.here() then
        step(row, Fees.CASH)
        return
    end
    local number, why = Config.Bills.write(row.patient, row.fee, reasonOf(row), "case:" .. row.id, money.agency, money.minutes)
    if number then
        if step(row, Fees.DONE, 0, number) then
            log(row, ("A bill was written for %s"):format(row.patientName), row.fee)
            early(number, row.fee)
        end
    elseif number == false then
        Console.warning("fees", "no bill for case %d: %s. Cash is taken instead", row.id, tostring(why))
        step(row, Fees.CASH)
    end
end

--@ Whether the money of a row that says TAKING left the player. nil while nobody can know
---@return boolean|nil
local function left(row)
    local player = Config.FrameworkPlayerOf(row.patient)
    if player then
        return Marks.has(player.marks(), row.id)
    end
    if Config.FrameworkLeaving(row.patient) or os.time() - (row.moved or 0) < PATIENCE then
        return nil
    end
    local marks = Config.DatabaseMarks(row.patient)
    return marks ~= nil and Marks.has(marks, row.id)
end

local function take(row)
    local player = Config.FrameworkPlayerOf(row.patient)
    if not player then
        return
    end
    --@ The desk helps after it was paid. After a restart nobody stands there any more
    local desk <const> = row.how == MedicWire.END.desk
    local amount = math.min(row.fee, player.money(money.cash))
    if desk and not (row.ready and row.ready(player)) or amount <= 0 then
        step(row, Fees.DONE, 0)
        return
    end
    if not step(row, Fees.TAKING, amount) then
        return
    end
    player = Config.FrameworkPlayerOf(row.patient)
    if player and desk and not row.ready(player) then
        step(row, Fees.DONE, 0)
        return
    end
    if not player or not wallet.touch(player, { { money.cash, -amount } }, row.id, reasonOf(row)) then
        step(row, Fees.CASH, 0)
        return
    end
    row.moved = os.time()
    Config.FrameworkNotify(player.source, "fee_cash", "info", amount)
    if row.given then
        row.given(player)
    end
end

local function store(row)
    if money.account then
        local ok = Config.Bank.add(money.account, row.paid, "case:" .. row.id, reasonOf(row))
        if ok == nil then
            return
        elseif ok == false then
            Console.warning("fees", "%d of case %d could not be put into %s, there is no such account", row.paid, row.id, money.account)
        end
    end
    if step(row, Fees.DONE) then
        wallet.unmark(row.patient, row.id)
        log(row, ("%s paid with cash"):format(row.patientName), row.paid)
    end
end

---@return boolean open false when nothing is left to do
local function again(row)
    --@ The lost write may have happened long after its own time. Whoever asked in between gets the case once more
    Config.DatabaseTouch(row.id, Fees.moment())
    local now = Config.DatabaseFeeOf(row.id)
    if not now or now.step == Fees.DONE then
        close(row)
        wallet.unmark(row.patient, row.id)
        if now and now.bill > 0 then
            early(now.bill, row.fee)
        end
        return false
    end
    row.step, row.paid, row.bill, row.doubt = now.step, now.paid, now.bill, nil
    return true
end

--@ Goes as far with a fee as it can right now
local function run(row)
    if row.doubt and not again(row) then
        return
    end
    if (row.step == Fees.BILL or row.step == Fees.CASH) and os.time() - row.ended > GIVE_UP then
        step(row, Fees.DONE, 0)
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
            step(row, Fees.CASH, 0)
        elseif gone and wallet.saved(row.patient, row.id) then
            step(row, Fees.TAKEN)
        end
    end
    if row.step == Fees.TAKEN then
        store(row)
    end
end

function Fees.settle(row)
    locks.run({ row.patient }, function()
        if open[row.id] ~= row then
            return
        end
        local ok, err = pcall(run, row)
        if not ok then
            Console.error("fees", "the fee of case %d waits: %s", row.id, tostring(err))
        end
    end)
end

--@ The case is written, from now on its fee goes its way
---@param row table { id, patient, patientName, ended, place, how, fee, step, ready = fun(player): boolean, given = fun(player), over = fun() } the last three only from the desk
function Fees.add(row)
    if row.step == Fees.DONE then
        return
    end
    row.paid, row.bill = row.paid or 0, row.bill or 0
    open[row.id] = row
    CreateThread(function()
        Fees.settle(row)
    end)
end

local function everything()
    local rows = {}
    for _, row in pairs(open) do
        rows[#rows + 1] = row
    end
    for _, row in ipairs(rows) do
        Fees.settle(row)
    end
end

--@ Somebody is here again: what they still owe goes on, and marks of fees that are long done are taken away
function Fees.join(identifier)
    for _, row in pairs(open) do
        if row.patient == identifier then
            CreateThread(function()
                Fees.settle(row)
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

--@ What a bill costs and what was paid of it, for the history. It moves no money
---@param bill table as raven_billing shows it
---@param gone boolean|nil it was cancelled, whatever the bill says
function Fees.billed(bill, gone)
    local number = math.tointeger(tonumber(bill.id))
    if not number then
        return
    end
    local sums = gone and { fee = 0, paid = 0 } or Config.Bills.sums(bill)
    asked[number], unknown[number] = nil, nil
    tell(number, sums.fee, sums.paid)
end

--@ After a start: everything that was under way
function Fees.start()
    for _, row in ipairs(Config.DatabaseFeesOpen()) do
        open[row.id] = open[row.id] or row
    end
    CreateThread(function()
        while true do
            everything()
            Wait(EVERY * 1000)
        end
    end)
    CreateThread(catchUp)
end

return Fees
