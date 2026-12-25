BillWindow = {}

--@ The page. It gets words and labels from here and sends back what the player wants

local Window, Wire, Bill, Issue, Dispute = BillWindow, BillWire, BillBill, BillIssue, BillDispute
local L <const> = Config.Locale
--@ $%s in a text is an amount of money, with the sign of the config
for key, text in pairs(L) do
    if type(text) == "string" then
        L[key] = text:gsub("%$%%s", function()
            return tostring(Config.Currency):gsub("%%", "%%%%") .. "%s"
        end)
    end
end
local ANSWER_MS <const> = 30000
--@ How often the pad looks who is close, and how many it asks the server about at most
local NEAR_MS <const>, NEAR_MOST <const> = 700, 16

--@ The same as in server/dispute.lua
local LETTERS <const> = math.max(20, math.min(250, math.tointeger(Config.DisputeMost) or 200))

--@ { name, place, agency, grade } while a window is open
local open = nil
--@ Requests the server has not answered yet: { [number] = cb }
local waiting, last = {}, 0

--@ main.lua fills these in
Window.book = nil
Window.read = function(...) end
Window.closed = function() end

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

--@ The key that closed the window would open the pause menu
local function holdPause()
    CreateThread(function()
        local stop = GetGameTimer() + 350
        while GetGameTimer() < stop do
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            Wait(0)
        end
    end)
end

---@return string|nil name "bills", "pad", "office" or "admin"
function Window.shown()
    return open and open.name
end

---@return string|nil name of the place of config.places.lua it was opened at
function Window.place()
    return open and open.place
end

--@ 25000 as 25,000
function Window.money(value)
    local digits = tostring(value)
    if math.type(value) ~= "integer" then
        return digits
    end
    local sign, rest = digits:match("^(%-?)(%d+)$")
    return sign .. rest:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function placeName(x, y)
    if not x or not y then
        return nil
    end
    local name = RavenHooks.ask("PlaceName", nil, x, y)
    return type(name) == "string" and name ~= "" and name or nil
end

--@ What a bill is called when no agency wrote it
local function senderOf(row)
    local agency = type(row.agency) == "number" and Window.book.agencies[row.agency] or nil
    if agency then
        return agency.label, agency
    end
    return type(row.agency) == "string" and row.agency or L.ui[Bill.KINDS[row.kind]] or "", nil
end

local function linesOf(row, sender, agency)
    local lines = {}
    for place, line in ipairs(row.lines or {}) do
        local template = agency and type(line[1]) == "number" and agency.templates[line[1]]
        lines[place] = { label = template and template.label or tostring(line[1] or sender), amount = line[2] }
    end
    return lines
end

local function billsOf(rows)
    local out = {}
    for i, row in ipairs(Wire.bills.unpackAll(rows or {})) do
        local sender, agency = senderOf(row)
        out[i] = {
            id = row.id, kind = Bill.KINDS[row.kind], sender = sender, amount = row.amount, paid = row.paid, held = row.held or 0, state = Bill.STATES[row.state], left = row.left,
            who = row.issuer, where = placeName(row.x, row.y), at = row.created, lines = linesOf(row, sender, agency), note = row.note, closed = row.closed, auto = row.how == Bill.AUTO,
            argue = row.argue, fight = Dispute.STATES[row.fight], verdict = row.verdict, plan = row.plan, fee = row.fee, by = row.by, why = row.why,
        }
    end
    return out
end

---@param plan table|false|nil { left, seconds, amount }
local function planOf(plan)
    return type(plan) == "table" and { left = plan[1], seconds = plan[2], amount = plan[3] } or false
end

local function look(name)
    local set = Config.Look or {}
    return { scale = tonumber(set.scale) or 1, side = set[name] or "center", top = set.slipTop == true, seconds = tonumber(set.slipSeconds) or 9 }
end

local function common(name)
    return {
        locale = L.ui, months = L.months, currency = Config.Currency, look = look(name), idle = tonumber(Config.IdleSeconds) or nil,
        most = Config.AmountMost,
    }
end

--@ Everybody who waits hears that nothing comes any more
local function drop()
    local left = waiting
    waiting = {}
    for _, cb in pairs(left) do
        cb({ ok = false })
    end
end

