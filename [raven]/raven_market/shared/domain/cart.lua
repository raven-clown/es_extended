MarketCart = {}

--@ What a player wants to buy in one go: a list of { good, times }, every good once. It travels flat as n, times, n, times

local Cart = MarketCart

--@ The most different goods in one cart
Cart.MOST = 20

---@param lines table[] { { n, times }, ... }
---@return integer[]
function Cart.pack(lines)
    local out = {}
    for _, line in ipairs(lines) do
        out[#out + 1] = line.n
        out[#out + 1] = line.times
    end
    return out
end

---@param raw any
---@param shop table of the book
---@return table[]|nil lines nil for something the page never sends. How often is checked when it is bought
function Cart.read(raw, shop)
    local size = type(raw) == "table" and #raw or 0
    if size == 0 or size % 2 ~= 0 or size > Cart.MOST * 2 then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, size, 2 do
        local good = math.type(raw[i]) == "integer" and shop.byN[raw[i]]
        if not good or seen[good] then
            return nil
        end
        seen[good] = true
        out[#out + 1] = { good = good, times = raw[i + 1] }
    end
    return out
end

return Cart
