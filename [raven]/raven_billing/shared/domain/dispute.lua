BillDispute = {}

--@ A player who thinks a bill is wrong can say so once. Somebody else than the writer decides

local Dispute, Bill = BillDispute, BillBill

--@ The numbers are saved, only add new ones at the end
--@ OPEN       nobody decided yet
--@ KEPT       the bill was right
--@ LOWERED    it costs less now
--@ CANCELLED  it is gone, also when it was cancelled without a look at the dispute
Dispute.OPEN, Dispute.KEPT, Dispute.LOWERED, Dispute.CANCELLED = 1, 2, 3, 4
Dispute.STATES = { "open", "kept", "lowered", "cancelled" }

--@ What a judge can say. The place in the list is what is sent
Dispute.VERDICTS = { "keep", "lower", "cancel" }

--@ Seconds a player still has, nil when this bill can not be disputed at all
---@param rules table|false { hours, kinds = { [index] = true } }
---@return integer|nil
function Dispute.left(bill, now, rules)
    if not rules or not rules.kinds[bill.kind] or (bill.fight or 0) > 0 or bill.state ~= Bill.OPEN and bill.state ~= Bill.PAID then
        return nil
    end
    --@ Who has not seen it yet has all the time
    local since = bill.seen and bill.seen > 0 and bill.seen or now
    local left = since + rules.hours * 3600 - now
    return left > 0 and left or nil
end

--@ Whether some of the money of a bill is theirs
---@param parts table[]|nil { { uid }, ... }
---@param uid integer|nil
---@return boolean
function Dispute.paidBy(parts, uid)
    for _, part in ipairs(uid and parts or {}) do
        if part.uid == uid then
            return true
        end
    end
    return false
end

--@ A player without a character is not the console, nobody can say whose bills are theirs
---@param who table|nil { playerId, person } nobody for a script
---@return string|nil why
function Dispute.unknown(who)
    return who and who.playerId and not who.person and "not_ready" or nil
end

--@ Whether a bill is their own business: they wrote it, have to pay it or paid something on it
---@param about table { uid, issuer = 0 for a script, parts }
---@param uid integer|nil nil for the console and scripts
---@return string|nil why
function Dispute.own(about, uid)
    if not uid or uid < 1 then
        return nil
    elseif about.issuer == uid then
        return "judge_own"
    end
    return (about.uid == uid or Dispute.paidBy(about.parts, uid)) and "not_yourself" or nil
end

--@ Whether somebody can not decide about it
---@param about table { uid, issuer, agency, passed, parts = { { uid }, ... } what was paid on it }
---@param judge table { uid = nil for the console and scripts, agency, grade, staff = any agency and any time }
---@param from integer|false the lowest grade that decides
---@return string|nil why
function Dispute.barred(about, judge, from)
    if not judge.staff then
        if about.agency ~= judge.agency then
            return "not_your_agency"
        elseif type(from) ~= "number" or judge.grade < from then
            return "no_access"
        end
    end
    return Dispute.own(about, judge.uid) or about.passed and not judge.staff and "dispute_passed" or nil
end

--@ Where the money comes from when a bill costs less than what was paid on it: what still waits here first, then the agency
---@param parts table[] { payment, uid, amount, out = true when the agency has it }
---@param sum integer
---@return table[]|nil cuts { payment, uid, amount, all }, integer claw what the agency has to give back
function Dispute.cuts(parts, sum)
    local cuts, claw = {}, 0
    for _, out in ipairs({ false, true }) do
        for _, part in ipairs(parts) do
            local amount = (part.out == true) == out and math.min(sum, part.amount) or 0
            if amount > 0 then
                cuts[#cuts + 1] = { payment = part.payment, uid = part.uid, amount = amount, all = amount == part.amount }
                sum, claw = sum - amount, claw + (out and amount or 0)
            end
        end
    end
    if sum > 0 then
        return nil, claw
    end
    return cuts, claw
end

return Dispute
