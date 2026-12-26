BattleCalendar = {}

--@ Days and times of the schedule. A day is a number like 20261227, a minute counts from midnight, both by the clock of the server

local Calendar, Read = BattleCalendar, BattleRead

Calendar.DAYS = { "sun", "mon", "tue", "wed", "thu", "fri", "sat" }

---@param text any "21:30"
---@return integer|nil minute
function Calendar.clock(text)
    local hour, minute = tostring(text):match("^(%d%d?):(%d%d)$")
    hour, minute = tonumber(hour), tonumber(minute)
    return hour and hour < 24 and minute < 60 and hour * 60 + minute or nil
end

---@return integer day, integer minute
function Calendar.parts(at)
    local now = os.date("*t", at)
    return now.year * 10000 + now.month * 100 + now.day, now.hour * 60 + now.min
end

---@return integer|nil at nil for a day or a time that does not exist
function Calendar.at(day, minute)
    day, minute = math.tointeger(tonumber(day)), math.tointeger(tonumber(minute))
    if not day or not minute or day < 20000101 or day > 21001231 or minute < 0 or minute >= 1440 then
        return nil
    end
    local at = os.time({ year = day // 10000, month = day // 100 % 100, day = day % 100, hour = minute // 60, min = minute % 60, sec = 0 })
    local same, clock = Calendar.parts(at)
    return same == day and clock == minute and at or nil
end

--@ The first time of an entry of the config that is not before from
---@param entry table { minute, days = { [1 to 7] = true } or false }
---@return integer at
function Calendar.next(entry, from)
    local now = os.date("*t", from)
    for i = 0, 8 do
        local at = os.time({ year = now.year, month = now.month, day = now.day + i, hour = entry.minute // 60, min = entry.minute % 60, sec = 0 })
        if at >= from and (not entry.days or entry.days[os.date("*t", at).wday]) then
            return at
        end
    end
    return from + 7 * 86400
end

--@ Matches that open by themselves
---@return table[] { { minute, days, note, options } }
function Calendar.read(say, raw)
    local out = {}
    for i, entry in ipairs(Read.table(say, "Config.Schedule.every", raw)) do
        entry = type(entry) == "table" and entry or {}
        local minute, days, fine = Calendar.clock(entry.at), false, true
        if entry.days ~= nil then
            days = {}
            for _, name in ipairs(type(entry.days) == "table" and entry.days or { entry.days }) do
                local place = nil
                for k, day in ipairs(Calendar.DAYS) do
                    place = day == name and k or place
                end
                if place then
                    days[place] = true
                else
                    say("the entry %d of Config.Schedule.every has the day %s, it has to be one of %s", i, tostring(name), table.concat(Calendar.DAYS, ", "))
                end
            end
            fine = next(days) ~= nil
        end
        if not minute then
            say("the entry %d of Config.Schedule.every needs a time like \"21:30\"", i)
        elseif fine then
            local options = {}
            for key, value in pairs(entry) do
                if key ~= "at" and key ~= "days" and key ~= "note" then
                    options[key] = value
                end
            end
            out[#out + 1] = { place = i, minute = minute, days = days, note = type(entry.note) == "string" and entry.note or "", options = options }
        end
    end
    return out
end

return Calendar
