BillDesk = {}

--@ The windows. The server decides again with every request, the client only shows what it was told

local Desk, Debtors, Collect, Write, Court, Days, Office = BillDesk, BillDebtors, BillCollect, BillWrite, BillCourt, BillDays, BillOffice
local Bill, Split, Dispute, People, Wire = BillBill, BillSplit, BillDispute, BillPeople, BillWire

local book <const> = Debtors.book
local features <const> = book.features
local PAGE <const> = math.max(5, math.min(60, math.tointeger(Config.History.page) or 20))
local AMOUNT_MOST <const> = math.tointeger(Config.AmountMost) or 100000000
--@ Answers that are kept, so a request that is sent twice is not done twice
local ANSWERS <const> = 8

--@ { [playerId] = { window, answers, order } }
local sessions = {}
local soon = {}

local function odd(playerId, what, value)
    Config.FrameworkFlag(playerId, ("%s: %s"):format(what, tostring(value)))
end

local function reply(playerId, name, ...)
    TriggerClientEvent("raven_billing:" .. name, playerId, ...)
end

--@ Set by server/admin.lua: the window of staff is not open any more
Desk.left = function() end

--@ What is sent

function Desk.row(bill)
    local agency, now, lines = book.agency(bill.agency), os.time(), {}
    for i, line in ipairs(bill.lines) do
        local template = agency and line[1] and agency.byCode[line[1]]
        lines[i] = { template and template.index or line[1] or line[3], line[2] }
    end
    local left = nil
    if bill.state == Bill.ASKED then
        left = bill.answer and math.max(0, bill.answer - now) or 0
    elseif Bill.isOpen(bill) then
        left = bill.due and math.max(0, bill.due - now) or bill.left
    end
    return {
        id = bill.id, kind = bill.kind, agency = agency and agency.index or bill.agency ~= "" and bill.agency or nil, amount = bill.amount, paid = bill.paid, state = bill.state, left = left,
        issuer = bill.issuer_name, x = bill.x ~= 0 and bill.x or nil, y = bill.y ~= 0 and bill.y or nil, created = bill.created, lines = lines, note = bill.note ~= "" and bill.note or nil,
        closed = bill.closed ~= 0 and bill.closed or nil, how = bill.how ~= 0 and bill.how or nil, held = (bill.held or 0) > 0 and bill.held or nil,
        argue = Dispute.left(bill, now, features.dispute), fight = (bill.fight or 0) > 0 and bill.fight or nil, verdict = bill.verdict ~= "" and bill.verdict or nil,
        plan = bill.plan and Bill.isOpen(bill) or nil, fee = (bill.fee or 0) > 0 and bill.fee or nil,
    }
end

--@ The instalments as they are sent: { left, seconds until the next one, how much it is }
local function planRow(debtor)
    local plan = Debtors.plan(debtor)
    return plan and { plan.left, math.max(0, plan.next - os.time()), plan.amount } or false
end

