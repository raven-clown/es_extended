PhoneWork = {}

--@ Which work notifications a character wants. A row is a number made of what is off for it, nothing saved is the way of the config

local Work = PhoneWork

Work.OFF, Work.SILENT, Work.STILL, Work.HIDDEN = 1, 2, 4, 8
Work.ALL = 15
Work.OWN = { "call", "new", "mine", "others" }
--@ Rows of job scripts one character can have changed
Work.MOST = 40
local FOREVER <const> = 1 << 31

local function set(list)
    local out = {}
    for _, name in ipairs(type(list) == "table" and list or {}) do
        out[name] = true
    end
    return out
end

---@param config table Config.Work
---@return table rule { off, locked, quiet }
function Work.rule(config)
    config = type(config) == "table" and config or {}
    return { off = set(config.off), locked = set(config.locked), quiet = math.max(0, math.floor(tonumber(config.quiet) or 60)) }
end

--@ "new", "down" or "case:rob". Job scripts name their own rows, so only the form is checked
function Work.isKey(value)
    return type(value) == "string" and #value <= 40 and value:match("^[%l%d_]+$") ~= nil or type(value) == "string" and #value <= 40 and value:match("^[%l%d_]+:[%w_%-]+$") ~= nil
end

local function bits(value)
    return math.type(value) == "integer" and value >= 0 and value <= Work.ALL and value or nil
end

--@ What was saved, without what is not known
---@return table work { rows = { [key] = bits }, quiet = os.time until when, 0 is not at all }
function Work.clean(raw)
    local out, count = { rows = {}, quiet = 0 }, 0
    raw = type(raw) == "table" and raw or {}
    for key, value in pairs(type(raw.rows) == "table" and raw.rows or {}) do
        value = bits(math.tointeger(tonumber(value)))
        if value and Work.isKey(key) and count < Work.MOST then
            out.rows[key], count = value, count + 1
        end
    end
    out.quiet = math.max(0, math.min(FOREVER, math.tointeger(tonumber(raw.quiet)) or 0))
    return out
end

---@return boolean changed
function Work.set(work, rule, key, value)
    value = bits(value)
    if not value or not Work.isKey(key) or rule.locked[key] then
        return false
    end
    if work.rows[key] == nil then
        local count = 0
        for _ in pairs(work.rows) do
            count = count + 1
        end
        if count >= Work.MOST then
            return false
        end
    end
    work.rows[key] = value
    return true
end

---@param now integer os.time
function Work.pause(work, rule, on, now)
    work.quiet = on and (rule.quiet > 0 and now + rule.quiet * 60 or FOREVER) or 0
end

--@ What is off for a row right now
---@return integer bits
function Work.bits(work, rule, key, now)
    if rule.locked[key] then
        return 0
    elseif work.quiet > now then
        return Work.ALL
    end
    return work.rows[key] or rule.off[key] and Work.OFF or 0
end

---@return boolean
function Work.wants(work, rule, key, now)
    return Work.bits(work, rule, key, now) & Work.OFF == 0
end

return Work
