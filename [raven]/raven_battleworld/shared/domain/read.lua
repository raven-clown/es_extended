BattleRead = {}

--@ Reading one value of the config. What is wrong is said and replaced

local Read = BattleRead

function Read.number(say, where, value, usual, least, most)
    local got = tonumber(value)
    if got and got == got and got >= least and got <= most then
        return got
    end
    if value ~= nil then
        say("%s has to be a number from %s to %s, %s is used", where, least, most, tostring(usual))
    end
    return usual
end

function Read.whole(say, where, value, usual, least, most)
    return math.floor(Read.number(say, where, value, usual, least, most))
end

function Read.table(say, where, value)
    if value ~= nil and type(value) ~= "table" then
        say("%s has to be a table", where)
    end
    return type(value) == "table" and value or {}
end

---@param words string[]
---@return integer place of the word in words
function Read.word(say, where, value, usual, words)
    for i, word in ipairs(words) do
        if word == value then
            return i
        end
    end
    if value ~= nil then
        say("%s has to be one of %s, %s is used", where, table.concat(words, ", "), words[usual])
    end
    return usual
end

---@return table|nil { x, y, z, h }
function Read.place(value)
    local kind = type(value)
    if kind ~= "table" and kind ~= "userdata" and kind ~= "vector3" and kind ~= "vector4" then
        return nil
    end
    local ok, x, y, z, h = pcall(function()
        return tonumber(value.x), tonumber(value.y), tonumber(value.z), kind ~= "vector3" and tonumber(value.w) or 0.0
    end)
    if not ok or not x or not y or not z then
        return nil
    end
    return { x = x + 0.0, y = y + 0.0, z = z + 0.0, h = (h or 0.0) + 0.0 }
end

return Read
