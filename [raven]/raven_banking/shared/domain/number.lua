BankNumber = {}

--@ Account numbers: 10 digits, the first ones say the kind, the last one is a check digit. One wrong digit is noticed at once

local Number = BankNumber
local DIGITS <const> = 10
Number.DIGITS = DIGITS

--@ The digit that makes the whole number right (Luhn)
local function check(body)
    local sum = 0
    for i = 1, #body do
        local digit = body:byte(#body - i + 1) - 48
        if i % 2 == 1 then
            digit = digit * 2
            if digit > 9 then
                digit = digit - 9
            end
        end
        sum = sum + digit
    end
    return (10 - sum % 10) % 10
end

---@param prefix string
---@return boolean
function Number.prefixOk(prefix)
    return type(prefix) == "string" and prefix:match("^[1-9]%d?%d?%d?$") ~= nil
end

--@ How many numbers a prefix has
function Number.room(prefix)
    return 10 ^ (DIGITS - 1 - #prefix) // 1 | 0
end

---@param prefix string
---@param place integer 0 up to room - 1
---@return integer
function Number.make(prefix, place)
    local body = prefix .. ("%0" .. DIGITS - 1 - #prefix .. "d"):format(place)
    return math.tointeger(tonumber(body .. check(body)))
end

--@ A number as a player or a script wrote it, with or without the signs between the digits
---@return integer|nil
function Number.read(value)
    if math.type(value) == "float" then
        value = math.tointeger(value)
    end
    if type(value) ~= "string" and (math.type(value) ~= "integer" or value < 0) then
        return nil
    end
    local text = tostring(value)
    if #text > 32 then
        return nil
    end
    text = text:gsub("[%s%-%.]", "")
    if #text ~= DIGITS or not text:match("^[1-9]%d+$") then
        return nil
    end
    if check(text:sub(1, -2)) ~= text:byte(-1) - 48 then
        return nil
    end
    return math.tointeger(tonumber(text))
end

---@param format string "###-#-#####-#"
function Number.show(number, format)
    local text, place = tostring(number), 0
    local count = select(2, format:gsub("#", ""))
    if count ~= #text then
        return text
    end
    return (format:gsub("#", function()
        place = place + 1
        return text:sub(place, place)
    end))
end

--@ The same for others to read, only the last five digits are there
function Number.masked(number, format)
    local text, hidden = Number.show(number, format), #tostring(number) - 5
    return (text:gsub("%d", function()
        hidden = hidden - 1
        return hidden >= 0 and "x" or nil
    end))
end

return Number
