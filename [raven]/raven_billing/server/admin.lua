BillAdmin = {}

--@ The window of staff: the bills of anybody, also of people who are away. Writing, changing and cancelling them and forgiving what
--@ somebody owes, each with a reason and the name of whoever did it. Whoever asks needs the ace of the command, and it is checked
--@ again with every request

local Admin, Desk, Debtors, Cancel, Write, Court, People = BillAdmin, BillDesk, BillDebtors, BillCancel, BillWrite, BillCourt, BillPeople
local Bill, Search, Wire = BillBill, BillSearch, BillWire

local book <const> = Debtors.book
local features <const> = book.features
local rule <const> = features.staff

local COMMAND <const> = type(Config.Admin) == "table" and type(Config.Admin.window) == "string" and Config.Admin.window ~= "" and Config.Admin.window or nil
--@ The ace when only the export opens the window
local ACE <const> = "command." .. (COMMAND or "billadmin")
local PAGE <const> = math.max(5, math.min(60, math.tointeger(Config.History.page) or 20))
local FOUND_MOST <const> = 30
local REASON_MOST <const> = 120
local AMOUNT_MOST <const> = math.tointeger(Config.AmountMost) or 100000000
local BILL_MOST <const>, LETTERS_MOST <const> = 4294967295, 64
--@ Bills of one person that are cleared at once, the button can be used again
local CLEAR_MOST <const> = 100
local WRITERS_MOST <const>, WRITER_DAYS <const>, DAY <const>, KEEP <const> = 60, 30, 86400, 45

--@ Who has the window open: { who, last = number of the last request, busy = something is being changed }
local open = {}
--@ Who had it since they joined. A late request of theirs is no cheating, also when the right is gone
local had = {}
local writers = nil

--@ The native answers 1 and not true
local function may(playerId)
    return IsPlayerAceAllowed(playerId, ACE) and true or false
end

local function odd(playerId, what)
    Config.FrameworkFlag(playerId, ("staff: %s"):format(tostring(what)))
end

--@ Reading

--@ Whoever has this identifier, without writing down that somebody looked
---@return table|nil person { uid = nil when they never had a bill, identifier, name, id }
local function personOf(identifier)
    if type(identifier) ~= "string" or identifier == "" or #identifier > LETTERS_MOST then
        return nil
    end
    local player, row = Config.FrameworkPlayerOf(identifier), Config.DatabasePerson(identifier)
    if not player and not row and not Config.DatabaseKnows(identifier) then
        return nil
    end
    return { uid = row and row.uid, identifier = identifier, name = player and player.name() or row and row.name or "", id = player and player.source or nil }
end

