--@ The bills behind the page "Bills". This is for raven_billing, for another resource only this file changes.
--@ The functions may wait. What can go wrong answers false and a key of config.locale.lua without its due_
local BILLING <const> = "raven_billing"

Config.BillingResource = BILLING

---@return boolean ready
function Config.BillingReady()
    return GetResourceState(BILLING) == "started"
end

--@ An export this version of raven_billing may not have yet
---@return boolean there, any value
local function maybe(run)
    local ok, value = pcall(run, exports[BILLING])
    return ok, value
end

---@return table info { pay, part, all, history, others = whether somebody else can pay a bill, sign }
function Config.BillingInfo()
    local ok, info = maybe(function(billing)
        return billing:getInfo()
    end)
    if not ok or type(info) ~= "table" then
        return { pay = true, part = true, all = true, history = true, others = false }
    end
    local pay = info.pay or {}
    return { pay = info.pay and true or false, part = pay.part and true or false, all = pay.all and true or false, history = info.history ~= false, others = info.others == true, sign = info.currency }
end

local function row(bill)
    local reasons = {}
    for i, reason in ipairs(bill.reasons or {}) do
        reasons[i] = { label = tostring(reason.label or reason.code or ""), amount = reason.amount }
    end
    return {
        id = bill.id, kind = bill.kind, state = bill.state, amount = bill.amount, owed = bill.owed or 0, left = bill.left, created = bill.created, closed = bill.closed,
        label = bill.label or bill.agency and Config.FrameworkJobLabel(bill.agency) or nil, issuer = bill.issuer, reasons = reasons, note = bill.note, player = bill.player,
    }
end

--@ What a player has to pay or to answer, the newest first, or with closed what is over
---@param closed table|nil { count, before = number of the last one the phone has }
---@return table[] bills { { id, kind = "fine", "invoice", "admin" or "script", state = "asked", "open", "paid", "cancelled", "declined" or "cancelling",
---@   amount, owed, left = seconds until it is taken by itself, created, closed, label, issuer, reasons = { { label, amount }, ... }, note, player }, ... }
function Config.BillingBills(playerId, closed)
    local filter = closed and { state = "closed", count = closed.count, before = closed.before } or { state = "open" }
    local out = {}
    for i, bill in ipairs(exports[BILLING]:getBills(playerId, filter) or {}) do
        out[i] = row(bill)
    end
    return out
end

--@ One bill, also of somebody who is not here
---@return table|nil bill
function Config.BillingBill(id)
    local ok, bill = maybe(function(billing)
        return billing:getBill(id)
    end)
    return ok and type(bill) == "table" and row(bill) or nil
end

--@ Where this player can pay from: "money" is cash, "bank" the main account, everything else the number of an account
---@return table[] sources { { id, name, balance }, ... } name and balance only when they are known
function Config.BillingSources(playerId)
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

---@param bill integer|nil nil pays all of them
---@param amount integer|nil nil pays what is left
---@return boolean ok, integer|string paid Or why not
function Config.BillingPay(playerId, bill, amount, from, ref)
    return exports[BILLING]:pay(playerId, bill, amount, from, ref)
end

--@ Somebody else pays. When the bill is cancelled later their money goes back to them
---@return boolean ok, integer|string paid Or why not
function Config.BillingPayFor(playerId, bill, amount, from, ref)
    return exports[BILLING]:payFor(playerId, bill, amount, from, ref)
end

--@ Yes or no to an invoice
---@return boolean ok, any why
function Config.BillingAnswer(playerId, bill, yes)
    return exports[BILLING]:accept(playerId, bill, yes)
end

--@ run(what, bill) with "new", "paid", "cancelled" or "overdue". It answers true when the phone tells the player, then raven_billing does not.
--@ It must not wait
function Config.BillingWatch(run)
    for event, what in pairs({ created = "new", paid = "paid", cancelled = "cancelled", overdue = "overdue" }) do
        AddEventHandler("raven_billing:" .. event, function(bill)
            if type(bill) == "table" and run(what, row(bill)) then
                CancelEvent()
            end
        end)
    end
end
