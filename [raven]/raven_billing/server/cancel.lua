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
    if player and not taken and not (who and who.quiet) then
        Config.FrameworkNotify(player.source, "bill_cancelled", "success", bill.id)
    end
end

--@ The same for a bill that costs more or less than before, when no dispute was decided with it
---@param was integer
function Cancel.changed(bill, person, was, text, back, who)
    local shown = Debtors.shown(bill, person)
    TriggerEvent("raven_billing:changed", shown, was, text, back)
    local taken = WasEventCanceled()
    RavenHooks.run("Changed", shown, was, text, back)
    Config.FrameworkLog("Bill changed", who and who.name or "a script", who and who.playerId, {
        { name = "Bill", value = tostring(bill.id) },
        { name = "Player", value = ("%s, %s"):format(person.name, person.identifier) },
        { name = "Before", value = Config.Currency .. was },
        { name = "Now", value = Config.Currency .. bill.amount },
        { name = "Back to the player", value = Config.Currency .. back },
        { name = "Reason", value = text ~= "" and text or "-" },
    }, { bill = bill.id, before = was, amount = bill.amount, refund = back, player = person.identifier })
    local player = Config.FrameworkPlayerOf(person.identifier)
    if player and not taken and not (who and who.quiet) then
        Config.FrameworkNotify(player.source, "bill_changed", bill.amount > was and "info" or "success", bill.id, bill.amount)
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
    elseif bill and before.turn > 0 then
        Cancel.changed(bill, person, before.amount, before.why, back, who)
    end
end

--@ The database said no, or nothing. Only the bill knows whether it was written
---@param same fun(bill): boolean whether this is how it looks afterwards
---@return boolean
local function written(id, same)
    local ok, bill = pcall(Config.DatabaseBill, id)
    return ok and bill ~= nil and same(bill)
end

--@ Whoever is bound to be fair gets nothing back by what they decide, and nobody ends a dispute over a bill they wrote or pay
---@return string|nil why
local function theirs(who, bill, spread)
    local uid = who and who.person and who.person.uid
    if bill.fight == Dispute.OPEN then
        return Dispute.unknown(who) or Dispute.own({ uid = bill.uid, issuer = bill.issuer, parts = spread.parts }, uid)
    end
    return uid and who.fair and Dispute.paidBy(spread.parts, uid) and "not_yourself" or nil
end

---@param id integer
---@param reason string|nil
---@param who table|nil { playerId, person, name, fair = true when they can not have paid on it, quiet = true tells the player nothing } nobody for a script
---@param unpaid boolean|nil only when nothing was paid on it
---@return boolean ok, string|integer why or what the player gets back
function Cancel.run(id, reason, who, unpaid)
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
        elseif not spread or unpaid and bill.paid > 0 then
            return false, "busy"
        end
        local own = theirs(who, bill, spread)
        if own then
            return false, own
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
---@param to integer|nil nil is what was paid so far, so nothing is owed any more
---@param who table { playerId, person, name }
---@return boolean ok, string|integer why or what the player gets back, table|nil bill, table|nil person, integer|nil was what it cost before
function Cancel.lower(id, to, reason, who)
    local bill = Config.DatabaseBill(id)
    local person = bill and People.of(bill.uid)
    if not person then
        return false, "bill_gone"
    end
    finish(id)
    local text, was = Bill.text(reason, TEXT_MOST) or "", nil
    local ok, answer = People.locks.run({ "uid:" .. bill.uid, "agency:" .. bill.agency }, function()
        local spread = Payments.spread(id)
        bill = Config.DatabaseBill(id)
        if not bill or bill.state ~= Bill.OPEN and (bill.state ~= Bill.PAID or not to) then
            return false, "bill_over"
        end
        to, was = to or bill.paid, bill.amount
        if to >= bill.amount or to < 1 then
            return false, "judge_amount"
        elseif not spread then
            return false, "busy"
        end
        local own = theirs(who, bill, spread)
        if own then
            return false, own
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
        bill.amount, bill.paid, bill.fee = to, math.min(bill.paid, to), 0
        bill.fight = bill.fight == Dispute.OPEN and Dispute.LOWERED or bill.fight
        bill.state = bill.paid >= to and Bill.PAID or Bill.OPEN
        Debtors.priced(person, bill)
        return true, back
    end)
    return ok, answer, bill, person, was