--@ With the name of whoever changed it, and the time that is left as it is known in memory
---@param rows table[]
local function pack(rows, uid)
    local judges, known, debtor = {}, {}, uid and Debtors.ofPerson(uid)
    for _, bill in ipairs(rows) do
        if bill.judge > 0 and not known[bill.judge] then
            known[bill.judge], judges[#judges + 1] = true, bill.judge
        end
    end
    local names, out = Config.DatabaseNames(judges), {}
    for i, bill in ipairs(rows) do
        local live = debtor and debtor.bills[bill.id]
        bill.due, bill.answer = live and live.due, live and live.answer
        local row = Desk.row(bill)
        row.argue, row.by, row.why = nil, names[bill.judge], bill.why ~= "" and bill.why or nil
        out[i] = Wire.bills.pack(row)
    end
    return out
end

---@return table[] rows, boolean more
local function olderOf(person, before)
    if not person.uid then
        return {}, false
    end
    local rows = Config.DatabaseHistory(person.uid, before, PAGE + 1)
    local more = #rows > PAGE
    rows[PAGE + 1] = nil
    return rows, more
end

local function has(rows, id)
    for _, row in ipairs(rows) do
        if row.id == id then
            return true
        end
    end
    return false
end

---@param id integer|nil A bill of theirs that has to be in the answer, also when it is on none of its pages
---@return boolean ok, table|string person or why, table[] open, table[] older, boolean more, table[]|nil one
local function look(identifier, id)
    local person = personOf(identifier)
    if not person then
        return false, "bad_player"
    end
    local rows = person.uid and Config.DatabaseOpenBills({ identifier }) or {}
    local older, more = olderOf(person, 0)
    local bill = id and not has(rows, id) and not has(older, id) and Config.DatabaseBill(id)
    local one = bill and bill.uid == person.uid and pack({ bill }, person.uid) or nil
    return true, { person.identifier, person.name, person.id }, pack(rows, person.uid), pack(older, person.uid), more, one
end

---@return table[] rows, boolean more
local function find(value)
    local want = Search.read(value)
    if not want then
        return {}, false
    end
    local exact, bills = {}, {}
    local function add(identifier, bill)
        if identifier and bills[identifier] == nil then
            exact[#exact + 1], bills[identifier] = identifier, bill or false
        end
    end
    local bill = want.bill and Config.DatabaseBill(want.bill)
    local owner = bill and Config.DatabasePersonOf(bill.uid)
    add(owner and owner.identifier, want.bill)
    local player = want.id and Config.FrameworkPlayer(want.id)
    add(player and player.identifier)
    add(want.name and personOf(want.text) and want.text)
    local rows = Config.DatabaseFind(want.name, exact, FOUND_MOST + 1)
    local more, seen = #rows > FOUND_MOST, {}
    rows[FOUND_MOST + 1] = nil
    for _, row in ipairs(rows) do
        seen[row.identifier] = true
    end
    --@ Whoever never had a bill is in no table of ours
    for _, identifier in ipairs(exact) do
        if not seen[identifier] then
            table.insert(rows, 1, { identifier = identifier, name = "", count = 0, owed = 0 })
        end
    end
    for _, row in ipairs(rows) do
        local here = Config.FrameworkPlayerOf(row.identifier)
        row.id, row.name, row.bill = here and here.source, here and here.name() or row.name, bills[row.identifier] or nil
    end
    return rows, more
end

local function writersNow()
    if not rule.writers then
        return false
    elseif writers and os.time() - writers.at < KEEP then
        return writers.rows
    end
    --@ "" are the bills of staff
    local names = { "" }
    for _, agency in ipairs(book.agencies) do
        names[#names + 1] = agency.name
    end
    local rows = Config.DatabaseWriters(names, os.time() - WRITER_DAYS * DAY, WRITERS_MOST)
    for _, row in ipairs(rows) do
        local agency = book.agency(row.agency)
        row.agency = agency and agency.index or nil
    end
    writers = { at = os.time(), rows = Wire.writers.packAll(rows) }
    return writers.rows
end

--@ Requests

local asks = {}
--@ These change something, one after the other for each of the staff
local CHANGES <const> = { write = true, edit = true, cancel = true, clear = true }

function asks.find(_, text)
    local rows, more = find(text)
    return true, Wire.found.packAll(rows), more
end

---@param id integer|nil the bill that was looked for
function asks.look(_, identifier, id)
    return look(identifier, math.type(id) == "integer" and id > 0 and id <= BILL_MOST and id or nil)
end

--@ With the name in it, because the window may show somebody else by now than who was asked for last
function asks.older(_, identifier, before)
    if math.type(before) ~= "integer" or before < 0 then
        return false, "refused"
    end
    local person = personOf(identifier)
    if not person then
        return false, "bad_player"
    end
    local rows, more = olderOf(person, before)
    return true, pack(rows, person.uid), more
end

---@return integer|nil id, string|nil text, string|nil why
local function wanted(id, reason)
    local text = Bill.text(reason, REASON_MOST)
    if math.type(id) ~= "integer" or id < 1 or id > BILL_MOST then
        return nil, nil, "refused"
    elseif not text then
        return nil, nil, "say_why"
    end
    return id, text
end

--@ The leaders of the agency may be looking at a dispute of this bill
local function shown(id)
    local bill = Court.changed and Config.DatabaseBill(id)
    if bill and bill.agency ~= "" and bill.fight > 0 then
        Court.changed(bill.agency)
    end
end

function asks.write(session, identifier, amount, reason, index)
    local text = Bill.text(reason, REASON_MOST)
    local agency = index ~= nil and book.agencies[index] or nil
    if index ~= nil and not agency then
        return false, "refused"
    elseif not Bill.amount(amount, AMOUNT_MOST) then
        return false, "bad_amount"
    elseif not text then
        return false, "say_why"
    end
    local person = personOf(identifier) and People.find(identifier)
    if not person then
        return false, "bad_player"
    end
    local ok, answer = Write.create(person, { kind = "admin", amount = amount, reason = text, agency = agency and agency.name }, session.who)
    if ok then
        Console.staff("bills", "%s wrote bill %d over %s%d for %s", session.who.name, answer, Config.Currency, amount, identifier)
    end
    return ok, answer, identifier
end

function asks.edit(session, id, amount, reason)
    local bill, text, why = wanted(id, reason)
    if not bill then
        return false, why
    elseif not Bill.amount(amount, AMOUNT_MOST) then
        return false, "bad_amount"
    end
    local ok, answer = Cancel.price(id, amount, text, session.who)
    if ok then
        Console.staff("bills", "%s changed bill %d to %s%d, %s%d go back to the player", session.who.name, id, Config.Currency, amount, Config.Currency, answer)
        shown(id)
    end
    return ok, answer, nil, id
end

function asks.cancel(session, id, reason)
    local bill, text, why = wanted(id, reason)
    if not bill then
        return false, why
    end
    local ok, answer = Cancel.run(id, text, session.who)
    if ok then
        Console.staff("bills", "%s cancelled bill %d, %s%d go back to the player", session.who.name, id, Config.Currency, answer)
        shown(id)
    end
    return ok, answer, nil, id
end

function asks.clear(session, identifier, reason)
    local text = Bill.text(reason, REASON_MOST)
    if not text then
        return false, "say_why"
    end
    local ok, answer = Admin.clear(identifier, text, session.who)
    return ok, answer, identifier
end

--@ Nothing of what somebody owes has to be paid any more. What was paid stays paid
---@param who table { playerId, person, name }
---@return boolean ok, integer|string how much that is, or why
function Admin.clear(identifier, reason, who)
    local person = personOf(identifier)
    if not person then
        return false, "bad_player"
    end
    local sum, count, problem = 0, 0, nil
    local quiet = { playerId = who.playerId, person = who.person, name = who.name, quiet = true }
    for _, bill in ipairs(person.uid and Config.DatabaseOpenBills({ identifier }) or {}) do
        if bill.state ~= Bill.TURNING and count < CLEAR_MOST then
            local worked, ok, answer = pcall(Cancel.forgive, bill.id, reason, quiet)
            if not worked then
                Console.error("staff", "bill %d: %s", bill.id, tostring(ok))
                ok, answer = false, "database"
            end
            if ok then
                sum, count = sum + answer, count + 1
                shown(bill.id)
            else
                problem = answer
            end
        end
    end
    if count == 0 then
        return false, problem or "nothing_owed"
    end
    Console.staff("bills", "%s cleared %d bills of %s, %s%d", who.name, count, identifier, Config.Currency, sum)
    local player = Config.FrameworkPlayerOf(identifier)
    if player then
        Config.FrameworkNotify(player.source, "debts_cleared", "success", sum)
    end
    return true, sum
end

--@ People like the window finds them, for another script
---@return table[] { { player = identifier, name, source = when they are here, count, owed, bill }, ... }
function Admin.find(text)
    local out = {}
    for i, row in ipairs((find(text))) do
        out[i] = { player = row.identifier, name = row.name, source = row.id, count = row.count, owed = row.owed, bill = row.bill }
    end
    return out
end

--@ Opens the window for somebody who may use it
---@return boolean ok, string|nil why
function Admin.open(playerId)
    if not rule then
        return false, "not_here"
    end
    local player = playerId and Config.FrameworkPlayer(playerId)
    if not player or not may(playerId) then
        return false, "no_access"
    elseif not Debtors.ready() then
        return false, "not_ready"
    end
    local person = People.here(player)
    local rows = writersNow()
    Desk.away(playerId)
    open[playerId] = { who = { playerId = playerId, person = person, name = ("%s, %s"):format(person.name, person.identifier) }, last = 0 }
    had[playerId] = true
    TriggerClientEvent("raven_billing:admin", playerId, rows)
    return true
end

if not rule then
    return Admin
end

local function shut(playerId)
    open[playerId] = nil
    TriggerClientEvent("raven_billing:shut", playerId)
end

Desk.left = function(playerId)
    open[playerId] = nil
end

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    open[tonumber(playerId)], had[tonumber(playerId)] = nil, nil
end)

local WAITS <const> = { cancel_waits = true }

local function answer(playerId, request, ok, ...)
    TriggerClientEvent("raven_billing:answer", playerId, request, ok, ...)
end

--@ What the window gets after a change: the answer, and everything about the person as it is now
---@param identifier string|nil nil is whoever has the bill
---@param id integer|nil the bill that changed
local function after(value, identifier, id)
    local result = table.pack(pcall(function()
        local bill = not identifier and Config.DatabaseBill(id)
        local owner = bill and Config.DatabasePersonOf(bill.uid)
        return look(identifier or owner and owner.identifier, id)
    end))
    if result[1] and result[2] then
        return true, value, table.unpack(result, 3, result.n)
    elseif not result[1] then
        Console.error("staff", "%s", tostring(result[2]))
    end
    --@ It is done, so a database that fails now does not make it a no
    return true, value
end

Config.FrameworkEvent("raven_billing:staff", function(playerId, request, what, ...)
    local name = math.type(what) == "integer" and Wire.STAFF[what]
    if math.type(request) ~= "integer" or not name then
        return odd(playerId, what)
    end
    local session = open[playerId]
    if not session then
        --@ Only the server opens this window
        if not had[playerId] and not may(playerId) then
            return odd(playerId, name)
        end
        return TriggerClientEvent("raven_billing:shut", playerId)
    end
    if not may(playerId) then
        shut(playerId)
        return Config.FrameworkNotify(playerId, "no_access", "error")
    end
    --@ The same request a second time does nothing
    if request <= session.last then
        return
    end
    session.last = request
    if CHANGES[name] and not rule[name] then
        return answer(playerId, request, false, Config.FrameworkMessage("not_here", "error"))
    elseif CHANGES[name] and session.busy then
        return answer(playerId, request, false, Config.FrameworkMessage("busy", "error"))
    end
    session.busy = CHANGES[name] or session.busy
    local result = table.pack(pcall(asks[name], session, ...))
    if CHANGES[name] then
        session.busy = nil
    end
    if not result[1] then
        Console.error("staff", "%s: %s", name, tostring(result[2]))
        result = table.pack(true, false, "database")
    end
    local ok, why = result[2], result[3]
    if open[playerId] ~= session then
        --@ The window is gone, they still want to know
        return CHANGES[name] and not ok and Config.FrameworkNotify(playerId, why or "refused", "error")
    end
    if not ok then
        return answer(playerId, request, false, Config.FrameworkMessage(why or "refused", WAITS[why] and "info" or "error"))
    elseif CHANGES[name] then
        return answer(playerId, request, after(why, result[4], result[5]))
    end
    answer(playerId, request, table.unpack(result, 2, result.n))
end, nil, true)

if COMMAND then
    RegisterCommand(COMMAND, function(playerId)
        if playerId == 0 then
            return Console.reply("%s", Config.Locale.only_game)
        end
        CreateThread(function()
            local worked, ok, why = pcall(Admin.open, playerId)
            if not worked then
                Console.error("staff", "%s", tostring(ok))
                ok, why = false, "database"
            end
            if not ok then
                Config.FrameworkNotify(playerId, why, "error")
            end
        end)
    end, true)
end

return Admin
