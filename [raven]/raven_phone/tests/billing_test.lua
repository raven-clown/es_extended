--@ The bills a phone gets from raven_billing, also from a version that has less

local api, handlers, cancelled

function GetResourceState() return "started" end
function AddEventHandler(name, run) handlers[name] = run end
function CancelEvent() cancelled = true end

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
    eq(Config.BillingInfo(), { pay = true, part = true, all = true, history = true, others = false })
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
    eq(Config.BillingInfo(), { pay = true, part = false, all = true, history = false, others = true, sign = "B" })
    eq(Config.BillingSources(1), { { id = "77", name = "Savings", balance = 5 } })
    eq(Config.BillingBill(4).id, 4)
    eq(select(2, Config.BillingPayFor(2, 4, 100, "77", "ref")), { 2, 4, 100, "77", "ref" })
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
