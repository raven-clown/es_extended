BillSearch = {}

--@ What staff typed to find somebody: the server id of a player, the number of a bill, a name or an identifier

local Search, Bill = BillSearch, BillBill

local LETTERS <const> = 64
--@ One letter fits nearly everybody
local LEAST <const> = 2
--@ No server gives out longer ids
local ID_MOST <const>, BILL_MOST <const> = 999999, 4294967295

---@return table|nil want { text = as it was typed, name = a part of a name or nil, id, bill }, nil when there is nothing to look for
function Search.read(value)
    local text = Bill.text(value, LETTERS)
    if not text then
        return nil
    end
    local sign, digits = text:match("^(#?)(%d+)$")
    local number = digits and #digits <= 10 and math.tointeger(tonumber(digits)) or nil
    local want = { text = text }
    if number and number >= 1 then
        want.id = sign == "" and number <= ID_MOST and number or nil
        want.bill = number <= BILL_MOST and number or nil
    end
    if not digits and utf8.len(text) >= LEAST then
        want.name = text
    end
    return (want.name or want.id or want.bill) and want or nil
end

return Search