local function show(name, place, data)
    local again = open ~= nil
    if again then
        drop()
    end
    open = { name = name, place = place, agency = data.agency, grade = data.grade }
    local message = common(name)
    message.screen = name
    for key, value in pairs(data.page) do
        message[key] = value
    end
    send("open", message)
    if not again then
        SetNuiFocus(true, true)
    end
    RavenHooks.run("Opened", name)
end

function Window.bills(place, data)
    local features = Window.book.features
    local accounts = {}
    for i, account in ipairs(Wire.accounts.unpackAll(data[6] or {})) do
        accounts[i] = { number = tostring(account.number), name = account.name, balance = account.balance }
    end
    show("bills", place, { page = {
        bills = billsOf(data[1]), cash = data[2], bank = data[3], over = billsOf(data[4]), more = data[5] == true, accounts = accounts, order = Window.book.order,
        rules = {
            pay = features.pay ~= false, part = features.pay and features.pay.part, all = features.pay and features.pay.all, choose = features.pay and features.pay.choose,
            history = features.history ~= false, collect = features.collect ~= false and (features.collect.due or features.collect.income or features.collect.sweep),
            split = features.pay and features.plan and { least = features.plan.least, most = features.plan.most, seconds = features.plan.hours * 3600 } or false,
        },
        letters = LETTERS, plan = planOf(data[7]),
    } })
end