local function openRows(debtor)
    local list = {}
    for _, bill in pairs(debtor and debtor.bills or {}) do
        list[#list + 1] = bill
    end
    table.sort(list, function(a, b)
        return a.id > b.id
    end)
    for i, bill in ipairs(list) do
        list[i] = Wire.bills.pack(Desk.row(bill))
    end
    return list
end

---@param before integer 0 for the newest
local function history(person, before)
    if not features.history or not person then
        return {}, false
    end
    local rows = Config.DatabaseHistory(person.uid, before, PAGE + 1)
    local more = #rows > PAGE
    rows[PAGE + 1] = nil
    for i, bill in ipairs(rows) do
        rows[i] = Wire.bills.pack(Desk.row(bill))
    end
    return rows, more
end

local function moneyOf(player)
    return player.money(book.names.money), player.money(book.names.bank)
end

local function personOf(player)
    local debtor = Debtors.of(player.source)
    if debtor then
        return debtor.person
    end
    local known = Config.DatabasePerson(player.identifier)
    return known and { uid = known.uid, identifier = player.identifier } or nil
end

--@ The bills of a player as they are now, for the window that is open. Several changes in a moment go out once
local function refresh(playerId)
    if soon[playerId] then
        return
    end
    soon[playerId] = true
    CreateThread(function()
        Wait(50)
        soon[playerId] = nil
        local session, player = sessions[playerId], Config.FrameworkPlayer(playerId)
        if session and player and session.window == Wire.WINDOWS.bills then
            local cash, bank = moneyOf(player)
            reply(playerId, "bills", openRows(Debtors.of(playerId)), cash, bank, planRow(Debtors.of(playerId)))
        end
    end)
end

Debtors.show = function(playerId)
    if sessions[playerId] then
        refresh(playerId)
    end
end

--@ Money of a player changed. Nobody who has no window open costs more than this look
function Desk.money(playerId)
    if sessions[playerId] then
        refresh(playerId)
    end
end

--@ Opening

local opens = {}

function opens.bills(_, player)
    local person = personOf(player)
    local cash, bank = moneyOf(player)
    local rows, more = history(person, 0)
    local accounts = {}
    if features.accounts and features.accounts.self and features.pay and features.pay.choose and Debtors.count(Debtors.of(player.source)) > 0 then
        accounts = Wire.accounts.packAll(Collect.accounts(player.source))
    end
    return true, { openRows(Debtors.of(player.source)), cash, bank, rows, more, accounts, planRow(Debtors.of(player.source)) }
end

function opens.office(playerId)
    return Office.open(playerId)
end

--@ The disputes of an agency changed: everybody who has the window open sees it
Court.changed = function(name)
    CreateThread(function()
        local readers = {}
        for playerId, session in pairs(sessions) do
            if session.window == Wire.WINDOWS.office then
                local who = Office.reader(playerId)
                if who and who.agency.name == name then
                    readers[playerId] = who
                end
            end
        end
        if next(readers) == nil then
            return
        end
        local agency = book.agency(name)
        local ok, list = pcall(Office.disputes, agency)
        for playerId, who in pairs(ok and list and readers or {}) do
            local uid = People.here(who.player).uid
            if sessions[playerId] then
                reply(playerId, "disputes", Office.packDisputes(list, agency, uid))
            end
        end
    end)
end

function opens.pad(playerId)
    local who, why = Write.writer(playerId)
    if not who then
        return false, why
    end
    if Config.NeedsItem and #RavenThings.listOf(Config.Items.pad) > 0 and not Config.FrameworkHas(playerId, RavenThings.listOf(Config.Items.pad)) then
        return false, "needs_pad"
    end
    return true, { who.agency.index, who.grade }
end

local function near(playerId, point)
    local ped = GetPlayerPed(playerId)
    if not ped or ped == 0 then
        return false
    end
    local at = GetEntityCoords(ped)
    for _, coords in ipairs(point.points) do
        if #(at - vector3(coords.x, coords.y, coords.z)) <= point.radius + Config.DistanceSlack then
            return true
        end
    end
    return false
end

---@param index integer A place of Wire.WINDOW
---@return boolean ok
function Desk.open(playerId, index)
    local name = Wire.WINDOW[index]
    local player = Config.FrameworkPlayer(playerId)
    if not player or not name then
        return false
    end
    if not Config.UseWhileDead and RavenHooks.ask("IsDead", false, playerId) then
        return false
    end
    if not Debtors.known(playerId) then
        Config.FrameworkNotify(playerId, "not_ready", "error")
        return false
    end
    local ok, done, what = pcall(opens[name], playerId, player)
    if not ok then
        Console.error("windows", "%s for %d: %s", name, playerId, tostring(done))
        done, what = false, "database"
    end
    if not done then
        Config.FrameworkNotify(playerId, what, "error")
        return false
    end
    Desk.left(playerId)
    sessions[playerId] = { window = index, answers = {}, order = {} }
    reply(playerId, "window", index, what)
    return true
end

--@ Another window takes the place of ours
function Desk.away(playerId)
    sessions[playerId] = nil
end

Config.FrameworkEvent("raven_billing:open", function(playerId, index, place)
    if math.type(index) ~= "integer" or not Wire.WINDOW[index] then
        return odd(playerId, "open", index)
    end
    if place ~= nil then
        local point = book.points[place]
        if not point or point.window ~= Wire.WINDOW[index] then
            return odd(playerId, "place", place)
        end
        if not near(playerId, point) then
            return
        end
        local player = Config.FrameworkPlayer(playerId)
        if not player or not RavenThings.jobOk(point.jobs, player.job, player.grade) then
            return Config.FrameworkNotify(playerId, "no_access", "error")
        end
    elseif type(Config.Open) == "table" and Config.Open[Wire.WINDOW[index]] == false then
        return Config.FrameworkNotify(playerId, "no_access", "error")
    end
    Desk.open(playerId, index)
end)

Config.FrameworkEvent("raven_billing:close", function(playerId)
    sessions[playerId] = nil
    Desk.left(playerId)
end, nil, true)

--@ Requests

local does = {}

local function idOf(playerId, value)
    if math.type(value) ~= "integer" or value < 1 then
        odd(playerId, "bill", value)
        return nil
    end
    return value
end

local function sourceOk(playerId, from)
    if from == nil then
        return true
    end
    if math.type(from) ~= "integer" and type(from) ~= "string" or not features.pay.choose then
        odd(playerId, "from", from)
        return false
    end
    return true
end

function does.pay(playerId, id, amount, from)
    id = idOf(playerId, id)
    if not id or not features.pay or not sourceOk(playerId, from) then
        return false, "refused"
    end
    if amount ~= nil then
        amount = Bill.amount(amount, AMOUNT_MOST)
        if not amount then
            return false, "bad_amount"
        end
        local debtor = Debtors.of(playerId)
        local bill = debtor and debtor.bills[id]
        if not features.pay.part and bill and amount < Split.owed(bill) then
            odd(playerId, "part", amount)
            return false, "refused"
        end
    end
    return Collect.pay(playerId, id, amount, from)
end

function does.payAll(playerId, from)
    if not features.pay or not features.pay.all or not sourceOk(playerId, from) then
        return false, "refused"
    end
    return Collect.pay(playerId, nil, nil, from)
end

function does.accept(playerId, id)
    id = idOf(playerId, id)
    if not id then
        return false, "refused"
    end
    return Write.accept(playerId, id, true)
end

function does.decline(playerId, id)
    id = idOf(playerId, id)
    if not id then
        return false, "refused"
    end
    return Write.accept(playerId, id, false)
end

function does.issue(playerId, kind, targetId, lines, note)
    local ok, why, extra, cheat = Write.issue(playerId, kind, targetId, lines, note)
    if cheat then
        odd(playerId, "issue", why)
    end
    return ok, why, extra
end

function does.dispute(playerId, id, text)
    id = idOf(playerId, id)
    local player = Config.FrameworkPlayer(playerId)
    if not id or not player or not features.dispute then
        return false, "refused"
    end
    local person = personOf(player)
    if not person then
        odd(playerId, "dispute", id)
        return false, "bill_gone"
    end
    local ok, why, extra, cheat = Court.open(person, playerId, id, text)
    if cheat then
        odd(playerId, "dispute", id)
    end
    return ok, why, extra
end

---@param id integer 0 is everything
function does.plan(playerId, id, count, from)
    if math.type(id) ~= "integer" or id < 0 or not features.pay or not sourceOk(playerId, from) then
        return false, "refused"
    end
    return Collect.plan(playerId, id > 0 and id or nil, count, from)
end

function does.judge(playerId, id, verdict, amount, text)
    id = idOf(playerId, id)
    if not id or math.type(verdict) ~= "integer" then
        return false, "refused"
    end
    return Office.judge(playerId, id, verdict, amount, text)
end

local reads = {}

function reads.debtors(playerId, from)
    local who = Office.reader(playerId)
    if not who or math.type(from) ~= "integer" or from < 0 or from > 5000 then
        return {}, false
    end
    return Office.debtors(who.agency, from)
end

function reads.history(playerId, before)
    local player = Config.FrameworkPlayer(playerId)
    if math.type(before) ~= "integer" or before < 0 or not player then
        return {}, false
    end
    return history(personOf(player), before)
end

function reads.near(playerId, ids)
    local who = Write.writer(playerId)
    if not who or type(ids) ~= "table" then
        return {}
    end
    return Wire.people.packAll(Write.near(playerId, who, ids))
end

--@ Which window a request belongs to
local WINDOW_OF <const> = {
    pay = "bills", payAll = "bills", accept = "bills", decline = "bills", dispute = "bills", plan = "bills", history = "bills",
    issue = "pad", near = "pad", judge = "office", debtors = "office",
}
--@ Not a mistake of the player: something is still on its way
local WAITS <const> = { pay_waits = true, cancel_waits = true }

local function guarded(name, run, ...)
    local result = table.pack(pcall(run, ...))
    if not result[1] then
        Console.error("windows", "%s: %s", name, tostring(result[2]))
        return false, "database"
    end
    return table.unpack(result, 2, result.n)
end

local function keep(session, request, answer)
    session.answers[request] = answer
    session.order[#session.order + 1] = request
    if #session.order > ANSWERS then
        session.answers[table.remove(session.order, 1)] = nil
    end
end

Config.FrameworkEvent("raven_billing:do", function(playerId, request, what, ...)
    local name = math.type(what) == "integer" and Wire.DO[what]
    if math.type(request) ~= "integer" or not name then
        return odd(playerId, "do", what)
    end
    local session = sessions[playerId]
    if not session or Wire.WINDOW[session.window] ~= WINDOW_OF[name] then
        return
    end
    local before = session.answers[request]
    if before == true then
        return
    elseif before then
        return reply(playerId, "answer", request, table.unpack(before, 1, before.n))
    end
    keep(session, request, true)
    local ok, answer, extra = guarded(name, does[name], playerId, ...)
    local result = ok and table.pack(true, answer) or table.pack(false, Config.FrameworkMessage(answer or "refused", WAITS[answer] and "info" or "error", extra))
    if session.answers[request] then
        session.answers[request] = result
    end
    if sessions[playerId] == session then
        return reply(playerId, "answer", request, table.unpack(result, 1, result.n))
    end
    --@ The window is gone, the player still wants to know
    if not ok then
        Config.FrameworkNotify(playerId, answer or "refused", "error", extra)
    end
end, 40)

Config.FrameworkEvent("raven_billing:read", function(playerId, request, what, ...)
    local name = math.type(what) == "integer" and Wire.READ[what]
    if math.type(request) ~= "integer" or not name then
        return odd(playerId, "read", what)
    end
    local session = sessions[playerId]
    if not session or Wire.WINDOW[session.window] ~= WINDOW_OF[name] then
        return
    end
    reply(playerId, "answer", request, true, guarded(name, reads[name], playerId, ...))
end, 40)

for _, name in ipairs({ "raven_billing:create", "raven_billing:setPaid" }) do
    Config.FrameworkDecoy(name)
end

--@ Another job: what belongs to the old one closes
function Desk.job(playerId)
    local session = sessions[playerId]
    if session and (session.window == Wire.WINDOWS.pad and not Write.writer(playerId) or session.window == Wire.WINDOWS.office) then
        sessions[playerId] = nil
        reply(playerId, "shut")
    end
end

function Desk.leave(playerId)
    sessions[playerId], soon[playerId] = nil, nil
end

--@ A text for another script, with the sign of the money
local function textOf(key, ...)
    local text = Config.Locale[key]:gsub("%$", function()
        return Config.Currency
    end)
    return text:format(...)
end

--@ Whether money may leave a player, see Config.Features.guard. Or whether they get no vehicle or can not trade, see garage and shops
---@param amount integer|string|nil the money, or the name of the shop
---@return boolean blocked, string|nil text
function Desk.blocks(playerId, act, amount)
    if act == "garage" or act == "shops" then
        local player = features[act] and playerId and Config.FrameworkPlayer(playerId)
        local blocked, owed, days
        if player then
            blocked, owed, days = Days.blocks(player, act, amount)
        end
        if not blocked then
            return false
        end
        return true, owed and textOf("blocked_" .. act, owed, days) or Config.Locale.not_ready
    end
    --@ Savings are not in what a player has below, so taking some of them away leaves that as it is
    local guard, saved = features.guard, act == "savings"
    if not guard or guard[saved and "bank" or act] ~= true or act == "given" then
        return false
    end
    local player = playerId and Config.FrameworkPlayer(playerId)
    if not player then
        return false
    end
    --@ Until their bills were read nobody knows what they owe
    if not Debtors.known(playerId) then
        return true, Config.Locale.not_ready
    end
    local debt = Debtors.debt(Debtors.of(playerId))
    if debt < 1 then
        return false
    end
    local cash, bank = moneyOf(player)
    if Split.mayLeave(cash + bank, saved and 0 or math.max(0, math.floor(tonumber(amount) or 0)), debt) then
        return false
    end
    return true, textOf("owes_first", debt)
end

return Desk
