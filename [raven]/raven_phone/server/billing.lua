PhoneBilling = {}

--@ Bills of agencies in the phone. They are kept and paid by raven_billing, here is what a player asks for, which sources a phone may use,
--@ and who may pay a bill that was sent to a chat

local Billing, Chat, Due, Money = PhoneBilling, PhoneChat, PhoneDue, PhoneMoney
local Chats, People, Bills, Use = PhoneChats, PhonePeople, PhoneBills, PhoneUse
local C <const>, F <const> = Config.Billing, Config.Features
--@ How long a payment that went through answers the same again
local KNOWN_MS <const> = 600000

local cards = PhoneCards.new(Chat.DUE, Due.idOf)
--@ { [uid:ref] = { at, value } }
local done = {}
--@ Bills somebody paid for somebody else while the bank still works on it: { [bill] = { { uid, ref, amount, name }, ... } }
local waits = {}

local ASK = {}
Billing.ASK = ASK

local function reason(why)
    if type(why) ~= "string" then
        return "failed"
    end
    local key = "due_" .. why
    if type(Config.Locale[key]) == "string" then
        return key
    end
    return why:find("%s") and why or "due_refused"
end

local function app(id)
    for _, one in ipairs(Config.Apps) do
        if one.id == id then
            return one.enable ~= false
        end
    end
    return false
end

function Billing.enabled()
    return F.billing and (app("bank") or app("bills"))
end

--@ What both sides allow
local function able()
    local info = Config.BillingInfo()
    local pay = F.billingPay and info.pay
    return {
        pay = pay, part = pay and F.billingPart and info.part, all = pay and F.billingAll and info.all, answer = F.billingAnswer, history = F.billingHistory and info.history,
        chat = pay and F.billingChat and info.others, sign = info.sign,
    }
end

--@ What a phone knows before the page was opened: which chats a bill can go to, and the sign of the money
---@return table|nil shown { pair, group, sign }
function Billing.shown()
    if not Billing.enabled() or not Config.BillingReady() then
        return nil
    end
    local can = able()
    return { pair = can.chat and C.chats.pair or false, group = can.chat and C.chats.group or false, sign = can.sign }
end

local function sourcesOf(person)
    return Due.sources(Config.BillingSources(person.source), C.from)
end

local function pack(bill)
    local reasons = {}
    for i, one in ipairs(bill.reasons) do
        reasons[i] = { one.label, one.amount or false }
    end
    return { bill.id, bill.kind, bill.state, bill.amount, bill.owed, bill.left or false, bill.created, bill.closed or false, bill.label or false, bill.issuer or false, reasons, bill.note or false }
end

local function packAll(bills)
    for i, bill in ipairs(bills) do
        bills[i] = pack(bill)
    end
    return bills
end

function ASK.look(person)
    if not Config.BillingReady() then
        return false, "due_not_ready"
    end
    local can, sources = able(), {}
    for i, source in ipairs(can.pay and sourcesOf(person) or {}) do
        sources[i] = { source.id, source.name or false, source.balance or false }
    end
    local bills, why = Config.BillingBills(person.source)
    if not bills then
        return false, reason(why)
    end
    can.pair, can.group, can.chat = can.chat and C.chats.pair or false, can.chat and C.chats.group or false, nil
    return { bills = packAll(bills), sources = sources, can = can, page = C.page }
end

function ASK.past(person, before)
    if before and (math.type(before) ~= "integer" or before < 1) then
        return false, "failed"
    end
    if not Config.BillingReady() then
        return false, "due_not_ready"
    end
    if not able().history then
        return false, "due_refused"
    end
    local bills, why = Config.BillingBills(person.source, { count = C.page, before = before or nil })
    if not bills then
        return false, reason(why)
    end
    return packAll(bills)
end

--@ What every payment goes through. The same ref counts once
---@param run fun(from: string, ref: string): boolean, integer|string
---@return table|false value { paid, waits }, string|nil why
local function pay(person, amount, from, ref, run)
    if amount and not Money.amount(amount) then
        return false, "due_bad_amount"
    end
    if not Money.isRef(ref) then
        return false, "failed"
    end
    if not Due.pick(sourcesOf(person), from) then
        return false, "due_account_gone"
    end
    local key = ("%d:%s"):format(person.uid, ref)
    if done[key] then
        return done[key].value
    end
    local ok, paid = run(from, key)
    local value = ok and { paid, false } or paid == "pay_waits" and { amount or 0, true }
    if not value then
        return false, reason(paid)
    end
    done[key] = { at = GetGameTimer(), value = value }
    return value
