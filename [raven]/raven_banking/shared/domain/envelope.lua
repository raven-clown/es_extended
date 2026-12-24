BankEnvelope = {}

--@ Money in an envelope that several people open, first come first served. The money waits in an account of its own, and what is in
--@ each part is fixed before anybody opens it

local Envelope = BankEnvelope

--@ NEW   nobody knows yet whether the money is in it
--@ OPEN  can be opened
--@ BACK  its time is over, the rest goes back
--@ DONE  every part is where it belongs
Envelope.NEW, Envelope.OPEN, Envelope.BACK, Envelope.DONE = 1, 2, 3, 4
--@ A part: nobody has it, somebody took it, the money is with them
Envelope.FREE, Envelope.TAKEN, Envelope.PAID = 0, 1, 2

--@ The kind of the account the money waits in, no config can have it
Envelope.KIND = "envelope"

---@param amount integer
---@param shares integer At most as many as amount, so nobody gets nothing
---@param draw? fun(least: integer, most: integer): integer Parts of different size, without it they are even
---@return integer[] parts They add up to amount
function Envelope.split(amount, shares, draw)
    local parts, left = {}, amount
    for i = 1, shares do
        local open = shares - i + 1
        local part = math.ceil(left / open)
        if draw and open > 1 then
            --@ Up to twice of what is fair, and at least 1 stays for everybody after
            part = draw(1, math.max(1, math.min(left - open + 1, 2 * left // open)))
        end
        parts[i], left = part, left - part
    end
    return parts
end

local DAYS <const> = { 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }

---@param text any "12-24"
---@return integer|nil day A number that grows through the year
function Envelope.dayOf(text)
    local month, day = tostring(text):match("^(%d%d)%-(%d%d)$")
    month, day = tonumber(month), tonumber(day)
    if not month or not DAYS[month] or day < 1 or day > DAYS[month] then
        return nil
    end
    return month * 100 + day
end

--@ Whether a day is in the season. One that ends before it begins goes over new year
---@param dates table|false { from = "12-24", to = "01-05" }, false is the whole year
---@param now integer os.time()
function Envelope.inSeason(dates, now)
    if not dates then
        return true
    end
    local from, to = Envelope.dayOf(dates.from), Envelope.dayOf(dates.to)
    local date = os.date("*t", now)
    local today = date.month * 100 + date.day
    if from <= to then
        return today >= from and today <= to
    end
    return today >= from or today <= to
end

return Envelope
