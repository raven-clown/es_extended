BillCancel = {}

--@ Cancelling a bill. What was paid on it goes back to the player, from what waits here or from the account of the agency

local Cancel, Debtors, Payments, Bill, People, M = BillCancel, BillDebtors, BillPayments, BillBill, BillPeople, RavenMarks

local TEXT_MOST <const> = 250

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

---@param id integer
---@param reason string|nil
---@param who table|nil { playerId, person, name } nobody for a script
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
        bill = Config.DatabaseBill(id)
        if not bill or bill.state ~= Bill.ASKED and bill.state ~= Bill.OPEN and bill.state ~= Bill.PAID then
            return false, "bill_over"
        end
        local released, account = 0, nil
        for _, part in ipairs(Config.DatabaseParts(id)) do
            if part.state == M.BEGUN or part.payout == M.BEGUN then
                return false, "busy"
            end
            if part.payout == M.DONE then
                released, account = released + part.amount, part.account
            end
        end
        local allowed, why = RavenHooks.allow("WillCancel", who and who.playerId, Debtors.shown(bill, person), text)
        if not allowed then
            return false, why or "refused"
        end
        local note, done = { judge = judge, text = text }, nil
        if released > 0 then
            done = Payments.claw(bill, released, account, note)
        else
            done = Payments.refund(bill, note) or nil
        end
        if done == false then
            return false, "agency_poor"
        end
        --@ Also when nobody knows yet: whatever happened is read again
        Payments.due(person)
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
    local shown = Debtors.shown(bill, person)
    TriggerEvent("raven_billing:cancelled", shown, text, answer)
    local taken = WasEventCanceled()
    RavenHooks.run("Cancelled", shown, text, answer)
    Config.FrameworkLog("Bill cancelled", who and who.name or "a script", who and who.playerId, {
        { name = "Bill", value = tostring(id) },
        { name = "Player", value = ("%s, %s"):format(person.name, person.identifier) },
        { name = "Amount", value = Config.Currency .. bill.amount },
        { name = "Back to the player", value = Config.Currency .. answer },
        { name = "Reason", value = text ~= "" and text or "-" },
    }, { bill = id, amount = bill.amount, refund = answer, player = person.identifier })
    local player = Config.FrameworkPlayerOf(person.identifier)
    if player and not taken then
        Config.FrameworkNotify(player.source, "bill_cancelled", "success", id)
    end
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
        bill = Config.DatabaseBill(id)
        if not bill or bill.state ~= Bill.OPEN and bill.state ~= Bill.PAID then
            return false, "bill_over"
        elseif to >= bill.amount or to < 1 then
            return false, "judge_amount"
        end
        local cuts, claw, account = Payments.cuts(bill, to)
        if not cuts then
            return false, "busy"
        end
        local why, back = { judge = who.person and who.person.uid or 0, text = text, to = to }, math.max(0, bill.paid - to)
        local done
        if claw > 0 then
            done = Payments.claw(bill, claw, account, why)
        else
            done = Payments.lower(bill, to, why) or nil
        end
        if done == false then
            return false, "agency_poor"
        end
        Payments.due(person)
        if not done then
            Debtors.unclear(person)
            return false, "cancel_waits"
        end
        bill.amount, bill.paid, bill.fee, bill.fight = to, math.min(bill.paid, to), 0, BillDispute.LOWERED
        bill.state = bill.paid >= to and Bill.PAID or Bill.OPEN
        Debtors.lowered(person, bill)
        return true, back
    end)
    return ok, answer, bill, person
end

return Cancel
