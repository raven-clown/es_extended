--@ The bills a phone gets from raven_billing, also from a version that has less

local api, handlers, cancelled, timers = nil, nil, nil, {}

function GetResourceState() return "started" end
function AddEventHandler(name, run) handlers[name] = run end
function CancelEvent() cancelled = true end
function CreateThread(run) coroutine.wrap(run)() end
function SetTimeout(_, run) timers[#timers + 1] = run end
promise = { new = function() return { resolve = function(self, value) self.value = value end } end }
--@ What does not answer at once is late
Citizen = { Await = function(answer)
    for _, run in ipairs(answer.value and {} or timers) do run() end
    timers = {}
    return answer.value
end }

local function load(billing)
    api, handlers, cancelled = billing, {}, false
    exports = setmetatable({}, { __index = function()
        return setmetatable({}, { __index = function(_, name)
            assert(api[name], "no such export")
            return function(_, ...) return api[name](...) end
        end })
    end })
    Config = { FrameworkJobLabel = function(name) return "The " .. name end }
    load_module("raven_phone/shared/domain/due.lua")
    load_module("raven_phone/config/functions/config.billing.server.lua")
end

local BILL <const> = { id = 4, kind = "fine", agency = "police", amount = 500, paid = 100, owed = 400, state = "open", player = "char:1", issuer = "Sam", reasons = { { code = "speeding", label = "Speeding", amount = 500 }, { code = "x" } }, created = 9, left = 60 }

test("bills_of_the_first_version_are_shown_and_paid_from_the_main_account", function()
    local asked
    load({ getBills = function(...) asked = { ... } return { BILL } end, pay = function(...) return true, select("#", ...) end })
    eq(Config.BillingInfo(), { pay = true, part = true, all = true, choose = true, history = true, others = false })
    eq(Config.BillingSources(1), { { id = "bank" } })
    eq(Config.BillingBill(4), nil)
    local bill = Config.BillingBills(1)[1]
    eq({ bill.id, bill.owed, bill.label, bill.player, bill.reasons }, { 4, 400, "The police", "char:1", { { label = "Speeding", amount = 500 }, { label = "x" } } })
    eq(asked, { 1, { state = "open" } })
    Config.BillingBills(1, { count = 20, before = 7 })
    eq(asked, { 1, { state = "closed", count = 20, before = 7 } })
end)

test("a_version_that_has_more_says_what_is_allowed", function()
    load({
        getInfo = function() return { pay = { part = false, all = true }, history = false, others = true, currency = "B" } end,
        getSources = function() return { { id = 77, name = "Savings", balance = 5 } } end,
        getBill = function() return BILL end,
        payFor = function(...) return true, { ... } end,
    })
    eq(Config.BillingInfo(), { pay = true, part = false, all = true, choose = true, history = false, others = true, sign = "B" })
    eq(Config.BillingSources(1), { { id = "77", name = "Savings", balance = 5 } })
    eq(Config.BillingBill(4).id, 4)
    eq(select(2, Config.BillingPayFor(2, 4, 100, "77", "ref")), { 2, 4, 100, "77", "ref" })
end)

test("an_invoice_nobody_accepted_shows_what_it_would_cost", function()
    local asked = { id = 5, kind = "invoice", amount = 300, paid = 0, owed = 0, state = "asked", reasons = {}, created = 9 }
    local moving = { id = 6, kind = "fine", amount = 300, paid = 0, owed = 0, state = "open", reasons = {}, created = 9 }
    load({ getBills = function() return { asked, moving } end })
    local bills = Config.BillingBills(1)
    eq({ bills[1].owed, bills[2].owed }, { 300, 0 })
end)

test("bills_that_can_not_be_read_are_not_told_as_none", function()
    load({ getBills = function() return false, "not_ready" end })
    eq({ Config.BillingBills(1) }, { nil, "not_ready" })
    load({ getBills = function() error("stopped") end })
    eq({ Config.BillingBills(1) }, { nil, "database" })
end)

test("a_payment_does_not_wait_for_a_resource_that_stopped", function()
    local never = function() coroutine.yield() end
    load({ pay = never, payFor = never, accept = never, getSources = never, getBill = never })
    eq({ Config.BillingPay(1, 4, 5, "bank", "ref") }, { false, "database" })
    eq({ Config.BillingPayFor(1, 4, 5, "bank", "ref") }, { false, "database" })
    eq({ Config.BillingAnswer(1, 4, true) }, { false, "database" })
    eq({ Config.BillingSources(1), Config.BillingBill(4) }, { { { id = "bank" } } })
end)

test("without_a_choice_the_bills_take_the_money_in_their_own_order", function()
    local asked
    load({ getInfo = function() return { pay = { choose = false } } end, pay = function(...) asked = table.pack(...) return true, 5 end })
    local list = PhoneDue.sources(Config.BillingSources(1), { cash = false, main = false, accounts = false })
    eq(list, { { id = PhoneDue.ANY } })
    eq({ Config.BillingPay(1, 4, 5, list[1].id, "ref") }, { true, 5 })
    eq({ asked[3], asked[4], asked[5] }, { 5, nil, "ref" })
end)

test("an_event_is_cancelled_only_when_the_phone_told_the_player", function()
    load({})
    local seen, answer = {}, false
    Config.BillingWatch(function(what, bill) seen[#seen + 1] = { what, bill.id } return answer end)
    handlers["raven_billing:created"](BILL)
    handlers["raven_billing:paid"](nil)
    eq({ seen, cancelled }, { { { "new", 4 } }, false })
    answer = true
    handlers["raven_billing:cancelled"](BILL)
    eq({ seen[2], cancelled }, { { "cancelled", 4 }, true })
end)

test("the_message_of_a_bill_gives_its_number_back", function()
    eq(PhoneDue.body(12, 500, "City Police"), "12 500 City Police")
    eq({ PhoneDue.idOf("12 500 City Police"), PhoneDue.idOf("12 500 ") }, { 12, 12 })
    for _, bad in ipairs({ "", "x", "0 5 a", "12", false }) do
        eq(PhoneDue.idOf(bad), nil)
    end
end)
