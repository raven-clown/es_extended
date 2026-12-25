BillDebtors = {}

--@ Everybody who is here and has a bill, with their bills in memory. Players without one are in no list, so money that comes in
--@ costs them one look into a table and nothing else

local Debtors, Bill, Split, Grace, People, Payments = BillDebtors, BillBill, BillSplit, BillGrace, BillPeople, BillPayments

local book <const> = BillBook.new(Config, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)
Debtors.book = book

local collect <const>, features <const> = book.collect, book.features
--@ Players who came at the same time are read together
local GATHER <const> = 500
local TOGETHER <const> = 200
--@ How long until bills that could not be read are tried again, in seconds
local AGAIN <const> = 15

local byUid, byPlayer = {}, {}
--@ Players who came and were not read yet: { [playerId] = number of the visit }. The next character on an id is another visit
local coming, reading, visits = {}, false, 0
--@ Who is being read right now, true once their bills changed meanwhile: { [identifier] = boolean }
local dirty = {}
local ticking, active = false, 0
local ready = false

--@ Set by server/collect.lua: collects(debtor, why)
Debtors.collect = nil
--@ Set by server/desk.lua: what a player sees has changed
Debtors.show = nil
--@ Set by server/issue.lua: nobody accepted an invoice in time
Debtors.expired = nil

local function show(playerId)
    if playerId and Debtors.show then
        Debtors.show(playerId)
    end
end

function Debtors.of(playerId)
    return byPlayer[playerId]
end

function Debtors.ofPerson(uid)
    return byUid[uid]
end

--@ Whether what is known about a player can be used: they were read, and nothing about them is unclear
function Debtors.known(playerId)
    local debtor = byPlayer[playerId]
    return ready and not coming[playerId] and not (debtor and debtor.stale)
end

