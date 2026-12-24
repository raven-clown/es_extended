BillGrace = {}

--@ The time a player has before the money is taken by itself. Only time on the server counts, so it is saved as seconds that are left.
--@ While somebody is here it is a moment instead, and nothing has to count down

local Grace = BillGrace

---@param left integer seconds that are left
---@param now integer os.time()
---@return integer due
function Grace.due(left, now)
    return now + math.max(0, left)
end

---@return integer seconds
function Grace.left(due, now)
    return math.max(0, due - now)
end

function Grace.over(bill, now)
    return bill.due <= now
end

return Grace
