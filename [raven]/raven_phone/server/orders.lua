PhoneOrders = {}

--@ The rest of the bank app: the sign of a shop next to the player, transfers that repeat, and payments that wait for a second person.
--@ The bank decides about all of it, these are requests of the bank app like those in server/bank.lua

local Orders = PhoneOrders
local Text, Money, Bank = PhoneText, PhoneMoney, PhoneBank
local F <const> = Config.Features
local EVERY <const> = { daily = true, weekly = true, monthly = true }
local NOTE <const> = 200

local ASK = Bank.ASK

local function away()
    return not Config.BankReady() and "bank_not_ready" or nil
end

---@return table[] signs { { place, label, person, amount } }, the one the player stands at or nothing
function ASK.sign(person)
    local sign = Config.BankReady() and Config.BankShop(person.source)
    return sign and { { sign.place, sign.label or false, sign.person or false, sign.amount or false } } or {}
end

---@return table[]|false rows { { id, amount, number, person, who made it, whether this player may end it, every, due, times, misses, note }, ... }
function ASK.repeats(person, number)
    number = Money.account(number)
    if not number then
        return false, "failed"
    end
    if away() then
        return false, away()
    end
    local rows, why = Config.BankRepeats(person.source, number)
    if not rows then
        return false, Bank.reason(why)
    end
    local out = {}
    for i, r in ipairs(rows) do
        out[i] = { r.id, r.amount, tostring(r.number), r.person or false, r.who or false, r.mine == true, r.every, r.due, r.times or false, r.misses or false, r.note or false }
    end
    return out
end

--@ The first one goes out right away
---@param every string "daily", "weekly" or "monthly"
---@param times integer 0 goes on until somebody ends it
---@return table|false value { id, pending, fee, next }
function ASK.again(person, from, by, value, amount, every, times, note)
    from, amount, note = Money.account(from), Money.amount(amount), Text.clean(note or "", NOTE)
    if not from or not amount then
        return false, "bank_bad_amount"
    end
    if not note or not EVERY[every] or by == "sign" or by == "shop" or math.type(times) ~= "integer" or times < 0 then
        return false, "failed"
    end
    local to, why, extra = Bank.target(person, by, value)
    if not to then
        return false, why, extra
    end
    if away() then
        return false, away()
    end
    --@ Without an answer it is not sent once more: the bank knows no reference for these, so it would be a second one
    local ok, id, more, next_ = Config.BankRepeat(person.source, from, to, amount, { every = every, times = times, note = note ~= "" and note or nil })
    if not ok then
        return false, id == "database" and "bank_repeat_unknown" or Bank.reason(id), more
    end
    return { id, more == true, 0, next_ or 0 }
end

function ASK.stop(person, id)
    if math.type(id) ~= "integer" then
        return false, "failed"
    end
    if away() then
        return false, away()
    end
    local ok, why, extra = Config.BankRepeatStop(person.source, id)
    if not ok then
        return false, Bank.reason(why), extra
    end
    return true
end

---@param yes boolean Whoever asked for it can only take it back
function ASK.judge(person, id, yes)
    if math.type(id) ~= "integer" or type(yes) ~= "boolean" then
        return false, "failed"
    end
    if away() then
        return false, away()
    end
    local ok, why, extra = Config.BankAnswer(person.source, id, yes)
    if not ok then
        return false, Bank.reason(why), extra
    end
    return true
end

--@ What config.features.lua turns off is a request nobody knows
if not F.signs or not F.transfer then
    ASK.sign = nil
end
if not F.schedules or not F.transfer then
    ASK.repeats, ASK.again, ASK.stop = nil, nil, nil
end
if not F.approvals then
    ASK.judge = nil
end

return Orders