--@ Who is close, the nearest first. The server decides who really shows up
---@return integer[] ids, table<string, number> apart
local function close(distance)
    local me, mine = PlayerId(), GetEntityCoords(PlayerPedId())
    local list, apart = {}, {}
    for _, player in ipairs(GetActivePlayers()) do
        local ped = player ~= me and GetPlayerPed(player) or 0
        if ped ~= 0 then
            local meters = #(mine - GetEntityCoords(ped))
            if meters <= distance then
                list[#list + 1] = { id = GetPlayerServerId(player), meters = meters }
            end
        end
    end
    table.sort(list, function(a, b)
        return a.meters < b.meters
    end)
    local ids = {}
    for i = 1, math.min(#list, NEAR_MOST) do
        ids[i] = list[i].id
        apart[tostring(list[i].id)] = math.floor(list[i].meters * 10 + 0.5) / 10
    end
    return ids, apart
end

local function keyOf(ids)
    local sorted = {}
    for i, id in ipairs(ids) do
        sorted[i] = id
    end
    table.sort(sorted)
    return table.concat(sorted, ",")
end

--@ Asks the server and answers cb when it did
---@param shape fun(...): table What the page gets from the values of the server
local function ask(event, cb, shape, ...)
    last = last + 1
    local request = last
    waiting[request] = function(data, ...)
        cb(data or shape(...))
    end
    TriggerServerEvent(event, request, ...)
    SetTimeout(ANSWER_MS, function()
        if waiting[request] then
            waiting[request] = nil
            cb({ ok = false, text = L.database })
        end
    end)
end

--@ Runs only while the pad is open. The server is asked when somebody came or went, how far they are the client knows itself
local function watch(session)
    CreateThread(function()
        local known, told = nil, nil
        while open == session do
            local ids, apart = close(session.agency.distance)
            local key = keyOf(ids)
            if key ~= known then
                known = key
                if #ids == 0 then
                    send("people", { people = {} })
                else
                    ask("raven_billing:read", function(data)
                        if open ~= session or not data.ok then
                            return
                        end
                        send("people", { people = data.people })
                    end, function(rows)
                        return { ok = true, people = Wire.people.unpackAll(rows) }
                    end, Wire.READS.near, ids)
                end
            end
            local text = json.encode(apart)
            if text ~= told then
                told = text
                send("apart", { apart = apart })
            end
            Wait(NEAR_MS)
        end
    end)
end

function Window.pad(place, data)
    local book = Window.book
    local agency, grade = book.agencies[data[1]], data[2]
    if not agency then
        return
    end
    local templates, kinds = {}, {}
    for i, template in ipairs(agency.templates) do
        templates[i] = { index = template.index, label = template.label, min = template.min, max = template.max }
    end
    for i, kind in ipairs(book.writes(agency)) do
        local seconds, asks = book.terms(kind, agency)
        kinds[i] = { index = kind, name = Bill.KINDS[kind], label = L.ui[Bill.KINDS[kind]], minutes = seconds // 60, asks = asks, answer = book.kinds[kind].answer }
    end
    local coords = GetEntityCoords(PlayerPedId())
    show("pad", place, { agency = agency, grade = grade, page = {
        agency = agency.label, templates = templates, kinds = kinds, custom = Issue.reaches(agency.custom, grade), rankMost = Issue.most(agency, grade) or 0,
        lines = math.min(12, tonumber(Config.LinesMost) or 6), noteMost = tonumber(Config.NoteMost) or 120, reasonMost = tonumber(Config.ReasonMost) or 60, where = placeName(coords.x, coords.y),
        collect = book.features.collect ~= false,
    } })
    watch(open)
end

local function casesOf(rows, agency)
    local out = {}
    for i, row in ipairs(Wire.disputes.unpackAll(rows)) do
        out[i] = {
            id = row.id, kind = Bill.KINDS[row.kind], amount = row.amount, paid = row.paid, who = row.issuer, name = row.name, asked = row.asked, text = row.text,
            lines = linesOf(row, agency.label, agency), note = row.note, where = placeName(row.x, row.y), at = row.created, mine = row.mine, passed = row.passed,
        }
    end
    return out
end

function Window.office(place, data)
    local agency = Window.book.agencies[data[1]]
    if not agency then
        return
    end
    show("office", place, { agency = agency, page = {
        agency = agency.label, disputes = data[2] and casesOf(data[2], agency) or false, debtors = data[3] and Wire.debtors.unpackAll(data[3]) or false, more = data[4] == true,
        income = data[5], since = data[6], held = data[7], open = data[8], writers = data[9] and Wire.writers.unpackAll(data[9]) or false, judge = data[10] == true, letters = LETTERS,
    } })
end

function Window.disputes(rows)
    if open and open.name == "office" and type(rows) == "table" then
        send("disputes", { disputes = casesOf(rows, open.agency) })
    end
end

--@ The window of staff, only the server opens it
function Window.admin(writers)
    local book, agencies, rows = Window.book, {}, writers and Wire.writers.unpackAll(writers) or false
    for i, agency in ipairs(book.agencies) do
        agencies[i] = { index = i, label = agency.label }
    end
    for _, row in ipairs(rows or {}) do
        local agency = row.agency and book.agencies[row.agency]
        row.agency = agency and agency.label or nil
    end
    local rule = book.features.staff or {}
    show("admin", nil, { page = {
        agencies = agencies, writers = rows, letters = 120,
        rules = { write = rule.write == true and book.features.admin ~= false, edit = rule.edit == true, cancel = rule.cancel == true, clear = rule.clear == true },
    } })
end

---@return boolean closed
function Window.close()
    if not open then
        return false
    end
    local was = open
    open = nil
    send("close")
    SetNuiFocus(false, false)
    holdPause()
    drop()
    Window.closed()
    RavenHooks.run("Closed", was.name)
    return true
end

function Window.update(rows, cash, bank, plan)
    if open and open.name == "bills" then
        send("bills", { bills = billsOf(rows), cash = cash, bank = bank, plan = planOf(plan) })
    end
end

--@ Money was taken by itself
function Window.slip(money, bank, other, owed, left)
    if not RavenHooks.allow("ShowSlip", { money = money, bank = bank, other = other, owed = owed, left = left }) then
        return
    end
    local message = common("slip")
    message.slip = { money = money, bank = bank, other = other, owed = owed, left = left }
    send("slip", message)
end

function Window.answer(request, ok, ...)
    local cb = waiting[request]
    if not cb then
        return
    end
    waiting[request] = nil
    if ok then
        return cb(nil, ...)
    end
    local line, kind = Window.read(...)
    cb({ ok = false, text = line, waits = kind == "info" or nil })
end

local function whole(value)
    value = tonumber(value)
    return value and math.tointeger(value) or nil
end

local function on(name, screen, run)
    RegisterNUICallback(name, function(data, cb)
        if not open or open.name ~= screen or type(data) ~= "table" then
            return cb({ ok = false })
        end
        run(data, cb)
    end)
end

--@ "cash" and "bank" travel as 1 and 2, an account as its number
local function fromOf(value)
    return value == "cash" and 1 or value == "bank" and 2 or type(value) == "string" and value ~= "" and value or nil
end

local function act(name, cb, shape, ...)
    ask("raven_billing:do", cb, shape, Wire.DOES[name], ...)
end

local function paid(amount)
    return { ok = true, amount = amount }
end

local function fine()
    return { ok = true }
end

on("pay", "bills", function(data, cb)
    act("pay", cb, paid, whole(data.id), whole(data.amount), fromOf(data.from))
end)

on("payAll", "bills", function(data, cb)
    act("payAll", cb, paid, fromOf(data.from))
end)

on("accept", "bills", function(data, cb)
    act("accept", cb, fine, whole(data.id))
end)

on("decline", "bills", function(data, cb)
    act("decline", cb, fine, whole(data.id))
end)

on("dispute", "bills", function(data, cb)
    act("dispute", cb, fine, whole(data.id), type(data.text) == "string" and data.text or nil)
end)

--@ id 0 is everything that is open
on("plan", "bills", function(data, cb)
    act("plan", cb, paid, whole(data.id) or 0, whole(data.count), fromOf(data.from))
end)

on("judge", "office", function(data, cb)
    act("judge", cb, paid, whole(data.id), whole(data.verdict), whole(data.amount), type(data.text) == "string" and data.text or nil)
end)

on("debtors", "office", function(data, cb)
    ask("raven_billing:read", cb, function(rows, more)
        return { ok = true, rows = Wire.debtors.unpackAll(rows or {}), more = more == true }
    end, Wire.READS.debtors, whole(data.from) or 0)
end)

on("history", "bills", function(data, cb)
    ask("raven_billing:read", cb, function(rows, more)
        return { ok = true, rows = billsOf(rows), more = more == true }
    end, Wire.READS.history, whole(data.before) or 0)
end)

on("issue", "pad", function(data, cb)
    local lines = {}
    for i, line in ipairs(type(data.lines) == "table" and data.lines or {}) do
        lines[i] = { whole(line.index) or 0, whole(line.amount), type(line.text) == "string" and line.text or nil }
    end
    act("issue", cb, function(id)
        return { ok = true, id = id }
    end, whole(data.kind), whole(data.target), lines, type(data.note) == "string" and data.note ~= "" and data.note or nil)
end)

local function staff(name, cb, shape, ...)
    ask("raven_billing:staff", cb, shape, Wire.STAFFS[name], ...)
end

---@param person table|nil { identifier, name, id }
---@param one table|nil the bill it is about, when it is not in the others
local function lookOf(person, rows, over, more, one)
    if type(person) ~= "table" then
        return { ok = true }
    end
    return {
        ok = true, person = { identifier = person[1], name = person[2], id = person[3] }, bills = billsOf(rows), over = billsOf(over), more = more == true, one = billsOf(one)[1],
    }
end

--@ value is the number of a new bill, or what goes back or does not have to be paid any more
local function changedOf(value, ...)
    local out = lookOf(...)
    out.value = value
    return out
end

local function textOf(value)
    return type(value) == "string" and value or nil
end

on("staffFind", "admin", function(data, cb)
    staff("find", cb, function(rows, more)
        return { ok = true, rows = Wire.found.unpackAll(rows or {}), more = more == true }
    end, textOf(data.text) or "")
end)

on("staffLook", "admin", function(data, cb)
    staff("look", cb, lookOf, textOf(data.identifier), whole(data.bill))
end)

on("staffOlder", "admin", function(data, cb)
    staff("older", cb, function(rows, more)
        return { ok = true, rows = billsOf(rows), more = more == true }
    end, textOf(data.identifier), whole(data.before) or 0)
end)

on("staffWrite", "admin", function(data, cb)
    staff("write", cb, changedOf, textOf(data.identifier), whole(data.amount), textOf(data.reason), whole(data.agency))
end)

on("staffEdit", "admin", function(data, cb)
    staff("edit", cb, changedOf, whole(data.id), whole(data.amount), textOf(data.reason))
end)

on("staffCancel", "admin", function(data, cb)
    staff("cancel", cb, changedOf, whole(data.id), textOf(data.reason))
end)

on("staffClear", "admin", function(data, cb)
    staff("clear", cb, changedOf, textOf(data.identifier), textOf(data.reason))
end)

RegisterNUICallback("close", function(data, cb)
    cb({ ok = true })
    if Window.close() and type(data) == "table" and data.idle then
        Config.Hooks.Notify(L.idle_closed, "info", "idle_closed")
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
    end
end)

return Window
