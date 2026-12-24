BankOffice = {}

--@ What waits for a second person, paying everybody of a job, and transfers that repeat. The numbers are saved, only add new ones at the end

local Office = BankOffice

--@ States of an approval: it waits, it was confirmed, or somebody said no
Office.WAITING, Office.YES, Office.NO = 1, 2, 3
--@ States of a payroll and a schedule: a second person has to confirm it, it goes on, it is finished, or it was stopped
Office.ASKED, Office.ON, Office.OVER, Office.STOPPED = 1, 2, 3, 4
--@ States of one wage. LEFT is for whoever had another job by then
Office.UNPAID, Office.PAID, Office.LEFT = 0, 1, 2

--@ What can wait for a second person
Office.ASKS = { "withdraw", "transfer", "payall", "schedule" }
Office.ASK = {}
for i, name in ipairs(Office.ASKS) do
    Office.ASK[name] = i
end

--@ How often a transfer repeats
Office.EVERY = { "daily", "weekly", "monthly" }

--@ Who is paid when everybody is paid, each one has everybody of the one before
Office.WHO = { "duty", "online", "all" }

---@return integer seconds When the next day begins
function Office.tomorrow(now)
    local date = os.date("*t", now)
    return os.time({ year = date.year, month = date.month, day = date.day + 1, hour = 0 })
end

--@ The date at the place count after the first one, at the same time of the day. The 31st is the last day in a shorter month
---@param first integer seconds
---@param every integer A place in Office.EVERY
---@param count integer
---@return integer seconds
function Office.at(first, every, count)
    local date = os.date("*t", first)
    local clock = { hour = date.hour, min = date.min, sec = date.sec }
    if every ~= 3 then
        return os.time({ year = date.year, month = date.month, day = date.day + count * (every == 2 and 7 or 1), hour = clock.hour, min = clock.min, sec = clock.sec })
    end
    local last = os.date("*t", os.time({ year = date.year, month = date.month + count + 1, day = 0, hour = 12 }))
    return os.time({ year = last.year, month = last.month, day = math.min(date.day, last.day), hour = clock.hour, min = clock.min, sec = clock.sec })
end

local LENGTH <const> = { 86400, 7 * 86400, 28 * 86400 }

--@ The first date after now. Dates that were missed while the server was off do not come back
function Office.next(first, every, now)
    if now < first then
        return first
    end
    --@ A little before where it has to be, months and days of a clock change are not all the same
    local count = math.max(0, (now - first) // (every == 3 and 31 * 86400 or LENGTH[every]) - 1)
    local at = Office.at(first, every, count)
    while at <= now do
        count = count + 1
        at = Office.at(first, every, count)
    end
    return at
end

return Office
