RavenAnswers = {}

--@ What a script gets from a field and from a button in a table

local Answers = RavenAnswers

--@ nil when nothing was typed, otherwise a text without spaces around it. A number comes back as text too
---@param value any
---@param numbers table|false { round, positive }
---@return boolean ok, string|nil value
function Answers.typed(value, numbers)
    if value == nil then
        return true, nil
    end
    local text = tostring(value):match("^%s*(.-)%s*$")
    local number = numbers and tonumber(text)
    if not number then
        return true, text
    end
    if number ~= number or math.abs(number) == math.huge then
        return false
    end
    if numbers.round then
        if math.type(number) == "float" then
            number = math.floor(number + 0.5)
        end
        text = math.type(number) == "integer" and tostring(number) or ("%.0f"):format(number)
    end
    if numbers.positive and number <= 0 then
        return false
    end
    return true, text
end

--@ The value of {{Text|value}}. Numbers, true and false arrive as such, scripts compare them that way
function Answers.pressed(text)
    if text == "true" then
        return true
    elseif text == "false" then
        return false
    elseif text == "null" then
        return nil
    end
    local number = tonumber(text)
    if number and tostring(number) == text then
        return number
    end
    return text
end

return Answers
