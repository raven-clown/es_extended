BankSearch = {}

--@ What staff typed to find accounts: the server id of a player, a number or a part of it, a name, an identifier or a job

local Search, Number, Rights = BankSearch, BankNumber, BankRights

local LETTERS <const> = 60
--@ Fewer digits than this fit nearly every number
local DIGITS_LEAST <const> = 3
--@ No server gives out longer ids
local ID_MOST <const> = 6

---@param clean fun(text: string, most: integer): string|nil Takes out what does not show, see BankWire.text
---@return table|nil want { text, id, number, digits }, nil when nothing was typed
function Search.read(value, clean)
    local text = clean(value, LETTERS)
    if not text then
        return nil
    end
    local want = { text = text }
    if text:find("^[%d%s%-%.]+$") then
        local digits = text:gsub("%D", "")
        want.id = text == digits and #digits <= ID_MOST and math.tointeger(tonumber(digits)) or nil
        want.number = Number.read(text)
        want.digits = #digits >= DIGITS_LEAST and #digits <= Number.DIGITS and digits or nil
    end
    return want
end

--@ The owners of the accounts of every job whose name or label has the text in it
---@param kinds table[] Of the book
---@return string[]
function Search.jobs(kinds, text)
    local out, part = {}, text:lower()
    for _, kind in ipairs(kinds) do
        for job, entry in pairs(kind.jobs or {}) do
            if job:lower():find(part, 1, true) or tostring(entry.label or ""):lower():find(part, 1, true) then
                out[#out + 1] = Rights.jobOwner(job)
            end
        end
    end
    table.sort(out)
    return out
end

return Search