end

--@ An open bill costs more from now on
---@return boolean ok, string|integer why or 0, table|nil bill, table|nil person, integer|nil was
local function raise(id, to, reason, who)
    local bill = Config.DatabaseBill(id)
    local person = bill and People.of(bill.uid)
    if not person then
        return false, "bill_gone"
    end
    local was = nil
    local ok, answer = People.alone(bill.uid, function()
        bill = Config.DatabaseBill(id)
        if not bill or bill.state ~= Bill.OPEN then
            return false, "bill_over"
        elseif to <= bill.amount then
            return false, "busy"
        end
        --@ Whoever only paid something on it gains nothing by more
        local own = bill.fight == Dispute.OPEN and Dispute.own({ uid = bill.uid, issuer = bill.issuer }, who.person and who.person.uid)
        if own then
            return false, own
        end
        was = bill.amount
        local asked, done = pcall(Config.DatabaseRaise, bill, to, { judge = who.person and who.person.uid or 0, text = Bill.text(reason, TEXT_MOST) or "" })
        if (not asked or not done) and not written(id, function(now)
            return now.amount == to
        end) then
            Debtors.unclear(person)
            return false, "database"
        end
        bill.amount = to
        Debtors.priced(person, bill)
        return true, 0
    end)
    return ok, answer, bill, person, was
end

--@ Staff or a script gives a bill another amount. More is only possible while it is open
---@param to integer
---@param who table { playerId, person, name }
---@return boolean ok, string|integer why or what goes back
function Cancel.price(id, to, reason, who)
    local bill = Config.DatabaseBill(id)
    local person = bill and People.of(bill.uid)
    if not person then
        return false, "bill_gone"
    elseif bill.state ~= Bill.OPEN and (bill.state ~= Bill.PAID or to > bill.amount) then
        return false, "bill_over"
    elseif to == bill.amount then
        return false, "same_amount"
    end
    local text = Bill.text(reason, TEXT_MOST) or ""
    local ok, answer = RavenHooks.allow("WillChange", who.playerId, Debtors.shown(bill, person), to, text)
    if not ok then
        return false, answer or "refused"
    end
    local was
    ok, answer, bill, person, was = (to > bill.amount and raise or Cancel.lower)(id, to, text, who)
    if ok then
        Cancel.changed(bill, person, was, text, answer, who)
    end
    return ok, answer
end

--@ Nothing is owed for a bill any more, and what was paid on it stays paid
---@param who table { playerId, person, name, quiet }
---@return boolean ok, string|integer why or how much nobody has to pay any more
function Cancel.forgive(id, reason, who)
    local ok, answer = false, "bill_over"
    --@ A payment that is done in between makes it the other case
    for _ = 1, 2 do
        local bill = Config.DatabaseBill(id)
        if not bill or bill.state ~= Bill.ASKED and bill.state ~= Bill.OPEN then
            return false, "bill_over"
        elseif bill.paid == 0 then
            ok, answer = Cancel.run(id, reason, who, true)
            answer = ok and bill.amount or answer
        else
            local text, person, now, was = Bill.text(reason, TEXT_MOST) or "", People.of(bill.uid), nil, nil
            local allowed, why = RavenHooks.allow("WillChange", who.playerId, Debtors.shown(bill, person), bill.paid, text)
            if not allowed then
                return false, why or "refused"
            end
            ok, answer, now, person, was = Cancel.lower(id, nil, text, who)
            if ok then
                Cancel.changed(now, person, was, text, 0, who)
                answer = was - now.amount
            end
        end
        if ok or answer ~= "busy" then
            break
        end
    end
    return ok, answer
end

return Cancel
