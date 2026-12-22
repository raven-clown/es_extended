GarageRules = {}

GarageRules.LOCK_GIVE = 1
GarageRules.LOCK_RENT = 2

GarageRules.TYRE_POS = { [0] = "fl", [1] = "fr", [2] = "ml", [3] = "mr", [4] = "rl", [5] = "rr" }
local TYRE_STATES <const> = { ok = true, leak = true, flat = true, rim = true }

---@return string|nil the plate the way vehicles are stored
function GarageRules.plate(value)
    if type(value) ~= "string" or #value > 64 then
        return nil
    end
    local plate = string.upper(value:match("^%s*(.-)%s*$"))
    if plate == "" or #plate > 12 then
        return nil
    end
    return plate
end

---@param locks integer|table bits, or { give = bool, rent = bool }
function GarageRules.lockBits(locks)
    if math.type(locks) == "integer" then
        return locks & 3
    end
    if type(locks) ~= "table" then
        return 0
    end
    return (locks.give and GarageRules.LOCK_GIVE or 0) | (locks.rent and GarageRules.LOCK_RENT or 0)
end

---@param job table|nil { name, grade }
---@param jobs table|nil job name to the lowest grade allowed, nil means everyone
function GarageRules.gradeOk(job, jobs)
    if not jobs then
        return true
    end
    local min = job and jobs[job.name]
    return min ~= nil and job.grade >= min
end

---@return string|nil a vehicle name a player typed, cleaned and cut to 24 characters
function GarageRules.cleanName(value)
    if type(value) ~= "string" or #value > 512 then
        return nil
    end
    value = value:gsub("[%c<>\"'`\\]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    local length = utf8.len(value)
    if value == "" or not length then
        return nil
    end
    if length > 24 then
        value = value:sub(1, utf8.offset(value, 25) - 1)
    end
    return value
end

function GarageRules.percent(value, base)
    return math.max(0, math.min(100, math.floor((tonumber(value) or base) / base * 100)))
end

--@ Lifts a vehicle that leaves a pound to at least this many percent. A vehicle in a better state stays as it is,
--@ and so does a value that was never saved: that vehicle is new
---@param condition table|nil { engine = 0-100, body = 0-100, fuel = 0-100 }
function GarageRules.atLeast(props, condition)
    if type(condition) ~= "table" then
        return
    end
    for field, key in pairs({ engineHealth = "engine", bodyHealth = "body", fuelLevel = "fuel" }) do
        local percent, now = tonumber(condition[key]), tonumber(props[field])
        if percent and now then
            local want = math.max(0, math.min(100, percent)) * (key == "fuel" and 1.0 or 10.0)
            props[field] = math.max(now, want)
        end
    end
end

function GarageRules.num(value, lo, hi)
    value = tonumber(value)
    if not value or value ~= value then
        return nil
    end
    return math.max(lo, math.min(hi, value))
end

---@return table the tyres of a vehicle, old saves that only know burst tyres included
function GarageRules.tyresOf(props)
    if type(props.tyres) == "table" and #props.tyres > 0 then
        return props.tyres
    end
    local burst = type(props.tyreBurst) == "table" and props.tyreBurst or {}
    local out = {}
    for _, t in ipairs({ 0, 1, 4, 5 }) do
        local b = burst[tostring(t)] or burst[t]
        out[#out + 1] = { t = t, w = #out, s = b and "rim" or "ok", h = b and 0 or 1000 }
    end
    return out
end

function GarageRules.tyreView(props)
    local list, out = GarageRules.tyresOf(props), {}
    for i, tyre in ipairs(list) do
        local pos = GarageRules.TYRE_POS[tyre.t] or tostring(tyre.t)
        if #list == 2 then
            pos = i == 1 and "f" or "r"
        end
        out[i] = { pos = pos, state = tyre.s, health = math.floor((tonumber(tyre.h) or 1000) / 10) }
    end
    return out
end

---@return table the door and window flags a client sent, only 0 to 63
function GarageRules.flags(t)
    local out = {}
    if type(t) ~= "table" then
        return out
    end
    for k, v in pairs(t) do
        local i = tonumber(k)
        if v == true and i and i >= 0 and i <= 63 and i == math.floor(i) then
            out[tostring(math.floor(i))] = true
        end
    end
    return out
end

---@return table|nil the tyres a client sent, only known positions and states
function GarageRules.cleanTyres(list)
    if type(list) ~= "table" then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, math.min(#list, 8) do
        local t = list[i]
        if type(t) == "table" then
            local tyre, wheel = math.tointeger(t.t), math.tointeger(t.w)
            if tyre and GarageRules.TYRE_POS[tyre] and not seen[tyre] and wheel and wheel >= 0 and wheel <= 9 and TYRE_STATES[t.s] then
                seen[tyre] = true
                out[#out + 1] = { t = tyre, w = wheel, s = t.s, h = math.floor(GarageRules.num(t.h, 0, 1000) or 1000) }
            end
        end
    end
    return #out > 0 and out or nil
end

return GarageRules
