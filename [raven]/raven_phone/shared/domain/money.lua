PhoneMoney = {}

--@ What a page may ask the bank for. Whether there is enough and who may pay is up to the bank

local Money = PhoneMoney
local MOST <const> = 1000000000000

---@return string|nil number The number of an account
function Money.account(value)
    return type(value) == "string" and #value <= 20 and value:match("^%d+$") or nil
end

---@return integer|nil amount A whole amount above 0
function Money.amount(value)
    value = type(value) == "number" and value == value and math.tointeger(value) or nil
    return value and value >= 1 and value <= MOST and value or nil
end

---@return boolean ok The page makes one for every payment
function Money.isRef(value)
    return type(value) == "string" and #value >= 8 and #value <= 32 and value:match("^%w+$") ~= nil
end

return Money
