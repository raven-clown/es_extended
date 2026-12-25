BillCancel = {}

--@ Cancelling a bill. What was paid on it goes back to whoever paid it, from what waits here or from the account of the agency

local Cancel, Debtors, Payments, Bill, Dispute, People, M = BillCancel, BillDebtors, BillPayments, BillBill, BillDispute, BillPeople, RavenMarks

local TEXT_MOST <const> = 250

--@ Set by server/dispute.lua: judged(before, bill, person, back, who), a decision that could only be finished later. bill is nil when
--@ the agency could not pay and nothing came of it
Cancel.judged = nil

--@ Money of the bill that is still on its way is finished first
local function finish(id)
    for _, part in ipairs(Config.DatabaseParts(id)) do
        if part.state == M.BEGUN then
            Payments.settle(part.payment)
        end
        if part.payout == M.BEGUN then
            Payments.settle(part.released)
        end
    end
end

--@ Everybody hears that a bill is gone
---@param bill table as it is now
local function told(bill, person, text, back, who)
    local shown = Debtors.shown(bill, person)
    TriggerEvent("raven_billing:cancelled", shown, text, back)
    local taken = WasEventCanceled()
    RavenHooks.run("Cancelled", shown, text, back)
    Config.FrameworkLog("Bill cancelled", who and who.name or "a script", who and who.playerId, {
        { name = "Bill", value = tostring(bill.id) },
        { name = "Player", value = ("%s, %s"):format(person.name, person.identifier) },
        { name = "Amount", value = Config.Currency .. bill.amount },
        { name = "Back to the player", value = Config.Currency .. back },
        { name = "Reason", value = text ~= "" and text or "-" },
    }, { bill = bill.id, amount = bill.amount, refund = back, player = person.identifier })
    local player = Config.FrameworkPlayerOf(person.identifier)
    if player and not taken then
        Config.FrameworkNotify(player.source, "bill_cancelled", "success", bill.id)
    end
end

--@ The agency gave the money back after everybody stopped waiting for it, or it could not
Payments.turned = function(before, person, worked)
    local judge = before.judge > 0 and People.of(before.judge) or nil
    local player = judge and Config.FrameworkPlayerOf(judge.identifier)
    local who = judge and { playerId = player and player.source, person = judge, name = ("%s, %s"):format(judge.name, judge.identifier) } or nil
    local bill, back = worked and Config.DatabaseBill(before.id) or nil, math.max(0, before.paid - before.turn)
    if not worked and player then
        Config.FrameworkNotify(player.source, "agency_poor", "error")
    end
    if bill and before.turn == 0 then
        told(bill, person, before.why, back, who)
    end
    if before.fight == Dispute.OPEN and Cancel.judged then
        Cancel.judged(before, bill, person, back, who)
    end
end

--@ The database said no, or nothing. Only the bill knows whether it was written
---@param same fun(bill): boolean whether this is how it looks afterwards
---@return boolean
local function written(id, same)
    local ok, bill = pcall(Config.DatabaseBill, id)
    return ok and bill ~= nil and same(bill)
end

--@ Whoever is bound to be fair gets nothing back by what they decide
local function theirs(who, spread)
    return who ~= nil and who.fair == true and who.person ~= nil and Dispute.paidBy(spread.parts, who.person.uid)
end

---@param id integer
---@param reason string|nil
---@param who table|nil { playerId, person, name, fair = true when they can not have paid on it } nobody for a script
---@return boolean ok, string|integer why or what the player gets back
function Cancel.run(id, reason, who)
    local bill = Config.DatabaseBill(id)
    local person = bill and People.of(bill.uid)
    if not person then
        return false, "bill_gone"
    end
    finish(id)
    local text = Bill.text(reason, TEXT_MOST) or ""
    local judge = who and who.person and who.person.uid or 0
    local ok, answer = People.locks.run({ "uid:" .. bill.uid, "agency:" .. bill.agency }, function()
        --@ Before the bill, so a payment that is done in between is in what was paid
        local spread = Payments.spread(id)
        bill = Config.DatabaseBill(id)
        if not bill or bill.state ~= Bill.ASKED and bill.state ~= Bill.OPEN and bill.state ~= Bill.PAID then
            return false, "bill_over"
        elseif not spread then
            return false, "busy"
        elseif theirs(who, spread) then
            return false, "not_yourself"
        end
        local allowed, why = RavenHooks.allow("WillCancel", who and who.playerId, Debtors.shown(bill, person), text)
        if not allowed then
            return false, why or "refused"
        end
        local note, done = { judge = judge, text = text }, true
        if spread.out > 0 then
            done = Payments.claw(bill, spread.out, spread, note)
        elseif not Payments.refund(bill, spread, note) and not written(id, function(now)
            return now.state == Bill.CANCELLED
        end) then
            Debtors.unclear(person)
            Payments.due(id)
            return false, "database"
        end
        if done == false then
            return false, "agency_poor"
        end
        --@ Also when nobody knows yet: whatever happened is read again
        Payments.due(id)
        if not done then
            Debtors.unclear(person)
            return false, "cancel_waits"
        end
        Debtors.cancelled(person, id)
        return true, bill.paid
    end)
    if not ok then
        return false, answer
    end
    bill.state, bill.closed = Bill.CANCELLED, os.time()
    told(bill, person, text, answer, who)
    return true, answer
end

--@ The bill costs less from now on. What was paid too much goes back to the player the same way as above
---@param to integer
---@param who table { playerId, person, name }
---@return boolean ok, string|integer why or what the player gets back, table|nil bill, table|nil person
function Cancel.lower(id, to, reason, who)
    local bill = Config.DatabaseBill(id)
    local person = bill and People.of(bill.uid)
    if not person then
        return false, "bill_gone"
    end
    finish(id)
    local text = Bill.text(reason, TEXT_MOST) or ""
    local ok, answer = People.locks.run({ "uid:" .. bill.uid, "agency:" .. bill.agency }, function()
        local spread = Payments.spread(id)
        bill = Config.DatabaseBill(id)
        if not bill or bill.state ~= Bill.OPEN and bill.state ~= Bill.PAID then
            return false, "bill_over"
        elseif to >= bill.amount or to < 1 then
            return false, "judge_amount"
        elseif not spread then
            return false, "busy"
        elseif theirs(who, spread) then
            return false, "not_yourself"
        end
        local back = math.max(0, bill.paid - to)
        local cuts, claw = Dispute.cuts(spread.parts, back)
        if not cuts then
            return false, "busy"
        end
        local why, done = { judge = who.person and who.person.uid or 0, text = text, to = to }, true
        if claw > 0 then
            done = Payments.claw(bill, claw, spread, why)
        elseif not Payments.lower(bill, to, spread, why) and not written(id, function(now)
            return now.amount == to
        end) then
            Debtors.unclear(person)
            Payments.due(id)
            return false, "database"
        end
        if done == false then
            return false, "agency_poor"
        end
        Payments.due(id)
        if not done then
            Debtors.unclear(person)
            return false, "cancel_waits"
        end
        bill.amount, bill.paid, bill.fee, bill.fight = to, math.min(bill.paid, to), 0, Dispute.LOWERED
        bill.state = bill.paid >= to and Bill.PAID or Bill.OPEN
        Debtors.lowered(person, bill)
        return true, back
    end)
    return ok, answer, bill, person
end

return Cancel
