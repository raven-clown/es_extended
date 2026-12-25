BillPenalty = {}

--@ What happens to somebody who does not pay for long. Only days they were in the game count

local Penalty = BillPenalty

--@ Midnight is spread over so many seconds, so not everybody is written in the same one
local SPREAD <const> = 600

--@ The day as one number, 20261224
---@param now integer os.time()
---@param uid integer|nil whose day it is
---@return integer
function Penalty.day(now, uid)
    return math.tointeger(tonumber(os.date("%Y%m%d", now - (uid or 0) % SPREAD)))
end

---@param rule table|false { days, amount }
---@param days integer
---@param owed integer what they owe altogether
function Penalty.on(rule, days, owed)
    return rule ~= false and owed > 0 and days >= rule.days and owed >= rule.amount
end

--@ What one more day costs. Counted from the amount of the bill without earlier fees, and never more than most percent of it
---@param bill table { amount, fee }
---@param rule table { percent, most }
---@return integer
function Penalty.fee(bill, rule)
    local own = bill.amount - bill.fee
    return math.max(0, math.min(own * rule.percent // 100, own * rule.most // 100 - bill.fee))
end

return Penalty
