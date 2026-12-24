PhoneDue = {}

--@ Bills somebody else wrote for a player: what the message of one says, and where the money may come from

local Due = PhoneDue

--@ ANY is the order the bills resource takes money in by itself
Due.CASH, Due.MAIN, Due.ANY = "money", "bank", "any"

--@ The message in a chat: the number of the bill, what was open when it was sent, and who wrote it
---@param label string|nil
function Due.body(id, owed, label)
    return ("%d %d %s"):format(id, owed, label or "")
end

---@return integer|nil id
function Due.idOf(body)
    local id = math.tointeger(tonumber(type(body) == "string" and body:match("^(%d+) %d+ ") or nil))
    return id and id > 0 and id or nil
end

--@ The sources a phone may use. Cash, the main account and other accounts each have a switch
---@param list table[] { { id, name, balance }, ... }
---@param allowed table { cash, main, accounts }
---@return table[]
function Due.sources(list, allowed)
    local out = {}
    for _, source in ipairs(list) do
        local kind = source.id == Due.CASH and "cash" or source.id == Due.MAIN and "main" or "accounts"
        if source.id == Due.ANY or allowed[kind] then
            out[#out + 1] = source
        end
    end
    return out
end

---@return string|nil id Only one that is in the list
function Due.pick(list, id)
    for _, source in ipairs(list) do
        if source.id == id then
            return id
        end
    end
end

return Due
