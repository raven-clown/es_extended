OptimizeClean = {}

local Clean = OptimizeClean

local DATES <const> = { datetime = "date", timestamp = "date", date = "day" }
local NUMBERS <const> = { int = true, bigint = true }
local KEYS <const> = { int = true, bigint = true, mediumint = true, smallint = true, char = true, varchar = true }
local SECONDS_FROM <const> = 1000000000
local SECONDS_TO <const> = 100000000000
local MS_FROM <const> = 1000000000000

local function amount(value, fallback, least)
    value = tonumber(value)
    if not value or value ~= value or value < least or value >= math.huge then
        return fallback
    end
    return math.floor(value)
end

local function plain(name)
    return type(name) == "string" and name ~= "" and not name:find("[`%z?%%]")
end

---@param defaults table { batch, pause, most, never = { "users" } }
---@return table? rule, string? problem
function Clean.read(name, raw, defaults)
    if type(raw) ~= "table" then
        return nil, "is not a table"
    end
    if not plain(raw.table) or not plain(raw.column) then
        return nil, "needs table and column"
    end
    for _, never in ipairs(defaults.never) do
        if raw.table:lower() == tostring(never):lower() then
            return nil, ("%s is in Config.CleanNever"):format(raw.table)
        end
    end
    local days, hours = raw.days or 0, raw.hours or 0
    if type(days) ~= "number" or type(hours) ~= "number" then
        return nil, "needs days or hours as a number"
    end
    local age = days * 86400 + hours * 3600
    if not (days >= 0 and hours >= 0 and age >= 3600 and age < math.huge) then
        return nil, "needs days or hours, at least one hour"
    end
    if raw.where ~= nil and (type(raw.where) ~= "string" or not raw.where:find("%S")) then
        return nil, "where has to be a condition in SQL"
    end
    if raw.where and raw.where:find("?", 1, true) then
        return nil, "where cannot have a question mark in it"
    end
    if raw.unit ~= nil and raw.unit ~= "ms" and raw.unit ~= "seconds" then
        return nil, "unit is \"ms\" or \"seconds\""
    end
    return {
        name = name,
        table = raw.table,
        column = raw.column,
        age = math.floor(age),
        unit = raw.unit,
        where = raw.where,
        try = raw.try ~= false,
        batch = math.min(amount(raw.batch, defaults.batch, 1), 5000),
        pause = amount(raw.pause, defaults.pause, 0),
        most = amount(raw.most, defaults.most, 1),
    }
end

--@ What the table looks like decides the key and the kind of time
---@param columns table { { name, type, primary } }
---@return string? problem
function Clean.fit(rule, columns)
    if #columns == 0 then
        return ("there is no table %s"):format(rule.table)
    end
    local time, key, keys = nil, nil, 0
    for _, column in ipairs(columns) do
        if column.name:lower() == rule.column:lower() then
            time = column
        end
        if column.primary then
            key, keys = column, keys + 1
        end
    end
    if not time then
        return ("%s has no column %s"):format(rule.table, rule.column)
    end
    if keys ~= 1 or not KEYS[key.type] then
        return ("%s needs a primary key of one column with a number or a text"):format(rule.table)
    end
    if DATES[time.type] then
        if rule.unit then
            return ("%s is a date, leave unit out"):format(rule.column)
        end
        rule.kind = DATES[time.type]
    elseif NUMBERS[time.type] then
        rule.kind = rule.unit or "seconds"
    else
        return ("%s is neither a date nor a whole number"):format(rule.column)
    end
    rule.key = key.name
end

--@ A number that is something else, or in another unit, would make every row look old
---@return string? problem
function Clean.unit(rule, newest)
    if not newest or newest <= 0 then
        return
    end
    if newest < SECONDS_FROM or newest >= SECONDS_TO and newest < MS_FROM then
        return ("%s does not look like a time since 1970"):format(rule.column)
    end
    if rule.kind == "ms" and newest < MS_FROM then
        return ("%s is in seconds, not in milliseconds"):format(rule.column)
    end
    if rule.kind == "seconds" and newest >= MS_FROM then
        return ("%s is in milliseconds, set unit = \"ms\""):format(rule.column)
    end
end

---@param times table { "05:30" }
---@param now table os.date("*t")
---@return integer? seconds until the next one, nil without one
function Clean.untilNext(times, now)
    local passed, best = now.hour * 3600 + now.min * 60 + now.sec, nil
    for _, text in ipairs(times) do
        local hour, minute = Clean.clock(text)
        if hour then
            local left = hour * 3600 + minute * 60 - passed
            if left <= 0 then
                left = left + 86400
            end
            best = math.min(best or left, left)
        end
    end
    return best
end

---@return integer? hour, integer? minute
function Clean.clock(text)
    local hour, minute = tostring(text):match("^(%d%d?):(%d%d)$")
    hour, minute = tonumber(hour), tonumber(minute)
    if hour and hour < 24 and minute < 60 then
        return hour, minute
    end
end

--@ "7 days", "12 hours", "1 day and 6 hours"
function Clean.age(seconds)
    local days, hours = seconds // 86400, seconds % 86400 // 3600
    local parts = {}
    if days > 0 then
        parts[1] = days == 1 and "1 day" or ("%d days"):format(days)
    end
    if hours > 0 or days == 0 then
        parts[#parts + 1] = hours == 1 and "1 hour" or ("%d hours"):format(hours)
    end
    return table.concat(parts, " and ")
end

return Clean
