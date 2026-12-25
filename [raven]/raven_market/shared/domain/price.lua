MarketPrice = {}

--@ What something costs, always in whole numbers. The page counts the same way, see web/src/lib/rules.js

local Price = MarketPrice

Price.CASH, Price.BANK = 1, 2

--@ The tax of a payment from the bank, rounded up. The small part taken off first keeps 5 percent of 100 at 5
---@param sum integer
---@param percent number
---@return integer
function Price.tax(sum, percent)
    if percent <= 0 then
        return 0
    end
    return math.ceil(sum * percent / 100 - 0.000001)
end

--@ The tax is on the whole sum, so a cart is not rounded up once for every line
---@param sum integer
---@param way integer Price.CASH or Price.BANK
---@param percent number
---@return integer total, integer tax
function Price.total(sum, way, percent)
    local tax = way == Price.BANK and Price.tax(sum, percent) or 0
    return sum + tax, tax
end

--@ How much is missing. An account can have cents, the whole numbers in it count
---@param have number
---@param total integer
---@return integer missing 0 when there is enough
function Price.missing(have, total)
    return math.max(0, total - math.floor(have))
end

return Price
