NameMode = {}

--@ What staff set for the whole server travels as one number: the mode in the two lowest bits,
--@ and one bit for every part that is off

NameMode.PARTS = { "id", "name", "job", "ping", "health", "armor", "talking", "tag" }

local MODES <const> = { [0] = "everyone", "staff", "off" }
local NUMBERS <const> = { everyone = 0, staff = 1, off = 2 }
local BITS = {}
for i = 1, #NameMode.PARTS do
    BITS[NameMode.PARTS[i]] = 1 << (i + 1)
end

function NameMode.isMode(name)
    return NUMBERS[name] ~= nil
end

function NameMode.isPart(name)
    return BITS[name] ~= nil
end

local function whole(value)
    return math.tointeger(tonumber(value)) or 0
end

---@return integer
function NameMode.with(value, mode)
    return whole(value) & ~3 | (NUMBERS[mode] or 0)
end

---@return integer
function NameMode.withPart(value, part, on)
    local bit = BITS[part] or 0
    value = whole(value)
    return on and value & ~bit or value | bit
end

---@return string
function NameMode.name(value)
    return MODES[whole(value) & 3] or "everyone"
end

---@return boolean
function NameMode.partOn(value, part)
    return whole(value) & (BITS[part] or 0) == 0
end

return NameMode
