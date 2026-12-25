local world

local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end
function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, V)
end

function GetCurrentResourceName() return "raven_billing" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn)
    local before = world.handlers[name]
    world.handlers[name] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function RegisterNetEvent(name, fn) AddEventHandler(name, fn) end
function TriggerEvent() end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = table.pack(name, ...) end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.keys[name] = key end
--@ A thread runs until it waits, world.turn() lets the ones that wait go on
function CreateThread(fn)
    local thread = coroutine.create(fn)
    world.threads[#world.threads + 1] = thread
    assert(coroutine.resume(thread))
end
function Wait() coroutine.yield() end
function SetTimeout(_, fn) world.late[#world.late + 1] = fn end
function GetGameTimer()
    world.now = world.now + 1000
    return world.now
end
function DisableControlAction() end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function SetNuiFocus(on) world.focus = on end
function RegisterNUICallback(name, fn)
    world.nui[name] = function(data)
        local box = {}
        fn(data, function(value)
            box.count, box.value = (box.count or 0) + 1, value
        end)
        return box
    end
end
function PlayerPedId() return 1 end
function PlayerId() return 1 end
function GetActivePlayers()
    local list = {}
    for id in pairs(world.players) do
        list[#list + 1] = id
    end
    table.sort(list)
    return list
end
function GetPlayerPed(id) return id end
function GetPlayerServerId(id) return id * 10 end
function GetEntityCoords(ped) return world.players[ped] end

local function turn()
    for _, thread in ipairs(world.threads) do
        if coroutine.status(thread) == "suspended" then
            assert(coroutine.resume(thread))
        end
    end
end

local function boot(change)
    world = {
        handlers = {}, sent = {}, late = {}, page = {}, nui = {}, out = {}, points = {}, notes = {}, commands = {}, keys = {}, threads = {}, now = 0,
        players = { [1] = vector3(0.0, 0.0, 0.0) },
    }
    --@ Only told apart by what is in it, that is all watch() needs
    json = { encode = function(list)
        local out = {}
        for key, value in pairs(list) do
            out[#out + 1] = key .. "=" .. value
        end
        table.sort(out)
        return table.concat(out, ",")
    end }
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/row", "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "features", "agencies", "collect", "places" }) do
        load_module("raven_billing/config/config." .. file .. ".lua")
    end
    if change then
        change(Config)
    end
    for _, file in ipairs({ "bill", "split", "grace", "issue", "dispute", "plan", "penalty", "features", "wire", "book" }) do
        load_module("raven_billing/shared/domain/" .. file .. ".lua")
    end
    RavenPoints = {
        add = function(p) world.points[#world.points + 1] = p return p end, clear = function() world.points = {} end, refreshBlips = function() end,
        input = function(_, _, _, fn) world.press = fn end,
    }
    load_module("raven_billing/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.Hooks.PlaceName = function() return "Vespucci Boulevard" end
    Config.FrameworkLoaded = function() return true end
    Config.FrameworkJob = function(job) return job or { name = "none", grade = 0 } end
    load_module("raven_billing/client/window.lua")
    load_module("raven_billing/client/main.lua")
    world.handlers.onClientResourceStart("raven_billing")
end

local function police()
    return BillBook.new(Config).agency("police").index
end

local function row(data)
    local out = { id = 7, kind = 1, agency = police(), amount = 1300, paid = 300, state = BillBill.OPEN, left = 600, issuer = "Omar B.", x = 5, y = 6, created = 1700000000, lines = { { 1, 800 }, { "Own words", 500 } } }
    for key, value in pairs(data or {}) do
        out[key] = value
    end
    return BillWire.bills.pack(out)
end

local function openBills(rows)
    world.commands.bills()
    world.handlers["raven_billing:window"](BillWire.WINDOWS.bills, { rows or { row() }, 900, 5000, { row({ id = 3, state = BillBill.PAID, paid = 1300, closed = 1700000100, how = BillBill.AUTO }) }, true, { BillWire.accounts.pack({ number = 1101, name = "Boat", balance = 70 }) } })
end

local function openPad(grade)
    world.commands.writebill()
    world.handlers["raven_billing:window"](BillWire.WINDOWS.pad, { police(), grade or 4 })
end

local function last()
    return world.sent[#world.sent]
end

local function messages(action)
    local out = {}
    for _, message in ipairs(world.page) do
        if message.action == action then
            out[#out + 1] = message
        end
    end
    return out
end

test("the command asks the server, and the page gets words for the numbers", function()
    boot()
    openBills()
    eq({ world.sent[1][1], world.sent[1][2], world.sent[1][3] == nil }, { "raven_billing:open", 1, true })
    local page = world.page[1]
    eq({ page.action, page.screen, page.cash, page.bank, page.more }, { "open", "bills", 900, 5000, true })
    local bill = page.bills[1]
    eq({ bill.kind, bill.state, bill.amount, bill.paid, bill.held, bill.left, bill.who, bill.where }, { "fine", "open", 1300, 300, 0, 600, "Omar B.", "Vespucci Boulevard" })
    eq(bill.sender, Config.Agencies.police.label)
    eq(bill.lines, { { label = Config.Agencies.police.templates[1].label, amount = 800 }, { label = "Own words", amount = 500 } })
    eq({ page.over[1].state, page.over[1].auto }, { "paid", true })
    eq(page.accounts, { { number = "1101", name = "Boat", balance = 70 } })
    eq(page.order, { "money", "bank" })
    eq(world.focus, true)
end)

test("a bill of an agency that is gone keeps the name it was saved with", function()
    boot()
    openBills({ row({ agency = "harbour", lines = { { "mooring", 1300 } } }), row({ agency = false, kind = 4, lines = {} }) })
    local bills = world.page[1].bills
    eq({ bills[1].sender, bills[1].lines[1].label }, { "harbour", "mooring" })
    eq(bills[2].sender, Config.Locale.ui.script)
end)

test("what is turned off is not in the page", function()
    boot(function(config)
        config.Features.pay = { part = false, all = false, choose = false }
        config.Features.history = false
        config.Features.collect = false
        config.Features.points = false
    end)
    openBills()
    local rules = world.page[1].rules
    eq({ rules.pay, rules.part, rules.all, rules.choose, rules.history, rules.collect }, { true, false, false, false, false, false })
    eq({ #world.points, world.press == nil }, { 0, true })
end)

test("a request gets its own answer, once", function()
    boot()
    openBills()
    local first = world.nui.pay({ id = 7, amount = 100, from = "bank" })
    local ask = last()
    eq({ ask[1], ask[3], ask[4], ask[5], ask[6] }, { "raven_billing:do", BillWire.DOES.pay, 7, 100, 2 })
    local second = world.nui.payAll({ from = "1101" })
    eq({ last()[3], last()[4] }, { BillWire.DOES.payAll, "1101" })
    world.handlers["raven_billing:answer"](ask[2], true, 100)
    eq({ first.count, first.value.ok, first.value.amount }, { 1, true, 100 })
    eq(second.count, nil)
    world.handlers["raven_billing:answer"](ask[2], true, 100)
    for _, fn in ipairs(world.late) do
        fn()
    end
    eq(first.count, 1)
    eq({ second.count, second.value.ok, second.value.text }, { 1, false, Config.Locale.database }, "the server never answered")
end)

test("a no comes as a text, a bank that is still busy as news", function()
    boot(function(config)
        config.Currency = "%฿"
    end)
    openBills()
    local pack = RavenNotice.new(Config.Locale).pack
    local box = world.nui.pay({ id = 7 })
    world.handlers["raven_billing:answer"](last()[2], false, pack("grade_most", "error", 50000))
    eq({ box.value.ok, box.value.text, box.value.waits == nil }, { false, "Your rank can write up to %฿50,000", true })
    box = world.nui.pay({ id = 7 })
    world.handlers["raven_billing:answer"](last()[2], false, pack("pay_waits", "info"))
    eq(box.value.waits, true)
end)

test("what the page sends is made into numbers and texts first", function()
    boot()
    openBills()
    world.nui.pay({ id = "x", amount = {}, from = 5 })
    local ask = last()
    eq({ ask[4] == nil, ask[5] == nil, ask[6] == nil }, { true, true, true })
    openPad()
    world.nui.issue({ kind = 1.0, target = "20", lines = { { index = 1, amount = 800 }, { amount = 5.5, text = "Own" }, { index = 2, amount = 10, text = {} } }, note = "" })
    ask = last()
    eq({ ask[3], ask[4], ask[5], ask[7] == nil }, { BillWire.DOES.issue, 1, 20, true })
    eq({ ask[6][1][1], ask[6][1][2], ask[6][1][3] == nil }, { 1, 800, true })
    eq({ ask[6][2][1], ask[6][2][2] == nil, ask[6][2][3] }, { 0, true, "Own" })
    eq(ask[6][3][3], nil)
end)

test("a window only takes its own requests", function()
    boot()
    openBills()
    local count = #world.sent
    eq(world.nui.issue({ kind = 1 }).value.ok, false)
    eq(#world.sent, count)
    world.nui.close({})
    eq(world.nui.pay({ id = 7 }).value.ok, false)
end)

test("the pad knows what the grade can write", function()
    boot()
    openPad(0)
    local page = world.page[1]
    local agency = BillBook.new(Config).agency("police")
    eq({ page.screen, page.agency, page.where }, { "pad", agency.label, "Vespucci Boulevard" })
    eq({ page.rankMost, page.custom }, { BillIssue.most(agency, 0), BillIssue.reaches(agency.custom, 0) })
    eq(#page.templates, #agency.templates)
    eq({ page.kinds[1].index, page.kinds[1].name, page.kinds[1].minutes, page.kinds[1].asks }, { 1, "fine", BillBook.new(Config).terms(1, agency) // 60, false })
end)

test("the server is asked who is close when somebody comes or goes, not when they move", function()
    boot()
    world.players[2], world.players[3] = vector3(2.0, 0.0, 0.0), vector3(400.0, 0.0, 0.0)
    openPad()
    local ask = last()
    eq({ ask[1], ask[3], ask[4] }, { "raven_billing:read", BillWire.READS.near, { 20 } })
    eq(messages("apart")[1].apart, { ["20"] = 2.0 })
    world.handlers["raven_billing:answer"](ask[2], true, { BillWire.people.pack({ id = 20, name = "Sara Berg", apart = 20, owes = 2 }) })
    eq({ messages("people")[1].people[1].name, messages("people")[1].people[1].owes }, { "Sara Berg", 2 })
    local count = #world.sent
    world.players[2] = vector3(3.0, 0.0, 0.0)
    turn()
    eq(#world.sent, count, "moving asks nothing")
    eq(messages("apart")[2].apart, { ["20"] = 3.0 })
    turn()
    eq(#messages("apart"), 2, "standing still sends nothing")
    world.players[2] = nil
    turn()
    eq(#world.sent, count)
    eq(messages("people")[2].people, {})
    world.players[3] = vector3(1.0, 0.0, 0.0)
    turn()
    eq(last()[4], { 30 })
    world.nui.close({})
    turn()
    count = #world.sent
    world.players[2] = vector3(1.0, 0.0, 0.0)
    turn()
    eq(#world.sent, count, "nobody looks any more")
end)

test("changes reach the window of the bills only", function()
    boot()
    openBills()
    world.handlers["raven_billing:bills"]({}, 800, 4000)
    local message = messages("bills")[1]
    eq({ message.bills, message.cash, message.bank }, { {}, 800, 4000 })
    world.nui.close({})
    openPad()
    world.handlers["raven_billing:bills"]({}, 800, 4000)
    eq(#messages("bills"), 1)
end)

test("a bill says what became of its dispute, and instalments show when the next one is due", function()
    boot(function(config)
        config.DisputeMost = 90
    end)
    world.commands.bills()
    local rows = { row({ argue = 500, fee = 40 }), row({ id = 8, fight = BillDispute.LOWERED, verdict = "Half of it", plan = true }) }
    world.handlers["raven_billing:window"](1, { rows, 1, 2, {}, false, {}, { 3, 86000, 250 } })
    local page = world.page[1]
    eq({ page.bills[1].argue, page.bills[1].fight, page.bills[1].fee, page.bills[2].fight, page.bills[2].verdict, page.bills[2].plan }, { 500, nil, 40, "lowered", "Half of it", true })
    eq({ page.plan, page.letters, page.rules.split }, { { left = 3, seconds = 86000, amount = 250 }, 90, { least = 50000, most = 5, seconds = 86400 } })
    world.handlers["raven_billing:bills"]({}, 1, 2, false)
    eq(messages("bills")[1].plan, false)
    world.nui.dispute({ id = 7, text = "I was not there" })
    eq({ last()[3], last()[4], last()[5] }, { BillWire.DOES.dispute, 7, "I was not there" })
    world.nui.dispute({ id = 7, text = {} })
    eq(last()[5], nil)
    world.nui.plan({ count = 4, from = "bank" })
    eq({ last()[3], last()[4], last()[5], last()[6] }, { BillWire.DOES.plan, 0, 4, 2 })
end)

test("the window of the leaders", function()
    boot()
    world.commands.billoffice()
    eq({ last()[1], last()[2] }, { "raven_billing:open", BillWire.WINDOWS.office })
    local case = BillWire.disputes.pack({ id = 9, kind = 1, amount = 800, paid = 100, issuer = "Omar B.", name = "Sara Berg", asked = 1700000000, text = "No", lines = { { 1, 800 } }, x = 1, y = 2, created = 1700000000 })
    local debtor = BillWire.debtors.pack({ uid = 4, name = "Sara Berg", days = 2, count = 1, owed = 700, since = 1700000000, here = true })
    local writer = BillWire.writers.pack({ name = "Omar B.", count = 5, sum = 4000, cancelled = 1, lowered = 0 })
    world.handlers["raven_billing:window"](BillWire.WINDOWS.office, { police(), { case }, { debtor }, true, { 5, 6 }, 1700000000, 50, 700, { writer }, true })
    local page = world.page[1]
    eq({ page.screen, page.agency, page.more, page.income, page.held, page.open, page.judge }, { "office", Config.Agencies.police.label, true, { 5, 6 }, 50, 700, true })
    eq({ page.disputes[1].text, page.disputes[1].kind, page.disputes[1].lines[1].label, page.disputes[1].where }, { "No", "fine", Config.Agencies.police.templates[1].label, "Vespucci Boulevard" })
    eq({ page.debtors[1].owed, page.debtors[1].here, page.writers[1].cancelled }, { 700, true, 1 })
    world.handlers["raven_billing:disputes"]({})
    eq(messages("disputes")[1].disputes, {})
    local box = world.nui.judge({ id = 9, verdict = 2, amount = 300, text = "Half" })
    eq({ last()[3], last()[4], last()[5], last()[6], last()[7] }, { BillWire.DOES.judge, 9, 2, 300, "Half" })
    world.handlers["raven_billing:answer"](last()[2], true, 100)
    eq({ box.value.ok, box.value.amount }, { true, 100 })
    box = world.nui.debtors({ from = 30 })
    eq({ last()[1], last()[3], last()[4] }, { "raven_billing:read", BillWire.READS.debtors, 30 })
    world.handlers["raven_billing:answer"](last()[2], true, { debtor }, false)
    eq({ box.value.rows[1].name, box.value.more }, { "Sara Berg", false })
    eq(world.nui.pay({ id = 7 }).value.ok, false, "not from this window")
end)

test("a part of the office that is off is false for the page", function()
    boot()
    world.commands.billoffice()
    world.handlers["raven_billing:window"](BillWire.WINDOWS.office, { police(), false, false, false, false, 0, 0, 0, false, false })
    local page = world.page[1]
    eq({ page.disputes, page.debtors, page.income, page.writers, page.judge }, { false, false, false, false, false })
end)

test("closing answers everybody who waits and tells the server", function()
    boot()
    openBills()
    local box = world.nui.history({ before = 3 })
    world.nui.close({ idle = true })
    eq({ box.count, box.value.ok, world.focus }, { 1, false, false })
    eq(last()[1], "raven_billing:close")
    eq(world.notes[1][3], "idle_closed")
end)

test("another job closes the pad", function()
    boot()
    openPad()
    world.handlers["raven_billing:shut"]()
    eq({ world.out.isOpen(), world.focus }, { false, false })
end)

test("a point asks with its number and closes when the player walks away", function()
    boot()
    eq({ #world.points, world.points[1].text }, { 1, Config.Locale.press_bills })
    eq(world.press(world.points[1]), true)
    eq({ last()[1], last()[2], last()[3] }, { "raven_billing:open", 1, 1 })
    world.handlers["raven_billing:window"](1, { {}, 1, 2, {}, false, {} })
    eq(world.out.isOpen(), "bills")
    world.points[1].onExit()
    eq(world.out.isOpen(), false)
    openBills()
    world.points[1].onExit()
    eq(world.out.isOpen(), "bills", "it was opened by the command")
end)

test("a script can keep it closed until it lets go or stops", function()
    boot()
    openBills()
    world.caller = "my_cuffs"
    world.out.block(true)
    eq(world.out.isOpen(), false)
    eq(world.out.open("bills"), false)
    world.handlers["raven_billing:window"](1, { {}, 1, 2, {}, false, {} })
    eq({ world.out.isOpen(), last()[1] }, { false, "raven_billing:close" })
    world.handlers.onResourceStop("my_cuffs")
    eq(world.out.open(), true)
end)

test("a hook can refuse a window and the slip", function()
    boot()
    Config.Hooks.CanOpen = function() return false, "refused" end
    eq({ world.out.open("pad"), #world.sent, world.notes[1][1] }, { false, 0, Config.Locale.refused })
    world.handlers["raven_billing:slip"](100, 200, 0, 50, 2000)
    local message = messages("slip")[1]
    eq(message.slip, { money = 100, bank = 200, other = 0, owed = 50, left = 2000 })
    eq({ message.look.side, message.look.seconds }, { "right", 9 })
    local seen
    Config.Hooks.ShowSlip = function(what)
        seen = what
        return false
    end
    world.handlers["raven_billing:slip"](100, 200, 0, 50, 2000)
    eq({ #messages("slip"), seen.owed }, { 1, 50 })
end)

test("command and key can be taken away", function()
    boot(function(config)
        config.Open = { bills = { command = "debts", key = "F6" }, pad = { command = false } }
    end)
    eq({ world.commands.bills == nil, world.commands.writebill == nil, world.keys.debts }, { true, true, "F6" })
end)

test("the window of staff: names for the numbers, and the answers", function()
    boot()
    local police_ = police()
    world.handlers["raven_billing:admin"]({ BillWire.writers.pack({ name = "Omar", count = 3, sum = 900, cancelled = 1, lowered = 0, agency = police_ }) })
    local page = world.page[1]
    eq({ page.screen, page.writers[1].agency, page.agencies[police_].label }, { "admin", Config.Agencies.police.label, Config.Agencies.police.label })
    eq(page.rules, { write = true, edit = true, cancel = true, clear = true })
    local found = world.nui.staffFind({ text = "sa" })
    eq({ last()[1], last()[3], last()[4] }, { "raven_billing:staff", BillWire.STAFFS.find, "sa" })
    world.handlers["raven_billing:answer"](last()[2], true, { BillWire.found.pack({ identifier = "sara", name = "Sara", id = 4, count = 1, owed = 1000 }) }, false)
    eq(found.value, { ok = true, rows = { { identifier = "sara", name = "Sara", id = 4, count = 1, owed = 1000 } }, more = false })
    local done = world.nui.staffEdit({ id = 7, amount = 500, reason = "Wrong" })
    eq({ last()[3], last()[4], last()[5], last()[6] }, { BillWire.STAFFS.edit, 7, 500, "Wrong" })
    world.handlers["raven_billing:answer"](last()[2], true, 0, { "sara", "Sara", 4 }, { row({ by = "Omar", why = "Wrong" }) }, {}, false)
    eq({ done.value.value, done.value.person.identifier, done.value.bills[1].by, done.value.bills[1].why }, { 0, "sara", "Omar", "Wrong" })
    eq(world.nui.pay({ id = 7 }).value, { ok = false }, "the other windows are not open")
end)
