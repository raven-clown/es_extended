--@ The bills behind the page "Bills". This is for raven_billing, for another resource only this file changes.
--@ The functions may wait. What can go wrong answers false and a key of config.locale.lua without its due_
local BILLING <const> = "raven_billing"
--@ A resource that stops never answers what it was asked before. Longer than this nobody waits
local WAIT_MS <const> = 10000
--@ Stands for the order raven_billing takes money in, when players may not choose
local ANY <const> = PhoneDue.ANY

Config.BillingResource = BILLING

---@return boolean ready
function Config.BillingReady()
    return GetResourceState(BILLING) == "started"
end

--@ An export this version of raven_billing may not have yet, or that does not answer any more
---@return boolean there, any value, any why
local function maybe(run)
    local answer, open = promise.new(), true
    local function finish(value)
        if open then
            open = false
            answer:resolve(value)
        end
    end
    CreateThread(function()
        finish(table.pack(pcall(run, exports[BILLING])))
    end)
    SetTimeout(WAIT_MS, function()
        finish({ false })
    end)
    local got = Citizen.Await(answer)
    return got[1], got[2], got[3]
end

--@ What changes something. Without an answer nobody knows whether it did
---@return boolean ok, any why
local function sure(run)
    local there, ok, why = maybe(run)
    if not there then
        return false, "database"
    end
    return ok, why
end

--@ This one must not wait
---@return table info { pay, part, all, choose = whether players say where the money comes from, history, others = whether somebody else can pay a bill, sign }
function Config.BillingInfo()
    local ok, info = pcall(function()
        return exports[BILLING]:getInfo()
    end)
    if not ok or type(info) ~= "table" then
        return { pay = true, part = true, all = true, choose = true, history = true, others = false }
    end
    local pay = info.pay or {}
    return { pay = info.pay and true or false, part = pay.part and true or false, all = pay.all and true or false, choose = pay.choose ~= false, history = info.history ~= false, others = info.others == true, sign = info.currency }
end

local function row(bill)
    local reasons = {}
    for i, reason in ipairs(bill.reasons or {}) do
        reasons[i] = { label = tostring(reason.label or reason.code or ""), amount = reason.amount }
    end
    return {
        --@ An invoice nobody accepted is not owed yet, the phone shows what it would be
        id = bill.id, kind = bill.kind, state = bill.state, amount = bill.amount, owed = bill.state == "asked" and bill.amount or bill.owed or 0, left = bill.left, created = bill.created, closed = bill.closed,
        label = bill.label or bill.agency and Config.FrameworkJobLabel(bill.agency) or nil, issuer = bill.issuer, reasons = reasons, note = bill.note, player = bill.player,
    }
end

--@ What a player has to pay or to answer, the newest first, or with closed what is over
--@ An open one with nothing owed is one the bank still works on
---@param playerId integer the server id of the player
---@param closed table|nil { count, before = number of the last one the phone has }
---@return table[]|nil bills { { id, kind = "fine", "invoice", "admin" or "script", state = "asked", "open", "paid", "cancelled", "declined" or "cancelling",
---@   amount, owed, left = seconds until it is taken by itself, created, closed, label, issuer, reasons = { { label, amount }, ... }, note, player }, ... }
---@return string|nil why nil bills are not the same as none
function Config.BillingBills(playerId, closed)
    local filter = closed and { state = "closed", count = closed.count, before = closed.before } or { state = "open" }
    local there, list, why = maybe(function(billing)
        return billing:getBills(playerId, filter)
    end)
    if not there or type(list) ~= "table" then
        return nil, there and why or "database"
    end
    local out = {}
    for i, bill in ipairs(list) do
        out[i] = row(bill)
    end
    return out
end

--@ One bill, also of somebody who is not here
---@param id integer the number of the bill
---@return table|nil bill
function Config.BillingBill(id)
    local ok, bill = maybe(function(billing)
        return billing:getBill(id)
    end)
    return ok and type(bill) == "table" and row(bill) or nil
end

--@ Where this player can pay from: "money" is cash, "bank" the main account, everything else the number of an account
---@param playerId integer the server id of the player
---@return table[] sources { { id, name, balance }, ... } name and balance only when they are known
function Config.BillingSources(playerId)
    if not Config.BillingInfo().choose then
        return { { id = ANY } }
    end
    local ok, list = maybe(function(billing)
        return billing:getSources(playerId)
    end)
    if not ok or type(list) ~= "table" then
        return { { id = "bank" } }
    end
    local out = {}
    for i, source in ipairs(list) do
        out[i] = { id = tostring(source.id), name = source.name, balance = source.balance }
    end
    return out
end

---@param playerId integer the server id of the player
---@param bill integer|nil nil pays all of them
---@param amount integer|nil nil pays what is left
---@param from string the number of the account it leaves
---@param ref string the same one never counts twice
---@return boolean ok, integer|string paid Or why not
function Config.BillingPay(playerId, bill, amount, from, ref)
    return sure(function(billing)
        return billing:pay(playerId, bill, amount, from ~= ANY and from or nil, ref)
    end)
end

--@ Somebody else pays. When the bill is cancelled later their money goes back to them
---@param playerId integer the server id of the player
---@param bill integer the number of the bill
---@param amount integer how much
---@param from string the number of the account it leaves
---@param ref string the same one never counts twice
---@return boolean ok, integer|string paid Or why not
function Config.BillingPayFor(playerId, bill, amount, from, ref)
    return sure(function(billing)
        return billing:payFor(playerId, bill, amount, from ~= ANY and from or nil, ref)
    end)
end

--@ Yes or no to an invoice
---@param playerId integer the server id of the player
---@param bill integer the number of the bill
---@param yes boolean
---@return boolean ok, any why
function Config.BillingAnswer(playerId, bill, yes)
    return sure(function(billing)
        return billing:accept(playerId, bill, yes)
    end)
end

--@ run(what, bill, amount) with "new", "paid", "cancelled" or "overdue", amount is what was paid just now. It answers true when the phone tells the player, then raven_billing does not.
--@ It must not wait
---@param run fun(what: string, bill: table, amount: integer|nil): boolean|nil
function Config.BillingWatch(run)
    for event, what in pairs({ created = "new", paid = "paid", cancelled = "cancelled", overdue = "overdue" }) do
        AddEventHandler("raven_billing:" .. event, function(bill, amount)
            if type(bill) == "table" and run(what, row(bill), what == "paid" and amount or nil) then
                CancelEvent()
            end
        end)
    end
end
