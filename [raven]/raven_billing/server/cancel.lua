BillCancel = {}

--@ Cancelling a bill. What was paid on it goes back to the player, from what waits here or from the account of the agency

local Cancel, Debtors, Payments, Bill, People, M = BillCancel, BillDebtors, BillPayments, BillBill, BillPeople, RavenMarks

local TEXT_MOST <const> = 120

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
        local debtor = Debtors.ofPerson(bill.uid)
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
            if debtor then
                Debtors.unsure(debtor)
            end
            return false, "cancel_waits"
        end
        local known = debtor and debtor.bills[id]
        if known then
            known.state = Bill.CANCELLED
            Debtors.remove(debtor, known)
        end
        return true, bill.paid
    end)
    if not ok then
        return false, answer
    end
    bill.state, bill.closed = Bill.CANCELLED, os.time()
    local shown = Debtors.shown(bill, person)
    TriggerEvent("raven_billing:cancelled", shown, text, answer)
    RavenHooks.run("Cancelled", shown, text, answer)
    Config.FrameworkLog("Bill cancelled", who and who.name or "a script", who and who.playerId, {
        { name = "Bill", value = tostring(id) },
        { name = "Player", value = ("%s, %s"):format(person.name, person.identifier) },
        { name = "Amount", value = Config.Currency .. bill.amount },
        { name = "Back to the player", value = Config.Currency .. answer },
        { name = "Reason", value = text ~= "" and text or "-" },
    }, { bill = id, amount = bill.amount, refund = answer, player = person.identifier })
    local player = Config.FrameworkPlayerOf(person.identifier)
    if player then
        Config.FrameworkNotify(player.source, "bill_cancelled", "success", id)
    end
    return true, answer
end

return Cancel
