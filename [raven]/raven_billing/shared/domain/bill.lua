BillBill = {}

--@ What a bill is, and what is written on it

local Bill = BillBill

--@ The numbers are saved, only add new ones at the end
Bill.KINDS = { "fine", "invoice", "admin", "script" }
Bill.KIND = {}
for i, name in ipairs(Bill.KINDS) do
    Bill.KIND[name] = i
end

--@ ASKED      an invoice the player did not answer yet
--@ OPEN       it has to be paid
--@ PAID, CANCELLED, DECLINED   it is over
--@ TURNING    it is being cancelled and the money goes back, nothing is taken for it any more
Bill.ASKED, Bill.OPEN, Bill.PAID, Bill.CANCELLED, Bill.DECLINED, Bill.TURNING = 1, 2, 3, 4, 5, 6
--@ The same as words, for other scripts
Bill.STATES = { "asked", "open", "paid", "cancelled", "declined", "cancelling" }

--@ How a payment was made. The numbers are saved
Bill.SELF, Bill.AUTO = 1, 2

--@ What a row of the payments is. The numbers are saved
--@ TAKE       cash and main account of a player
--@ ACCOUNT    another account of theirs
--@ REFUND     what goes back to them
--@ PAYOUT     what goes on to an agency
--@ CLAW       what an agency gives back for a refund
Bill.TAKE, Bill.ACCOUNT, Bill.REFUND, Bill.PAYOUT, Bill.CLAW = 1, 2, 3, 4, 5

--@ What became of the money of a payment: it waits here, it went back to the player, nobody got it, or the number of the payout it
--@ left with
Bill.HELD, Bill.BACK, Bill.GONE = 0, 1, 2

---@param value any
---@param most integer
---@return integer|nil
function Bill.amount(value, most)
    if type(value) ~= "number" or value ~= value then
        return nil
    end
    local whole = math.tointeger(value)
    return whole and whole >= 1 and whole <= most and whole or nil
end

local function hidden(code)
    return code < 32 or code >= 127 and code < 160 or code >= 0x200B and code <= 0x200F or code >= 0x2028 and code <= 0x202E
        or code >= 0x2060 and code <= 0x206F or code == 0xFEFF
end

--@ Text of a player without signs that do harm or do not show, and not longer than most letters
---@param bytes integer|nil Longer than that is refused, what is below only loses its end. nil is what most letters can have
---@return string|nil nil when nothing is left
function Bill.text(value, most, bytes)
    if type(value) ~= "string" or #value > (bytes or most * 4) or not utf8.len(value) then
        return nil
    end
    local out = {}
    for _, code in utf8.codes(value) do
        if not hidden(code) then
            if #out == most then
                break
            end
            out[#out + 1] = utf8.char(code)
        end
    end
    local text = table.concat(out):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    return text ~= "" and text or nil
end

--@ "Sara Berg" as "Sara B."
function Bill.short(name)
    local first, rest = tostring(name or ""):match("^(%S+)%s+(%S.*)$")
    if not first or not utf8.len(rest) then
        return name or ""
    end
    --@ A Thai vowel in front of its consonant says nothing alone
    local code = utf8.codepoint(rest, 1)
    local letters = code >= 0x0E40 and code <= 0x0E44 and utf8.len(rest) > 1 and 2 or 1
    return ("%s %s."):format(first, rest:sub(1, utf8.offset(rest, letters + 1) - 1))
end

--@ What a bill is for, as it is saved: { code, amount } from the list of the agency, { false, amount, text } for a text of its own
---@param raw any
---@return table[]
function Bill.lines(raw)
    local out = {}
    for _, line in ipairs(type(raw) == "table" and raw or {}) do
        local amount = type(line) == "table" and math.tointeger(tonumber(line[2]))
        if amount then
            out[#out + 1] = { type(line[1]) == "string" and line[1] or false, amount, type(line[3]) == "string" and line[3] or nil }
        end
    end
    return out
end

--@ Whether the bill can still take money from the player
function Bill.isOpen(bill)
    return bill.state == Bill.OPEN
end

return Bill
