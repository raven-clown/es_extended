PhonePlan = {}

--@ Appointments: when they come again. web/src/lib/plan.js counts the same way

local Plan = PhonePlan

Plan.ONCE, Plan.DAY, Plan.WEEK, Plan.MONTH, Plan.YEAR = 0, 1, 2, 3, 4
local DAY <const> = 86400

--@ Days since 1970 of a date
local function dayOf(year, month, day)
    year = month <= 2 and year - 1 or year
    local era = year // 400
    local yoe = year - era * 400
    local doy = (153 * (month + (month > 2 and -3 or 9)) + 2) // 5 + day - 1
    return era * 146097 + yoe * 365 + yoe // 4 - yoe // 100 + doy - 719468
end

--@ The n-th time after the first. The 31st is the last day in a shorter month
---@param plan table { at, again, zone } zone is the minutes the one who made it is ahead of UTC
---@return integer seconds
function Plan.time(plan, n)
    local again = plan.again
    if n == 0 or again == Plan.ONCE then
        return plan.at
    elseif again == Plan.DAY or again == Plan.WEEK then
        return plan.at + n * (again == Plan.WEEK and 7 or 1) * DAY
    end
    local here = plan.at + plan.zone * 60
    local d = os.date("!*t", here)
    local months = d.month - 1 + n * (again == Plan.YEAR and 12 or 1)
    local year, month = d.year + months // 12, months % 12 + 1
    local first = dayOf(year, month, 1)
    local size = dayOf(month == 12 and year + 1 or year, month % 12 + 1, 1) - first
    return (first + math.min(d.day, size) - 1) * DAY + here % DAY - plan.zone * 60
end

--@ The first time that is not before from
---@return integer|nil seconds nil when there is none any more
function Plan.next(plan, from)
    if plan.at >= from then
        return plan.at
    end
    if plan.again == Plan.ONCE then
        return nil
    end
    local step = ({ DAY, 7 * DAY, 31 * DAY, 366 * DAY })[plan.again]
    local n = math.max(1, (from - plan.at) // step)
    while Plan.time(plan, n) < from do
        n = n + 1
    end
    return Plan.time(plan, n)
end

--@ When the next reminder is due. remind is minutes before, below 0 is none
function Plan.due(plan, now)
    if plan.remind < 0 then
        return nil
    end
    local at = Plan.next(plan, now + plan.remind * 60 + 1)
    return at and at - plan.remind * 60
end

return Plan
