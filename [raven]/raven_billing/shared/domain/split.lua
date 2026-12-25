BillSplit = {}

--@ How much is taken from where, and which bill gets it. Everything here is plain arithmetic, nothing waits and nothing is changed

local Split = BillSplit

--@ What a bill still needs. held is money that left the player already but is not written down yet
function Split.owed(bill)
    return math.max(0, bill.amount - bill.paid - (bill.held or 0))
end

---@param bills table[]
---@return integer
function Split.total(bills)
    local sum = 0
    for _, bill in ipairs(bills) do
        sum = sum + Split.owed(bill)
    end
    return sum
end

--@ Whoever waited longest is paid first
---@param bills table[] { id, amount, paid, held, due = os.time() }
---@return table[] a new list
function Split.sort(bills)
    local out = {}
    for i = 1, #bills do
        out[i] = bills[i]
    end
    table.sort(out, function(a, b)
        if a.due ~= b.due then
            return a.due < b.due
        end
        return a.id < b.id
    end)
    return out
end

---@param bills table[] the ones to pay, in this order
---@param sum integer
---@return table[] parts { bill = id, amount }, integer left what no bill needs
function Split.parts(bills, sum)
    local parts = {}
    for _, bill in ipairs(bills) do
        local amount = math.min(sum, Split.owed(bill))
        if amount > 0 then
            parts[#parts + 1] = { bill = bill.id, amount = amount }
            sum = sum - amount
        end
    end
    return parts, sum
end

--@ Takes from the places in their order until the sum is there or nothing is left
---@param places table[] { name, have }
---@param sum integer
---@param keep integer|nil what has to be left in all of them together
---@return table[] taken { name, amount }, integer total
function Split.take(places, sum, keep)
    local all = 0
    for _, place in ipairs(places) do
        all = all + math.max(0, place.have)
    end
    local left = math.min(sum, math.max(0, all - (keep or 0)))
    local taken, total = {}, 0
    for _, place in ipairs(places) do
        local amount = math.min(left, math.max(0, place.have))
        if amount > 0 then
            taken[#taken + 1] = { name = place.name, amount = amount }
            left, total = left - amount, total + amount
        end
    end
    return taken, total
end

--@ Who gets how much back. What no payment stands for belongs to whoever has the bill
---@param from table[] { uid, amount }
---@param owner integer
---@param sum integer
---@return table[]|nil back { uid, sum }, nil when the payments are more than that
function Split.back(from, owner, sum)
    local out, byUid = {}, {}
    local function add(uid, amount)
        if amount > 0 and not byUid[uid] then
            byUid[uid] = { uid = uid, sum = 0 }
            out[#out + 1] = byUid[uid]
        end
        if amount > 0 then
            byUid[uid].sum, sum = byUid[uid].sum + amount, sum - amount
        end
    end
    for _, entry in ipairs(from) do
        add(entry.uid, entry.amount)
    end
    if sum < 0 then
        return nil
    end
    add(owner, sum)
    return out
end

--@ Whether money may leave a player who owes something: what stays has to cover the bills
---@param have integer cash and bank together
function Split.mayLeave(have, amount, debt)
    return debt <= 0 or have - amount >= debt
end

return Split