end

---@param id integer|false false pays all of them
---@param amount integer|false false pays what is left
function ASK.pay(person, id, amount, from, ref)
    if id and (math.type(id) ~= "integer" or id < 1) then
        return false, "due_bill_gone"
    end
    if not Config.BillingReady() then
        return false, "due_not_ready"
    end
    local can = able()
    if not can.pay or not id and not can.all or amount and (not id or not can.part) then
        return false, "due_refused"
    end
    return pay(person, amount, from, ref, function(source, key)
        return Config.BillingPay(person.source, id or nil, amount or nil, source, key)
    end)
end

function ASK.answer(person, id, yes)
    if math.type(id) ~= "integer" or type(yes) ~= "boolean" then
        return false, "due_bill_gone"
    end
    if not Config.BillingReady() then
        return false, "due_not_ready"
    end
    local ok, why = Config.BillingAnswer(person.source, id, yes)
    return ok and true or false, not ok and reason(why) or nil
end

--@ Who paid a bill for somebody, only those who are in this chat with their name
local function payersOf(ids, members)
    local out = {}
    for _, row in ipairs(#ids > 0 and Config.DatabasePayers(ids) or {}) do
        local bill, uid = math.tointeger(tonumber(row.bill)), math.tointeger(tonumber(row.uid))
        local list = out[bill] or {}
        out[bill] = list
        list[#list + 1] = { members[uid] and uid or 0, math.tointeger(tonumber(row.amount)) }
    end
    return out
end

local function show(message, bill, payers)
    local first = bill.reasons[1]
    return { message, bill.state, bill.amount, bill.owed, bill.label or false, first and first.label or false, #bill.reasons, payers or {}, bill.note or false }
end

---@return table[] cards { message, state, amount, owed, label, first reason, how many reasons, payers = { { uid or 0, amount }, ... }, note }
function ASK.cards(person, chat, messages)
    local wanted, out, bills, ids = cards.wanted(messages), {}, {}, {}
    if #wanted == 0 then
        return out
    end
    if not Config.BillingReady() then
        return false, "due_not_ready"
    end
    for message, card in pairs(cards.find(person, chat, wanted) or {}) do
        local bill = Config.BillingBill(card.id)
        if bill then
            bills[message], ids[#ids + 1] = bill, bill.id
        end
    end
    local payers = payersOf(ids, Chats.members(chat))
    for message, bill in pairs(bills) do
        out[#out + 1] = show(message, bill, payers[bill.id])
    end
    return out
end

--@ Sends an own bill to a chat, so somebody there can pay it
---@param chat integer|string A chat, or the phone number of somebody
---@return table|false value { chat, message, body }, string|nil why
function ASK.send(person, chat, id)
    if not Config.BillingReady() then
        return false, "due_not_ready"
    end
    if not able().chat then
        return false, "due_refused"
    end
    local bill = math.type(id) == "integer" and Config.BillingBill(id)
    if not bill or bill.player ~= person.identifier then
        return false, "due_bill_gone"
    end
    if bill.state ~= "open" or bill.owed < 1 then
        return false, "due_bill_over"
    end
    if type(chat) == "string" then
        if not C.chats.pair then
            return false, "due_refused"
        end
        local room, why = Chats.between(person, chat)
        if not room then
            return false, why
        end
        chat = room.id
    end
    local body = Due.body(bill.id, bill.owed, bill.label)
    local room, why = Bills.write(person, chat, Chat.DUE, body)
    if not room then
        return false, why
    end
    if not C.chats[room.kind == Chat.PAIR and "pair" or "group"] then
        return false, "due_refused"
    end
    Bills.count(person)
    local message = Chats.post(room, person.uid, Chat.DUE, body)
    cards.remember(message, room.id, bill.id, person.uid)
    return { room.id, message, body }
end

--@ The phone of who has the bill. what is a word of the page, name who did it
---@return boolean told The phone shows it to them
local function tell(identifier, what, bill, notify, amount, name)
    --@ A phone that was not open yet knows neither the sign of the money nor which app has the bills
    local playerId = identifier and Config.FrameworkPlayerOf(identifier)
    local person = playerId and People.known(playerId)
    if not person then
        return false
    end
    notify = notify and Use.carries(playerId) ~= nil
    if notify or person.open then
        TriggerClientEvent("raven_phone:push", playerId, "due", what, bill.id, amount or bill.owed, bill.label or false, name or false, notify, notify and Config.BillingInfo().sign or false, notify and app("bank") and Config.BankReady() or false)
    end
    return notify
end

--@ Pays a bill of a chat for whoever sent it
---@return table|false value { paid, waits, card }, string|nil why
function ASK.cover(person, chat, message, amount, from, ref)
    if not Config.BillingReady() then
        return false, "due_not_ready"
    end
    local can = able()
    if not can.chat or amount and not can.part then
        return false, "due_refused"
    end
    local card = cards.one(person, chat, message)
    local bill = card and Config.BillingBill(card.id)
    if not bill then
        return false, "due_bill_gone"
    end
    local known = Money.isRef(ref) and done[("%d:%s"):format(person.uid, ref)]
    if not known and (bill.state ~= "open" or bill.owed < 1) then
        return false, "due_bill_over"
    end
    local own = bill.player == person.identifier
    local value, why = pay(person, amount, from, ref, function(source, key)
        return (own and Config.BillingPay or Config.BillingPayFor)(person.source, bill.id, amount or nil, source, key)
    end)
    if not value then
        return false, why
    end
    --@ It is paid already, so what goes wrong from here on is no reason to say no
    local fine, shown = pcall(function()
        if not own and not known then
            if value[2] then
                local list = waits[bill.id] or {}
                waits[bill.id] = list
                list[#list + 1] = { uid = person.uid, ref = ref, amount = amount or bill.owed, name = person.name or false }
            else
                Config.DatabaseAddPayer(person.uid, ref, bill.id, value[1], os.time())
            end
        end
        local members = Chats.members(chat)
        local now = Config.BillingBill(bill.id) or bill
        local mine = show(message, now, payersOf({ bill.id }, members)[bill.id])
        if not known then
            for uid, member in pairs(members) do
                if uid ~= person.uid and message > member.clear then
                    Chats.push(uid, "duecard", mine)
                end
            end
            if not own and not value[2] then
                tell(bill.player, "covered", now, C.notify.covered, value[1], person.name or false)
            end
        end
        return mine
    end)
    if not fine then
        Console.error("billing", "bill %d was paid by %s, but not written down in the phone: %s", bill.id, person.identifier, tostring(shown))
    end
    return { value[1], value[2], fine and shown or false }
end

--@ The bank is done with a payment somebody made for somebody else
local function through(bill, amount)
    local list = waits[bill.id]
    for i, one in ipairs(list or {}) do
        if one.amount == amount then
            table.remove(list, i)
            waits[bill.id] = #list > 0 and list or nil
            CreateThread(function()
                Config.DatabaseAddPayer(one.uid, one.ref, bill.id, amount, os.time())
            end)
            return tell(bill.player, "covered", bill, C.notify.covered, amount, one.name)
        end
    end
end

--@ Something happened to a bill, in the phone or anywhere else
---@param amount integer|nil What was paid just now
---@return boolean told
function Billing.changed(what, bill, amount)
    if what == "cancelled" then
        waits[bill.id] = nil
    elseif what == "paid" then
        through(bill, amount)
    end
    if what == "new" then
        return tell(bill.player, bill.state == "asked" and "asked" or "new", bill, C.notify.new, bill.amount)
    elseif what == "cancelled" then
        return tell(bill.player, "cancelled", bill, C.notify.cancelled, bill.amount)
    end
    tell(bill.player, "changed", bill, false)
    return false
end

function Billing.tidy()
    local now = GetGameTimer()
    for key, one in pairs(done) do
        if now - one.at > KNOWN_MS then
            done[key] = nil
        end
    end
end

--@ What config.features.lua turns off is a request nobody knows
if not F.billingPay then
    ASK.pay = nil
end
if not F.billingPay or not F.billingChat then
    ASK.send, ASK.cards, ASK.cover = nil, nil, nil
end
if not F.billingAnswer then
    ASK.answer = nil
end
if not F.billingHistory then
    ASK.past = nil
end

return Billing
