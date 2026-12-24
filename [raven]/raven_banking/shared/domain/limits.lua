BankLimits = {}

--@ What a place lets through: how much at once, how much a day and what it costs

local Limits = BankLimits
local HARD <const> = 1000000000000

local function whole(value, least)
    value = math.tointeger(tonumber(value))
    return value and value >= least and value <= HARD and value or nil
end

local function percent(value)
    value = tonumber(value)
    return value and value >= 0 and value <= 100 and value or nil
end

local FIELDS <const> = { most = true, least = true, day = true, fee = true }

--@ Reads false, true or { most, least, day, fee = { flat, percent } }
---@param say fun(text: string, ...: any)
---@return table|nil rule nil is not allowed here
function Limits.read(raw, say, what)
    if raw == nil or raw == false then
        return nil
    end
    if raw == true then
        return {}
    end
    if type(raw) ~= "table" then
        say("%s has to be true, false or { most = 50000 }, it is turned off", what)
        return nil
    end
    local rule, wrong = {}, false
    for name, value in pairs(raw) do
        if not FIELDS[name] then
            say("%s does not know %s", what, tostring(name))
        elseif name ~= "fee" and value ~= false then
            rule[name] = whole(value, 1)
            if not rule[name] then
                say("%s.%s has to be a whole number from 1", what, name)
                wrong = true
            end
        end
    end
    if type(raw.fee) == "table" then
        local flat, part = whole(raw.fee.flat or 0, 0), percent(raw.fee.percent or 0)
        if flat and part then
            rule.fee = (flat > 0 or part > 0) and { flat = flat, percent = part } or nil
        else
            say("%s.fee has to look like { flat = 10, percent = 1.5 }", what)
            wrong = true
        end
    elseif raw.fee then
        say("%s.fee has to look like { flat = 10, percent = 1.5 }", what)
        wrong = true
    end
    if rule.least and rule.most and rule.least > rule.most then
        say("%s.least is above most", what)
        wrong = true
    end
    --@ A limit that can not be read must not become no limit
    if wrong then
        say("%s is turned off until that is right", what)
        return nil
    end
    return rule
end

---@return integer
function Limits.fee(rule, amount)
    local fee = rule.fee
    if not fee then
        return 0
    end
    return fee.flat + math.floor(amount * fee.percent / 100 + 0.5)
end

--@ A whole number a player can ask for. Everything else never comes out of the window
---@return integer|nil
function Limits.amount(value, most)
    if type(value) ~= "number" or value ~= value then
        return nil
    end
    value = math.tointeger(value)
    return value and value >= 1 and value <= math.min(most, HARD) and value or nil
end

---@param used integer|nil Moved today already
---@return string|nil why, integer|nil number
function Limits.problem(rule, amount, used)
    if rule.least and amount < rule.least then
        return "least", rule.least
    end
    if rule.most and amount > rule.most then
        return "most", rule.most
    end
    if rule.day and amount + (used or 0) > rule.day then
        local left = math.max(0, rule.day - (used or 0))
        if left == 0 then
            return "day_over", rule.day
        end
        return "day", left
    end
    return nil
end

return Limits