---@return table[] the bills that have to be paid, the ones that waited longest first
function Debtors.open(debtor, over)
    local out, now = {}, os.time()
    for _, bill in pairs(debtor.bills) do
        if Bill.isOpen(bill) and Split.owed(bill) > 0 and (not over or not debtor.start and Grace.over(bill, now)) then
            out[#out + 1] = bill
        end
    end
    return Split.sort(out)
end

---@return integer
function Debtors.debt(debtor)
    local sum = 0
    for _, bill in pairs(debtor and debtor.bills or {}) do
        if Bill.isOpen(bill) then
            sum = sum + Split.owed(bill)
        end
    end
    return sum
end

---@return integer
function Debtors.count(debtor)
    local count = 0
    for _, bill in pairs(debtor and debtor.bills or {}) do
        if Bill.isOpen(bill) and Split.owed(bill) > 0 then
            count = count + 1
        end
    end
    return count
end

--@ Time

--@ How much time is left. Only what is less than the last time it was written
---@param list table[] { bill, seconds }, what is found comes to it
local function timeOf(debtor, list)
    local now = os.time()
    for _, bill in pairs(debtor.bills) do
        if bill.due and Bill.isOpen(bill) then
            local left = math.min(bill.left, Grace.left(bill.due, now))
            if left < bill.left then
                bill.left = left
                list[#list + 1] = { bill.id, left }
            end
        end
    end
    return list
end

local function saveTime(debtor)
    local list = timeOf(debtor, {})
    if #list > 0 then
        local ok, problem = pcall(Config.DatabaseLeft, list)
        if not ok then
            Console.error("bills", "the time of %s could not be saved: %s", debtor.person.identifier, tostring(problem))
        end
    end
end

--@ The player hears what they owe, and from here on the time counts
local function begin(debtor)
    local unseen, count, sum = {}, 0, 0
    local now = os.time()
    for id, bill in pairs(debtor.bills) do
        if bill.seen == 0 then
            unseen[#unseen + 1], bill.seen = id, now
        end
        if Bill.isOpen(bill) and Split.owed(bill) > 0 then
            count, sum = count + 1, sum + Split.owed(bill)
        end
    end
    if count > 0 then
        Config.FrameworkNotify(debtor.playerId, "you_owe", "info", count, sum)
    end
    if #unseen > 0 then
        Config.DatabaseSeen(unseen, now)
    end
end

local function aside(run, ...)
    local args = table.pack(...)
    CreateThread(function()
        local ok, problem = pcall(run, table.unpack(args, 1, args.n))
        if not ok then
            Console.error("bills", "%s", tostring(problem))
        end
    end)
end

--@ Whoever waits for their turn, and the places of the first and the last one. # can not count a list that starts empty
local line, first, last = {}, 1, 0

--@ As many as Config.Collect.atOnce at the same time, the next one starts as soon as one is done
local function work()
    while active < collect.atOnce and line[first] do
        local debtor = line[first]
        line[first], first = nil, first + 1
        debtor.inLine = nil
        local reason = not debtor.busy and not debtor.stale and byUid[debtor.person.uid] == debtor and debtor.want
        if reason then
            debtor.want = nil
        end
        if reason and #Debtors.open(debtor, true) > 0 then
            debtor.busy, active = true, active + 1
            CreateThread(function()
                local ok, problem = pcall(Debtors.collect, debtor, reason)
                debtor.busy, active = nil, active - 1
                if not ok then
                    Console.error("bills", "the bills of %s could not be collected: %s", debtor.person.identifier, tostring(problem))
                end
                work()
            end)
        end
    end
    if first > last then
        line, first, last = {}, 1, 0
    end
end

local function look(debtor, now)
    if debtor.stale then
        if debtor.stale <= now then
            debtor.stale = now + AGAIN
            aside(Debtors.reload, debtor.person)
        end
        return
    end
    local why = nil
    if debtor.start then
        if debtor.start > now then
            return
        end
        debtor.start = nil
        aside(begin, debtor)
        why = features.collect and features.collect.join and "join"
    end
    for _, bill in pairs(debtor.bills) do
        if bill.state == Bill.ASKED then
            if bill.answer and bill.answer <= now then
                bill.answer = nil
                aside(Debtors.expired, debtor, bill)
            end
        elseif not bill.over and Bill.isOpen(bill) and Grace.over(bill, now) then
            bill.over = true
            if not why then
                why = features.collect and features.collect.due and "due"
            end
            TriggerEvent("raven_billing:overdue", Debtors.shown(bill, debtor.person))
            show(debtor.playerId)
        end
    end
    if debtor.income and debtor.income <= now then
        debtor.income = nil
        why = why or "income"
    end
    if debtor.sweep <= now then
        debtor.sweep = now + collect.sweep
        aside(saveTime, debtor)
        why = why or features.collect and features.collect.sweep and "sweep"
    end
    debtor.want = why or debtor.want
    if debtor.want and Debtors.collect and not debtor.busy and not debtor.inLine then
        debtor.inLine = true
        last = last + 1
        line[last] = debtor
        work()
    end
end

--@ One look a second at whoever owes something. It ends with the last of them
local function tick()
    if ticking or next(byUid) == nil then
        return
    end
    ticking = true
    CreateThread(function()
        while next(byUid) do
            local now, list = os.time(), {}
            for _, debtor in pairs(byUid) do
                list[#list + 1] = debtor
            end
            for _, debtor in ipairs(list) do
                local ok, problem = pcall(look, debtor, now)
                if not ok then
                    Console.error("bills", "%s", tostring(problem))
                end
            end
            Wait(1000)
        end
        ticking = false
    end)
end

--@ The list

local function touched(identifier)
    if dirty[identifier] ~= nil then
        dirty[identifier] = true
    end
end

local function drop(debtor)
    if byUid[debtor.person.uid] == debtor then
        byUid[debtor.person.uid] = nil
    end
    if byPlayer[debtor.playerId] == debtor then
        byPlayer[debtor.playerId] = nil
    end
end

local function debtorOf(person, playerId)
    local debtor = byUid[person.uid]
    if debtor then
        return debtor
    end
    debtor = { person = person, playerId = playerId, bills = {}, sweep = os.time() + collect.sweep }
    byUid[person.uid], byPlayer[playerId] = debtor, debtor
    tick()
    return debtor
end

--@ When the money is taken, or until when an invoice can be accepted
local function clock(debtor, bill)
    local now = os.time()
    if bill.state == Bill.ASKED then
        bill.answer = bill.created + book.kinds[bill.kind].answer
    elseif Bill.isOpen(bill) then
        bill.due = Grace.due(bill.left, math.max(now, debtor.start or 0))
        bill.over = nil
    end
end

--@ A bill that was written right now
function Debtors.add(person, playerId, bill)
    touched(person.identifier)
    local debtor = debtorOf(person, playerId)
    debtor.bills[bill.id] = bill
    clock(debtor, bill)
    show(playerId)
    return debtor
end

--@ An invoice was accepted
function Debtors.accepted(debtor, bill)
    bill.state, bill.answer = Bill.OPEN, nil
    clock(debtor, bill)
    show(debtor.playerId)
end

--@ A bill is over
function Debtors.remove(debtor, bill)
    touched(debtor.person.identifier)
    debtor.bills[bill.id] = nil
    if next(debtor.bills) == nil then
        drop(debtor)
    end
    show(debtor.playerId)
end

--@ All the time that was left is gone
function Debtors.now(debtor)
    local now, list = os.time(), {}
    for _, bill in pairs(debtor.bills) do
        if Bill.isOpen(bill) and not Grace.over(bill, now) then
            bill.due, bill.left = now, 0
            list[#list + 1] = { bill.id, 0 }
        end
    end
    if #list > 0 then
        aside(Config.DatabaseLeft, list)
        show(debtor.playerId)
    end
    return #list
end

---@param rows table[] of Config.DatabaseOpenBills, all of one player
local function put(person, playerId, rows, start)
    local before = byUid[person.uid]
    if #rows == 0 then
        if before then
            drop(before)
        end
        return
    end
    local debtor = debtorOf(person, playerId)
    local old = debtor.bills
    debtor.stale, debtor.bills = nil, {}
    if start then
        debtor.start = start
    end
    for _, bill in ipairs(rows) do
        debtor.bills[bill.id] = bill
        local known = old[bill.id]
        if known and known.state == bill.state and known.due then
            bill.due, bill.over, bill.left = known.due, known.over, math.min(bill.left, known.left)
        else
            clock(debtor, bill)
        end
    end
end

--@ A bill was cancelled, also of somebody whose bills are being read right now
function Debtors.cancelled(person, id)
    touched(person.identifier)
    local debtor = byUid[person.uid]
    local bill = debtor and debtor.bills[id]
    if bill then
        bill.state = Bill.CANCELLED
        Debtors.remove(debtor, bill)
    end
end

--@ The same when nobody knows how it ended
function Debtors.unclear(person)
    touched(person.identifier)
    if byUid[person.uid] then
        Debtors.unsure(byUid[person.uid])
    end
end

--@ Reads the bills of somebody again, after something was finished that was left behind or nobody knows how something ended
function Debtors.reload(person)
    People.alone(person.uid, function()
        local player = Config.FrameworkPlayerOf(person.identifier)
        if not player or coming[player.source] then
            return touched(person.identifier)
        end
        Payments.owed(person, true)
        local rows = Config.DatabaseOpenBills({ person.identifier })
        local now = Config.FrameworkPlayerOf(person.identifier)
        --@ They left meanwhile, and are read on their own when they are back
        if not now or now.source ~= player.source or coming[now.source] then
            return touched(person.identifier)
        end
        put(person, now.source, rows)
        show(now.source)
    end)
end

--@ Nobody knows how something with their bills ended. Nothing is taken or paid until they were read again
function Debtors.unsure(debtor)
    debtor.stale = os.time()
    tick()
end

Payments.changed = function(person)
    aside(function()
        local debtor = byUid[person.uid]
        local ok, problem = pcall(Debtors.reload, person)
        if not ok then
            if debtor then
                Debtors.unsure(debtor)
            end
            error(problem, 0)
        end
    end)
end

--@ Coming and going

--@ Reads the bills of several players with two queries
---@param ids table<integer, integer> { [playerId] = number of the visit }
local function readAll(ids)
    local players, here, identifiers = {}, {}, {}
    dirty = {}
    local function over(playerId)
        if coming[playerId] == ids[playerId] then
            coming[playerId] = nil
        end
    end
    for playerId in pairs(ids) do
        local player = Config.FrameworkPlayer(playerId)
        if player then
            players[#players + 1], here[player.identifier] = player, playerId
            identifiers[#identifiers + 1], dirty[player.identifier] = player.identifier, false
        else
            over(playerId)
        end
    end
    if #players == 0 then
        return
    end
    Payments.join(players)
    local rows = {}
    for _, bill in ipairs(Config.DatabaseOpenBills(identifiers)) do
        rows[bill.identifier] = rows[bill.identifier] or {}
        table.insert(rows[bill.identifier], bill)
    end
    local start = os.time() + collect.join
    for identifier, playerId in pairs(here) do
        local list, player = rows[identifier], Config.FrameworkPlayerOf(identifier)
        --@ Something about their bills changed while this was read, so they stay in the list and are read again
        if not dirty[identifier] or not player then
            if list and player and player.source == playerId then
                put(People.known(playerId, list[1].uid, identifier, list[1].owner_name), playerId, list, start)
            end
            over(playerId)
            show(playerId)
        end
    end
end

local function gather()
    if reading then
        return
    end
    reading = true
    CreateThread(function()
        while next(coming) do
            Wait(GATHER)
            local ids, count = {}, 0
            for playerId, visit in pairs(coming) do
                ids[playerId], count = visit, count + 1
                if count == TOGETHER then
                    break
                end
            end
            local ok, problem = pcall(readAll, ids)
            dirty = {}
            if not ok then
                Console.error("bills", "the bills of %d players could not be read, they are tried again: %s", count, tostring(problem))
                Wait(AGAIN * 1000)
            end
        end
        reading = false
    end)
end

function Debtors.join(playerId)
    visits = visits + 1
    coming[playerId] = visits
    if ready then
        gather()
    end
end

function Debtors.leave(playerId)
    coming[playerId] = nil
    local debtor = byPlayer[playerId]
    if not debtor then
        return
    end
    drop(debtor)
    aside(saveTime, debtor)
    --@ Who leaves does not accept it
    for _, bill in pairs(debtor.bills) do
        if bill.state == Bill.ASKED and Debtors.expired then
            aside(Debtors.expired, debtor, bill)
        end
    end
end

--@ Money came in from somewhere. More of it in the next seconds counts as one
function Debtors.income(playerId, account, amount)
    local debtor = byPlayer[playerId]
    if not debtor or debtor.income or not features.collect or not features.collect.income then
        return
    end
    if (account == book.names.money or account == book.names.bank) and (tonumber(amount) or 0) > 0 then
        debtor.income = os.time() + collect.income
    end
end

--@ The server stops: what is left of the time of everybody. Nothing goes on after the first answer, so everything is sent at once
function Debtors.save()
    local list = {}
    for _, debtor in pairs(byUid) do
        timeOf(debtor, list)
    end
    for from = 1, #list, TOGETHER do
        local some = table.move(list, from, math.min(#list, from + TOGETHER - 1), 1, {})
        Citizen.CreateThreadNow(function()
            local ok, problem = pcall(Config.DatabaseLeft, some)
            if not ok then
                Console.error("bills", "the time of %d bills could not be saved: %s", #some, tostring(problem))
            end
        end)
    end
end

function Debtors.start()
    ready = true
    gather()
end

function Debtors.ready()
    return ready
end

--@ A bill as other scripts and hooks get it
---@param person table who has to pay it
function Debtors.shown(bill, person)
    local agency, reasons = book.agency(bill.agency), {}
    for i, line in ipairs(bill.lines) do
        local template = agency and line[1] and agency.byCode[line[1]]
        reasons[i] = { code = line[1] or nil, label = template and template.label or line[1] or line[3], amount = line[2] }
    end
    return {
        id = bill.id, kind = Bill.KINDS[bill.kind], agency = bill.agency ~= "" and bill.agency or nil, amount = bill.amount, paid = bill.paid, owed = Bill.isOpen(bill) and Split.owed(bill) or 0,
        state = Bill.STATES[bill.state], player = person and person.identifier, issuer = bill.issuer_name, reasons = reasons, note = bill.note ~= "" and bill.note or nil,
        created = bill.created, closed = bill.closed ~= 0 and bill.closed or nil, left = Bill.isOpen(bill) and (bill.due and Grace.left(bill.due, os.time()) or bill.left) or nil,
    }
end

return Debtors
