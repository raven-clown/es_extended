CouncilRules = {}

--@ What can be decided from numbers alone

local Rules = CouncilRules

--@ Meters up and down the server allows between a spot of the config and somebody who stands there
Rules.HEIGHT = 12.0

---@param jobs table<string, table<string, integer>> settings.jobs
---@return boolean
function Rules.has(jobs, job, grade, right)
    local rights = job and jobs[job]
    local from = rights and rights[right]
    return from ~= nil and (tonumber(grade) or 0) >= from
end

--@ Two characters of the same player: char1:abc and char2:abc
---@return boolean
function Rules.same(one, other)
    return one:gsub("^char%d+:", "") == other:gsub("^char%d+:", "")
end

--@ A whole number between two others, nil when it is none
---@return integer|nil
function Rules.count(value, least, most)
    local count = type(value) == "number" and math.tointeger(value) or nil
    return count and count >= least and count <= most and count or nil
end

--@ How far apart two places are, without their height
---@return number
function Rules.flat(a, b)
    return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2)
end

---@return boolean
function Rules.inside(place, at)
    return Rules.flat(place.center, at) <= place.radius
end

--@ Somebody is close enough to work at a spot. The height of the config is only about right
---@return boolean
function Rules.at(spot, at, meters)
    return Rules.flat(spot, at) <= meters and math.abs(spot.z - at.z) <= Rules.HEIGHT
end

--@ The next spot of a place. Never the same twice in a row, and as far from the last one as asked, when there is one
---@param last table|nil { x, y, index }
---@param apart number
---@param random fun(least: integer|nil, most: integer|nil): number like math.random
---@return table spot { x, y, z, index }
function Rules.pick(place, last, apart, random)
    local free, far, best = {}, nil, -1
    for i, spot in ipairs(place.spots) do
        if not last or last.index ~= i then
            local gap = last and Rules.flat(spot, last) or math.huge
            --@ Both can be moved towards each other by the spread
            if gap - place.spread * math.sqrt(2) >= apart then
                free[#free + 1] = i
            end
            if gap > best then
                far, best = i, gap
            end
        end
    end
    local index = #free > 0 and free[random(1, #free)] or far
    local spot = place.spots[index]
    local function moved(value)
        return math.floor((value + (random() * 2 - 1) * place.spread) * 100 + 0.5) / 100
    end
    return { x = moved(spot.x), y = moved(spot.y), z = spot.z, index = index }
end

--@ ms somebody needs at least from one spot to the next
---@param reach number meters they can stand away from each of them
---@return integer
function Rules.walk(from, to, reach, fastest)
    return math.floor(math.max(0, Rules.flat(from, to) - 2 * reach) / fastest * 1000)
end

--@ The day and time of a moment that is already moved to the time zone it is shown in
---@param seconds integer
---@return table { year, month, day, hour, minute } two digits each, four for the year
function Rules.date(seconds)
    local days, rest = seconds // 86400, seconds % 86400
    local shifted = days + 719468
    local era = shifted // 146097
    local doe = shifted - era * 146097
    local yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    local doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    local mp = (5 * doy + 2) // 153
    local month = mp < 10 and mp + 3 or mp - 9
    return {
        year = ("%04d"):format(yoe + era * 400 + (month <= 2 and 1 or 0)), month = ("%02d"):format(month), day = ("%02d"):format(doy - (153 * mp + 2) // 5 + 1),
        hour = ("%02d"):format(rest // 3600), minute = ("%02d"):format(rest % 3600 // 60),
    }
end

return Rules
